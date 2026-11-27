# A recognition route A1 could not see

## What was found

The corpus entry `list_L8167_list_all_iff` states

    EVERY P xs <=> !x. MEM x xs ==> P x

which is `listTheory.EVERY_MEM`.  Its recipe was

    benchLib.Invoke
      (benchLib.Simp,
       [benchExplicit.fragment "benchmark list predicate normalization"])

and that fragment is, in full:

    simpLib.std_conv_ss
      {name = "benchmark EVERY membership normalization",
       pats = [``EVERY (predicate : 'a -> bool) xs``],
       conv = Conv.REWR_CONV listTheory.EVERY_MEM}

merged with the same for `EXISTS_MEM`.  The goal was closed by
rewriting with the goal.

## Why A1 missed it

A1 works through `benchLib.permitted_for`, which asks
`named_theorem` for the argument's theorem and compares it with the
goal.  For a fragment,

    named_theorem (SimpFragmentAdd _) = NONE

and an argument with no theorem is permitted.  A fragment is therefore
a hole of exactly the shape A1 exists to close, and it is a worse one
than a plain argument: `std_conv_ss` wraps its theorem in a closure,
so even a detector that tried to look inside would find a function
rather than a `thm`.

This was not on the audit's list.  It is not one of the 62 goals
closed by extra recipe arguments, nor one of the three closed by a
supplied lemma that is the goal -- those were visible.  This one was
not.

## Status

Closed structurally rather than by changing a detector.  The corpus
rewrite removed every call, so `benchExplicit.fragment` and
`list_predicate_normalization_frag` now have no callers at all;
deleting them leaves nothing in the tree that can build a
`SimpFragmentAdd` for a recipe.

The `SimpFragmentAdd` constructor was to be removed as well, so the
hole could not be reopened by writing one line.  **Decided 2026-08-21:
delete it.**  Verified done: `method_arg` carries no such constructor,
nothing under `src/` mentions it, `benchExplicit.fragment` is gone with
its `.sig`, and no benchmark source calls `std_conv_ss`.  The corpus
rewrite had already taken it out; this records that the decision and
the tree agree.

## Consequence for the measurement

`list_L8167_list_all_iff` is no longer solved.  Its Isabelle proof
cites `list.pred_set`, whose HOL4 counterpart is also `EVERY_MEM`, so
even the honest derivation resolves to the goal and the citation is
dropped.  The goal is a `TranslationGap`: HOL4 states as one theorem
two facts that Isabelle distinguishes, and there is no way to give
HOL4 the fact Isabelle used without giving it the answer.
