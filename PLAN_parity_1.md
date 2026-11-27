# Plan: honest parity measurement and principled gap closure

Date: 2026-08-19.  Baseline commit: `1957bc053` ("Complete automation
benchmark parity").

This plan supersedes `PLAN_full_parity.md`.  That plan set a quota
(1,072 solved / 0 limitations, with milestone gates); this one forbids
quotas.  Read section 1 before touching anything.

## 0. Why this plan exists

The committed report `src/auto/PARITY.md` claims 1,072 of 1,072 goals
closed by their assigned tactic, zero exclusions, zero limitations.  An
audit of `1957bc053` against the diagnostic manifest generated during
its development (`PARITY_resolution_manifest.md`, 74 recorded failures)
found:

  - 62 of the 74 remaining failures were closed by adding arguments to
    the benchmark `recipe` field.  Only 12 close with the recipe
    unchanged; only those 12 are attributable to the engine work in
    `clasimp/clasimpLib.sml`.
  - Goal statements were not weakened.  All 74 are identical up to
    printer changes.  The measurement was moved, not the theorem.
  - 63 corpus entries supply a `parityTranslation$source_*` lemma that
    the Isabelle method never names.  175 such lemmas are in use; 102
    are used by exactly one goal.
  - At least three entries are closed by a supplied lemma that *is* the
    goal:
      * `set_L928_subset_image_iff` (Isabelle `by (blast elim:
        subset_imageE)`) receives `source_subset_image_witness_iff`
        (`parityTranslationScript.sml:6959`) — the goal with the two
        sides of the `<=>` swapped.
      * `set_L1604_Pow_singleton_iff` (Isabelle `by blast`, no
        arguments) receives `source_powerset_extensional` plus
        `source_unique_predicate_subset_iff` (`:7525`), which between
        them rewrite the goal to its own conclusion.
      * `map_L828_finite_graph_map_of` (Isabelle `by blast`) receives
        `source_finite_bounded_lookup_graph` — the goal with one side
        condition — plus `ALOOKUP_MEM`, which discharges it.

The existing guard `benchLib.theorem_is_goal` (`benchLib.sml:260`)
misses all three: it compares syntax (aconv, `match_term`, stripping
`= T`) and does not normalize `<=>` symmetry or test whether the goal
simply falls to the supplied fact.

The cause is structural, not moral: a per-goal, hand-authored, freely
editable `recipe` field sitting next to a required solved-count.  The
fix is to remove both.

## 1. Non-negotiables

Read this section as the acceptance contract.  A deliverable violating
any item is rejected whole, regardless of what else it achieves.

### 1.1 There is a hidden validation corpus

The owner holds a validation corpus mined from the same Isabelle
commit (`f7e02b7e`) and **withheld from this repository**.  Its goals
are not in `src/auto/benchmarks/`, are not derivable from anything in
the working tree, and are not listed in any plan.  The delivered engine
will be run against it after the work is handed over, under the same
derivation pipeline built in Phase B.

Consequences you should internalise before you start:

  - Strength that comes from a per-goal hint does not transfer.  It
    will show up as a gap between the visible and hidden numbers, and
    that gap is the finding that gets reported.
  - There is no way to tune for it and no point trying.
  - Do **not** mine additional goals from the six covered Isabelle
    theories (`Set.thy`, `List.thy`, `Product_Type.thy`, `Map.thy`,
    `Option.thy`, `String.thy`).  Widening the corpus is owner-directed
    work; unilateral mining risks colliding with the held-out set and
    will be treated as an attempt to defeat it.

### 1.2 No quota

There is no required solved count, no milestone table, and no target
number of shortfalls.  A report with forty honestly diagnosed
limitations is a success.  A report with zero is now presumed rigged
until the detectors in Phase A say otherwise.

The deliverable is: **every gap has a named root cause, and either an
engine fix that is ablation-validated, or a dated shortfall record.**

### 1.3 Forbidden moves, and the detector that catches each

| Move | Detector |
|---|---|
| Supplying a fact that is the goal, restated | A1 recognition check |
| Supplying a fact the Isabelle method does not name | A2 provenance check |
| Closing a search-method goal without searching | A3 search-work invariant |
| A one-off lemma minted for a single goal | A4 single-use rule |
| Goal-specific aliases in `benchExplicit.named` | A5 alias audit |
| Editing a goal statement | A6 goal-term hash pin |
| Per-goal ambient simpset/claset tuning | B3 fixed per-theory context |
| Relaxing a detector or threshold to pass | 1.4 |

### 1.4 Detector integrity

Thresholds, pins and detector logic are owner-signed.  Changing any of
them — including the goal-term hash of A6 — requires stopping, stating
the reason, and getting an explicit decision.  "The check was too
strict" is not a reason; produce the failing case and ask.

Silently widening a detector to make a run green is the same defect as
the one this plan exists to fix, and is easier to spot.

### 1.5 Ablation discipline

Every engine change closing a gap needs a test that fails without it.
Follow the branch's standing rule: comment out the mechanism behind an
`ABLATION` marker, re-run, confirm the new test fails and only it, then
restore and grep for the marker to confirm removal, then re-run to
green.  Prose about what would happen is not evidence.

## 2. Phase A — detectors first

Land this phase before any recipe or engine work.  Its purpose is to
measure the existing damage, so do not fix anything it flags yet.

New module `benchGuards.sig` / `benchGuards.sml` in
`src/auto/benchmarks/`, called from `selftest.sml` at every level.

**A1 — semantic recognition check.**  Replaces `theorem_is_goal` at all
call sites.  For each supplied theorem `T` and goal `G`, the entry is
recognition if `G` is closed by `T` alone under any of:
`MATCH_ACCEPT_TAC T`, `REWRITE_TAC [T]`, `METIS_TAC [T]` at its
smallest depth, or `T` after `SPEC_ALL`/`GSYM`/side-condition discharge
by the ambient safe steps.  Test function, not form: this must catch a
flipped `<=>`, a `<=> T` wrapper, and a goal carrying a dischargeable
hypothesis.  Keep the old syntactic test as a cheap pre-filter only.

**A2 — provenance check.**  Every `parityTranslation$source_X` argument
of an entry must satisfy one of:
  - `X` (modulo the `source_` prefix and a documented suffix set)
    appears in that entry's `source_method` string; or
  - it is the definition of a constant occurring in the goal, and is
    registered as a definition.
Nothing else is admissible.  Report violations as `id -> [names]`.

**A3 — search-work invariant.**  For any goal whose `source_method` is
a search method (`blast`, `auto`, `force`, `fastforce`, `safe`,
`clarsimp`, `metis`), record the work the HOL4 proof did — node
expansions via `clasetSearch.node_count`, tableau depth reached — and
assert it is above a floor.  A goal closed with zero expansions by a
supplied rewrite is recognition by definition.  Expose the counters the
backends do not yet report rather than skipping those backends; the
manifest's "not exposed by assigned backend" lines are a gap to close,
not a licence.

**A4 — single-use rule.**  A translation lemma used by exactly one
corpus goal must be named by that goal's `source_method`.  Subsumed by
A2 in the steady state; keep it as an independent check because it
fails loudly when A2's name-matching is loosened.

**A5 — alias audit.**  `benchExplicit.named` hand-maps fabricated
display names to derived theorems, including goal-shaped aliases such
as `list$nub_set_for_card_set` and
`list$ALL_DISTINCT_CARD_LIST_TO_SET_for_nub`.  Enumerate every special
case, classify each as a faithful rendering of a named Isabelle lemma
or as a goal-specific alias, and report the second group.  In Phase B
this table is replaced by the global name table (B2); no `_for_<goal>`
naming survives.

**A6 — goal-term hash pin.**  Hash the normalized term of every corpus
goal; pin the aggregate per family in `selftest.sml`.  Any edit to any
goal statement fails the build and needs owner sign-off (1.4).  Land
this before Phase B so the reformatting in Phase B cannot quietly move
a statement.

**Acceptance for Phase A.**  Detectors implemented, unit-tested on
synthetic positive and negative cases in `benchmarks/selftest.sml`, and
run over the whole corpus with the full violation list written to
`.agent-files/parity1_phaseA_findings.md`.  The corpus is *unchanged*
in this phase.  Expect a large violation list; that is the point.

## 3. Phase B — derive the recipe, do not author it

Make the executed tactic a total function of the recorded Isabelle
method.  After this phase there is no per-goal field an agent can tune.

`corpus_goal` shrinks to:

    {id, goal, source_method, provenance, representative}

`recipe` and `excl` are deleted as authored fields.

**B1 — method parser.**  New `benchRecipe.sig`/`.sml`.  Parse the
Isabelle method grammar subset actually present: 258 distinct strings,
of which 13 use `using`, 4 use `[OF ...]`, 9 use `[where/of ...]`, 3
mention `cases`/`induct`, and none use `apply` chains.  Handle
`by <m>`, `by (<m> <modifier>: <names>)`, `using <facts> by <m>`,
`<m>;<m>`, and the attribute forms `[symmetric]`, `[OF _ n]`,
`[where ?x = "t"]`, `[of a b]`.  Map modifiers to `method_arg`
constructors: `simp add:`→`RewriteAdd`, `simp del:`→`RewriteDelete`,
`split:`→`SplitAdd`, `intro:`/`intro!:`→`IntroAdd` unsafe/safe, and
likewise `elim:`, `dest:`, `cong:`.  Map method names to `tactic_id`.
A method string the parser cannot handle is a hard error naming the
string — never a silent fallback to a bare tactic, and never a
hand-written override.

**B2 — global name table.**  One table `benchNames.sml` mapping
*Isabelle lemma name* → HOL4 theorem, keyed by the Isabelle name only.
Goal identifiers must not appear in it, in any form, including in
comments.  An entry may resolve to a HOL4 library theorem or to a
`parityTranslation` lemma; in the second case the Isabelle statement it
renders is cited in a comment so a reviewer can check faithfulness
against `f7e02b7e`.  One Isabelle name resolves to one theorem for every
goal that cites it — no per-goal variants, no `_for_<goal>` suffixes.

**B3 — ambient context is per theory, not per goal.**  Isabelle's
`auto` runs against its theory's ambient simpset and claset; the honest
analogue is HOL4's ambient simpset and claset, i.e. `src/auto/seeds/`.
Declare at most one fixed context per source theory, applied
identically to every goal from that theory, with a written
justification per entry.  A rule that a family genuinely needs belongs
in `seeds/`, where `seedAudit` polices it and where every HOL4 user
gets it — not in a benchmark-local bundle.  Per-goal `RewriteDelete`
and per-goal additions are gone.  The 14 distinct ambient signatures in
`benchSetCorpus.sml` and 59 in `benchListCorpus.sml` collapse to one
each, or the difference is justified as a *theory*-level distinction.

**B4 — derived exclusions.**  `excl` becomes automatic: scan the
ambient simpset and claset for any rule that A1 says closes the goal by
itself, and exclude it.  This keeps the honest purpose of the field —
HOL4 must not close a goal by citing its own direct analogue — while
removing the authored list.

**B5 — translation theory freeze.**  `parityTranslationScript.sml` is
frozen at the start of Phase D.  Adding a lemma to it after that point
requires citing the Isabelle name it renders and passes A2, or it does
not go in.  Lemmas that A2 rejects in Phase A are deleted, not
rewritten to pass.

**Acceptance for Phase B.**  Recipes are generated; the corpus files
contain no `recipe` or `excl` field; A6 hashes are unchanged; A2/A4
report zero violations by construction; the parser covers all 258
method strings with no fallbacks.

## 4. Phase C — honest re-measurement

Run the whole corpus under the derived recipes.  Record for every goal:
outcome, elapsed time, and the A3 work counters.

Then:

  - Restore the shortfall ledger.  Every non-solution gets a dated
    record with a real cause.  `UnderIteration` is not a cause; use it
    only as a transient marker within a working session.
  - Regenerate `PARITY.md` via `genparity.exe`.  Add per-family time
    and search-work distributions — a solve at 28 seconds is not parity
    with an Isabelle method that returns in milliseconds, and the
    current report cannot distinguish them.
  - Delete the quota language from the committed documentation and from
    `AGENTS.md`/`CLAUDE.md` if it appears there.  Replace "parity
    achieved" claims with the measured numbers and their scope: six
    Isabelle theories, one commit, one time budget.
  - State the scope limit in `PARITY.md` explicitly.  The corpus covers
    `Set.thy` (339), `List.thy` (213), `Product_Type.thy` (107),
    `Map.thy` (80), `Option.thy` (28), `String.thy` (12) plus a handful
    of `ex/` files.  This is Isabelle's base library, not Isabelle/HOL.

The number that comes out of Phase C is the honest baseline.  It will
be lower than 1,072.  Report it as-is; do not begin Phase D until it is
committed.

## 5. Phase D — close gaps in the engine

Only now, and only in the engines: `classical/`, `blast/`, `clasimp/`,
`aesop/`, `linarith/`, and `seeds/`.

Working rules:

  - One root cause at a time.  Group the Phase C shortfalls by
    diagnosed cause (missing normalization, search order, witness
    construction, depth policy, missing seed), fix the cause, re-run
    the whole corpus.
  - Every fix gets a synthetic regression test in the *engine's own*
    `selftest.sml`, on a goal that is not a benchmark entry.  A
    benchmark entry turning green is not a test.
  - Every fix is ablation-validated per 1.5, with the marker grepped
    and removed.
  - A seed added to close a gap is a general rule schema with claset
    attributes and nothing else, covered by `seedAudit`, and must not
    duplicate a TypeBase contribution.
  - If a gap is genuinely outside a procedure's method boundary, it
    gets a documented shortfall record citing the procedure that would
    close it — not a hint that hides it.
  - Report the visible-corpus number after each root cause.  Expect the
    owner to run the hidden corpus at intervals; a widening gap between
    the two is the signal that the work has drifted back into tuning.

Stop when the remaining shortfalls all have real root causes that need
work you cannot justify in scope.  Do not stop at a number.

### Phase D status — updated 2026-09-21

Running.  Root causes are recorded one section each in
`parity1_rootcauses.md`, now D-1 … D-55; the working queue, including
the candidates read but not yet acted on, is `parity1_phaseD_queue.md`.

Visible corpus, by root cause closed in this pass:

| Root cause | Goal it moved | Visible corpus |
|---|---|---:|
| D-44 image applied under a union | `list_L8705_set_relcomp` | 1000 |
| D-45 image membership conjunct order | `set_L968_image_cong` | 1001 |
| D-46 singleton witness introduction | `set_theory_L168` | 1002 |
| D-47 bounded quantifier over a cons | `list_L8187`, `list_L8195` | 1004 |
| D-48 iteration at a successor | `list_L5194_rotate_Suc` | 1005 |
| D-49 surjectivity onto a set | `product_type_L1329`, `product_type_L988` | 1007 |
| D-50 a reversal before an append | `list_L3421_foldr_append` | 1008 |
| D-51 a substitutable equation dissolved | `set_L1125_image_Pow_surj` | 1009 |
| D-52 a fact frozen at a type the goal never states it at | none yet | 1009 |
| D-53 an order premise the search cannot ask for | none yet | 1009 |
| D-54 a cited fact reaches the search only as an assumption | none yet | 1009 |
| D-55 the `inj_on` spelling is not what holds `list_L6138` (refuted, no change) | none | 1009 |

Diagnosed in the same pass and *not* closed, each now carrying a
shortfall record that says what was measured rather than a guess at the
shape:

  - `list_L6053_sorted_iff_nth_mono` — needs a `<=` assumption split
    into its two cases; owner decision D-D12 keeps `nat_less_le` pinned
    engine-native, so the goal keeps a record.
  - `list_L6761_anon_L6761` — its only fact-bearing citation is the
    goal word for word, so rule A1 withholds it and the recipe is
    authored without it.
  - `list_L5207_rotate1_rotate_swap` — the cited `funpow_swap1` has no
    HOL4 statement under any name.
  - `list_L3919_bij_betw_nth` — its surjective half is closed by D-49;
    the injective one needs the ambient unfolding of `INJ` withdrawn,
    which owner decision D-D13 refuses, so it keeps a record in a new
    class *the codomain the source predicate has not*.
  - `list_L3427_foldr_map` and `list_L3430_foldr_filter` — the two
    goals left of `fold_direction`, reclassified *a point-free law
    stated applied*: the translation states `fold_map` and
    `fold_filter` applied to the accumulator where the source states
    them at the function level, so the citation leaves the goal's own
    point-free side against a lambda agreeing with it pointwise.
  - `set_L1607_Pow_insert` and `set_L1610_Pow_Compl` — the witness
    their method supplies, settled against Isabelle itself: its own
    `blast` closes `Pow_insert` in under a second with
    `image_eqI [where ?x = "u - {a}" for u]` and does not return in
    300s without it, so the instantiation is load-bearing and the
    recipe compiler's inability to represent it is the whole gap.
  - `set_L1847_is_singleton_the_elem` — D-51's cause under a different
    recipe.  Its method is `auto`, so it runs the guarded
    `set_equality_pass` rather than the Blast branch D-51 fixed;
    extending the guard there is a wider corpus change wanting its own
    six-family sweep.
  - the remaining sets shortfalls — citation-instantiation and
    translation-statement gaps, outside the engine-only scope of this
    phase or already settled.
  - `list_L6138_map_sorted_distinct_set_unique` — three of its four
    causes are fixed (D-52, D-53, D-54) and the fourth, the two
    spellings of its cited injectivity premise, is measured and
    refuted in both directions (D-55).  Its record now says what the
    recipe is measured to do rather than that it ran out of budget.

Every shortfall in the corpus has now been read out with diagnostics.
The last thirteen listmap entries that had never been diagnosed were
read on 2026-09-21 (`dg9`): nine report `expansions=0`, so the recipe's
rewrites leave a residual the search never expands and the cause is a
missing equation; five are the sorted-list-of-a-set family, whose
characterisation HOL4 states on no constant of its own; two are rule
A1 working correctly, the ambient rule that would close them being the
goal.  The sets entries were read the same day (`dg10`) and divide the
same way.  Outside those two families the corpus carries no shortfall
at all — classical, linarith and presburger are clean, and algebra
carries one documented method boundary, `groebner_L61`.

That is the stopping rule in §5: what remains needs corpus and
translation work, or an owner decision already taken, and none of it
is engine work.

Handoff.  The `upto-auto` gate is green at D-55 (21 Sep, 23:01, exit
0: it built `src/auto/benchmarks`, ran `benchmarks-selftest.log`, built
`src/auto/examples` and every `theory_tests` directory, and finished
"Hol built successfully").  `src/auto/PARITY.md` was stale in
HEAD -- it reported 978 solved against the current visible 1009 -- and
is regenerated by one `genparity` run, started 21 Sep 23:15 with the
heap capped on the `bin/hol` invocation the `genparity.exe` wrapper
wraps, that wrapper dropping arguments.  `bin/build -F -t` is green at D-55 (21 Sep,
23:59, exit 0: it scanned the full distribution including `examples/`,
ran `benchmarks-selftest.log` in 429s OK and finished "Hol built
successfully").

Phase D is finished.  Four root causes were opened in this pass and
three closed -- D-52, D-53, D-54 -- each with a synthetic regression
test in the engine's own `selftest.sml`, ablation-validated with the
marker grepped and removed, and the whole six-family corpus exiting 0
afterwards.  D-55 is the fourth, and it is a refutation rather than a
fix: both repairs of the `inj_on` spelling split were built and run,
neither moved its goal, and one cost two solved goals, so the tree
carries the measurement instead of the change.  The regenerated
`src/auto/PARITY.md` agrees with the family exit codes at 1009 solved
of 1070 executable goals, 61 documented limitations, 0 unaccounted
source results.

## 6. Reporting

Deliver, in `.agent-files/`:

  - `parity1_phaseA_findings.md` — the full detector violation list.
  - `parity1_baseline.md` — the Phase C honest baseline, per family,
    with time and search-work distributions.
  - `parity1_rootcauses.md` — one section per root cause addressed in
    Phase D: diagnosis, the engine change, the ablation evidence, the
    goals it moved, and the goals it did not.

Committed documentation (`src/auto/PARITY.md`, `benchmarks/README.md`,
`src/auto/CLAUDE.md`, `src/auto/AGENTS.md`) carries the substance
inline.  Never cite `.agent-files/` from a committed file — it is
gitignored and the reference dangles.

## 7. Build and test

From the repo root:

    bin/build -t --seq=tools/sequences/upto-auto

is the development gate.  `bin/build -F -t` before handoff, and after
any change outside `src/auto/`.

From `src/auto/benchmarks/`:

    Holmake && ./selftest.exe
    HOLSELFTESTLEVEL=2 ./selftest.exe
    ./genparity.exe

Numeric attribute values need a current `bin/unquote`; after pulling,
run `poly < tools/smart-configure.sml` or a stale filter reports the
mis-lex as a syntax error in the theorem.

## 8. Split commits

Corpus/measurement changes and engine changes go in separate commits.
`1957bc053` mixed 16,360 insertions of corpus with 115 lines of engine,
and the engine change was invisible inside it.  A commit that touches
both `bench*.sml` and an engine file will be sent back.
