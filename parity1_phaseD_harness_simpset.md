# The harness's own simpset lost a deletion (L7823, and every measurement)

## What was wrong

`benchLib.clean_simpset` implements rule A1 on the ambient simpset: a
rewrite that *is* the goal is withheld from the measurement.  It did so
by rebuilding:

    mk_simpset (map clean_fragment (List.rev (ssfrags_of (clasimp_ss ()))))

`ssfrags_of` returns the `ADDFRAG` items of the simpset's history and
nothing else, and `mk_simpset` folds `++` from `empty_ss`.  Every other
history item is therefore dropped -- delete events, the `excluded` set,
the limit, the rewrite maker, weakeners, strategy events.

`derive_clasimp_ss` ends with `remove_simps ["APPEND_ASSOC"]`, and its
own comment says why: HOL4's `APPEND_ASSOC` and the equation
normalisation that respells a trailing cons are each other's reverse,
and the pair loops.  The rebuild put `APPEND_ASSOC` back.  Every goal in
every family was measured on a simpset that loops on appends.

## Evidence

L7823 (`append_listrel1I`) was recorded as "the residual needs an
existential witness splitting a list at a member".  That is refuted:

- auto-only: over budget, and all five search meters read zero -- no
  search ran.
- simp-only: over budget.  `SIMP_CONV` on the same term: fast.
- bisection over the recipe's 82 arguments: the cost is
  `rewrite source_listrel1_def`, i.e. simplification, not search.
- simpset-variant probe: `mk_simpset (rev (ssfrags_of (clasimp_ss ())))`
  is slow where `clasimp_ss ()` is fast.
- four-way ablation over the lost history items: the delete event of
  `APPEND_ASSOC` alone accounts for it.

## The fix

`simpLib.filter_rewrites` (new, owner-chosen): filter each `ADDFRAG`'s
rewrites through the predicate, replay with `build_from_history`,
restore `limit` and `excluded`; return the simpset itself when nothing
is rejected.  `clean_simpset` calls it.  Failing-first test in
`src/simp/src/selftest.sml`: with the old rebuild in place of the
replay, "filter_rewrites keeps a rewrite the simpset removed by name
removed" FAILS; with the replay it is OK (ablation run 2026-09-18).

## Consequence

Every level-2 measurement predates the fix and has to be re-run.
