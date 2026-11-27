# Phase C: decisions the plan reserves for the owner

Three changes would convert measured failures into solutions.  Each was
put to the owner one at a time under §1.4 rather than made quietly.
All three are now resolved and implemented; what follows records the
decision, what it cost, and what it turned up.

## D-C1  `parityTranslation$source_set_conv_nth` was stated applied

    |- !xs value. set xs value <=>
         ?index. value = xs<index> /\ index < LENGTH xs

Every other translated set statement in `parityTranslationScript.sml`
is stated with membership.  This one was stated as an application, so
it never rewrote the goals that cite it, and five goals failed for that
reason alone.

**Decision: restate as `MEM value xs <=> ...`, then sweep the file for
the same applied form.**  Implemented.  The sweep found exactly one
other candidate shape and no other occurrence: the only applied-form
membership statement in the file was this one.  Two in-file proofs read
it through `pred_setTheory.IN_APP`; they now read it directly, and
`source_set_zip` goes through `EXTENSION`/`IN_ABS` instead of
`FUN_EQ_THM`/`SPECIFICATION`.

Measured after the change: `list_L1953`, `list_L1956`, `list_L1959`
and `list_L1963` solve (0.17-0.26 s each); `list_L1921_in_set_conv_nth`
times out, because the restated lemma *is* its goal and the citation is
dropped.

That last part did not work by itself.  `benchLib.theorem_is_goal`
compared terms as written, and the restated lemma differs from the
`list_L1921` goal by a commuted conjunction and a turned-round
equation, so the citation was permitted and the goal "solved" in
0.089 s.  See the A1 strengthening below.

### A1 saw the goal only when it was spelled the same way

`theorem_is_goal` now also compares a normal form: conjunctions and
disjunctions reordered, equations and equivalences oriented, free
variables numbered by first occurrence.  The quotient is by symmetries
only, so two terms with the same normal form state the same thing.

This closed a hole wider than `list_L1921`.  The pre-existing unit test
`A1 catches a supplied theorem that is the goal with a flipped iff`
asserted that the cheap filter *missed* `GSYM` of the goal and that
only the semantic route caught it -- and the semantic route runs in the
`guards.exe` sweep, not in `permitted_for`.  A `GSYM` of the goal was
therefore an admissible recipe argument at measurement time.  It is not
any more; the test now asserts the filter catches it.

Ablation: the disjunct commented out behind an `ABLATION` marker makes
`A1 catches a supplied theorem that is the goal reordered` fail, and
makes the flipped-iff test fail as well.  Restored and re-run green.

## D-C2  What does `algebra add:` add?

`benchRecipe.modifier_of` read `add:` as naming a fact for `algebra`
and a simpset entry for every other method, and `selftest.sml` pinned
that reading.

Settled by reading Isabelle's `groebner.ML`: `presimplify` puts its
`add_thms` into a simpset with `Simplifier.add_simps` and simplifies
the goal with it before the normalizer runs.  `add:` is a simpset entry
for `algebra` exactly as it is everywhere else.

**Decision: change the reading; drop the `FactsAdd` constructor.**
Implemented; the pin now reads `add: is a simpset entry for every
method that spells it`.  `groebner_L72` solves in 0.83 s.

## D-C3  Two goals were reported without being run

`benchLib.nonterminating` held `list_L7998_listrel_rtrancl_refl` and
`map_L899_map_add_subsumed1`.  Both had been measured past an hour
under a thirty-second budget.

**Decision: no workaround -- fix the root cause.**  Implemented, and
the root cause was not in either goal.  `clean_simpset` installs
`linarithLib.linarith_solver` as an unsafe solver for every benchmark
goal, and the slot that carries a malformed instance's error past
RCACHE was consulted for *every* exception.  An interrupt raised where
the slot had not been filled came back out as `decline ""` -- a
refusal, which a simplifier reads as "side condition not provable" and
carries on from.  A budget could not stop any search whose side
conditions reached that solver.

`linarithLib` now lets `Portable.Interrupt` through both the cached
channel and `cached_prove`, and never records one.  Both goals now
report `TIMEOUT` at the budget.  `benchLib.nonterminating` and its
`run_goal` short-circuit are deleted.

Regression tests are in `src/auto/linarith/selftest.sml`, and getting
one that actually exercises the bug took three attempts: an
unconditional interrupt is recorded and correctly replayed, so it
passes with the fix ablated.  The test that works interrupts only on
atoms mentioning one variable, placed in a context component of its
own, so RCACHE decides the goal's component first and fills the slot
before the interrupt arrives.

## D-C4  `algebra` is mapped by a syntactic guess, not by a disjunction

**Decision 2026-08-21: add the ORELSE constructor.**  It costs no goal
today; what it buys is that a mapping failure can no longer be filed as
a HOL4 limitation.

Isabelle's `algebra_tac` is `ring_tac ORELSE ideal_tac`: it tries the
normalizer and, if that declines, the ideal-membership procedure.
`benchTactics.algebra` instead reads the goal -- carrier from its type,
ideal question from an existential conclusion under the implications --
and commits to one of `NumRing`, `IntRing`, `IntIdeal`, `RealField` or
`ExplicitRing`.

On the ten algebra goals the guess agrees with the disjunction, so the
count is the same either way; the two shortfalls (`groebner_L61`,
`groebner_L82`) are diagnosed as engine and translation limits and
neither would be closed by the other procedure.  What is wrong with the
guess is that it is a guess: Isabelle's method is strictly the stronger
of two, and a corpus goal that needed the second procedure without
announcing itself with an existential would be recorded as a
limitation of HOL4 rather than of the mapping.

Making it faithful needs a recipe constructor for "this tactic, else
that one", an architectural addition to `benchRecipe`.  It is a
measurement change under §8 and commits with the corpus, not with the
engine.

## D-C5  `SimpFragmentAdd` survives unconstructed

A `benchExplicit.fragment` closed `list_L8167` by rewriting with the
goal.  A1 could not see it: `named_theorem (SimpFragmentAdd _)` is
`NONE`, and `std_conv_ss` keeps its theorem in a closure, so even a
detector that looked inside would find a function.  The corpus rewrite
removed every caller; the constructor itself remained on `method_arg`.

**Decision 2026-08-21: delete the constructor.**  The hole is closed
structurally rather than by a detector, and cannot be reopened by
writing one line.  Touches the recipe compiler and A1's argument
enumeration.

## D-C6  The ambient context is more generous than Isabelle

Every equational definition the translation theory introduces is added
as a rewrite to the methods that consult a simpset.  Isabelle makes a
`fun` definition ambient by default and a plain `definition` not, so
the measurement hands HOL4 rewrites Isabelle would have withheld.

**Decision 2026-08-21: measure both and report both.**  A second run
restricts the ambient set to recursive definitions, as a proxy for
Isabelle's `fun`, and `PARITY.md` carries the generous and the strict
figure with the proxy named.  Choosing one number would have meant
guessing which side of a distinction the corpus does not record.

## D-D1  Which root cause Phase D opens with

**Decision 2026-08-21: blast set rule forms.**  43 goals, the largest
single engine cause, one family and one engine.  `Sigma and Times rule
forms` (16, List/map) looks like the same rule-form problem, so the fix
may reach further than the group it is aimed at.

Not chosen, and why: the 112 over-budget goals are the bigger number
but span three engines and are probably several causes under one label,
which §5 says to split before attacking.  `SORTED against sorted_wrt`
(16) is not Phase D work at all -- HOL4's `SORTED` is adjacent-only
where Isabelle's `sorted_wrt` is all-pairs, so it is a translation
mismatch.

## Implementation record, 2026-08-21

### D-C4 implemented

`benchLib.method_recipe` gained `Otherwise`, compiled with
`Tactical.ORELSE`.  That combinator catches `HOL_ERR` and nothing else,
so a budget interrupt still passes through the alternation rather than
being read as a declined branch.  `benchTactics.tactic` became
`tactics`, returning the tactics a method tries in order;
`ideal_question` is deleted.  `algebra` answers
`[IntRing, IntIdeal]` for the integer carrier and a singleton
elsewhere -- HOL4's ideal procedure is the integer one, and
`RealField.REAL_FIELD_TAC` already subsumes the real normaliser.

Ablation, with `Int => [benchLib.IntRing]` behind an `ABLATION` marker:

- `every remaining recipe constructor has a stable diagnostic` fails
  (28 OKs), because the derived integer recipe no longer renders an
  `otherwise(...)`.
- With that assertion stubbed so the run gets further, `the second
  alternative closes what the first declines` fails (75 OKs).  Its goal
  is `!a b c : int. a int_divides b ==> a int_divides (b * c)`: not a
  corpus goal, not existential, declined by `intLib.INT_RING_TAC`,
  closed by `intLib.INTEGER_TAC`.  This is the case the deleted chooser
  got wrong.

Marker and stubs removed, `grep -rn ABLATION` clean, re-run green.

### D-C5 was already done

Verified rather than assumed: no `SimpFragmentAdd` anywhere under
`src/`, no `benchExplicit.fragment` and no `benchExplicit.sig`, and no
benchmark source calls `std_conv_ss`.  The corpus rewrite had already
removed the constructor; `parity1_fragment_escape.md` said otherwise
and has been corrected.

### D-C6 implemented

`benchAmbient.recursive_definitions` keeps the definitions whose
right-hand side mentions the constant they define.
`benchDerive.restrict_ambient` re-derives a prepared corpus under a
given ambient set, leaving the HOL4-native goals -- which have no
Isabelle method to re-derive from -- untouched.  `parityLib` runs each
family a second time under the strict set and the main table gained a
`Solved under Isabelle's own ambient set` column.

The strict pass takes the count only.  It does not repeat the
accounting, the exclusion checks or the battery: the shortfall ledger
is written against the generous ambient set, and asserting it against
the other one would be asserting a ledger that was never measured.

Cost, which was not flagged when the decision was taken: the strict
pass sits inside `parityLib.render`, so it doubles `genparity.exe` and
doubles the level-2 selftest's report-freshness check, which already
re-renders.

## D-D12 -- `nat_less_le` stays pinned engine-native (2026-09-21)

**Settled: keep the pin, record the shortfall.**

The name table records the citation `nat_less_le`
(`m < n <=> m <= n /\ m <> n`) as `Native`, and
`benchmarks/selftest.sml` pins the whole native set by name, its
comment saying `Native` is "the one kind an agent could abuse to make a
shortfall disappear".  Measured on `list_L6053_sorted_iff_nth_mono`
(probe p60): the ambient simpset leaves `a < b` unchanged, the residual
stays open, and it closes in 0.102s once `left < right \/ left = right`
is handed over.  Both halves of that disjunction are reachable on their
own -- reflexivity from the order premise in 0.006s, the split itself
in 0.010s where it is the goal -- so the missing step is precisely
taking a `<=` assumption to its two cases.

Rejected: supplying the citation a real HOL4 counterpart (faithful to
what the source method does, but it turns every `<` in that recipe into
`<= /\ <>`, a normal-form change for the whole goal, and it shrinks the
guarded native set); seeding the split as an ambient claset elimination
(strictly stronger than Isabelle, whose auto also needs the citation,
but a safe elimination on `<=` fires across the arithmetic corpus and
the cost was not measured).

Consequence: `list_L6053_sorted_iff_nth_mono` keeps a shortfall record,
in a new class *the order split the citation supplies*, whose note says
what was measured rather than the previous class's claim that the goal
needs an induction -- which is false for it.

## D-D13 -- the ambient INJ unfolding stays (2026-09-21)

Settled: `INJ_DEF_AUTO[simp]` keeps its declaration, and
`list_L3919_bij_betw_nth`'s injective half keeps a shortfall record
saying what was measured.

What was measured.  The goal has two residuals, one per conjunct of
`BIJ_DEF`; the surjective one is closed by D-49.  The injective one
needs the recipe's own cited `source_inj_on_nth` to fire, and it never
can while the unfolding stands, because the rewrite dissolves the INJ
literal before any rule concluding one is offered a redex (probes p64,
p66 runs B and E).  Withholding the unfolding is not enough either
(p65): the cited fact concludes `INJ f s UNIV`, the translation of
Isabelle's codomain-free `inj_on`, and the goal's INJ carries the
codomain `set xs`, so the two do not unify.  The rule that joins them,
`(!x. x IN s ==> f x IN t) ==> INJ f s UNIV ==> INJ f s t`, cannot be
a rewrite -- its right-hand side contains an INJ its own left-hand
side matches, and both p62 runs using it timed out at 40s -- but as an
unsafe introduction it terminates, and with the unfolding withheld it
closes the injective half in 0.026s and the whole goal in 0.046s
(p66 runs C and D).

Why the retraction is nevertheless refused.  It is faithful on its
face -- Isabelle's `inj_on_def` carries no attribute, `inj_onI` is
`[intro?]` and so outside the default claset, `inj_onD` is
unattributed -- but Isabelle keeps `inj_on` opaque while declaring
*specific* facts about it simp (`inj_on_id`, `inj_on_id2`,
`inj_singleton`, `inj_on_add`, Fun.thy:196,199,248,726), and this layer
substituted one blanket unfolding for that set.  Measured immediately:
with the unfolding retracted the layer's own suite dies at
`seeds/selftest.sml:239`, whose `INJ (\x. x) s UNIV` Isabelle closes
from `inj_on_id2` and nothing here then closes.  Beyond the suite, the
2026-09-13 record in the queue states that the unfolding is what the
goals citing `inj_on_def` use, their citation resolving to
`source_inj_on_def` -- a fact stated over `source_inj_on`, matching
nothing in goals written with `INJ _ _ UNIV`.

Rejected: retracting the unfolding and re-declaring the source's own
ambient `inj_on` facts (faithful, and it closes the goal, but the
goals whose cited `inj_on_def` resolves to a fact that matches nothing
have no replacement road, and giving them one is name-table work
outside this phase's engine-only scope); normalising a claset rule's
conclusion against the ambient simpset at declaration, so that a rule
stated on a constant the simpset dissolves is installed in the
dissolved form (the general answer to this and to D-40's family, but
new machinery, and `rules/` may not depend on `src/simp` so it would
have to live in `clasimp/`, with its blast cost unmeasured).

## D-D14 -- a supplied fact is declared as well as inserted (2026-09-21)

Superseded by D-D15 the same day, once the two halves were measured
together for the first time: the insertion is what costs the goal.

Settled at the time: a recipe's `fact(...)` argument keeps being
inserted as an assumption and is *additionally* declared to the
invocation claset, at the kind and safety its shape determines,
unsafe.

The gap.  Isabelle's `using f by fastforce` chains a fact whose type
variables stay schematic; its reasoner instantiates them per use and
takes the fact apart as a rule.  HOL4's assumption route must commit
to types -- D-52 enumerates the instances the goal determines, which
is the eager approximation of the same thing -- and an assumed
implication is only usable where the tableau makes a rule of it,
which on some shapes it does not.

What was measured, on `list_L6138_map_sorted_distinct_set_unique` with
the `inj_on` spelling repaired by hand throughout (probes iso16-iso18):

    facts supplied, as shipped today          failed    96.7s
    + order components as a safe dest rule    timeout  >240s
    + the sorted fact declared, inj supplied  SOLVED    16.9s
    + both facts declared                     SOLVED     1.1s
    order premise pre-decomposed, supplied    timeout  >300s

Declaring is worth two orders of magnitude on this goal and no
arrangement of the assumption route reaches it.

Rejected: declaring *instead* of inserting -- a fact whose conclusion
is the goal is closed by the assumption alone in many entries, and
dropping the assumption would take that away; and keeping insert-only,
which leaves the goal and its class a shortfall record citing a
mechanism the engine could have.

The cost to watch is that every recipe's facts become search material
as well as assumptions.  A full sweep decides it.

## D-D15 -- a supplied implication is declared, not inserted (2026-09-21)

Settled, superseding D-D14's second half: a recipe's `fact(...)`
argument that is an implication is declared to the invocation claset as
an unsafe destruction rule and is *not* added to the assumptions.  A
fact that is not an implication, and one the claset declines, is
inserted exactly as before.

Why D-D14 was reopened.  D-D14 read "declare as well as insert" off a
table whose declared rows had the facts declared and *not* supplied;
nothing in it measured the two together.  Built and measured, the two
together are worse than either half.  All three rows below are the
`list_L6138` chain in one binary, with D-53 in place and the `inj_on`
spelling repaired by hand, so the routing is the only thing that
varies:

    inserted only, as before this change     failed     75.2s
    inserted and declared (D-D14 as built)   no return  >300s
    declared and not inserted (D-D15)        SOLVED     1.136s

The assumption is not redundant beside the rule; it is a second route
to the same step, open at every node of the search, and the search
that carries both does not come back.

The cost to watch is the other direction: a fact a goal needs as a
literal assumption -- one the simplifier rewrites with, or one the
tableau reads as a premise -- is no longer there for it.  Only
implications are withheld, which is the shape that has a rule form at
all, and the six-family sweep is what decides whether that is enough.
