# A set former an instantiation put behind a membership was an atom

Found 2026-08-28 while closing PLAN_parity_1 step 5, diagnosing the
"Sigma and Times rule forms" class.

## Symptom

`BLAST_TAC` failed

    (\x. x IN A) SUBSET A
    A SUBSET (\x. x IN A)
    A SUBSET C ==> (\x. x IN A) SUBSET (\x. x IN C)

while proving `A SUBSET C ==> A SUBSET C` and
`(!x. P x ==> Q x) ==> P SUBSET Q`.  `AUTO_TAC` and `FASTFORCE_TAC`
proved all of them, so the classical engine had no such gap.

## Mechanism

`IN` is a `boolTheory` constant, `IN = \x f. f x`, so `item IN (\y. b)`
is the beta redex `(\y. b) item` written through that definition.  The
crossing (`0c960a9c8`) made membership the normal form and blast
crosses everything on the way into a pterm --- the goal in
`initialBranch`, the rule in `canonical_data`.  A redex *present in the
goal* is therefore reduced on the way in, by `clasetNorm.formula`'s
`IN`-with-an-abstraction case.

A redex an *instantiation* creates is not.  `SET_SUBSET_I` has
conclusion `?s SUBSET ?t`; against `(\x. x IN A) SUBSET A` it binds
`?s` to the abstraction, and its premise `!x. x IN ?s ==> x IN ?t`
becomes `x IN (\y. y IN A)` inside the search.  blast's pterm
normalisers reduce a redex spelled `Abs $ x` and nothing else:
`norm`'s application case sees `Const(IN,_) $ item $ Abs`, whose head
is a `Const`, and `wkNorm` returns any `Const`-headed term as already
in weak head normal form.  The premise stayed an atom, no rule could
see inside it, and the branch never closed.

So the crossing moved a class of beta redexes out of reach of blast's
beta normaliser.  The classical engine never had the gap because
`clasetNorm.reduction` carries `member_beta_conv` alongside `BETA_CONV`
and runs at every point that compares two forms.

## Evidence

Same probe, same built state, before and after:

    (a) lambda-set on the left of SUBSET   FAILED -> PROVED
    (a) lambda-set on the right of SUBSET  FAILED -> PROVED
    (a) lambda-sets on both sides          FAILED -> PROVED
    (a) control: no lambda                 PROVED -> PROVED
    product_type_L1052_Sigma_mono          FAILED -> PROVED

## Fix

`blastTerm`: `membership` recognises `bool$IN`, and the four
normalisers reduce a membership in an abstraction exactly where they
reduce `Abs $ x` --- `norm`, `normMeasured`, `wkNorm`,
`wkNormMeasured`.  `aconv` is untouched: it reduces neither spelling.

Regression test in `blast/selftest.sml`, "blast reduces a membership an
instantiation put behind a set former".  Ablation-verified: with
`membership` stubbed to `false`, that test and only that test fails
(`SELFTEST=1`).

## What this does not fix

The rest of the Sigma class needs `FST (a,b) = a` and surjective
pairing.

**Correction, 2026-09-02.**  This file recorded the remainder of the
Sigma class as "not an engine gap".  It is a gap, but not the one I
first wrote down here, and the corrected diagnosis is below.

Probe goal, the shape `product_type_L1028_SigmaI` reaches HOL4 in,
reduced to its essential part:

    !A a b. FST ((a, b) : 'a # 'b) IN A ==> a IN A

  * `tableauLib.BLAST_TAC` fails.
  * `classicalLib.FAST_TAC` fails.
  * `clasimpLib.AUTO_TAC` proves it.

The first reading was "the classical engine reduces a projection and
blast does not".  That is wrong: **neither** classical engine reduces
it.  AUTO_TAC proves it because AUTO_TAC is simp plus classical, and it
is the *simpset* that carries `pairTheory.FST`.  So the gap is in the
classical layer's normal form, and blast inherits it.

Four fixes were tried and all four are refuted; nothing of them is in
the tree.

1. **Reduce in the four pterm normalisers** (`norm`, `normMeasured`,
   `wkNorm`, `wkNormMeasured`), where `membership` is recognised.  Red.
   A projection redex *present in the goal* does not reach them.

2. **Reduce at ingest**, in `blastRule.crossed_with`.  Red -- but the
   conversion works: exporting `crossed` and printing it gives
   `!A a b. a IN A ==> a IN A`, and blast proves that reduced goal as a
   control in the same run at the same depth.

3. **Read the search statistics** (`searchGoalWithStats` with an
   identity `accept`, which bypasses reconstruction) with 2 in place:

       result = PROOF FOUND  branches_created = 1  branches_closed = 1

   So the search finds a proof and **reconstruction** rejects it.  This
   is the distinction `run_depths` hides: it raises "found no
   reconstructible proof" whether a proof was found and rejected or
   never found at all.

4. **Reduce in `clasetNorm.reduction`**, which reconstruction replays
   through.  Red, with 1 and 2 also in place.  `reduce_conv` and
   `normalize_conv` demonstrably reduce the probe term afterwards --
   both print `a IN A` -- and `FAST_TAC` still fails on the goal.  That
   is the decisive one: goal-side terms never pass through `reduction`.
   Its own comment says as much: "[reduce_conv] is what shapes the
   engine's terms: an instantiated rule is reduced".  Rules are
   reduced; the goal arrives as written.

**Where the fix has to go.**  Goal-side terms entering the classical
engine, not blast and not `reduction`.  That changes what the engines
treat as the normal form of a goal, for every goal in the corpus, so it
is an owner decision rather than a patch --- and it is the same
decision for any other redex the simpset reduces and the classical
layer does not.

Note when writing a test here: `blast/` builds on `hol.state0` and
opens only `clasetSeedTheory` and `pred_setTheory`.  `FST` does parse
as `pair$FST`, but a goal like `P (FST (a, b)) ==> P a` has a variable
head and is second-order, which blast will not close for reasons that
have nothing to do with the redex.  Use a membership.
