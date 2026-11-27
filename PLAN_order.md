# D-34 — order solver (`src/auto/order/`)

Owner decision (2026-09-03): a real order-solver module, wired into
the clasimp stack the way `LINARITH_TAC` is.  Not transitivity as an
unsafe claset rule; not a recorded scope limit.

## What is missing, measured

`AUTO_TAC` on

    WeakLinearOrder le, le a b, le b c  |-  le a c

raises `Tactical.CHANGED_TAC: no change` -- the layer has the order
axioms ambiently (the seeds decompose the premise) and still cannot
chain.  The same probe shows the layer *can* instantiate a bounded
universal: `WeakLinearOrder le, MEM c tail, !item. MEM item tail ==>
le b item |- le b c` closes.  So the gap is chaining alone, and it is
reached only once the search has the two halves as literals -- which
is why the solver belongs where linarith is, inside the search's
simplifier, and not as a standalone tactic bolted on top.

Recorded corpus witnesses: `list_L6029_sorted2` (residual `MEM item'
tail, SORTED le tail, !item. MEM item tail ==> le right item, le left
right, WeakLinearOrder le |- le left item'`),
`list_L6053_sorted_iff_nth_mono`, `list_L415_strict_sorted_simps_2`.

## Where it sits

New pre-boss directory `src/auto/order/`, `HOLHEAP =
$(HOLDIR)/bin/hol.state0`, between `src/auto/linarith` and
`src/auto/clasimp` in `tools/sequences/upto-auto`, and added to
`SRCRELNAMES`.  `src/relation` is sequence entry 20 of `base-hol`, well
before `src/boss`, so relationTheory is in sigobj and needs no
INCLUDES entry.

Files: `orderData`, `orderSolve`, `orderLib` (+ `.sig`),
`selftest.sml`, `Holmakefile`.

## What it decides

**Context discovery.**  The relation and the axioms available for it
are read off the goal's hypotheses: `WeakOrder`, `WeakLinearOrder`,
`StrongOrder`, `StrongLinearOrder`, and the bare `reflexive`,
`irreflexive`, `transitive`, `antisymmetric`, `total`,
`trichotomous`.  One context per relation head; several relations in
one goal are handled independently.

**Atoms.**  For a non-strict context relation `R`: `R x y` (the
weak edge), `relation$STRORD R x y` (the strict edge), and `x = y`.
A strict context contributes strict edges directly and `RC R` weak
ones.

**Normalisation.**  Each literal becomes one of `x <= y`, `x < y`,
`x = y`, `x <> y`.  Negations need axioms and are only taken where the
context supplies them: `~(x <= y)` becomes `y < x` and `~(x < y)`
becomes `y <= x`, both under reflexivity and totality (totality itself
is derived from reflexivity and `trichotomous` when it is not stated).
In a partial order a negative weak literal is not an edge; it is a
target, and the split Isabelle bounds with `order_split_limit` is not
attempted in this cut.

A strict context is reduced on the way in rather than carried: the
context is built for `RC R`, and `order_strict_of_strong`'s
`R = STRORD (RC R)` is applied at each outermost occurrence -- once,
since its right side contains its left.  Both facts and the goal go
through that reduction, and the goal is carried back with `EQ_MP` on
the same equation, so a goal posed about `R` is answered about `R`.

**The graph (as implemented).**  A strict step is taken apart on the
way in: `STRORD R x y` is `R x y` together with `x <> y`.  So the
graph carries weak edges only, chaining is transitivity alone, and the
one closing rule is antisymmetry against a distinction.  That is
complete for the refutation the plan described -- a cycle carrying a
strict edge gives both directions between that edge's ends, so
antisymmetry identifies them and the edge's own distinction denies it
-- and it removes three of the four chaining cases and the weights.
Reachability is a relaxation to a fixpoint, at most one theorem per
node, bounded by `orderSolve.node_limit`.

**Two routes, not one.**  A refutation reads the *negated* goal as a
literal, and a relational atom has a negative reading only under
totality.  A goal that carries no totality -- `transitive R` and two
steps -- therefore has no refutation, and it is proved outright
instead: a weak target is a chain, an equation is two chains meeting,
a `x <> y` is the equation assumed and refuted, and a strict target is
a chain plus that.  The refutation is the fallback.

**Proof.**  The found path is walked and the axiom instances chained
with `MATCH_MP`; there is no reflection and no oracle.

## Interface

`ORDER_TAC : thm list -> tactic`, `ORDER_PROVE : term -> thm`,
`ORDER_CONV : conv`, `ORDER_REDUCER : Traverse.reducer`,
`ORDER_ss : simpLib.ssfrag`, `order_solver : Traverse.ssolver`.
`clasimpLib.derive_clasimp_ss` gains
`add_unsafe_solver orderLib.order_solver` beside the linarith one.

## Tests

`src/auto/order/selftest.sml`: context discovery per premise form,
each normalisation that an axiom licenses and each that it does not,
a weak cycle that is not a contradiction, a cycle with one strict
edge that is, antisymmetry against a disequality, and a refusal on a
relation with no axioms in the context.  Every closing case runs
through `Tactical.VALID`.  `src/auto/clasimp/selftest.sml` gains the
wiring check: a goal that only chaining closes, closed by `AUTO_TAC`.

## Neutrality

Only new identifiers; `clasimpLib`'s change is one added unsafe
solver, which cannot weaken an existing solve.  The corpus is
re-measured across all six families before the commit.
