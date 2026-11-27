# Where Phase B stands, and what is next

Commits so far on `isabelle-tactics`:

- `0d3b15fc8` B1 — `benchRecipe`, the Isabelle method parser
- `41343e491` B2 — five citations remapped to real HOL4 theorems

Working tree (uncommitted at time of writing):

- `src/list/src/listScript.sml` — `takeWhile` and ten theorems, purely
  additive, no attributes.  Under `bin/build -F -t`.
- `src/auto/benchmarks/benchNames.{sig,sml}` — the four takeWhile
  citations wired to the new library theorems; the `Theorems` comment
  widened to cover one Isabelle lemma whose content is split over
  several HOL4 theorems.

These are **two commits, not one**: `src/list` is a library change and
`bench*` is a measurement change.

## Immediately next

1. **`bin/build -F -t` must be green** before either commit lands.
2. **The table must not carry entries the corpus does not cite.**  There
   are 373 entries against 368 citations.  An entry nothing cites is a
   place to park a convenient lemma against a future goal, which is
   exactly the channel A2 exists to close.  Add the converse of "the
   name table covers every name the corpus cites":

       val uncited_entries =
         List.filter
           (fn name => not (List.exists (equal name) cited_by_corpus))
           benchNames.names

   Run it, delete what it names, keep it as a standing invariant.

## Then, in plan order

- **B3** ambient context per theory.  Set collapses nearly completely
  (208 of 333 goals share one five-fact signature); List does not
  collapse at all (197 goals, 104 signatures, empty intersection).  The
  per-theory ambient set for `Set.thy` is `SPECIFICATION`, `SUBSET_DEF`,
  `EXTENSION`, `FUN_EQ_THM`, `DISJOINT_DEF` plus the two
  `source_forall_iff` dest rules.  Definitional equations of translated
  constants belong here too — Isabelle's `fun` makes them ambient by
  default, which is why `by(simp)` closes `sorted_wrt [x]` there.
- **B4** derived exclusions via A1.  Three citations are themselves
  benchmark goals; see the section above.
- **B5** freeze `parityTranslationScript.sml`; delete A2-rejected lemmas.
- **Corpus rewrite** — delete `recipe` and `excl`, derive from
  `source_method` through `benchRecipe` + `benchNames`.
- **Phase C** honest re-measurement, **Phase D** engine gap closure.

## SETTLED with the owner, 2026-08-20

- **The A6 pins are not re-signed.**  Goals keep their `source_*`
  constants.  84 distinct such constants occur in goal terms over 255
  occurrences; only `source_takeWhile` (2) has an identical HOL4
  counterpart, `source_sorted`/`source_sorted_wrt` (32) are blocked by
  the adjacent-vs-all-pairs mismatch, and the rest have no counterpart
  after the no-library-growth decision.  Moving an owner-signed
  integrity pin to improve two goals is a bad trade.  Phase C states
  instead that goals are posed over translation constants, and names it
  a scope limit.  Re-open only with evidence that specific goals turn
  on it.

- **`run_goal`'s budget is made to preempt.**  Wrap the call:

      Thread_Attributes.with_attributes Thread_Attributes.private_interrupts
        (fn _ => Timeout.apply budget run ())

  `private_interrupts` is already defined in portableML and used this
  way by `Future.sml`; nothing there changes.  Ablation test: a tactic
  that loops forever, bounded to one second, returns TIMEOUT in about
  one second, and the test fails with the wrapper commented out.

  Note the framing: the reported numbers were never wrong — `run_goal`
  records true elapsed time and classifies an overrun as TIMEOUT.  What
  was broken is that nothing bounded a single goal, so suite wall clock
  was unbounded and runs wedged.  Operability, not honesty.
