# Phase C: the first honest measurement

> **Status, 2026-08-21.**  This file is the working record of the
> survey, kept in the order it was found.  Five of its open items have
> since been resolved and the sections that state them as open are
> superseded:
>
> - the `source_set_conv_nth` applied-set defect — fixed (D-C1);
> - `algebra add:` — settled as a simpset entry (D-C2);
> - "the budget does not preempt" / "two goals the budget does not
>   stop" — root-caused in `linarithLib` and fixed (D-C3), see
>   `parity1_timeout_not_binding.md`;
> - `groebner_L82` as a `TranslationGap` — it is an executable goal
>   the corpus carries, so it is recorded as an assigned-tactic
>   limitation whose note names the translation as the cause;
> - the baseline table at the end carries the final numbers.
>
> `parity1_owner_decisions.md` records all three decisions and what
> each cost.

Method: level 2, one process per family, `HOLBENCHNOBATTERY=1`,
`HOLBENCHPROGRESS=1`, 30-second budget, with `assert_accounting`
temporarily reporting the whole partition instead of stopping at the
first family (marked `SURVEY-TEMP`, reverted before commit).

## Families that came out clean

| Family | Goals | Unsolved |
|---|---:|---:|
| Classical | 25 | 0 |
| Linarith | 46 | 0 |
| Presburger | 34 | 0 |

Nothing in these three families was relying on an argument its Isabelle
method never named.

## Algebra: 4 of 10 unsolved, and three of them are derivation defects

`groebner_L61`, `groebner_L72`, `groebner_L82` are stated over an
abstract `IntegralDomain`, and `groebner_L113` is an ideal-membership
question over the integers.  `benchTactics.carrier_of` knows only
`Num`, `Int` and `Real`, so all four fall through to `Num` and run
`Grobner.NUM_RING`, which raises `Grobner.?: find` on a goal whose
operations are ring-record projections.  Two separate derivation
defects:

  * there is no abstract-ring carrier, so `algebra` cannot choose
    `ExplicitRing`;
  * `algebra` does not distinguish ring normalisation from ideal
    membership, so `groebner_L113` cannot choose `IntIdeal`.

Both are properties of the goal's type and shape, not of its identity,
so deriving them is faithful: Isabelle's single `algebra` method makes
the same dispatch internally.

`sq_def` resolves to `Inlined` in `benchNames`, but the translated
statements really do carry a `source_ring_sq` constant, so
`(algebra add: sq_def)` must resolve to
`parityAlgebraTranslation$source_ring_sq_def`.

What remains after those fixes:

  * `groebner_L61` -- the old recipe supplied two
    `source_idom_squares_y_nonzero_*` intro rules and
    `integral_domain_one_ne_zero`.  A2 rejects the first two; an
    `EngineLimitation`.
  * `groebner_L82` -- the HOL4 statement uses `source_ring_sum8` and
    `source_ring_neg`, two abbreviations the Isabelle statement writes
    out inline.  Their equations would have to be supplied to unfold
    them, and rewriting the statement to match Isabelle is not open:
    the A6 pin fixes the goal term and pins are not re-signed.  A
    `TranslationGap`, stated as a scope limit.

## Sets and List/map: one root cause dominates

Every Set.thy entry in the old corpus carried the same five arguments,
none of which its Isabelle method named:

    pred_set$SPECIFICATION
    pred_set$SUBSET_DEF        (as pred_setAutoSeed$SUBSET_DEF_AUTO)
    pred_set$EXTENSION
    bool$FUN_EQ_THM
    pred_set$DISJOINT_DEF

That block is the bulk of the 883 recipes that held an unnamed
argument.  B3 deliberately kept it out of the ambient context, because
none of those is `[simp]` in Isabelle's `Set.thy`.  The measurement now
shows what the block was hiding, and it is not a per-goal accident.

Isabelle proves `EMPTY SUBSET A` and `c IN A INTER B <=> c IN A /\ c IN B`
with `blast` because the **claset** at that point in `Set.thy` carries
the structural set rules -- `subsetI` `[intro!]`, `subsetD` `[elim]`,
`equalityI` `[intro!]`, `CollectI` `[intro!]`, `CollectD` `[dest]`,
`ballI`, `bspec`, `bexI`, `bexE`, `ext`.  None of that is simpset
context, and none of it is a fact the proof has to name.

Measured HOL4 behaviour on the same goals, with the goal's own
analogue excluded by A1 as it must be:

  * `set_L572_empty_subsetI` (`EMPTY SUBSET A`, `by blast`) --
    `tableauLib.run_depths: blast search found no reconstructible
    proof`.
  * `set_L690_Int_iff` (`by blast`) -- same, with
    `pred_set$IN_INTER` excluded.
  * `set_L421_ball_triv` (`by (simp add: Ball_def)`) -- residual is
    the goal unchanged.
  * `set_L563_empty_def` (`EMPTY = (\x. F)`) -- residual is the goal
    unchanged; the only HOL4 fact that proves it is `EMPTY_DEF`,
    which is the goal.

### What the five arguments were actually doing

`pred_setAutoSeed` already exports `SUBSET_DEF_AUTO` with `[iff]`, so
the claset is not simply missing `SUBSET_DEF`.  The five arguments
reached the tactic by a different route: `benchLib.simp_arg` maps
`DefinitionAdd` to a simpset rewrite, and `tactic_for _ Blast`
simplifies with those rewrites before handing the residual to
`tableauLib.BLAST_TAC`.  So each set goal was being given a private
pointwise-normalisation pass -- `SPECIFICATION`, `SUBSET_DEF`,
`EXTENSION`, `FUN_EQ_THM`, `DISJOINT_DEF` -- that Isabelle's `blast`
gets from its claset and never names.

`DefinitionAdd` is also A1's escape hatch: `permitted_for` lets a
registered definition through even when it is the goal's analogue.
Routing the block through that constructor is what kept A1 quiet
about it.

So the dominant Phase C root cause is a **missing seed, not a missing
hint**, and Phase D has to establish exactly which rules are absent.
Measured directly, outside the harness:

    BLAST_TAC [] on  EMPTY SUBSET A                         PROVED
    BLAST_TAC [] on  c IN A INTER B <=> c IN A /\ c IN B     PROVED
    BLAST_TAC [] on  !x. x IN EMPTY ==> x IN A              no

So HOL4's claset closes both goals *by the rule that is the goal* --
`EMPTY_SUBSET_AUTO` and `IN_INTER_AUTO`, both `[iff]` exports of
`pred_setAutoSeed` -- and has no second route once A1 excludes it.  The
pointwise residual is unreachable because `NOT_IN_EMPTY` is not
exported either.

Isabelle is not in that position.  `Int_iff` is `[simp]`, but the rules
`blast` uses to prove it are `IntI`, `IntD1` and `IntD2`, which are
separate theorems derived from `Int_def`; excluding `Int_iff` leaves
them untouched.  The same holds throughout `Set.thy`: `subsetI` /
`subsetD`, `equalityI`, `CollectI` / `CollectD`, `emptyE`, `UnI1` /
`UnI2` / `UnE`, `insertI1` / `insertI2` / `insertE`, `singletonI` /
`singletonD`, `PowI` / `PowD`, `ComplI` / `ComplD`, `DiffI` / `DiffD1`
/ `DiffD2`, `imageI` / `imageE`, `ballI` / `bspec`, `bexI` / `bexE`.

`pred_setAutoSeed` exports the characterisations and not the rule
forms.  That is the root cause, it is one root cause, and the fix is a
seed addition: general rule schemas with claset attributes, which is
exactly what `src/auto/CLAUDE.md` says a seed may carry.  It makes
HOL4's `BLAST_TAC` and `AUTO_TAC` stronger for every user, not only for
the benchmark, and it is not recognition: none of these rules names a
problem or its statement.

The individual rules still have to be established by experiment, one at
a time, each ablation-validated against a synthetic goal that is not in
the corpus.

`set_L563_empty_def` is a different, irreducible case: the translated
goal *is* a HOL4 library definition, so the only fact that discharges
it is the one A1 must exclude.  Those become accepted gaps with a
stated reason, not engine limitations.

## The 30-second budget does not always preempt

The first whole-corpus attempt wedged inside the Sets family: no
progress for six minutes, 100% CPU, resident set climbing to 24 GB.
`benchLib.within_budget` goes through Isabelle's `Timeout.apply`, which
arms an `Event_Timer` request and interrupts the running thread; the
interrupt is delivered only at a safe point and only if the frame's
thread attributes allow it.  Some goals do time out cleanly
(`set_theory_L36` reports `timeout` after its 30 seconds), so the
machinery works in general and fails on particular searches.

Two consequences, both honest report material: a measurement run needs
an external cap (`--maxheap`, `timeout`) to be repeatable, and the
elapsed-time distribution Phase C is meant to publish has a tail that
is not bounded by the stated budget.

## Set.thy + Set_Theory.thy: the complete honest measurement

353 goals run, 275 solved, 29 timeout, 49 failed — 78 unsolved.

Distribution of the unsolved by Isabelle source method:

    38  by blast
     8  by auto
     7  by (auto|simp|force simp: disjnt_def)
     5  by (blast elim: ...) / (blast intro: ...)
     4  by (simp add: {bot,top,inf,sup}_{set,fun}_def)
     2  by force
    14  other single-method citations

The shape of that table is itself the finding: the failures are not
concentrated in exotic methods.  Two thirds of them are goals whose
Isabelle proof is the bare word `blast`.

### RC-1 — BLAST has no Isabelle-style set rule forms

`pred_setAutoSeed` exports *characterisations* — `IN_INTER_AUTO`,
`EMPTY_SUBSET_AUTO` and friends, each an iff or a closed fact.  When
the benchmark goal is that same characterisation, A1 excludes it, and
the prover has no second route: `tableauLib.run_depths` reports "blast
search found no reconstructible proof".

Isabelle is never in that position.  `blast` proves `Int_iff` from
`IntI`, `IntD1` and `IntD2` — three separate theorems derived from
`Int_def` and declared as intro/elim rules — so excluding `Int_iff`
itself costs it nothing.

Direct measurement (probe, outside the harness) confirms the
diagnosis: `BLAST_TAC []` proves `∅ ⊆ A` and `c ∈ A ∩ B ⇔ …`
*by the rule that is the goal*, and fails once that rule is deleted.

Affected (not exhaustive): `set_L690_Int_iff`, `set_L717_Un_iff`,
`set_L769_insert_iff`, `set_L572_empty_subsetI`, `set_L1321_Int_Collect`,
and the set-algebra identities `set_L1366_Un_insert_right`,
`set_L1393_Un_Int_crazy`, `set_L1499_Diff_triv`,
`set_L1546_Un_Diff_cancel`, `set_L1555_Diff_Int`, `set_L1561_Un_Diff`,
`set_L1628_Int_Diff_Un`, `set_L869_doubleton_eq_iff`,
`set_L796_insert_ident`, `set_L872_Un_singleton_iff`,
`set_L875_singleton_Un_iff`.

Phase D candidate: add the Isabelle rule forms to
`seeds/pred_setAutoSeedScript.sml` alongside the characterisations —
`subsetI`/`subsetD`, `equalityI`, `CollectI`/`CollectD`, `emptyE`,
`IntI`/`IntD1`/`IntD2`, `UnI1`/`UnI2`/`UnE`,
`insertI1`/`insertI2`/`insertE`, `singletonI`/`singletonD`,
`PowI`/`PowD`, `ComplI`/`ComplD`, `DiffI`/`DiffD1`/`DiffD2`,
`imageI`/`imageE`, `ballI`/`bspec`, `bexI`/`bexE`.  A first probe of
that shape closed `∅ ⊆ A` but not `Int_iff`, so the rule set is not
yet right; the probe's exclusion was also weaker than the harness's,
which confounds it.  This needs redoing under the harness's own
exclusion before any seed is written.

### RC-2 — `∈` versus predicate application

Several residuals are one `SPECIFICATION` step from closing:

    set_L108_Collect_eqI   x ∈ P ⊢ P x
    set_L1245_insert_Collect   x ∈ P, x ≠ a ⊢ P x
    set_L1722_Collect_mono

In Isabelle `x ∈ P` for `P :: 'a set` *is* `P x`; the two forms are
the same term and no step separates them.  In HOL4 `pred_set` they are
separated by `SPECIFICATION`, and neither the claset nor BLAST's
preprocessing crosses it.  Normalising one form into the other is a
form normalisation, not instance recognition, so it is admissible
Phase D work.

### RC-3 — Isabelle lattice-instance definitions have no HOL4 analogue

    set_L563_empty_def   by (simp add: bot_set_def bot_fun_def)
    set_L595_UNIV_def    by (simp add: top_set_def top_fun_def)
    set_L687_Int_def     by (simp add: inf_set_def inf_fun_def)
    set_L714_Un_def      by (simp add: sup_set_def sup_fun_def)

Each residual has the shape `{x | P x} = (λx. P x)`.  The Isabelle
proof unfolds the *lattice instance* that makes `'a set` a complete
lattice; HOL4's `pred_set` defines `INTER`, `UNION`, `EMPTY` and `UNIV`
directly and has no such instance to unfold.  These are
`TranslationGap`, not `EngineLimitation`: the cited lemmas name a
structure the target library does not have.

### RC-4 — `disjnt`

Seven goals cite `disjnt_def`.  `DISJOINT_DEF` exists in HOL4 and the
ambient reaches the simpset methods, so the four `by (auto simp:
disjnt_def)` entries reduce but time out rather than fail; the two `by
(simp add: disjnt_def)` entries leave a residual that still mentions
`{x | x ∈ X ∧ x ∈ Y} = ∅`, i.e. RC-2 again in set clothing.

### RC-5 — bounded-quantifier one-point rules

`set_L421_ball_triv`, `set_L425_bex_triv`, `set_L429`–`set_L438`
(`bex_triv_one_point*`, `bex_one_point*`).  Isabelle discharges these
from `Ball_def`/`Bex_def` plus its one-point simprocs.  HOL4's simpset
has `RES_EXISTS`/`RES_FORALL` machinery but the goals here are stated
with plain `∈`, so the one-point rewrite never fires.

### RC-6 — `vimage`

`set_L1740`, `set_L1770`, `set_L1773`, `set_L1790`, `set_L1793`,
`set_L1796`, `set_L1799`.  `PREIMAGE` exists in HOL4 and the goals
translate, so this is an engine reach question, downstream of RC-1.

### Set_Theory.thy examples

`set_theory_L36`, `L44`, `L48`, `L164`, `L168`, `L184` time out;
`set_theory_L79` fails.  L79 is the `lfp_unfold [OF monoI, of F]`
entry — the `[OF …, of …]` instantiation limitation recorded
separately; its old recipe supplied the fixed-point lemmas A2 rejects.

## A translation defect found during the List.thy measurement

`parityTranslation$source_set_conv_nth` reads

    |- !xs value. set xs value <=> ?index. value = xs ' index /\
                                            index < LENGTH xs

— the membership is written as *application of the set to the element*.
Every corpus goal that cites it is stated with `MEM`, so the lemma can
never rewrite the goal it was translated for.  `list_L1921`,
`list_L1953`, `list_L1956`, `list_L1959` and `list_L1963` all fail or
time out with residuals that one instance of `MEM_EL` would close.

The faithful rendering of Isabelle's `set_conv_nth` is
`MEM value xs <=> ?index. value = EL index xs /\ index < LENGTH xs`,
which is `listTheory.MEM_EL`.  It is the only applied-set statement in
`parityTranslationScript.sml` — a grep for that shape finds one.

Restating it is a faithfulness fix, not an A2 evasion: the Isabelle
method does name `set_conv_nth`, and once restated A1 excludes it from
`list_L1921_in_set_conv_nth`, whose goal it then is.  It is still a
change that converts failures into solutions, so it goes to the owner
rather than being made quietly.

## List.thy, Map.thy, Option.thy, String.thy, Product_Type.thy

The first 369 goals of the list/map family measured 172 solved, 158
failed and 30 over budget; one goal, `list_L7998_listrel_rtrancl_refl`,
pinned the 40 GB heap for twenty minutes without returning and had to
be killed.  The remaining goals were measured in chunks.

The failure rate here is roughly twice the Set.thy rate, and the root
causes are more varied.  What follows is what the residuals show.

### The recurring shapes

**`SORTED` against `sorted_wrt`.**  Isabelle's `sorted` *is*
`sorted_wrt (<=)`, so a lemma like `sorted_wrt_append` applies to a
`sorted` goal with no step in between.  HOL4's `SORTED` is the
adjacent-pairs predicate and coincides with the all-pairs one only for
a transitive relation, which is why the corpus states these goals with
a `WeakLinearOrder le` hypothesis.  The bridge from one to the other is
a step the Isabelle method never names, so the derived recipe cannot
supply it and the goal comes back untouched:
`list_L6034_sorted_append`, `list_L6038_sorted_map`,
`list_L6042_sorted01`, `list_L6049_sorted_iff_nth_mono_less`,
`list_L6061_sorted_iff_nth_Suc`, `list_L6104_sorted_butlast`,
`list_L6146_sorted_dropWhile` and the rest of that block.

**Definitional unfolding that stops one step short.**  `rotate_def`
turns `source_rotate` into `FUNPOW source_rotate1` and then nothing
reduces the `FUNPOW`; `nths_def`, `indexed_from_eq_zip`,
`map_upds_def` and `lenlex_def` behave the same way.  The residual in
each case is the goal with one constant unfolded.

**Characterisation-is-the-goal, again.**  `list_L8167_list_all_iff`
cites `list.pred_set`, which resolves to `listTheory.EVERY_MEM` — and
`EVERY_MEM` is the goal.  A1 excludes it and nothing else reaches the
statement.  This is the Set.thy RC-1 pattern in list clothing.

**Two one-line residuals that should not be residuals.**

    list_L5001_in_set_replicate
      y = x /\ 0 < n <=> x = y /\ 0 < n
    map_L346_map_add_empty
      (\k. m k) = m

The first needs the simplifier to orient a symmetric equation between
two variables; Isabelle's simplifier does this with its term order, and
HOL4's does not.  The second is eta.  Both are general defects, not
list defects, and both are cheap to test in isolation.

**`MEM` against `EL`.**  `list_L1953`, `list_L1956`, `list_L1959`,
`list_L1963`, `list_L8223`, `list_L8227` all reduce to one instance of
`MEM_EL` — see the `source_set_conv_nth` defect above.

**Interval membership.**  `list_L1384`, `list_L1388`, `list_L1392`,
`list_L1396`, `list_L1400`, `list_L1404` all leave
`MEM x (GENLIST ...)` against an arithmetic bound.  `MEM_GENLIST`
exists in HOL4; it is not reaching the assigned tactics.

**`blast` reporting no proof.**  `list_L4319`, `list_L4326`,
`list_L4450`, `list_L7771`, `list_L7861`, `list_L8006`, `list_L9013` —
the same shape as the Set.thy RC-1 cluster.

## The honest baseline

| Family | Executable | Solved | Unsolved |
|---|---:|---:|---:|
| Classical | 25 | 25 | 0 |
| Sets | 353 | 275 | 78 |
| List/map | 604 | 346 | 258 |
| Linarith | 46 | 46 | 0 |
| Presburger | 34 | 34 | 0 |
| Algebra | 10 | 8 | 2 |
| **Total** | **1072** | **734** | **338** |

734 of 1,072, not 1,072 of 1,072.  These are the final Phase C
numbers, measured 2026-08-21 with D-C1, D-C2 and D-C3 all in place.

The three decisions moved twelve goals between them and cost four.
`list_L1953`, `list_L1956`, `list_L1959`, `list_L1963`,
`list_L3172_list_all2_same`, `list_L8223_list_all_length` and
`list_L8227_list_ex_length` solve once `set_conv_nth` is stated as
membership; `groebner_L72` solves once `add:` is read as a simpset
entry.  Against that, `list_L1921_in_set_conv_nth`,
`list_L8660_card_set`, `list_L8683_can_select_set_list_ex1`,
`option_L361_equal_None_code_unfold_1` and `string_L728_anon_L728`
stopped solving, because strengthening A1 to see a statement through a
commuted conjunction or a turned-round equation removed the theorem
that *is* each of those goals — from the recipe's citations and from
`clean_simpset` alike.  Four of those five had been solved by
recognition in the previous measurement and nothing reported it.

Classical, Linarith and Presburger are genuinely clean: every goal in
them solves under a recipe derived from the Isabelle method with no
supplied lemma the method does not name.  That is worth saying plainly
— the inflation was concentrated in Set.thy and List.thy, where the
old per-goal recipes carried the five-argument set block and the
one-goal translation lemmas.

## Two goals the budget does not stop

`map_L899_map_add_subsumed1` and `list_L7998_listrel_rtrancl_refl` run
for more than an hour at a steady 1.6 GB.  They are CPU-bound, not
memory-bound: the 30-second budget fires, `Timeout.apply` raises the
interrupt, and the tactic keeps going.  Other goals in the same run do
report `timeout`, so the timer thread works; these two swallow the
interrupt somewhere inside.

This is not only a reporting problem.  A level-2 selftest run has to
get through both of them, so the routine gate cannot be trusted to
terminate in a useful time until the budget is made to preempt.

## Algebra after the derivation fix

`benchTactics` now picks the ring instance from the goal's carrier
(`Num`, `Int`, `Real`, or an explicit `ring` parameter) and routes an
existential conclusion over the integers to `INTEGER_TAC` rather than
`INT_RING_TAC`.  `benchNames` resolves `sq_def` to the translation's
`source_ring_sq_def` instead of dropping it.  That takes algebra from
6/10 to 7/10.

The three that remain -- `groebner_L61`, `groebner_L72`,
`groebner_L82` -- are the abstract integral-domain goals.  Isabelle
states them in a type class, so `algebra` works over an implicit ring;
the translation carries the ring as an explicit parameter and
`EXPLICIT_RING_TAC` then looks for a `Ring r` assumption where the goal
offers `IntegralDomain r`.

Their old recipes were the clearest A2/A4 cases in the corpus.
`groebner_L61` is `by algebra` in Isabelle and was given four
`source_idom_squares_*` lemmas minted for it alone.  `groebner_L72`
and `groebner_L82` are `by (algebra add: sq_def)` and were given
`sq_def`, `sum8_def` and `neg_def` -- two facts the method never names.

## Open question: what does `algebra add:` add?

`benchRecipe.modifier_of` reads `add:` as naming a fact for `algebra`
and a simpset entry for everything else.  Isabelle's `algebra` method
presimplifies the goal with its `add:` theorems before it normalizes,
which would make `add:` a rewrite there too.

Measured, with `sq_def` supplied as a rewrite instead of a fact:

    simp-add groebner_L72: SOLVED 0.867
    simp-add groebner_L82: FAILED
    def-add  groebner_L72: SOLVED 0.865
    bare     groebner_L61: FAILED

So the reading is worth one goal.  The measurement here keeps the
current fact reading and records all three as limitations; changing it
converts a failure into a solution, so it is an owner decision, not a
quiet edit.  `selftest.sml` pins the current reading in
"algebra add: names facts, not rewrites".

## The budget does not preempt: measured, not inferred

`benchLib.within_budget` is `Timeout.apply`.  On a plain allocation
loop it works: a two-second budget stops a spin at 2.001 s, both with
the caller's inherited thread attributes and with
`Thread_Attributes.private_interrupts` forced.  So the timer thread
fires and the interrupt is deliverable.

On `map_L899_map_add_subsumed1` and `list_L7998_listrel_rtrancl_refl`
it does nothing.  A five-second budget on `list_L7998` did not return
in 1795 seconds.  The searches are CPU-bound at a steady 1.6 GB, not
allocation-starved, so this is a swallowed exception rather than a
missed safe point -- something on those two paths catches `Interrupt`
and treats it as a failed branch.

`map_L899` is `by (simp add: map_add_le_mapI map_le_antisym)`.
`map_le_antisym` as a conditional rewrite turns any equation into two
subgoals that contain equations, so the simplifier has no reason to
stop; Isabelle's `simp_depth_limit` makes the same rule fail instead
of loop.  `list_L7998` is `using listrel_refl_on[of UNIV, OF
refl_rtrancl] by auto`.

Consequence for this phase: a level-2 run cannot terminate, so
`PARITY.md` cannot be regenerated until the budget is made to bite.

## The ambient context is generous, and the report now says so

`benchAmbient` supplies every equational definition in
`parityTranslationTheory` as a rewrite, identically for every goal, to
every method that consults a simpset.  It stands in for the simpset an
Isabelle method reads without naming, and it cannot be tuned against
one goal: it is read out of the theory, it holds no lemmas, and it is
the same list everywhere.

It is still more generous than Isabelle in one direction.  Isabelle
puts a `fun` definition into the default simpset and a plain
`definition` not; this makes no such distinction.  The first draft of
the report described it as "the source theory's default simpset, the
same for every goal in that theory", which is wrong twice over -- it
is not per-theory and it is not a source simpset.  The generation was
stopped and restarted rather than publish that sentence.

Tightening it to match Isabelle's `fun`/`definition` split would mean
knowing which translated constant came from which, which the
translation does not record.  Recording it is corpus work, not engine
work, and it can only lower the number.
