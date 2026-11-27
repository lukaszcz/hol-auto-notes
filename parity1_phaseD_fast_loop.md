# Phase D root cause 3: depth-first search can re-enter a state it has left

## Symptom

The membership crossing (root cause 2) closes thirteen goals and
regresses exactly one: `map_L874_map_le_implies_dom_le` in the listmap
family, whose recipe is `fastforce`.  It goes from 0.13s to no answer
at 30s, 120s and 180s.  `force`, `auto` and `blast` still close it
(0.28s / 0.26s / 0.145s), and no other family drifts.

## Diagnosis

`FASTFORCE_TAC` runs `classicalLib.CS_FAST_TAC`, which is
`clasetSearch.DEPTH_SOLVE` over `clasetStep.step`: unbounded
depth-first search, with the unsafe simp wrapper
`NAPPEND (NCHANGED (LIFT (asm_full_simp ss simp_args)), step)`
installed.  blast is not involved.

Env-switch bisect over the crossing: the divergence needs *both* the
`clasetUnify` crossing and the three-spelling `clasetStep.candidates`
lookup; disabling either alone restores a 0.13s solve.  So the crossing
is what routes the search into the state, not what makes the state
inescapable.

A classical trace at level 3 shows the search alternating between two
states and no others:

    A = {g x = NONE, map_le} |- f x <> SOME x'
    B = {f x = SOME x', g x = NONE, map_le} |- F

and a step-kind trace shows the two steps that do it:

    step wrapper
    step intro !t. (t ==> F) ==> ~t
    step wrapper
    step intro !t. (t ==> F) ==> ~t
    ...

`NOT_INTRO` takes `~t` apart into the assumption `t` and the goal `F`;
the unsafe wrapper's `asm_full_simp` runs with `imp_rebuild = true` and
puts the assumption back into the goal as `~t`.  Each step changes the
node, so `NCHANGED` is satisfied and neither step is at fault on its
own; the composite is the identity.

The loop is **pre-existing**.  Ablation: with the engine reverted to
`develop` over a temporary commit, a goal in state A --
`{!k v. L k = SOME v ==> R k = SOME v, R x = NONE} |- L x <> SOME y` --
does not come back on the unmodified engine either.  The crossing only
made a route into A reachable from a goal that previously took another
one.

## Root cause

`DEPTH_SOLVE` has no loop check on expansion.  `member_node` is
consulted only when a node is a *solution*, to suppress duplicate
answers; a node that repeats one of its own ancestors is expanded
again, and a two-step cycle is therefore explored for ever.

## Fix

`clasetSearch.repeats_ancestor`: before expanding a node, compare it
with the `source` of every frame on the stack.  The frame stack is
exactly the ancestor chain -- `frame_for source` records the node whose
expansion the frame holds -- so no new bookkeeping is needed, and
`clasetGoal.equal` is a stored size plus a cached canonical rendering,
so the scan is a walk of integer comparisons.

Completeness is preserved, and strictly improved.  `expand` is a
function of the node, so the subtree below a repetition is the subtree
below the ancestor; every proof through the repeated state is a proof
from the ancestor by a strictly shorter path, offered there as an
alternative that depth-first search reaches once the cycle stops
absorbing it.  `clasetGoal.equal` ignores the replay script (nodes keep
their cached rendering across `record_step`), which is what makes a
returning state equal to the one it returns to.

## Measured

  * `map_L874_map_le_implies_dom_le` closes again.
  * The synthetic subset goal in `src/auto/seeds/selftest.sml`, which
    reproduces the regression without naming a benchmark, closes.
  * The state-A goal terminates and reports no proof instead of not
    coming back.  Closing it is a strength question and is left a pass
    either way, as `src/auto/CLAUDE.md` requires of a goal that is
    merely too hard.
