# Phase B2 — the global name table, and what it exposes

Baseline: `1957bc053`.  Table: `src/auto/benchmarks/benchNames.{sig,sml}`,
373 entries covering all 368 citations the corpus's Isabelle methods make.

## A2 is vacuous by construction

The table is keyed by the Isabelle name alone and carries no goal
identifier.  Every argument a derived recipe emits therefore comes from
a name the source proof actually cites, so the Phase A2 provenance
detector can no longer fire: there is no channel through which a lemma
the source never mentioned can reach a goal.  This is the intended end
state, not a weakening of A2 — A2 stays as the guard that the channel
is not reopened.

## Resolution categories

| category        | count | meaning |
|-----------------|-------|---------|
| `Theorems`      | ~300  | a HOL4 theorem (or a fact-list abbreviation) |
| `Context`       |       | an Isar context fact; the translated goal carries it as a hypothesis |
| `Inlined`       | 29    | an Isabelle definition the translation writes out as a beta-redex in the goal, so the citation has nothing left to unfold |
| `Native`        | 6     | applied by a HOL4 engine without being handed it |
| `Unrepresented` | 40    | no HOL4 counterpart |

`Native` is the one category an agent could abuse to make a shortfall
disappear, so the selftest pins its whole membership by name.

## The Unrepresented list was wrong, and by a lot

The first pass put 45 citations here.  Auditing them against the real
theorem database — rather than against a constant-name search — moved
five out on confirmed counterparts:

| citation              | HOL4 counterpart |
|-----------------------|------------------|
| `zip_rev`             | `rich_list$REVERSE_ZIP` (symmetric) |
| `distinct_zipI1`      | `list$ALL_DISTINCT_ZIP` |
| `wf_iff_acc`          | `relation$WF_EQ_WFP` |
| `div_mult2_numeral_eq`| `arithmetic$DIV_DIV_DIV_MULT` |
| `listrel_subset`      | `list$LIST_REL_MEM_IMP` |

The cause of the error is worth recording: `DB.find` returns zero hits
for every query when run from the repo root, because `load` fails there
without printing anything.  A zero-hit result is indistinguishable from
a real absence.  Run `bin/hol` from a directory whose Holmakefile
`INCLUDES` the theories, and sanity-check the harness against a query
that must hit.

`DB.find` also matches theorem *names* only.  Concepts present under a
different name are invisible to it — which is how the `sorted_wrt`
family below was misclassified.

## The remaining 40, by kind

**Constant genuinely absent from HOL4 (17).**  `transpose`, `nths`,
`insort`/`insort_key`/`sort_key`, `lists`/`acc`, `asym`/`lex`, and
`rotate` (which exists only in `combinatorics`, outside the list
library).  `takeWhile` was in this group; it is being added.

**`sorted_wrt`: present, but not the same constant (11).**  HOL4's
`sorting$SORTED R l` constrains only *adjacent* pairs; Isabelle's
`sorted_wrt P l` constrains *all* pairs.  They coincide exactly when
`R` is transitive, which is why `SORTED_APPEND`, `SORTED_EL_LESS` and
`SORTED_ALL_DISTINCT_LIST_TO_SET_EQ` each carry a `transitive R`
hypothesis their Isabelle counterparts do not.

This is a distinct and more interesting limitation than "no
counterpart": the fact exists, but using it costs a side condition the
source proof never had to discharge.  Reporting it as a flat absence
would understate HOL4 and overstate the gap.  The side condition is
itself general (`transitive_LE`, `transitive_LESS` are facts about the
relations, not about any goal), so the honest place to supply it is the
per-theory ambient context of B3 — not a per-citation special case,
which would be exactly the smuggling A2 exists to prevent.

Affected: `sorted_wrt_append`, `sorted_wrt_drop`, `sorted_wrt_map`,
`sorted_wrt01`, `sorted_wrt_iff_nth_Suc_transp`,
`sorted_wrt_mono_rel[OF _ sorted_wrt_upt]`,
`sorted_wrt_mono_rel[OF _ sorted_wrt_upto]`, `sorted_iff_nth_mono`,
`sorted_distinct_set_unique`, `strict_sorted_equal`,
`idem_if_sorted_distinct`.

**Isabelle `bit` class (6).**  `bit_simps`, `possible_bit_def`,
`drop_bit_of_nat`, `bit_take_bit_iff`, `bit_iff_odd_drop_bit`,
`drop_bit_eq_div`.  HOL4's bit reasoning lives in `bitTheory` and the
word libraries with a different organising abstraction; there is no
class of the Isabelle shape to map onto.

**Sets and maps (4).**  `greaterThanLessThan_eq`, `lessThan_Suc_atMost`
(HOL4 has `count`, but no `atMost`/`lessThan` interval family of the
Isabelle shape), `ran_distinct`, `rel_set_def`.

**Locale and inductive-package facts (2).**  `fold_insort_key.remove`
(a locale-qualified fact) and `lists_accD`.

## Three citations are themselves benchmark goals

`sorted_iff_nth_mono`, `sorted_insort_insert_key[of "\<lambda>x. x"]`
and `sorted_wrt01` name lemmas that the corpus also carries as goals.
Supplying them as library facts would let each goal be closed by
itself.  Wherever a counterpart for one of these is added, it must be
added without `[simp]`, and B4's derived exclusions are the enforcement
point — A1 catches the case where the supplied fact *is* the goal.

# B3 input — what the per-goal recipes actually carry

**Scope caveat.** The census below scans only the corpus files that
write entries as literal records (`{id = "...", ...}`).  Roughly 300
further goals live in files that build entries through a helper
(`entry "id" line "method" recipe goal`) — `benchListOrder.sml`,
`benchListRemoval.sml` and their siblings — and are *not* counted here.
The proportions are indicative; the exact figures come from the runtime
dump, not from this scan.  The same blind spot cost an earlier miner
300 goals and 135 citations, so it is worth restating.

Measured over the six literal-record corpus files (753 goals with a
`recipe` field), counting the *set* of `named_at` arguments each recipe
supplies:

| file                    | goals | distinct argument signatures | goals given a `source_*` lemma |
|-------------------------|------:|-----------------------------:|-------------------------------:|
| `benchSetCorpus.sml`    |   333 |                           23 |                            111 |
| `benchListCorpus.sml`   |   197 |                          104 |                             88 |
| `benchProductCorpus.sml`|   106 |                           14 |                            106 |
| `benchMapCorpus.sml`    |    79 |                           13 |                             78 |
| `benchOptionCorpus.sml` |    27 |                           12 |                             10 |
| `benchStringCorpus.sml` |    11 |                           11 |                             11 |
| **total scanned**       |   753 |                              |                            404 |

(These are argument-*set* signatures and so differ from the counts in
the plan, which were taken on a different key; the picture is the same.)

## Sets collapses almost completely

208 of 333 Set goals carry exactly one signature —
`SPECIFICATION, SUBSET_DEF, EXTENSION, FUN_EQ_THM, DISJOINT_DEF` — and
another 80 carry that set plus `source_forall_iffD1/D2`.  Those seven
facts are the ambient context of `Set.thy`, and B3's "collapse to one
per theory" is nearly free here.

The residue is small and explicit: `CONJ_COMM` (14 goals),
`LEFT_FORALL_IMP_THM` (6), `LEFT_EXISTS_AND_THM` (3).  None is cited by
the Isabelle method of the goal that receives it.  Under a derived
recipe they disappear, and those goals either close without them or
become honest shortfalls.

`pred_set$SPECIFICATION` is the only argument supplied to *every* Set
goal, which is the shape an ambient declaration should have.

## List does not collapse, and that is the finding

197 goals, 104 distinct signatures, and an **empty** intersection — no
single fact is supplied to every List goal.  42 goals get no arguments
at all while others get a dozen.  There is no ambient context here to
extract; the per-goal argument list *is* the proof.

## How much of this is uncited

Matching each supplied `parityTranslation$source_*` lemma against the
identifiers in the goal's own Isabelle method string:

- 1768 `source_*` arguments supplied in total
- **370 of 753 goals** receive at least one whose Isabelle name the
  method never mentions
- across **105 distinct** translation lemmas

The matching is deliberately generous (substring, `_def` stripped), so
370 is an upper bound on the problem rather than the shortfall: some of
these are the definitional equations of translated constants, which
Isabelle's `fun` makes ambient by default and which B3 should therefore
declare per theory rather than per goal.  The rest is the §0 finding,
measured.

# The hand-written generality tests do not defend what they look like

`selftest.sml` guards three of the goals §0 names by re-running the
goal's recipe on a *different* term, e.g. for `set_L928_subset_image_iff`:

    recipe_solves (#recipe subset_image_dependency_goal)
      ``((v_source0 SUBSET IMAGE v_function0 (\value. v_predicate0 value) <=>
          ?v_chosen0. v_chosen0 SUBSET (\value. v_predicate0 value) /\
                      v_source0 = IMAGE v_function0 v_chosen0) /\
         v_source0 SUBSET v_source0)``

The intent is "the recipe is general, not tuned to one problem".  But
the witness term *is* the supplied lemma's statement, conjoined with
`v_source0 SUBSET v_source0`.  If the recipe is rigged — if it hands the
goal a lemma that is the goal — then the lemma discharges the first
conjunct and reflexivity discharges the second, and this test passes
precisely *because* of the rigging it is meant to rule out.

The same shape appears for `set_L1604_Pow_singleton_iff` and
`map_L828_finite_graph_map_of`.  A generality test whose witness is
built from the supplied lemma cannot distinguish a general recipe from a
circular one.

Phase A's A1 is the real check — it is semantic and it fires on all
three — so these three hand-written tests should be retired in favour of
A1 running over the corpus, not kept alongside it as if they were
independent evidence.

# SETTLED — how far `src/list` grows for the benchmark

Owner decision, 2026-08-20: add `takeWhile` and nothing else.

`takeWhile` earns its place on library grounds independent of the
benchmark — HOL4 carries `dropWhile` with nine supporting theorems and
has no `takeWhile` at all, which is a hole regardless of what the parity
corpus wants.  It also closes four citations (`set_takeWhileD`,
`takeWhile_nth`, `dropWhile_eq_drop`, `dropWhile_append3`).

The remaining seventeen absent constants — `transpose`, `nths`,
`insort`/`insort_key`/`sort_key`, `lists`/`acc`, `asym`/`lex`, and
`rotate` (which exists only in `combinatorics`) — are **not** being
added.  Each is a real library design decision, and making one in order
to move a benchmark number is letting the benchmark drive the library.
They are reported as translation-limited, per §1.2: a report with forty
honestly diagnosed limitations is a success.

This is the standing answer for any later citation that turns out to
need a constant HOL4 lacks.  A new constant goes into `src/list` when it
is right for the library; otherwise the goal is a documented shortfall.
