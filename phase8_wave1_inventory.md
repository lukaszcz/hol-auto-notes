# Phase 8 wave-1 declaration inventory

Date: 2026-08-10.  Isabelle source commit: `f7e02b7e1f311d9c41ee075d22ff788b3e0de6db`.

This is the theorem-search working inventory requested by
`PLAN_phase_8.md` section 2.3.  Isabelle locations below are mirror paths at
the pinned commit.  HOL4 statements were checked against the generated
theory signatures and loaded theorem database in this worktree.  The
classification is the proposed Phase-8 declaration, not a claim that the
D65 inversion audit has already accepted it.

Scope rule: the tables cover active, general-purpose `[intro]`, `[elim]`,
`[dest]`, `[iff]`, `[split]`, and arithmetic-collection declarations useful
to wave 1.  Diagnostic attributes such as `[intro?]`/`[dest?]`, deleted
attributes, simp-only facts, and the sorting/list-order sections reserved for
wave 2 are not seed candidates.  Datatype injectivity, distinctness,
constructor introductions, and case splits supplied by TypeBase are also
excluded rather than duplicated.

Classification key:

- `sintro`, `selim`, `sdest`: candidate safe claset declaration; must pass
  D65.
- `intro`, `elim`, `dest`: unsafe claset declaration.
- `iff`, `split`: the corresponding persistent theorem set.
- `collection`: D69 `algebra_simps`/`algebra_split_simps` material.
- `structural/skip`: the engine or TypeBase already supplies the behavior.
- `no analogue`: the Isabelle constant or concept has no HOL4 counterpart.

## 1. Bool re-audit (`HOL.thy`)

The Phase-0 seed is substantively faithful.  Its existing statements are
shown exactly in the analogue column; this also identifies the remaining
two useful gaps (`if_split` and definite-description equality).

| Isabelle declaration and line | Exact HOL4 analogue or local statement | Classification / action |
|---|---|---|
| `iffI [intro!]`, `src/HOL/HOL.thy:869` | `bool.IMP_ANTISYM_AX`: `|- !p q. (p ==> q) ==> (q ==> p) ==> (p <=> q)` | Existing `sintro`; audit. |
| `notI [intro!]`, `:870` | `bool.IMP_F`: `|- !p. (p ==> F) ==> ~p` | Existing `sintro`; audit. |
| `impI [intro!]`, `:871` | No object theorem is needed: implication introduction is a structural tactic operation. | `structural/skip`. |
| `disjCI [intro!]`, `:872` | `clasetSeed.DISJ_CINTRO_THM`: `|- !p q. (~q ==> p) ==> p \/ q` | Existing local `sintro`; audit. |
| `conjI [intro!]`, `:873` | `bool.AND_INTRO_THM`: `|- !p q. p ==> q ==> p /\ q` | Existing `sintro`; audit. |
| `TrueI [intro!]`, `:874` | `bool.TRUTH`: `|- T` | Existing `sintro`; audit. |
| `refl [intro!]`, `:875` | `bool.EQ_REFL`: `|- !x. x = x` | Existing `sintro`; audit. |
| `iffCE [elim!]`, `:877` | `clasetSeed.IFF_CELIM_THM`: `|- !p q r. (p <=> q) ==> (p ==> q ==> r) ==> (~p ==> ~q ==> r) ==> r` | Existing local `selim`; audit. |
| `FalseE [elim!]`, `:878` | `bool.FALSITY`: `|- !p. F ==> p` | Existing `selim`; audit. |
| `impCE [elim!]`, `:879` | `clasetSeed.IMP_CELIM_THM`: `|- !p q r. (p ==> q) ==> (~p ==> r) ==> (q ==> r) ==> r` | Existing local `selim`; audit. |
| `disjE [elim!]`, `:880` | `bool.OR_ELIM_THM`: `|- !r p q. p \/ q ==> (p ==> r) ==> (q ==> r) ==> r` | Existing `selim`; audit. |
| `conjE [elim!]`, `:881` | `clasetSeed.CONJ_ELIM_THM`: `|- !p q r. p /\ q ==> (p ==> q ==> r) ==> r` | Existing local `selim`; audit. |
| `ex_ex1I [intro!]`, `:883` (priority reset at `:895`) | `clasetSeed.EX_EX1_INTRO_THM`: `|- !P. (?x. P x) ==> (!x y. P x /\ P y ==> x = y) ==> ?!x. P x` | Existing local `sintro`; preserve the Isabelle priority intent if priorities are revisited. |
| `allI [intro!]`, `:884` | Universal introduction is structural. | `structural/skip`. |
| `exI [intro]`, `:885` | `clasetSeed.EXISTS_INTRO_THM`: `|- !P x. P x ==> ?y. P y` | Existing unsafe `intro`. |
| `exE [elim!]`, `:887` | `clasetSeed.EXISTS_ELIM_THM`: `|- !P q. (?x. P x) ==> (!x. P x ==> q) ==> q` | Existing local `selim`; audit. |
| `allE [elim]`, `:888` | `clasetSeed.FORALL_ELIM_THM`: `|- !P x r. (!y. P y) ==> (P x ==> r) ==> r` | Existing unsafe `elim=75`. |
| `ex1I [intro]`, `:896` | `clasetSeed.EX1_INTRO_THM`: `|- !P a. P a ==> (!x. P x ==> x = a) ==> ?!x. P x` | Existing unsafe `intro`. |
| `ext [intro]`, `:898` | `bool.EQ_EXT`: `|- !f g. (!x. f x = g x) ==> f = g` | Existing unsafe `intro`. |
| `alt_ex1E [elim!]`, `:904` | `clasetSeed.EX1_ELIM_THM`: `|- !P r. (?!x. P x) ==> (!x. P x /\ (!y z. P y /\ P z ==> y = z) ==> r) ==> r` | Existing local `selim`; audit. |
| `the_equality [intro]`, `:940` | Prove locally: `|- !P a. P a ==> (!x. P x ==> x = a) ==> (@x. P x) = a`.  Closest stored theorem is `bool.SELECT_UNIQUE`: `|- !P x. (!y. P y <=> y = x) ==> $@ P = x`. | Missing unsafe `intro`; add locally only if benchmarks exercise definite descriptions. |
| `if_split` defined at `:1161`, declared `[split]` at `:1448` | Prove locally in P-form: `|- !P b x y. P (if b then x else y) <=> (b ==> P x) /\ (~b ==> P y)`.  `bool.COND_EXPAND` is only the boolean-result specialization. | Missing `split`; high-value wave-1 addition. |
| `ex1_eq [iff]`, `:1736` (two facts) | `bool.EXISTS_UNIQUE_REFL`: `|- !a. ?!x. x = a`; prove the symmetric `|- !a. ?!x. a = x` locally or by equality symmetry. | `iff` propositions; low-cost addition, subject to duplicate check against the simp base. |

`NOT_IMP_CELIM_THM`, `NOT_FORALL_CELIM_THM`, and `NOT_ELIM_THM` in
`clasetSeedScript.sml` are useful derived rules but are currently untagged;
they have no direct active declaration in this `HOL.thy` block and should not
be counted as parity omissions.

## 2. Pair (`Product_Type.thy`)

HOL4's product eliminator is `UNCURRY`; Isabelle's `case_prod` rules can be
translated exactly.  Isabelle's dependent set product `Sigma` has no HOL4
constant (HOL4 has only the non-dependent `pred_set.CROSS`).

| Isabelle declaration and line | Exact HOL4 analogue or local statement | Classification / action |
|---|---|---|
| `less_eq_unit [iff]`, `src/HOL/Product_Type.thy:140`; `less_unit [iff]`, `:146` | HOL4 has the one-element type but no ordered-unit instance. | `no analogue`; record only. |
| `case_prodE [elim!]`, `:604` | Prove locally: `|- !c p Q. UNCURRY c p ==> (!x y. p = (x,y) ==> c x y ==> Q) ==> Q`; follows from `pair.pair_CASES` (`|- !p. ?x y. p=(x,y)`) and `pair.UNCURRY_DEF`. | `selim`; audit. |
| `case_prodE' [elim!]`, `:608` | Prove the applied form: `|- !c p z Q. UNCURRY c p z ==> (!x y. p=(x,y) ==> c x y z ==> Q) ==> Q`. | `selim`; audit. |
| `mem_case_prodI2 [intro!]`, `:628`; `mem_case_prodI`, `:632` | Membership is predicate application in HOL4.  Use local `|- (!x y. p=(x,y) ==> z IN c x y) ==> z IN UNCURRY c p` and the pair-specialized consequence of `pair.UNCURRY_DEF`. | `sintro`; audit; the second is probably redundant after rewriting. |
| `case_prodI2'`, `case_prodI2`, `case_prodI` `[intro!]`, `:633-635` | Local forms follow from `pair.UNCURRY_DEF: |- !f x y. UNCURRY f (x,y)=f x y` and `pair.pair_CASES`.  General form: `|- (!x y. p=(x,y) ==> c x y) ==> UNCURRY c p`. | `sintro`; keep only the general form after duplicate/subsumption check. |
| `mem_case_prodE [elim!]`, `:637` | Same representation-adjusted statement as `case_prodE`, with `c x y` a set predicate and an extra `z` application. | `selim`; likely subsumed by the general applied eliminator. |
| `pair_imageI [intro]`, `:682` | Prove locally from `pred_set.IN_IMAGE`: `|- (a,b) IN A ==> f a b IN IMAGE (UNCURRY f) A`. | Unsafe `intro`; useful only if image goals appear. |
| `curryI [intro!]`, `:788`; `curryD [dest!]`, `:791` | `pair.CURRY_DEF`: `|- !f x y. CURRY f x y = f (x,y)`. | Prefer one `iff` declaration on `CURRY_DEF` rather than duplicate intro/dest; its derived rules are safe. |
| `map_prod_imageI [intro]`, `:880` | Prove locally using `pair.PAIR_MAP_THM` (`|- !f g x y. (f ## g) (x,y)=(f x,g y)`) and `pred_set.IN_IMAGE`: `|- (a,b) IN R ==> (f a,g b) IN IMAGE (f ## g) R`. | Unsafe `intro`; medium value. |
| `prod_fun_imageE [elim!]`, `:883` | Prove locally: `|- c IN IMAGE (f ## g) R ==> (!x y. c=(f x,g y) ==> (x,y) IN R ==> P) ==> P`. | `selim`; audit. |
| `SigmaI [intro!]`, `:1028`; `SigmaE [elim!]`, `:1031`; `mem_Sigma_iff [iff]`, `:1073` | No dependent Sigma-set constructor exists in HOL4.  For constant fibres only, `pred_set.IN_CROSS` is exact: `|- !p s t. p IN s CROSS t <=> FST p IN s /\ SND p IN t`. | `no analogue` for dependent Sigma.  Do not mis-seed `CROSS` as if it were dependent; the pred-set section covers `IN_CROSS`. |

Do not add `PAIR_EQ`, `PAIR_FST_SND_EQ`, or `pair_CASES` merely to mirror
product construction: TypeBase already contributes injectivity and case
splits.  `pair.FORALL_PROD` and `pair.EXISTS_PROD` are useful simplifier facts
but are not active `[iff]` declarations upstream (Isabelle explicitly warns
that the forall form loops at `Product_Type.thy:520-521`).

## 3. Sum (`Sum_Type.thy`)

| Isabelle declaration and line | Exact HOL4 analogue or local statement | Classification / action |
|---|---|---|
| `InlI [intro!]`, `src/HOL/Sum_Type.thy:217`; `InrI [intro!]`, `:220`; `PlusE [elim!]`, `:225` | Isabelle's `A <+> B` is a set-level coproduct.  HOL4 has the datatype constructors `INL`/`INR`, but no set coproduct constant. | `no analogue`; record only.  Do not substitute datatype constructor rules, which TypeBase already supplies. |

`sum.sum_CASES`, `sum.FORALL_SUM`, and `sum.EXISTS_SUM` are exact datatype
facts, but none corresponds to the three active set-coproduct declarations;
the case theorem would also duplicate TypeBase.

## 4. Option (`Option.thy`)

| Isabelle declaration and line | Exact HOL4 analogue or local statement | Classification / action |
|---|---|---|
| `not_None_eq [iff]`, `src/HOL/Option.thy:33` | Prove locally: `|- !x. x <> NONE <=> ?y. x = SOME y`, from `option.IS_SOME_EQ_NOT_NONE` and `option.IS_SOME_EXISTS`. | `iff`; high value. |
| `not_Some_eq [iff]`, `:36` | Prove locally: `|- !x. (!y. x <> SOME y) <=> x = NONE`, by `option.option_CASES`. | `iff`; high value. |
| `ospec [dest]`, `:91`; `elem_set [iff]`, `:96` | HOL4 option theory has no `set_option`/option-as-set constant. | `no analogue`; record only. |
| `map_option_is_None [iff]`, `:105`; `None_eq_map_option_iff [iff]`, `:108` | `option.OPTION_MAP_EQ_NONE_both_ways`: `|- (OPTION_MAP f x = NONE <=> x = NONE) /\ (NONE = OPTION_MAP f x <=> x = NONE)`. | One `iff` declaration (split the conjunction if the attribute does not split stored conjunctions). |
| `map_option_eq_Some [iff]`, `:111` | `option.OPTION_MAP_EQ_SOME`: `|- !f x y. OPTION_MAP f x = SOME y <=> ?z. x = SOME z /\ y = f z`. | `iff`; exact up to equality orientation. |

Do not seed `SOME_11`, `NOT_NONE_SOME`, `option_CASES`, or constructor
introductions: they are TypeBase/simplifier contributions, not gaps in this
guide-file declaration list.  `option.OPTREL_NONE` and `OPTREL_SOME` mirror
nearby simp-only `rel_option` facts, not active iff declarations.

## 5. List (`List.thy`, non-sorting wave-1 sections)

### 5.1 Core list iff/dest declarations

| Isabelle declaration and line | Exact HOL4 analogue or local statement | Classification / action |
|---|---|---|
| `length_0_conv [iff]`, `src/HOL/List.thy:874` | `list.LENGTH_EQ_0`: `|- !l. LENGTH l = 0 <=> l = []`. | `iff`. |
| `length_greater_0_conv [iff]`, `:877` | `list.LENGTH_NON_NIL`: `|- !l. 0 < LENGTH l <=> l <> []`. | `iff`. |
| `append_is_Nil_conv`, `Nil_is_append_conv` `[iff]`, `:958,961` | Both orientations are conjuncts of `list.APPEND_eq_NIL`: `|- ([] = l1 ++ l2 <=> l1=[] /\ l2=[]) /\ (l1 ++ l2=[] <=> l1=[] /\ l2=[])`. | `iff`; declare the stored conjunction only if the iff importer splits it, otherwise local conjunct names. |
| `append_self_conv`, `self_append_conv`, `append_self_conv2`, `self_append_conv2` `[iff]`, `:963,966,990,993` | The four exact orientations are the conjuncts of `list.APPEND_EQ_SELF`. | `iff`; use conjuncts, avoiding four local reproofs. |
| `same_append_eq`, `append_same_eq` `[iff]`, `:981,987` | The two exact orientations are `list.APPEND_11`: `|- (!l1 l2 l3. l1++l2=l1++l3 <=> l2=l3) /\ (!l1 l2 l3. l2++l1=l3++l1 <=> l2=l3)`. | `iff`; use conjuncts. |
| `append1_eq_conv [iff]`, `:984` | `list.SNOC_11`: `|- !x xs y ys. SNOC x xs = SNOC y ys <=> x=y /\ xs=ys`; HOL4 `SNOC x xs` corresponds to Isabelle `xs @ [x]`. | `iff`. |
| `map_is_Nil_conv`, `Nil_is_map_conv` `[iff]`, `:1123,1126` | `list.MAP_EQ_NIL`: `|- !l f. (MAP f l=[] <=> l=[]) /\ ([]=MAP f l <=> l=[])`. | `iff`; use conjuncts if necessary. |
| `map_eq_Cons_D`, `Cons_eq_map_D [dest!]`, `:1138` | `list.MAP_EQ_CONS`: `|- MAP f l = h::t <=> ?x0 t0. l=x0::t0 /\ h=f x0 /\ t=MAP f t0`; the reverse orientation follows by symmetry. | Prefer `iff` on the exact theorem plus a local symmetric theorem; do not add redundant `sdest` rules if `[iff]` installs the same destinations. |
| `inj_map [iff]`, `:1210` | No exact unrestricted HOL4 theorem.  `list.INJ_MAP_EQ_IFF` is set-relative: `|- INJ f (set l1 UNION set l2) UNIV ==> (MAP f l1 = MAP f l2 <=> l1=l2)`. | `no exact analogue`; do not weaken the Isabelle statement.  A function-level local proof would require HOL4's global one-one predicate and should be benchmark-justified. |
| `rev_is_Nil_conv`, `Nil_is_rev_conv` `[iff]`, `:1261,1264` | `list.REVERSE_EQ_NIL`: `|- REVERSE l=[] <=> l=[]`; symmetric orientation locally by `GSYM`. | `iff`. |
| `rev_is_rev_conv [iff]`, `:1272` | `list.REVERSE_11`: `|- !l1 l2. REVERSE l1=REVERSE l2 <=> l1=l2`. | `iff`. |
| `rev_eq_Cons_iff [iff]`, `:1287` | Prove locally in HOL4 notation: `|- REVERSE xs = y::ys <=> xs = REVERSE ys ++ [y]`; follows from `REVERSE_REVERSE`, `REVERSE_APPEND`, and `REVERSE_EQ_NIL`. | `iff`; medium value. |
| `inj_on_rev [iff]`, `:1292` | No exact `inj_on` predicate in HOL4; `REVERSE_11` is the stronger direct fact. | `structural/skip`; do not create an adapter-only rule. |
| `finite_set [iff]`, `:1347` | `list.FINITE_LIST_TO_SET`: `|- !l. FINITE (set l)`. | `iff` proposition; safe intro view. |
| `set_empty`, `set_empty2` `[iff]`, `:1362,1365` | Both orientations are `list.LIST_TO_SET_EQ_EMPTY`. | `iff`; use conjuncts. |

### 5.2 `list_all2`, list-forming predicates, and later relation lifts

| Isabelle declaration and line | Exact HOL4 analogue or local statement | Classification / action |
|---|---|---|
| `list_all2_Nil`, `list_all2_Nil2`, `list_all2_Cons` `[iff]`, `:3014,3017,3020` | The four constructor equations are `list.EVERY2_THM`/`list.LIST_REL_THM`; in particular `LIST_REL P [] ys <=> ys=[]`, `LIST_REL P xs [] <=> xs=[]`, and the cons cases with existentially exposed opposite lists. | `iff`; split the stored conjunction into named local facts if required.  TypeBase does not derive rules for this inductive predicate. |
| `list_all2_rev [iff]`, `:3042` | Stored `list.LIST_REL_REVERSE` is only forward: `|- LIST_REL R l1 l2 ==> LIST_REL R (REVERSE l1) (REVERSE l2)`.  Prove the exact iff locally using it twice and `REVERSE_REVERSE`. | `iff`. |
| `distinct_remdups [iff]`, `:3795`; `length_remdups_leq`, `length_remdups_eq` `[iff]`, `:3812,3815` | `remdups` corresponds to HOL4 `nub`, which is not in base `listTheory` (it belongs to the wave-2 `rich_list` band). | `no wave-1 analogue`; record for `rich_listAutoSeed` analogy, do not introduce a wave-2 dependency here. |
| `distinct_adj_appendD1`, `distinct_adj_appendD2 [dest]`, `:4439-4440` | HOL4 `listTheory` has `ALL_DISTINCT`, not Isabelle's adjacent-distinctness predicate. | `no analogue`; `ALL_DISTINCT_APPEND` is stronger but is not a statement-equivalent substitute. |
| `lists.Nil`, `lists.Cons` `[intro!]`, `:6917-6918`; `listsE`, `listspE [elim!]`, `:6920-6921` | Isabelle `listsp A xs` corresponds to HOL4 `EVERY A xs`.  Constructor behavior is already in `list.EVERY_DEF`; an exact global characterization is `list.EVERY_MEM`: `|- !P l. EVERY P l <=> !e. MEM e l ==> P e`. | Prefer `iff` on `EVERY_MEM`; constructor intro/elim rules would duplicate its derived search behavior and simp equations. |
| `append_in_listsp_conv`, `append_in_lists_conv` `[iff]`, `:6951,6954` | `list.EVERY_APPEND`: `|- !P l1 l2. EVERY P (l1++l2) <=> EVERY P l1 /\ EVERY P l2`. | `iff`; exact. |
| `in_listspD`, `in_listsD [dest!]`, `:6962,6965`; `in_listspI`, `in_listsI [intro!]`, `:6967,6970` | Both directions are exactly the derived rules of `list.EVERY_MEM`. | One `iff` declaration on `EVERY_MEM`; do not separately duplicate `sdest`/`sintro`. |
| `not_Nil_listrel1`, `not_listrel1_Nil`, `Cons_listrel1_Cons` `[iff]`, `:7806,7809,7812`; eliminators at `:7829,7836` | HOL4 base `listTheory` has `LIST_REL` (pointwise relation), but no one-position-change `listrel1` operator. | `no analogue`; do not confuse `LIST_REL` with `listrel1`. |
| `Cons_acc_listrel1I [intro!]`, `:7890` | The premise and conclusion use the absent one-position-change `listrel1` and Isabelle's accessible-part set. | `no analogue`; record only. |
| `listrel_Nil1`, `listrel_Nil2`, `listrel_Cons1`, `listrel_Cons2 [elim!]`, `:7935-7938` | Isabelle `listrel r` is exactly HOL4's pointwise `LIST_REL` after changing a pair set to a curried predicate.  `list.LIST_REL_NIL` gives both nil iff facts; `LIST_REL_CONS1` and `LIST_REL_CONS2` give the two existential cons iff facts. | Prefer those four `iff` views; they subsume the eliminators and are safe. |
| `listrel_rtrancl_refl [iff]`, `:7998` | Prove the representation-adjusted local proposition `|- !R xs. LIST_REL (RTC R) xs xs`, using `list.LIST_REL_refl`: `|- (!x. MEM x xs ==> R x x) ==> LIST_REL R xs xs` and reflexivity of `RTC`. | `iff` proposition; medium value if relation-lift benchmarks use it. |

The high-value wave-1 list seed is therefore compact: the core equality
iffs, `LIST_REL` constructor/reverse facts, `EVERY_APPEND`, and `EVERY_MEM`.
The numerous `[simp]` declarations in `List.thy` are outside the requested
claset/iff inventory and must not be copied wholesale.

## 6. Pred-set (`Set.thy`)

HOL4 sets are predicates, so many Isabelle intro/elim pairs collapse to one
exact membership iff.  Prefer the single `[iff]` theorem shown below; it
produces both search directions and avoids separately owned duplicates.

| Isabelle declaration and line | Exact HOL4 analogue or local statement | Classification / action |
|---|---|---|
| `ballI [intro!]`, `src/HOL/Set.thy:378`; `bspec`, `ballE`, `bexI`, `bexE`, `:383,404,407,418` | Bounded quantifiers are syntax in HOL4: `!x. x IN A ==> P x` and `?x. x IN A /\ P x`. | `structural/skip`; ordinary quantifier/implication/conjunction rules already implement these. |
| `subsetI [intro!]`, `:484`; `subsetD [elim]`, `:493`; `subsetCE [elim]`, `:501` | `pred_set.SUBSET_DEF`: `|- !A B. A SUBSET B <=> !x. x IN A ==> x IN B`; `SUBSET_THM` is its forward rule. | Prefer `iff` on `SUBSET_DEF`; audit the derived safe intro, while the major-premise destination remains unsafe as in Isabelle. |
| `subset_antisym [intro!]`, `:529` | `pred_set.SUBSET_ANTISYM`: `|- !A B. A SUBSET B /\ B SUBSET A ==> A=B`. | `sintro`; audit. |
| `equalityCE [elim]`, `:551` | Prove locally if needed: `|- A=B ==> (c IN A ==> c IN B ==> P) ==> (c NOTIN A ==> c NOTIN B ==> P) ==> P`. | Unsafe `elim`; low priority because equality substitution normally dominates. |
| `emptyE [elim!]`, `:569` | `pred_set.NOT_IN_EMPTY`: `|- !x. x NOTIN EMPTY`; derive local `|- x IN EMPTY ==> P`. | `selim`; likely redundant with simplification, so duplicate-check first. |
| `empty_subsetI [iff]`, `:572` | `pred_set.EMPTY_SUBSET`: `|- !A. EMPTY SUBSET A`. | `iff` proposition. |
| `UNIV_I [intro]`, `:601`; `UNIV_not_empty [iff]`, `:624` | `pred_set.IN_UNIV`: `|- !x. x IN UNIV`; `pred_set.UNIV_NOT_EMPTY`: `|- UNIV <> EMPTY`. | `sintro`/`iff` propositions.  Although upstream deliberately makes `UNIV_I` unsafe, the HOL statement has no premises; classify by HOL shape and confirm with D65. |
| `Pow_iff [iff]`, `:636` | `pred_set.IN_POW`: `|- !A B. A IN POW B <=> A SUBSET B`. | `iff`. |
| `ComplI [intro!]`, `:660`; `ComplD [dest!]`, `:670` | `pred_set.IN_COMPL`: `|- !x A. x IN COMPL A <=> x NOTIN A`. | One `iff`; derived rules are safe. |
| `IntI [intro!]`, `:693`; `IntE [elim!]`, `:702` | `pred_set.IN_INTER`: `|- !A B x. x IN A INTER B <=> x IN A /\ x IN B`. | One `iff`; derived rules are safe. |
| `UnCI [intro!]`, `:727`; `UnE [elim!]`, `:730` (the ordinary `UnI1/2` are diagnostics only) | `pred_set.IN_UNION`: `|- !A B x. x IN A UNION B <=> x IN A \/ x IN B`. | One `iff`; derived intro is unsafe in the ordinary directions, while the classical intro/elimination is safe only after D65 validates the generated form. |
| `DiffI [intro!]`, `:746`; `DiffE [elim!]`, `:755` | `pred_set.IN_DIFF`: `|- !A B x. x IN A DIFF B <=> x IN A /\ x NOTIN B`. | One `iff`; safe derived rules. |
| `insertE [elim!]`, `:778`; `insertCI [intro!]`, `:781` | `pred_set.IN_INSERT`: `|- !x y A. x IN y INSERT A <=> x=y \/ x IN A`. | One `iff`; D65 must decide whether the generated ordinary intro/dest set matches the intended classical safe pair. |
| `singletonI [intro!]`, `:827`; `singletonD [dest!]`, `:831` | `pred_set.IN_SING`: `|- !x y. x IN {y} <=> x=y`. | One `iff`; safe. |
| `singleton_inject [dest!]`, `:839` | `pred_set.EQUAL_SING`: `|- !x y. {x}={y} <=> x=y`. | `iff`, not a separate destination. |
| `singleton_insert_inj_eq`, symmetric form `[iff]`, `:842,845` | `pred_set.INSERT_EQ_SING`: `|- !A x y. x INSERT A={y} <=> x=y /\ A SUBSET {y}`; prove the equality-reversed orientation locally or use `GSYM`. | `iff`. |
| `imageE [elim!]`, `:896` | `pred_set.IN_IMAGE`: `|- !y A f. y IN IMAGE f A <=> ?x. y=f x /\ x IN A`. | One `iff`; the derived existential elimination is safe. |
| `image_is_empty`, `empty_is_image` `[iff]`, `:952,955` | Both orientations are `pred_set.IMAGE_EQ_EMPTY`. | `iff`; use conjuncts if necessary. |
| `psubsetI`, `psubsetE` `[intro!]/[elim!]`, `:1085,1088` | `pred_set.PSUBSET_DEF`: `|- !A B. A PSUBSET B <=> A SUBSET B /\ A<>B`; alternatively `PSUBSET_EQN`: `A PSUBSET B <=> A SUBSET B /\ ~(B SUBSET A)`. | One `iff`; `PSUBSET_DEF` is the closer exact shape. |
| `not_psubset_empty [iff]`, `:1187` | Local proposition `|- !A. ~(A PSUBSET EMPTY)`, immediate from `PSUBSET_DEF` and `EMPTY_SUBSET`. | `iff` proposition; low-cost. |
| `Un_empty [iff]`, `:1399` | Derive locally from `IN_UNION`/extensionality: `|- A UNION B=EMPTY <=> A=EMPTY /\ B=EMPTY`. | `iff`; high value. |
| `Compl_subset_Compl_iff [iff]`, `:1461`; `Compl_eq_Compl_iff [iff]`, `:1464` | Prove locally: `|- COMPL A SUBSET COMPL B <=> B SUBSET A`; equality follows from `pred_set.COMPL_COMPL`. | `iff`; medium value. |
| `vimageI [intro]`, `:1746`; `vimageE [elim!]`, `:1752` | `pred_set.IN_PREIMAGE`: `|- !f B x. x IN PREIMAGE f B <=> f x IN B`. | One `iff`; no separate unsafe intro/safe elim duplicates. |

`mem_Collect_eq [iff]` at `Set.thy:19` is the defining behavior of HOL4
predicate application itself and has no seedable HOL4 theorem.  Function
`range` and Isabelle relation-image syntax also lack direct HOL4 set
constants; do not manufacture wrappers solely to obtain name parity.

## 7. Finite sets (`Finite_Set.thy`)

| Isabelle declaration and line | Exact HOL4 analogue or local statement | Classification / action |
|---|---|---|
| `finite_Collect_less_nat [iff]`, `src/HOL/Finite_Set.thy:158` | `pred_set.count_def`: `|- count k = {n | n<k}` and `FINITE_COUNT`: `|- !k. FINITE (count k)`. | `iff` proposition via a local theorem on `{n | n<k}`; alternatively seed `FINITE_COUNT` if goals use `count`. |
| `finite_Collect_le_nat [iff]`, `:161` | Local from `count_def`: `{n | n<=k}=count (SUC k)` and `FINITE_COUNT`. | `iff` proposition; lower value than the `<` form in HOL4 syntax. |
| `finite_Un [iff]`, `:233` | `pred_set.FINITE_UNION`: `|- !A B. FINITE (A UNION B) <=> FINITE A /\ FINITE B`. | `iff`; high value. |
| `finite_Diff_insert [iff]`, `:268` | No exact stored iff.  It is locally provable from finiteness of singleton deletion/addition; `FINITE_DIFF` only states `FINITE A ==> FINITE (A DIFF B)`. | Local `iff` only if a corpus consumer exists. |
| `finite_UN_I [intro]`, `:287` | Closest is `pred_set.FINITE_BIGUNION`: `|- FINITE P /\ (!s. s IN P ==> FINITE s) ==> FINITE (BIGUNION P)`. | Unsafe `intro`; exact after translating the indexed union to `BIGUNION (IMAGE A I)`.  Prefer no adapter theorem unless benchmarked. |
| `finite_Inter [intro]`, `:294`; `finite_INT [intro]`, `:297` | `pred_set.FINITE_BIGINTER`: `|- (?s. s IN P /\ FINITE s) ==> FINITE (BIGINTER P)`; indexed form requires `IMAGE`. | Unsafe `intro`; `FINITE_BIGINTER` is the direct set-family analogue. |
| `finite_Pow_iff [iff]`, `:532` | `pred_set.FINITE_POW_EQN`: `|- FINITE (POW A) <=> FINITE A`. | `iff`; exact. |
| `finite_converse [iff]`, `:586` | HOL4 predicate relations use `relation.inv`, not a set-of-pairs converse.  No stored finiteness theorem connects a relation predicate with a finite pair set. | `no analogue` in this representation. |
| `fold_graph.emptyI`, `insertI [intro]`, `:798-799`; `empty_fold_graphE [elim!]`, `:801` | Isabelle-internal finite-set fold graph has no corresponding public HOL4 relation. | `no analogue`; record only. |
| `infinite_UNIV_nat [iff]`, `:2990` | `pred_set.INFINITE_NUM_UNIV`: `|- INFINITE UNIV(:num)`. | `iff` proposition; exact. |

## 8. Predicate relations (`Relation.thy`)

Isabelle represents most relations as sets of pairs; HOL4
`relationTheory` represents them as curried predicates.  The four exact
representation-adjusted iff theorems below are the useful seed material.

| Isabelle declaration and line | Exact HOL4 analogue or local statement | Classification / action |
|---|---|---|
| Bottom/top/intersection/union rule block, `src/HOL/Relation.thy:19-54` | `relation.EMPTY_REL_DEF`: `|- !x y. REMPTY x y <=> F`; `RUNIV`: `|- !x y. RUNIV x y <=> T`; `RINTER`: `|- (R1 RINTER R2) x y <=> R1 x y /\ R2 x y`; `RUNION`: `|- (R1 RUNION R2) x y <=> R1 x y \/ R2 x y`. | Prefer four `iff` declarations.  They subsume the binary active intro/elim rules.  The arbitrary `Inf`/`Sup` rules have no predicate-relation constants and are `no analogue`. |
| `asym_onI`, `asymI`, `asymp_onI`, `asympI [intro]`, `:378,382,385,389` | HOL4 has `antisymmetric` but no `asym`/asymmetric predicate in `relationTheory`. | `no analogue`; do not map asymmetry to antisymmetry. |
| `IdI [intro]`, `:1047`; `IdE [elim!]`, `:1050`; `pair_in_Id_conv [iff]`, `:1053` | HOL4 identity relation is equality itself; application is already `x=y`, and `relation.inv_Id` states `(=)^T = (=)`. | `structural/skip`; `bool.EQ_REFL`/equality substitution already cover it. |
| `Id_onI [intro!]`, `:1099`; `Id_onE [elim!]`, `:1102` | No `Id_on` restricted-diagonal relation in HOL4 `relationTheory`. | `no analogue`; record only. |
| `relcompI [intro]`, `:1135`; `relcomppE [elim!]`, `:1150`; `relcompE [elim!]`, `:1152` | `relation.O_DEF`: `|- !R1 R2 x z. (R1 O R2) x z <=> ?y. R2 x y /\ R1 y z`.  **Argument order differs:** Isabelle `r O s` is HOL4 `s O r`. | `iff` on `O_DEF`; document/reverse operands in translated goals. |
| `converseE`, `conversepE [elim!]`, `:1267,1275`; `converse_iff`, `conversep_iff [iff]`, `:1277,1280` | `relation.inv_DEF`: `|- !R x y. R^T x y <=> R y x`. | One `iff`; exact for predicate relations and subsumes the eliminators. |
| `DomainI [intro]`, `DomainE/DomainpE [elim!]`, `:1413,1417-1418` | `relation.IN_RDOM`: `|- x IN RDOM R <=> ?y. R x y`. | `iff`; exact predicate-relation analogue. |
| `RangeI [intro]`, `RangeE/RangepE [elim!]`, `:1421,1425-1426` | `relation.IN_RRANGE`: `|- y IN RRANGE R <=> ?x. R x y`. | `iff`; exact predicate-relation analogue. |
| `Image_singleton_iff [iff]`, `:1572`; `ImageI [intro]`, `:1575`; `ImageE [elim!]`, `:1578` | HOL4 `relationTheory` has domain/range but no set-image-through-relation operator corresponding to Isabelle `r `` A`. | `no analogue`; record only. |

The diagnostic `refl/sym/trans` intro/dest candidates at
`Relation.thy:175-756` are not active declarations.  If later benchmarks
justify them, the exact HOL4 characterization theorems are
`relation.reflexive_def`, `symmetric_def`, `antisymmetric_def`, and
`transitive_def`; they should be considered as `[iff]` declarations rather
than copied as separate candidate rules.

## 9. Arithmetic (`Nat.thy`, `Orderings.thy`, `Groups.thy`)

### 9.1 Nat/order iff declarations

| Isabelle declaration and line | Exact HOL4 analogue or local statement | Classification / action |
|---|---|---|
| `add_is_0 [iff]`, `src/HOL/Nat.thy:303` | `arithmetic.ADD_EQ_0`: `|- !m n. m+n=0 <=> m=0 /\ n=0`. | `iff`. |
| `le0 [iff]`, `:398` | `arithmetic.ZERO_LESS_EQ`: `|- !n. 0 <= n`. | `iff` proposition. |
| `Suc_le_mono [iff]`, `:409` | `arithmetic.LESS_EQ_MONO`: `|- !m n. SUC m <= SUC n <=> m <= n`. | `iff`. |
| `le_0_eq [iff]`, `:415` | `arithmetic.LESS_EQ_0`: `|- !n. n <= 0 <=> n=0`. | `iff`. |
| `not_less0 [iff]`, `:419` | `prim_rec.NOT_LESS_0`: `|- !n. ~(n<0)`. | `iff` proposition. |
| `Suc_less_eq [iff]`, `:427` | `arithmetic.LESS_MONO_EQ`: `|- !m n. SUC m < SUC n <=> m<n`. | `iff`. |
| `lessI [iff]`, `:502` | `prim_rec.LESS_SUC_REFL`: `|- !n. n<SUC n`. | `iff` proposition. |
| `zero_less_Suc [iff]`, `:505` | `prim_rec.LESS_0`: `|- !n. 0<SUC n`. | `iff` proposition. |
| `less_Suc0`, `less_one` `[iff]`, `:534,537` | Prove locally `|- !n. n<1 <=> n=0`, from `prim_rec.LESS_THM` and `NOT_LESS_0`; `1` is `SUC 0`. | One `iff`; both Isabelle declarations translate to the same HOL4 theorem. |
| `neq0_conv [iff]`, `:703` | `arithmetic.NOT_ZERO` (also `NOT_ZERO_LT_ZERO`): `|- !n. n<>0 <=> 0<n`. | `iff`. |
| `not_gr0 [iff]`, `:715` | `arithmetic.NOT_LT_ZERO_EQ_ZERO`: `|- !n. ~(0<n) <=> n=0`. | `iff`. |
| `add_gr_0 [iff]`, `:769` | `arithmetic.ZERO_LESS_ADD`: `|- !m n. 0<m+n <=> 0<m \/ 0<n`. | `iff`. |
| `not_add_less1`, `not_add_less2` `[iff]`, `:1196,1200` | Prove local propositions `|- !i j. ~(i+j<i)` and `|- !i j. ~(j+i<i)` from `arithmetic.LESS_EQ_ADD`, `ADD_COMM`, and `NOT_LESS`. | `iff` propositions; low priority because the arithmetic solver already closes them. |
| `dvd_1_left [iff]`, `:2510` | `divides.ONE_DIVIDES_ALL`: exact proposition `|- !n. 1 divides n` (the `divides` theory is later than bare arithmetic). | `iff` proposition only if the seed's parent ancestry intentionally includes `divides`; otherwise record and omit. |
| `order_refl [iff]`, `src/HOL/Orderings.thy:208` | For wave-1 num, `arithmetic.LESS_EQ_REFL`: `|- !n. n<=n`.  HOL4 has no typeclass-generic order theorem. | `iff` proposition in `arithmeticAutoSeed`; document num specialization. |
| `less_irrefl [iff]`, `Orderings.thy:228` | For num, `prim_rec.LESS_REFL`: `|- !n. ~(n<n)`. | `iff` proposition in `arithmeticAutoSeed`; document num specialization. |

No vendored wave-1 guide file contains a direct Isabelle `[arith]` or
`[arith_split]` declaration.  Consequently the faithful wave-1 inventory
contains **no ordinary `[arith]` fact** and must not invent one merely to make
the table non-empty.  The facts above are `[iff]` declarations; arithmetic
decision procedures already know the num order laws internally.

### 9.2 D69 num `algebra_simps` collection

These are collection declarations, not `[arith]` context facts.  The
applicable `Groups.thy` corpus for natural numbers is:

| Isabelle declaration and line | Exact HOL4 analogue or local statement | Classification / action |
|---|---|---|
| `add.assoc`, `src/HOL/Groups.thy:221` | `arithmetic.ADD_ASSOC`: `|- !a b c. a+(b+c)=(a+b)+c` (reverse orientation of Isabelle's displayed axiom). | `collection`; include in num algebra and split-algebra fragments. |
| `add.commute`, `add.left_commute`, `:234-235` | `arithmetic.ADD_COMM`: `|- !a b. a+b=b+a`; prove local left-commute `|- !a b c. a+(b+c)=b+(a+c)` from `ADD_ASSOC`/`ADD_COMM` (no stored arithmetic theorem has this exact name). | `collection`. |
| `mult.assoc`, `:252` | `arithmetic.MULT_ASSOC`: `|- !a b c. a*(b*c)=(a*b)*c`. | `collection`. |
| `mult.commute`, `mult.left_commute`, `:265-266` | `arithmetic.MULT_COMM`: `|- !a b. a*b=b*a`; `arithmetic.MULT_COMM_ASSOC`: `|- !a b c. a*(b*c)=b*(a*c)` is the exact left-commute shape. | `collection`. |
| `diff_diff_add`, `:341` | `arithmetic.SUB_RIGHT_SUB`: `|- !a b c. a-b-c = a-(b+c)`. | `collection`; exact. |

The later `Groups.thy` collection facts at `:563-578`, `:612`, and
`:939-960` assume an additive group/order and are false or unavailable for
truncated natural subtraction.  They belong to the int/real wave-2 parts,
not the num collection.

## 10. Concrete wave-1 seed cut

The theorem-mining result supports this implementation cut:

1. Bool: keep the Phase-0 rules; add the local P-form conditional `split`;
   add definite-description and unique-reflexivity facts only after a
   duplicate/benchmark check.
2. Pair: seed the general `UNCURRY` intro/elim family and `CURRY_DEF` as an
   iff; image rules are second priority.  Record dependent Sigma as absent.
3. Sum: no declarations; all active upstream rules concern the absent
   set-coproduct constant.
4. Option: two local NONE/SOME iff facts plus the stored `OPTION_MAP` iff
   theorems.
5. List: core equality iffs, `LIST_REL` constructors/reverse,
   `EVERY_APPEND`, and `EVERY_MEM`; no remdups/listrel1 substitutions.
6. Pred-set: use membership/definition iffs (`SUBSET`, `POW`, complement,
   inter/union/diff/insert/singleton/image/preimage/psubset), plus
   `SUBSET_ANTISYM`; add finite union/powerset/count facts.  Use predicate
   relation iffs for empty/universal/inter/union/composition/converse/domain/
   range, respecting composition order.
7. Arithmetic: seed the exact nat iff corpus and the seven num
   `algebra_simps` facts; add no invented `[arith]` facts.

Before scripts land, every candidate marked safe above still needs the D65
obligation check, and every stored conjunction selected as `[iff]` needs a
small importer experiment: if the attribute does not split conjunctions,
save named conjuncts locally rather than declaring a malformed aggregate.
