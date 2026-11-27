# Step 5 groundwork: what a SHORTLEX/LLEX seed can and cannot reach

Analysis only --- no edits --- taken against Isabelle commit
`f7e02b7e` and `src/list/src/listScript.sml`.  The eleven List/map
`list_relation_lifting` residuals after the 2026-08-25 measurement are
the target; this note records which of them a seed could reach, and
why the rest cannot be reached at all.

## What Isabelle actually declares

Read from `List.thy` at the pinned commit, not from memory:

- `lexord_Nil_left`, `lexord_Nil_right`, `lexord_cons_cons` are
  `[simp]` --- collectively `lexord_simps`;
- `Nil_lenlex_iff1`, `Nil_lenlex_iff2` are `[simp]`;
- **`lenlex_length` and `Cons_lenlex_iff` carry no attributes at all.**

So a seed that declares the second pair would be *stronger* than
Isabelle's own context, not a transplant of it.  That is an A-rule
question for the owner if it ever becomes the only route.

## The structural obstacle

Isabelle's `lenlex` is defined as

    length xs < length ys  \/  (length xs = length ys /\ (xs,ys) : lex r)

and `lenlex_conv` is that unfolding.  **HOL4's `SHORTLEX_def` is
primitive-recursive** --- it is not the length-then-`LLEX`
disjunction.  HOL4 therefore has *no analogue of `lenlex_conv`*, and

- `list_L7256_lenlex_conv`
- `list_L7304_Cons_lenlex_iff`
- `list_L7318_lenlex_length`

cannot be closed by unfolding the definition.  They need the bridging
theorems as facts.

## What the library already has

`listTheory` carries `SHORTLEX_LENGTH_LE` and `LENGTH_LT_SHORTLEX`.
Neither has a claset attribute.  Note that **`SHORTLEX_LENGTH_LE` *is*
goal L7318**, so seeding it is safe under A1 --- `prepare_goal`
withholds it from that goal --- while still being available to L7256
and L7304, which are different statements.  That is exactly the shape
the withholding machinery exists to permit.

## The remaining residuals, each with its blocker

| Goal | Needs | Status |
|---|---|---|
| `list_L7300_Nil_lenlex_iff1` | `SHORTLEX_THM`'s first clause | that clause **is** the goal -> withheld |
| `list_L7508_lexord_trans` | `LLEX_transitive` | **is** the goal -> withheld |
| `list_L7401_lexord_append_leftD` | `irreflexive_def` unfolded | see below |
| `list_L7256`, `L7304`, `L7318` | `SHORTLEX_LENGTH_LE` / `LENGTH_LT_SHORTLEX` | reachable by seed |
| `list_L3089_list_all2_appendI` | --- | not yet diagnosed |
| `list_L7995_equiv_listrel` | --- | not yet diagnosed |
| `list_L7570_asym_lenlex` | --- | not yet diagnosed |
| `list_L7922_wf_listrel1_iff` | --- | not yet diagnosed |
| `list_L9009_null_transfer` | --- | not yet diagnosed |

`L7401` is a genuine statement mismatch, not a search failure:
Isabelle's premise is **pointwise** (`!a. (a,a) ~: r`), ours is the
predicate `irreflexive relation`.  The two agree, but only after
unfolding `irreflexive_def`, which the assigned tactic does not do.

## Where a seed would go

`src/auto/seeds/listAutoSeedScript.sml`, following its existing
pattern: `export_iff`, `[iff]`, and a
`(* src/HOL/List.thy:NNN-MMM @ f7e02b7e *)` provenance comment on each
declaration.  Every seed must cite the Isabelle declaration it
transplants; a seed with no counterpart at the pinned commit is an A2
violation.

## Measured outcome, 2026-08-27

Comparing every *attributed* Isabelle lex fact at `f7e02b7e` against its
HOL4 analogue leaves exactly one gap: `lenlex_transI [intro]`, where
HOL4 states `SHORTLEX_transitive` and declares it nowhere.  Seeded as
`[intro]` in `27d76a8f6`.

`wf_lenlex [intro!]` was also transplanted and then withdrawn:
`seedAudit` refused it, because a *safe* intro rule owes the
invertibility obligation `WF (SHORTLEX R) ==> WF R` and the fixed
prover stack does not close it in 5 s.  The obligation is true.  It was
dropped rather than waived --- HOL4's existing `WF_SHORTLEX [simp]`
already closes `WF (SHORTLEX R)` from `WF R`, so the declaration bought
almost nothing against an unproven safety claim.

The seed is **neutral**: a per-family level-2 sweep gives an identical
solved count in all six families before and after (classical 27, sets
313, listmap 358, linarith 48, presburger 36, algebra 10).  It stays
because Isabelle declares it.

## What is left, and the one open question

The residuals split three ways:

1. **The goal itself** --- L7300, L7318, L7508 are `SHORTLEX_THM`'s
   first clause, `SHORTLEX_LENGTH_LE` and `LLEX_transitive`.  A1
   withholds each from its own goal.  Working as designed; no action.
2. **Diagnosed 2026-08-27 from the run residuals**, none of them a
   seed target:

   - **L3089 `list_all2_appendI`** --- the residual is the goal
     untouched, `LIST_REL P a b ==> LIST_REL P c d ==> LIST_REL P
     (a ++ c) (b ++ d)`.  The fact that closes it is the append
     congruence for `LIST_REL`, which *is* this goal, so A1 withholds
     it.  Same family as the "characterisation is the goal" group.
   - **L9009 `null_transfer`** --- residual `NULL xs, LIST_REL R xs ys
     |- NULL ys` and its converse.  The seeded `LIST_REL_NIL_LEFT_AUTO`
     and `..._RIGHT_AUTO` would close it, but they are stated about
     `[]` and the hypothesis is `NULL xs`.  Nothing normalises `NULL xs`
     to `xs = []`, so the rules never match.  A normalisation gap, not
     a missing rule.
   - **L7922 `wf_listrel1_iff`** --- residual `WFP (source_listrel1 R)
     |- WFP R` and converse.  `listrel1` has no HOL4 constant, so this
     is well-foundedness transfer across the *translation's own*
     definition and needs induction over it.
   - **L7995 `equiv_listrel`** --- residual is the whole goal: an
     equivalence-relation transfer through `LIST_REL`, again needing
     induction the assigned tactic does not perform.

   L3089 is withheld by design; the other three are engine reach, and
   only L9009 would be cheap to close (by normalising `NULL`).
3. **A definitional-shape mismatch** --- L7256, L7304, and this is the
   open one.

Isabelle *defines* `lenlex` as the length-then-`lex` disjunction, so
`lenlex_conv` is free by unfolding and needs no attribute to be
available.  HOL4's `SHORTLEX_def` is primitive-recursive, so the same
characterisation is a *theorem*.  The pieces all exist in `listTheory`
--- `SHORTLEX_LENGTH_LE`, `LENGTH_LT_SHORTLEX`, `SHORTLEX_same_lengths`
--- and **none of them carries any attribute**, because none of their
Isabelle counterparts does.

So Isabelle's method gets the characterisation from its definition for
free, and HOL4's search cannot get it at all.  Closing L7256/L7304
means declaring rules Isabelle leaves unattributed, which is an A2
question and the owner's to settle.  Asked 2026-08-27.

## 2026-08-27, after the seeds were declared

Declaring the two rules changed nothing: the residual was
byte-identical whether the companion was `forward` or `dest`.  That
turned out to be an engine defect, not a seed question --- a rule
parameter stated free was rigid and the rule matched nothing.  See
`BUG_rigid_free_parameters.md`.  `SHORTLEX_TRANSITIVE_AUTO`, landed in
27d76a8f6, had been inert since it landed for the same reason.

Whether the seeds are still needed once parameters generalise is a
measurement question, and is measured before they are kept.

## Outcome, measured

Two sweeps of all six families at level 2, engine fix in both:

  - without the seeds: 780 solved (fc5)
  - with the seeds: 782 solved (fc6), gaining
    `list_L7300_Nil_lenlex_iff1` and `list_L7304_Cons_lenlex_iff`,
    losing none.

That pair of runs is the seeds' ablation.  The fix by itself moved no
count in any family --- it makes six rules live, and none of them
closes a corpus goal alone --- but it is what lets a declared rule
match at all, so the seeds could not have worked without it.

Both seeds are unsafe (`intro`, `dest`), so `seedAudit.obligations`
returns nothing for them; they are in the audited ambient claset and
carry no proof obligation, which is what unsafeness means.

Still open in this family, with reasons that are not seed questions:

  - `list_L7256_lenlex_conv` --- the length half now closes; the
    residual is `SHORTLEX R xs ys |- LLEX R xs ys` under equal lengths
    and its converse.  That needs `SHORTLEX_same_lengths` or an
    equivalent, and a rule form for LLEX, which nothing in listTheory
    states in a form a claset can carry.
  - `list_L7318_lenlex_length` --- is `SHORTLEX_LENGTH_LE`.  A1
    withholds the seed from its own goal.  Recorded under
    "characterisation is the goal".
  - `list_L7570_asym_lenlex` --- wants the full characterisation, and
    asymmetry of the underlying relation lifted through it.
