# Phase 8 implementation plan — seeding and benchmarks
# (`src/auto/seeds/`, `src/auto/benchmarks/`)

Date: 2026-08-06.  Owner decisions D63–D70 (this file §0), on top of
PLAN.md §11's Phase-8 sketch and the recorded scope revisions D55–D58.

Status (2026-08-11): delivered and gate-verified.  The exhaustive corpus
contains 874 executable goals, has no under-iteration entries, and its
generated parity report is reproducible byte-for-byte.  All focused,
partial-sequence, style, and full-distribution gates in §10 passed.
Grounding: verified surveys of the delivered layer (Phases 0–5), the
existing seed (`src/auto/rules/clasetSeedScript.sml`), the blast
benchmark harness pattern (`src/auto/blast/selftest.sml:3991–4260`),
the vendored Isabelle snapshot (`.agent-files/sources/`, pinned mirror
commit `f7e02b7e1f311d9c41ee075d22ff788b3e0de6db`), the build-sequence
layout (`tools/sequences/upto-auto`,
`src/parallel_builds/core/Holmakefile`), and the in-repo arith corpora
(`src/integer/testing/`).

Committed sources must not reference `.agent-files/` paths; committed
provenance cites the Isabelle mirror path + pinned commit instead
(e.g. `src/HOL/List.thy:NNN @ f7e02b7e`).  Inside this plan,
`sources/...` refers to the vendored copies.

## 0. Owner decisions (2026-08-06, one-by-one)

- **D63 — Seeding scope: the full 13-theory list, in two waves.**
  Wave 1 = the logic/datatype band the parity suite depends on:
  `pair`, `sum`, `option`, `list`, `pred_set`, `arithmetic`, plus a
  re-audit of the Phase-0 `bool` seed under the new D65 audit.
  Wave 2 = `finite_map`, `integer`, `real`, `string`, `rich_list`,
  `sorting`.  Each wave is gated by the benchmark suite before the
  next proceeds.  Rejected: core-band-only scope (partial parity
  claim, second phase needed anyway); benchmark-driven-only seeding
  (inverts the plan's mining method; corpora never exercise every
  shape users need — exactly how clasets rot).
- **D64 — Seed layout: new post-boss `src/auto/seeds/`, one seed
  theory per source theory plus an umbrella.**  Per-theory theories
  (`pairAutoSeed`, `listAutoSeed`, …) hold the declarations about
  their source theory; umbrella theory `autoSeed` has all of them
  (and the Phase-0 `clasetSeed`) as parents, so `open autoSeedTheory`
  is the one-stop opt-in while per-theory seeds allow fine ancestry
  control.  A selftest enforces umbrella completeness.  Per-theory
  files are exactly D10's promotion unit: promotion moves each file's
  declarations into the theorems' home `*Script.sml` as attributes,
  one mechanical PR per theory.  Rejected: one monolithic seed theory
  (promotion requires dissection; unwanted ancestry; conflict
  magnet); band-split placement (two homes split by a build-sequence
  accident, no semantic gain).
- **D65 — Safety classification enforced by an automated inversion
  audit with explicit waivers.**  A reusable audit library
  synthesizes, for every rule declared safe, the inversion obligation
  expressing the invertibility criterion (`classical.ML:8–16`) and
  attempts to prove it with a fixed prover stack under a budget; the
  seeds' selftest runs the audit over the whole declared corpus.
  Rules the audit cannot check carry an explicit waiver (rule name,
  reason, date) supplied to the audit call; an unwaivered failure is
  a red selftest.  Waiver counts are reported in `PARITY.md`.
  Rejected: recorded manual review only (record and code drift; new
  additions skip review silently); benchmark-regression-only (catches
  only what the corpus exercises; dormant rot).
- **D66 — Benchmark home: dedicated post-boss `src/auto/benchmarks/`
  with a shared harness.**  A harness library generalizing the blast
  selftest pattern (corpus as data, per-goal budgets, solved-count
  and shortfall-list assertions, per-tactic result recording); one
  corpus module per family; one `selftest.exe`.  Exhaustive corpora
  behind `HOLSELFTESTLEVEL >= 2`, a representative slice at level 1.
  Existing per-directory suites (blast Pelletier/Table 1/sets,
  linarith strength suite) stay as engine-level regressions.
  Rejected: distributing into existing selftests (pre-boss dirs
  cannot see post-boss theories or seeds; harness duplication);
  reusing `src/auto/examples/` (conflates human-facing showcase with
  adversarial corpora).
- **D67 — Parity ground truth is the pinned vendored source.**  A
  goal enters the corpus with the method call that closes it in the
  vendored `.thy` file; that recorded call *is* the Isabelle-side
  result (Isabelle solves 100% of the corpus by construction), and
  the gate is the HOL4-side solved count against it.  Wall-clock is
  tracked against our own absolute budgets only; no cross-system
  timing claims.  Rejected: running Isabelle locally (heavyweight
  dependency; cross-logic/kernel/hardware timings invite wrong
  conclusions; the gate gains nothing); a hybrid one-off measurement
  (ages immediately, irreproducible).
- **D68 — Corpus composition and gating.**  Corpus = (1) the Isabelle
  example theories `ex/Classical.thy`, `ex/Set_Theory.thy`,
  `ex/Arith_Examples.thy`, the Presburger and Gröbner example
  theories (vendoring the missing ones at the pinned commit);
  (2) one-call-method lemmas mined from the vendored library files
  (`Set.thy`, `List.thy`, `Map.thy`, plus the wave-2 counterparts)
  translated to HOL4 analogues under the documented selection rule
  (§5.4); (3) the in-repo corpora (`src/integer/testing/`,
  `NUM_RING`/`INT_RING` examples).  Each goal **gates** the tactic
  its Isabelle method maps to (§5.3); the harness additionally
  **records** (never gates) a battery column including `AESOP_TAC`
  for the comparison table.  Rejected: example theories only (the
  seeds would go largely unexercised); battery-gating everything
  (invents obligations without an Isabelle counterpart, drowning the
  shortfall signal in by-design entries).
- **D69 — `algebra_simps`/`field_simps` ship as named collections**
  (closing the hook D58 left open): ThmSetData-backed sets mirroring
  the `Groups.thy`/`Fields.thy` corpora over `num`/`int`/`real`
  (`rat` where the lemma base allows), declared in the corresponding
  seed theories, exposed as stateful ssfrag accessors, wired into no
  default simpset.  Rejected: benchmark-demand-only (mined proofs
  using `simp add: algebra_simps` would have no mapping — the
  demand mechanism would be blinded by the absence); leaving it a
  recorded D58 shortfall (user-facing gap that is cheap to close).
- **D70 — Parity gate: exhaustive accounting with an explicit
  shortfall register; table in committed `src/auto/PARITY.md`.**
  Every corpus goal is either solved by its mapped tactic within
  budget or listed in a per-family shortfall register entry carrying
  goal id, cause class (§5.5), and date.  Selftests assert exact
  solved counts and exact shortfall lists — drift in either direction
  is red (a fixed goal must be promoted out of the register).  The
  comparison table is generated from the harness into `PARITY.md`;
  a family claims parity only when its register has no
  `under-iteration` entries.  Rejected: percentage thresholds (a
  place for regressions to hide; parity becomes statistical);
  counts-only with a hand-written table (drift; compensating
  regressions invisible).

Overarching (unchanged): judge by resulting tactic strength; general,
principled, extensible; benchmark goals are closed by search, never
recognition (`src/auto/CLAUDE.md` testing rules bind this phase most
of all).

## 1. Scope

Delivered by Phase 8 (per PLAN.md §11 as fixed by D63–D70):

1. `src/auto/seeds/`: twelve per-theory seed theories + the `autoSeed`
   umbrella, covering claset rules, `[iff]`, `[split]`, `[arith]`/
   `[arith_split]`, sparse aesop metadata, and the D69 collections;
   every safe classification audited (D65) or waivered.
2. The `seedAudit` inversion-audit library with per-kind obligation
   synthesis, prover stack, budgets, and waiver reporting.
3. `src/auto/benchmarks/`: the `benchLib` harness, five corpus
   families (classical, sets, list/map library mining, linear arith,
   presburger, algebra/ring — see §5.2), shortfall registers, and the
   `PARITY.md` generator.
4. Vendored additions to the pinned Isabelle snapshot (§2.2) with
   updated `sources/README.md` rows.
5. Committed `src/auto/PARITY.md`: per-family corpus size, solved
   counts, shortfall register by cause, budgets, waiver counts.
6. Build wiring (`upto-auto`, `SRCRELNAMES`), selftests at two
   levels, user documentation.

Explicitly not in scope: any change to distribution simpsets or core
theories (promotion, Phase 9, D10); new engines or tactic surface
(the phase adds rules and goals, not code paths — the sole new
user-facing values are the seed theories and the D69 collection
accessors); reviving `ARITH_TAC`/`PRESBURGER_TAC`/`RING_TAC`
(D55/D57/D58 stand; their accepted gaps become register entries);
Isabelle-side measurement (D67); the in-engine `mut_impc` revisit
(PLAN.md §11 — *triggered by* this phase's data if gaps warrant, but
planned separately then).

## 2. Grounding

### 2.1 What exists (verified this session)

- Phase-0 `bool` seed: `src/auto/rules/clasetSeedScript.sml` (19
  declarations: `export_rule` over ancestor theorems + locally proved
  classical variants tagged `[sintro]`/`[selim]`/`[intro]`/
  `[elim=NN]`).  The pattern generalizes directly.
- Attribute/set machinery, all delivered: claset `AncestryData`
  instance + `[intro]`/`[elim]`/`[dest]`/`[sintro]`/`[selim]`/
  `[sdest]` (+ numeric args), `[iff]` (D29/D40), `[split]` (D19),
  `[arith]`/`[arith_split]` (D61), `[norm]`/`[forward]`/
  `[aesop_simp]` (D47), removal functions throughout.
- TypeBase hook contributions: distinctness/injectivity (Phase 0),
  constructor intros via `[iff]` (Phase 3), case splits (Phase S).
  Seeds must not duplicate these (§4.5); the layer already warns on
  duplicate declarations.
- Benchmark precedents: blast selftest's corpus/budget/
  expected-failure/count-assertion pattern
  (`src/auto/blast/selftest.sml:3991–4260`, 30 s budgets,
  `HOLSELFTESTLEVEL` bands); linarith instances strength suite;
  `src/integer/testing/` (Omega/Cooper problem generators and
  corpora).
- Build bands: `rules/`…`aesop/` pre-boss; `linarith/instances/` and
  `examples/` post-boss at the end of `upto-auto`; `SRCRELNAMES`
  lists all layer dirs; `theory_tests` excluded via `!`-entries.
- `src/auto/examples/` is an empty wired post-boss placeholder — it
  stays the showcase home (D66 rejected reusing it); Phase-8 example
  updates are limited to opening `autoSeedTheory` where it improves
  the showcase (non-gating).

### 2.2 Vendoring additions (same pinned commit `f7e02b7e`)

Already vendored and used by this phase: `HOL.thy`, `Set.thy`,
`List.thy`, `Map.thy`, `Groups.thy`, `Fields.thy`, `Presburger.thy`,
`ex/Arith_Examples.thy`, `Examples/Groebner_Examples.thy`.

To vendor (T1), with `sources/README.md` rows; each fetched from the
pinned commit, path verified against the mirror tree at fetch time —
if a listed name does not exist at the pinned commit, the rule is:
locate the theory holding that content at the commit (e.g. sorting
lives in `List.thy`; the Presburger examples historically moved
between `ex/PresburgerEx.thy` and other homes) and vendor that file
instead, recording the actual path:

| File | Guides / feeds |
|---|---|
| `src/HOL/Product_Type.thy` | `pair` seed |
| `src/HOL/Sum_Type.thy` | `sum` seed |
| `src/HOL/Option.thy` | `option` seed |
| `src/HOL/Nat.thy` | `arithmetic` seed |
| `src/HOL/Orderings.thy` | order-rule shapes for arith seeds |
| `src/HOL/Int.thy` | `integer` seed |
| `src/HOL/Real.thy` | `real` seed |
| `src/HOL/String.thy` | `string` seed |
| `src/HOL/Finite_Set.thy` | `pred_set`/`finite_map` seeds |
| `src/HOL/Relation.thy` | `pred_set` relation-rule shapes |
| `src/HOL/ex/Classical.thy` | classical corpus |
| `src/HOL/ex/Set_Theory.thy` | sets corpus |
| Presburger examples (path per above rule) | presburger corpus |

`rich_list` has no Isabelle counterpart; its seed is classified by
shape-analogy to the `List.thy` corpus and recorded as such (§4.2).

### 2.3 HOL4 side inventory method

For each source theory, the wave task builds a declaration inventory:
every Isabelle declaration (`[simp]`, `[intro]`/`[intro!]`,
`[elim]`/`[elim!]`, `[dest]`/`[dest!]`, `[iff]`, `[split]`,
`[arith]`) in the guide file, the HOL4 analogue theorem (located via
`DB.match`/theorem-search; the `theorem-search` agent is the tool of
choice), or "prove locally" when absent, or "no analogue —
recorded" when the concept doesn't exist in HOL4's theory.  The
inventory is a working artifact (scratch/`.agent-files`), never
committed; the committed result is the seed script itself.

## 3. Architecture

```
src/auto/
  rules/         (existing; bool seed stays, re-audited)
  ...
  seeds/         NEW  post-boss: per-theory seeds + autoSeed umbrella
                      + seedAudit library + selftest
  benchmarks/    NEW  post-boss: benchLib harness + corpus modules
                      + genparity tool + selftest
  PARITY.md      NEW  committed, generated comparison table
```

Data flow: seed theories write persistent deltas into the layer's
existing databases (claset, `[iff]`, `[split]`, `[arith]`,
collections); user theories (and the benchmark harness) opt in by
ancestry via `autoSeedTheory`.  Corpus modules feed `benchLib`, which
gates mapped tactics, records the battery, maintains shortfall
registers, and emits the `PARITY.md` table.  `seedAudit` reads the
assembled claset and checks every safe rule.

Both new directories sit in the post-boss band: `seeds/` after
`linarith/instances` (it needs `pred_set`, `finite_map`, `real`,
`sort`, `string`, `rich_list` theories and the linarith instances for
`[arith]` seeding); `benchmarks/` after `seeds/` (its corpus runs
under the seeded state).  Sequence entries added to `upto-auto` (and
`SRCRELNAMES`) in that order, before `src/auto/examples`.

Dependency stratification (CLAUDE.md) is unaffected: pre-boss layer
code never depends on `seeds/`; the layer's *libraries* work with
whatever the ancestry provides, which is exactly the promotion-ready
design.

## 4. Seeding design

### 4.1 Seed theory anatomy and naming

One script per source theory, named `<thy>AutoSeedScript.sml`,
theory `<thy>AutoSeed` (`pairAutoSeed`, `sumAutoSeed`,
`optionAutoSeed`, `listAutoSeed`, `pred_setAutoSeed`,
`arithmeticAutoSeed`, `finite_mapAutoSeed`, `integerAutoSeed`,
`realAutoSeed`, `stringAutoSeed`, `rich_listAutoSeed`,
`sortingAutoSeed`).  The Phase-0 `clasetSeed` keeps its name and
pre-boss home (renaming would churn ancestry for nothing); the
umbrella subsumes it.  Collision check of all new theory names
against the tree is a T1 step.

Each script contains, in order:
1. `export_rule` claset declarations about ancestor theorems
   (kind × safety × optional prio), grouped by Isabelle guide-file
   section, each group headed by a provenance comment
   (`(* List.thy:NNN @ f7e02b7e *)` — upstream path, never
   `.agent-files`).
2. `[iff]`, `[split]`, `[arith]`/`[arith_split]` declarations via the
   existing attributes/exports.
3. Locally proved rule variants (classical forms, missing analogues)
   tagged inline, following the `clasetSeedScript.sml` pattern.
4. D69 collection declarations (in the numeric-theory seeds, §4.6).

Seeds contain *general rule schemas with claset attributes and
nothing else* (CLAUDE.md): no benchmark-statement theorems, nothing
justified by a single goal.

### 4.2 Theory-by-theory plan (waves per D63)

| Wave | Seed | Guide file(s) | Notes |
|---|---|---|---|
| 1 | (`bool` re-audit) | `HOL.thy` | audit + close any HOL.thy gaps |
| 1 | `pairAutoSeed` | `Product_Type.thy` | pairs, `UNCURRY` shapes |
| 1 | `sumAutoSeed` | `Sum_Type.thy` | |
| 1 | `optionAutoSeed` | `Option.thy` | |
| 1 | `listAutoSeed` | `List.thy` | largest wave-1 item |
| 1 | `pred_setAutoSeed` | `Set.thy`, `Finite_Set.thy`, `Relation.thy` | Isabelle's richest claset corpus (`Set.thy` intro/elim/dest density); the classical/sets corpora gate it |
| 1 | `arithmeticAutoSeed` | `Nat.thy`, `Orderings.thy`, `Groups.thy` | incl. `[arith]` facts; num `algebra_simps` part |
| 2 | `finite_mapAutoSeed` | `Map.thy` | `FUPDATE`/`FLOOKUP` analogues |
| 2 | `integerAutoSeed` | `Int.thy` | + int collections part |
| 2 | `realAutoSeed` | `Real.thy`, `Fields.thy` | + real/field collections |
| 2 | `stringAutoSeed` | `String.thy` | thin; mostly `[iff]`/`[simp]`-shaped |
| 2 | `rich_listAutoSeed` | by analogy to `List.thy` | no counterpart; each classification records the analogous `List.thy` shape or an explicit local judgment |
| 2 | `sortingAutoSeed` | `List.thy` (sorting sections) | `sorted`/`PERM` rules |

Classification defaults follow the guide file: `[intro!]`→safe intro,
`[intro]`→unsafe intro, `[elim!]`/`[dest!]`→safe, `[iff]`→`[iff]`,
`[split]`→`[split]`, `arith`-tagged facts→`[arith]` — then every
*safe* classification is confirmed or downgraded by the D65 audit,
and every classification is sanity-checked against the HOL4 analogue
statement (analogues sometimes differ in exact shape; the
classification follows the HOL4 statement, not the Isabelle label).

### 4.3 The inversion audit (`seedAudit`, D65)

Location: `src/auto/seeds/seedAudit.{sig,sml}` (post-boss is fine —
its only consumers are seed selftests and future seed additions).

Obligation synthesis per rule kind, over the *preprocessed* rule as
the claset stores it (the audit consumes `clasetLib.rules_of`
output, so it checks what search actually uses):

- **Safe intro** with premises `P1 … Pn`, conclusion `C`: obligation
  `⊢ ∀(free C). C ⇒ ∃(frees only in premises). P1 ∧ … ∧ Pn` —
  provability of the conclusion must yield provability of all
  premises (no loss of provability).
- **Safe elim/dest** with major `M`, minor premises
  `Hi ⇒ r` (each `Hi` a conjunction of added hypotheses, possibly
  under eigenvariables): two obligations — exhaustiveness
  `⊢ M ⇒ ∨i ∃(eigenvars_i). Hi`, and (information preservation, per
  minor) that assuming `Hi` does not lose `M`-derivable facts is
  *not* separately checkable in general; the audit checks
  exhaustiveness and flags elims whose major premise is consumed
  without appearing derivable from any branch for waiver review.
- **0-subgoal safe rules** (`safe0` net): obligation degenerates to
  the rule itself; nothing to check beyond well-formedness.
- **`[iff]` declarations**: already safe-by-construction from the
  D41 derivation; audited as safe intros/dests of both halves
  (cheap, catches conditional iffs misdeclared unconditional).
- **`[split]` rules**: shape validation already exists (D61 for
  arith; splitLib for `[split]`); the audit re-runs it corpus-wide.

Prover stack for obligations, in order under a per-obligation budget
(default 5 s, configurable): `PROVE_TAC []` /
`mesonLib`, `metisLib.METIS_TAC []`, `SIMP_TAC (srw_ss()) []` then
meson, and — deliberately — the layer's own `AUTO_TAC` last (using
the layer to audit the layer is acceptable because a false *success*
requires unsoundness, not misclassification; the kernel checks
everything).

Waivers: `seedAudit.audit` takes
`{waivers : {rule : string, reason : string, date : string} list}`;
the waiver list lives in `src/auto/seeds/selftest.sml` next to the
audit invocation (code, not comments, so the audit consumes it and
the count is reportable).  Expected waiver classes: quantifier rules
whose obligations are higher-order (`EXISTS_ELIM_THM`-likes are fine;
some choice-adjacent shapes are not), and elims flagged by the
information-preservation caveat.  A waiver is a reviewed human
judgment that the rule *is* safe — rules that are genuinely unsafe
get reclassified, not waivered.

The audit is incremental-friendly: it audits whatever the claset
holds at selftest time, so future seed additions (and promotion-era
inline attributes) stay covered wherever the audit runs.

### 4.4 Aesop metadata policy

Per D48, unsafe rules default to 50% and seeds annotate only where
the CPP'23 corpus or clear structural grounds differ (e.g. lower
priority for duplicating quantifier rules, `[forward]` for
transitivity-shaped dests where Phase 4 established the pattern).
No blanket priority mining: priorities are tuning, the benchmark
suite is the arbiter, and retuning is recorded as data-driven
adjustments in the wave tasks, not new decisions (PLAN.md §11
"Numeric defaults").

### 4.5 Interplay with TypeBase contributions

The TypeBase hook already contributes distinctness, injectivity,
constructor-`[iff]`, and case splits for every registered datatype.
Wave tasks therefore seed only what the hook does not: non-datatype
rules (set/relation/order/arith), induction-adjacent elims where
Isabelle classifies them into the claset, and library-lemma
classifications.  The existing duplicate-declaration warnings are
promoted to selftest assertions in `seeds/` (a seed that duplicates
a TypeBase contribution is a red test, keeping the corpus clean as
TypeBase coverage grows).

### 4.6 `algebra_simps`/`field_simps` collections (D69)

- Settypes `"algebra_simps"` and `"field_simps"` (ThmSetData,
  Symtab-keyed with REMOVE, the D61 pattern), attributes
  `[algebra_simps]`/`[field_simps]`, removal functions.
- Registered in a small `seedCollections.{sig,sml}` module in
  `seeds/` exporting stateful accessors returning ssfrags
  (`algebra_ss : unit -> ssfrag`, `field_ss : unit -> ssfrag`;
  exact names collision-checked in T1 — `arith_ss` precedent says
  lowercase `_ss` accessors are the house style).  Usable as
  `SF`-style arguments and `simp`-mapping support in the harness
  (`simp add: algebra_simps` ↔ adding the fragment).
- Contents mined from `Groups.thy` (semigroup/monoid/group
  rearrangement — instantiated at `num`, `int`, `real`, and `rat`
  where lemmas exist) and `Fields.thy` (division elimination,
  ordered-field rearrangement — `real`, `rat` where possible),
  declared in `arithmeticAutoSeed`, `integerAutoSeed`,
  `realAutoSeed`.  Missing HOL4 analogues are proved in the seed
  theory (expected: a handful of commuted/associated variants).
- Wired into no default simpset; promotion may revisit (D10).

### 4.7 Umbrella and completeness

`autoSeedScript.sml` declares theory `autoSeed` with parents = all
per-theory seeds + `clasetSeed`.  The seeds selftest asserts that
every `*AutoSeedTheory` in the directory is an ancestor of
`autoSeed` (completeness) and that loading `autoSeedTheory` twice is
delta-idempotent (the `rules/theory_tests` reload pattern, reused).
`theory_tests/` scenarios cover child-theory visibility and diamond
merges for at least one representative seed (the machinery is
already tested; one scenario guards the new wiring).

## 5. Benchmark design

### 5.1 The harness (`benchLib`)

`src/auto/benchmarks/benchLib.{sig,sml}`.  Core types:

```
type provenance = {file : string, line : int, commit : string}
type corpus_goal = {
  id : string,              (* family-unique, stable *)
  goal : term,
  source_method : string,   (* the Isabelle call, verbatim *)
  mapped : tactic_id,       (* what this goal gates, §5.3 *)
  excl : exclusion list,    (* self-analogue exclusions, below *)
  provenance : provenance
}
type outcome = SOLVED of Time.time | TIMEOUT | FAILED of string
type family_result = {
  gated : (string * outcome) list,
  battery : (string * tactic_id * outcome) list  (* recorded only *)
}
```

Behavior (generalizing `blast/selftest.sml:3991–4260`):
- Runs the mapped tactic under `Tactical.VALID` and a per-goal
  budget (default 30 s, per-family override); asserts the family's
  exact solved set = corpus minus the family's shortfall register;
  any deviation in either direction is red (D70).
- **Self-analogue exclusion**: a mined library goal whose HOL4
  analogue theorem is itself seeded (or in `srw_ss`) must not be
  closed by its own statement.  The harness applies per-goal
  exclusions (`Excl`/`delrule`-marker lists carried in the corpus
  entry) removing the goal's analogue and aconv-identical variants
  from the tactic's context — mirroring Isabelle's chronological
  state, where a lemma is proved before it is declared.  Corpus
  construction (§5.4) computes these exclusions; the harness
  additionally asserts the exclusion is effective (the goal's
  statement is not aconv to any rule the tactic context supplies).
- Battery mode (level ≥ 2): records outcomes of the non-gating
  column (`AESOP_TAC`, plus `BLAST_TAC`/`AUTO_TAC` where not the
  mapped tactic) into the results file consumed by the `PARITY.md`
  generator.  Battery outcomes are never asserted.
- Level bands: level 1 runs a fixed representative slice per family
  (slice membership is part of the corpus data, not sampling) plus
  all count assertions over the slice; level ≥ 2 runs everything.
  Never prune goals to make a gate pass (CLAUDE.md).

### 5.2 Corpus families and modules

| Module | Contents | Gates |
|---|---|---|
| `benchClassical` | `ex/Classical.thy` translations (minus goals already in blast's Pelletier suite — kept there; the overlap list is recorded, not duplicated) | `BLAST_TAC`, `AUTO_TAC`, `FORCE_TAC` per source call |
| `benchSets` | `ex/Set_Theory.thy` + `Set.thy` mined one-liners | per source call |
| `benchListMap` | `List.thy`, `Map.thy` (+ wave-2 `Option.thy`, `Product_Type.thy`, `String.thy`) mined one-liners | per source call |
| `benchLinarith` | `ex/Arith_Examples.thy` (full mapped-gated corpus; the Phase-5 linarith suite stays as engine regression) | `LINARITH_TAC` (D55 mapping) |
| `benchPresburger` | Presburger example theory + a curated import of `src/integer/testing/` cases | `intLib.ARITH_TAC` / `intLib.COOPER_TAC` (D57) |
| `benchAlgebra` | `Examples/Groebner_Examples.thy` + in-repo `NUM_RING`/`INT_RING` corpora | per-type ring entry points (D58); rat/words/ideal goals enter the register as accepted D58 shortfalls |

Provenance discipline: every entry carries `provenance` with the
upstream path and pinned commit; corpus files never mention
`.agent-files`.

### 5.3 Method → tactic mapping (fixed table, from D55/D57/D58)

| Isabelle call | HOL4 gated tactic |
|---|---|
| `simp`, `simp add: …` | simp with the D28 clasimp-layer simpset (+ mapped additions; `algebra_simps`/`field_simps` ↦ D69 fragments) |
| `auto` (+ modifiers) | `AUTO_TAC` (+ marker vocabulary) |
| `blast` | `BLAST_TAC` |
| `force` | `FORCE_TAC` |
| `fastforce` | `FASTFORCE_TAC` |
| `safe`/`clarify`/`clarsimp` residue proofs | `SAFE_TAC`/`CLARIFY_TAC`/`CLARSIMP_TAC` |
| `arith`, `linarith` | `LINARITH_TAC`; real-class goals may map to the real backends per D55 (mapping recorded per goal) |
| `presburger` | `intLib.ARITH_TAC`, `intLib.COOPER_TAC` (choice recorded per goal) |
| `algebra`, `ring` | `Grobner.NUM_RING` / `intLib` ring / `RealField.REAL_RING`/`REAL_FIELD_TAC` by carrier type |

Method modifiers translate through the shared marker vocabulary
(`intro!:` ↦ `SIntro`, `split:` ↦ `Split`, `simp add:` ↦ plain
rewrites/`SF`, …).  Calls outside this table (`metis`, `meson`,
`smt`, `induct`-then-method, apply-scripts) do not enter the corpus
(§5.4) — they are outside the parity program (PLAN.md §1.1).

### 5.4 Mining selection rule (documented, unbiased)

A library lemma enters the mined corpus iff:
1. its proof in the vendored file is a **single** method call from
   the §5.3 table (with modifiers expressible in our markers), and
2. it has a well-formed HOL4 translation: either an existing
   analogue theorem's statement (used verbatim — no strengthening or
   weakening) or a direct type-for-type translation when no analogue
   exists, and
3. its translation is not aconv to a goal already in the corpus.

The rule is applied to *every* qualifying lemma in the file — no
cherry-picking in either direction; exclusion of a qualifying lemma
requires a per-goal register entry with cause `translation-gap`
(e.g. the statement needs a type or constant HOL4 lacks).  This is
what keeps the corpus honest: the selection is a function of the
source, not of what we expect to pass.  Self-analogue exclusions
(§5.1) are computed here: the goal's analogue name (if seeded or in
`srw_ss`) goes into `excl`.

### 5.5 Shortfall registers and triage protocol

Register entry: `{id, cause, date, note}` with `cause` one of:
- `accepted-gap` — D55/D57/D58-recorded scope reductions (e.g. rat
  ring goals, Omega/Cooper alternation split, no single-name arith);
- `engine-limitation` — documented engine bounds (e.g. blast's
  carried-over Isabelle limits, PLAN.md §6.3); each cites the
  documented limitation; genuinely new engine defects instead become
  `notes/*.md` bug reports per the review-findings convention and a
  register entry pointing at the note;
- `translation-gap` — §5.4(2) failures;
- `under-iteration` — a real strength gap being worked; blocks the
  family's parity claim (D70) until fixed or reclassified by an
  owner decision.

Triage of every failing goal, in order: (1) seeding gap → fix the
seed (the default; this is the "iterate against the benchmark suite"
loop of PLAN.md §11); (2) misclassification → reclassify (audit +
benchmarks re-run); (3) preprocessing/normal-form gap in a mapped
backend → proposed as its own targeted task to the owner (the D57
`IntDP_Munge`-extension route); (4) engine defect → note + register;
(5) none of the above → stays `under-iteration` or goes to the owner
for an accepted-gap ruling.  Per-goal fixes (a rule whose only
justification is one benchmark goal) are recognition and forbidden.

### 5.6 `PARITY.md` generation

`src/auto/benchmarks/genparity.sml` (built as `genparity.exe`) runs
the full corpus in battery mode and writes `src/auto/PARITY.md`:
per family — corpus size, gated-solved count, register summary by
cause, budget, slice size; the battery table (per tactic column,
solved counts); the audit's waiver count; the pinned commit and
generation date.  Deterministic content only is asserted: the seeds/
benchmarks selftests recompute counts and register lists and fail on
mismatch with the committed file, while timings in the file are
informational (measured-on date recorded).  `PARITY.md` cites only
upstream Isabelle paths and in-repo paths.  Updated per release and
at each wave boundary.

## 6. Build integration

- `tools/sequences/upto-auto`: add `src/auto/seeds` then
  `src/auto/benchmarks` after `src/auto/linarith/instances` and
  before `src/auto/examples`; `!src/auto/seeds/theory_tests`
  exclusion entry.  Neither directory sets `HOL_LNSIGOBJ` (the
  sequence-entry constraint recorded in memory/`upto-auto` comments).
- `src/parallel_builds/core/Holmakefile`: `auto/seeds`,
  `auto/benchmarks` into `SRCRELNAMES`.
- Holmakefiles: post-boss (no `hol.state0` heap), `INCLUDES` on the
  layer dirs + the source-theory dirs (`../../pred_set/src`,
  `../../finite_maps`, `../../integer`, `../../real`,
  `../../rational`, `../../string`, `../../sort`, `../../list/src`
  as needed); `selftest.exe` targets with `HOLSELFTESTLEVEL` tee
  into `seeds-selftest.log`/`benchmarks-selftest.log`.
- `src/auto/CLAUDE.md`: extend the architecture map and testing
  rules with the two new directories, the audit, and the register
  discipline (radical-concision style).

## 7. Selftests

`src/auto/seeds/selftest.sml`:
1. D65 audit over the full assembled claset, with the waiver list;
   red on unwaivered failure or stale waiver (waiver naming a rule
   that now passes or no longer exists).
2. Umbrella completeness + reload idempotence (§4.7).
3. No-duplicate assertions vs TypeBase contributions (§4.5).
4. Collection round-trips: add/remove for `"algebra_simps"`/
   `"field_simps"`, fragment accessors build, `Excl` works on
   members (D40 parity).
5. Representative strength smoke tests per seed theory (a few goals
   each, level 1) — the real strength gate lives in `benchmarks/`.

`src/auto/seeds/theory_tests/`: child visibility + diamond merge for
one representative seed; umbrella-through-child scenario.

`src/auto/benchmarks/selftest.sml`:
1. Harness unit tests (budget handling, exclusion effectiveness,
   register accounting — including the both-directions drift checks).
2. Level-1 slices of every family with exact count + register
   assertions.
3. Level ≥ 2: full corpora, battery recording, `PARITY.md`
   consistency check (§5.6).

Gates: every task ends green on
`bin/build -t --seq=tools/sequences/upto-auto`; wave boundaries and
the phase boundary run explicit `bin/build -F -t`; `h4pedant` over
both new directories; `git diff --check`.

## 8. Documentation

- `src/auto/PARITY.md` (§5.6) — the user-facing parity statement.
- Docfiles for the new public SML identifiers: `seedAudit.audit`,
  `seedCollections` accessors and removal functions,
  `benchLib`'s public entry (if any beyond the selftest, else none).
- A short usage section (where the layer's user docs live) on
  `open autoSeedTheory`, per-theory seeds, and the collections
  (`SF`-style use with the layer tactics).
- `sources/README.md` rows for every vendored addition (§2.2).

## 9. Task breakdown

- **T1** Record D63–D70 in PLAN.md §2 + §11 status; vendor §2.2
  files (path verification rule) + README rows; create `seeds/` and
  `benchmarks/` skeletons; build wiring (§6); name-collision checks
  (theory names, `seedAudit`, `benchLib`, `algebra_ss`/`field_ss`,
  settype names); CLAUDE.md updates.
- **T2** `seedAudit`: obligation synthesis per kind, prover stack,
  waiver plumbing, unit tests; run over the existing corpus (Phase-0
  bool seed + TypeBase contributions) and land the initial waiver
  list; bool re-audit findings fixed or waivered.
- **T3** `benchLib` harness + `genparity` skeleton: types, gating/
  battery modes, budgets, exclusion machinery, register accounting;
  unit tests (§7).
- **T4** Seed-independent corpora: `benchLinarith` (full
  `Arith_Examples` mapping), `benchPresburger` (examples theory +
  `src/integer/testing/` import), `benchAlgebra`
  (`Groebner_Examples` + in-repo corpora, D58 accepted-gap register
  entries); first registers land.
- **T5** Wave-1 seeds A: `pairAutoSeed`, `sumAutoSeed`,
  `optionAutoSeed` (inventories, declarations, audit green).
- **T6** Wave-1 seeds B: `listAutoSeed`, `pred_setAutoSeed`,
  `arithmeticAutoSeed` (incl. `[arith]` facts and the num collection
  part); umbrella `autoSeed` v1 (wave-1 parents + `clasetSeed`) +
  completeness/idempotence tests; `theory_tests` scenarios.
- **T7** Classical/sets/list corpora: `benchClassical`, `benchSets`,
  `benchListMap` (wave-1 files) under the §5.4 rule with
  self-analogue exclusions; first full iteration loop over wave-1
  seeds (triage per §5.5); wave-1 boundary: registers free of
  `under-iteration` or owner rulings obtained; `bin/build -F -t`.
- **T8** Wave-2 seeds A: `finite_mapAutoSeed`, `integerAutoSeed`,
  `realAutoSeed` (incl. int/real collection parts; D69 settypes +
  `seedCollections` land here if not already in T6's num part —
  whichever wave first needs them carries the module).
- **T9** Wave-2 seeds B: `stringAutoSeed`, `rich_listAutoSeed`
  (analogy method, recorded), `sortingAutoSeed`; umbrella v2;
  audit green corpus-wide.
- **T10** Wave-2 corpora extensions: `Map.thy`/`Option.thy`/
  `Product_Type.thy`/`String.thy` mining into `benchListMap`/
  `benchSets`; collections mapping support in the harness
  (`simp add: algebra_simps` goals); second iteration loop; wave-2
  boundary gates.
- **T11** Battery mode + `genparity` completion; first committed
  `src/auto/PARITY.md`; consistency selftest; Docfiles + user docs
  (§8).
- **T12** Final audit: live-consumer discipline over every delivered
  mechanism (audit, collections, harness features, registers);
  registers contain no `under-iteration` entries (or explicit owner
  rulings recorded as decisions); phase gate `bin/build -F -t`;
  PLAN.md §11 gate record + Phase-8 status.

Dependencies: T2, T3 after T1 (parallel with each other); T4 after
T3; T5–T6 after T2; T7 after T3+T6; T8–T9 after T7; T10 after
T8–T9; T11 after T10; T12 last.  The wave structure means benchmarks
and seeds interleave by design — T4 lands before any wave-1 seed so
the arith families gate Phase-5 behavior from the start.

## 10. Risks and mitigations

- **Corpus circularity / recognition** (the phase's cardinal risk,
  given the Phase-2 incident record): mined goals overlapping seeded
  statements are neutralized by mandatory self-analogue exclusion
  (§5.1) with an effectiveness assertion; the §5.4 rule makes
  selection a function of the source; the CLAUDE.md recognition
  rules apply verbatim; T12 re-runs the recognition audit
  discipline.
- **Waiver abuse rotting the audit**: waivers are code with reasons
  and dates, counted in `PARITY.md`, stale-checked by selftest; a
  growing waiver count is a visible review flag.
- **Misclassification despite the audit** (exhaustiveness checks
  pass but a rule still hurts search): the benchmark loop is the
  backstop; triage step (2) reclassifies; the D25-style search
  telemetry (trace levels) diagnoses.
- **Corpus size vs build time**: level-1 slices keep the routine
  gate fast; budgets bound worst cases; exhaustive runs at level ≥ 2
  and wave boundaries only.  Slice membership is data, so slice
  drift is reviewable.
- **Timing flakiness on slow hosts**: gates assert counts and
  registers, never timings; budgets are generous (30 s default,
  blast precedent); timing lives in `PARITY.md` as information.
- **Translation bias** (accidentally easier/harder statements):
  verbatim reuse of existing HOL4 analogue statements where they
  exist; type-for-type translation otherwise; provenance per goal
  makes spot-review cheap.
- **`rich_list` analogy drift** (no ground truth): every
  classification records its `List.thy` analogue or an explicit
  local judgment; the audit covers its safe rules like any other.
- **Seed-induced regressions elsewhere in the layer**: seeds are
  ancestry-opt-in and touch no distribution simpset; the existing
  per-directory suites plus `bin/build -F -t` at wave boundaries
  catch interaction regressions (e.g. a new safe rule slowing
  `AUTO_TAC` on old selftest goals).
- **Vendored-path surprises at the pinned commit**: the §2.2
  verification rule resolves moved content at fetch time and records
  actual paths; no plan dependency on exact filenames.
- **Duplicate/conflicting declarations vs TypeBase or `srw_ss`**:
  duplicate warnings promoted to selftest assertions (§4.5); the
  layer's existing cross-kind warnings stay authoritative.

## 11. Interfaces later work relies on (freeze list)

- Theory names: `autoSeed` (umbrella), the twelve `<thy>AutoSeed`
  theories, `clasetSeed` unchanged.  Promotion (Phase 9) consumes
  these per-theory files as its unit of work.
- `seedAudit`: `audit` entry with the waiver-record type; obligation
  semantics per rule kind (§4.3).
- `seedCollections`: settype names `"algebra_simps"`,
  `"field_simps"`; attributes; accessors and removal functions
  (exact identifiers fixed after the T1 collision check).
- `benchLib`: the `corpus_goal`/register data shapes and the
  both-directions drift-assertion semantics (D70); corpus module
  names per §5.2.
- `src/auto/PARITY.md`: path and generated-section format (§5.6).
- Register cause vocabulary (§5.5) — Phase 9 promotion decisions and
  any revived D57/D58 follow-up tasks read it.

## 12. Micro-decisions resolved in this plan

- Seed naming pattern `<thy>AutoSeed`; umbrella `autoSeed`;
  `clasetSeed` untouched.
- Audit prover-stack order and 5 s default obligation budget;
  waiver list lives in `seeds/selftest.sml`.
- Per-goal benchmark budget default 30 s; level-1 slice is explicit
  corpus data.
- Battery column recorded at level ≥ 2 only; never gated.
- Overlap between `ex/Classical.thy` and the blast Pelletier suite
  stays in blast; the benchmarks module records the overlap list.
- `src/integer/testing/` cases are imported (translated into corpus
  data with in-repo provenance), not moved; the directory is
  untouched.
- Working inventories (§2.3) are uncommitted artifacts; committed
  provenance is upstream-path + pinned-commit only.
- New directories carry no `HOL_LNSIGOBJ`; sequence entries per §6.
