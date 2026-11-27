# Phase D queue after root causes 2 and 3

Closed so far: the membership crossing (root cause 2, thirteen goals)
and the depth-first ancestor guard (root cause 3, which the crossing
exposed).  The remaining shortfall classes, by size, with what each
record's note claims and what has to be checked before opening it.

| goals | class | family | note's claim |
|---|---|---|---|
| 19 | list relation lifting | list | LIST_REL, LLEX, SHORTLEX carry no claset rules |
| 17 | simplification and search reports no proof | list/map | the method terminates and says no proof |
| 16 | SORTED against sorted_wrt | list | adjacent versus all-pairs; not the same predicate |
| 14 | interval membership | list | membership in a GENLIST is not reduced to a bound |
| 13 | Sigma and Times rule forms | product | no intro/elim rules for Sigma and cross products |
| 12 | predicate and set representation | list/map/product | `(\x. F)` is not EMPTY, `(\x. t x)` is not `t`, `x IN P` is not `P x` |
| 11 | blast search reports no proof | list | BLAST_TAC terminates and says no proof |

Ranking for the next root cause:

  1. **list relation lifting** (19).  A seeds gap, and `seeds/` is in
     Phase D's scope.  Two corrections to the record's note, both
     checked: LIST_REL is *not* undeclared -- `listAutoSeedScript`
     exports `LIST_REL_NIL`, `LIST_REL_CONS1/2` and
     `LIST_REL_REVERSE_AUTO` as `[iff]` -- and the goals are not about
     LLEX and SHORTLEX as such: they are stated over the source
     constant `source_lenlex`, which the translation carries to HOL4's
     `SHORTLEX`.  Probe: `list_L7300_Nil_lenlex_iff1` under AUTO leaves

         xs <> [] |- SHORTLEX relation' [] xs

     and `listTheory` already has `SHORTLEX_THM[simp]`,
     `SHORTLEX_NIL2[simp]`, `SHORTLEX_LENGTH_LE`, `SHORTLEX_transitive`
     and the rest.  So the missing step is not a SHORTLEX rule but the
     case split the simp form needs: from `xs <> []` conclude
     `?y ys. xs = y::ys` (Isabelle's `neq_Nil_conv`).  Confirm that on
     the other eighteen before opening the class.
  2. **Sigma and Times rule forms** (13).  Same shape -- a seeds gap --
     and D-D1 guessed it was the blast set rule class; the crossing
     landing without moving any of these settles that it is not.
  3. **interval membership** (14).  Needs `x IN GENLIST f n` reduced to
     an arithmetic bound; that is a normalisation, not a rule set, so
     it is an engine change rather than a seed.

Not next: *predicate and set representation* (12) names three
obstacles and the crossing removed one of them without closing any of
the twelve, so its note needs re-checking against the current
measurement before the class is opened -- the remaining two are
`(\x. F)` against EMPTY and eta against a set former.  The two
*reports no proof* classes (17 and 11) are not one cause; each goal
has to be attributed before any of them counts as a root cause.
*SORTED against sorted_wrt* is a translation limit, not an engine gap:
the two predicates coincide only for transitive relations.

## Observed while measuring D-3 (2026-08-28), not yet diagnosed

- `set_L598_UNIV_I` prints, on every sweep, `simpLib.process_tags:
  Ignoring Excl that matched nothing:
  pred_setAutoSeed$IN_UNIV_AUTO.__clasimp_iff_intro`.  A derived
  exclusion names a rule form that is not in the simpset under that
  name, so the exclusion silently does nothing.  The goal solves either
  way, so this is a correctness question about the exclusion machinery
  rather than a shortfall.  Pre-dates D-3 (present in fc10, fc11 and
  the ETA-ablated fc12 alike).

## Candidate root cause: the predicate encoding drops set extensionality

Isabelle's `'a set` is a type whose equality is extensional, and
`set_eqI`/`Collect_cong` are ambient there.  The translation writes a
set as a predicate, so those become function extensionality, which no
`src/auto` simpset carries.  Measured (2026-08-28) by installing
`boolTheory.FUN_EQ_THM` ambiently and re-running every corpus goal that
contains a function-typed equation -- 354 of them, before and after:

- **+20**, of which ten are the `predicate and set representation`
  shortfall class itself (`set_L563_empty_def`, `set_L595_UNIV_def`,
  `set_L687_Int_def`, `set_L714_Un_def`, `map_L578_dom_empty`,
  `map_L786_graph_empty`, `option_L288_these_empty`,
  `product_type_L469_cond_case_prod_eta`,
  `product_type_L797_curry_case_prod`,
  `product_type_L1184_sing_Times_sing`), plus `set_L76_Collect_cong`,
  `set_L1874_empty_bind`, `map_L372_map_add_upds`,
  `map_L565_dom_eq_empty_conv`, `list_L5191_rotate0`,
  `list_L5197_rotate_add`, `list_L7861_listrel1_converse` and the three
  `product_type_L1364/1367/1370_disjnt_*`.
- **-9**, all congruence or set-equality goals whose shape the
  expansion destroys: `set_L456_ball_cong`, `set_L466_bex_cong`,
  `set_L535_equalityD1`, `set_L538_equalityD2`, `set_L548_equalityE`,
  `set_L554_eqset_imp_iff`, `product_type_L1168_fst_image_Sigma`,
  `product_type_L1171_snd_image_Sigma`, `list_L8619_compl_coset`.

Probe budget was 20s against the corpus default, so the four rows that
move out of `timeout` are the soft ones; the solved/failed rows are
not.  Isabelle does not declare `fun_eq_iff` simp, so this is a case
for the owner's narrow allowance -- a rule recovering what Isabelle's
definition supplies for free -- and is an architectural decision, not
a silent one.  It also subsumes the one regression D-3 records,
`set_L76_Collect_cong`.

## Root cause 4: the conditional congruence (2026-08-30)

`list_L3506_hd_upt` is a two-line goal whose recipe is
`simp[source_upt_rec, <ambient>]`, and it does not return in 25s.
Measured, in this order:

- no single `listAutoSeed` rewrite is responsible, and dropping all
  seven interval/zip/length seeds together still times out (`upt1`);
- neither the ~100 ambient `source_*_def` rewrites, nor `cond_depth`,
  nor the `linarith` unsafe solver is responsible: plain
  `srw_ss()` with `source_upt_rec` as the only rewrite times out just
  the same (`upt2`, six variants, all 25s).

What is responsible is the conditional congruence.  `source_upt_rec` is

    GENLIST (\i. s + i) (e - s) =
      if s < e then s :: GENLIST (\i. SUC s + i) (e - SUC s) else []

whose right-hand side contains an instance of its own left-hand side,
inside the then-branch.  HOL4's `COND_CONG` is Isabelle's `if_cong`:
the simplifier descends into each branch with the condition assumed.
The then-branch is therefore entered under exactly the condition that
licenses the next unfolding, and the rewriting never stops.  Isabelle's
default is `if_weak_cong` -- the condition is simplified, the branches
are not -- with `if_split` as a default split rule to recover the
branch reasoning.  That is why the same rule is usable there.

Replacing `COND_CONG` by the weak form in a derived `clasimp_ss`
(`upt3`, same budget, same recipes):

| goal | strong | weak |
|---|---|---|
| `list_L3506_hd_upt` | over budget (25s) | closed, 0.001s |
| `list_L3485_upt_conv_Cons` | over budget (25s) | closed, 0.001s |
| `list_L3635_upto_empty` | over budget (25s) | closed, 0.001s |
| `list_L3509_tl_upt` | over budget (25s) | residual 1, 0.021s |

Fixed in `clasimpLib.weaken_cond_congruence`, applied by both
`derive_clasimp_ss` (whose `split_ss` supplies the branch reasoning)
and `derive_aesop_ss` (which leaves that reasoning to the search
already).  Regression: `clasimp/selftest.sml`, "a conditional recursion
unfolds once, not forever", on an assumed recursive equation over free
variables -- no benchmark goal, no library theorem.  Ablated: with
`weaken_cond_congruence` removed from `derive_clasimp_ss` the check
fails on its 30s budget and the suite stops there; restored, 85 OK and
no failures.

This is the queued architectural question (a).  The change is
implemented and measured but not the owner's decision yet: it is put to
them with the corpus numbers, since what it costs -- branch reasoning
that now waits for a case split -- is only visible there.

### Corpus effect (level 2, per family, against HEAD's registered records)

`classical`, `sets`, `linarith`, `presburger` and `algebra` all exit 0,
so each matches its records exactly and the congruence moved nothing in
them.  `listmap` drifts, and its drift message is the measurement:

    + list_L3485_upt_conv_Cons   + list_L3506_hd_upt
    + list_L3635_upto_empty      + list_L3638_upto_single
    + list_L3641_upto_Nil
    - map_L420_restrict_map_empty

**+5 / -1.**  (An earlier reading of +10/-2 compared against a run made
before HEAD; five of those "gains" and the one "loss" were commits
`5905a3dda` and `85b049dec`, not this change.  The records are the
baseline, not the previous log.)

The single loss is understood.  `map_L420_restrict_map_empty` leaves

    (\k. if k IN D then (\x. NONE) k else NONE) = (\x. NONE)

-- an uncontracted beta-redex in the then-branch.  Under the strong
congruence the traversal entered the branch and contracted it, which
exposed `if c then NONE else NONE` for COND_ID.  Isabelle never meets
the redex at all: it beta-normalises the instance of a rewrite's
right-hand side, so its terms are beta-normal whatever the congruence
does.  Recovering that in HOL4 means beta-normalising rewrite
instantiation, which is `src/simp` and changes pre-existing behaviour;
a beta-normalising pre-pass over the goal would close this one goal
without closing the general case, so it is not the fix.  Recorded as a
shortfall with that cause instead.

## Citation audit: facts the name table left unrepresented (2026-08-31)

31 corpus goals run a method naming a fact `benchNames` resolved to
`Unrepresented`, so the measured tactic was denied a fact the source
proof had.  No shortfall carried that as its cause and the report was
silent about it, although `benchNames.sig` promises the measurement
"reports it as translation-limited rather than pretending otherwise".

Owner decision: prove the translatable ones, report the rest.

Four were not gaps at all but wrong verdicts, checked against the
Isabelle2025-2 sources at `~/.local/opt/Isabelle2025-2`:
`sorted_wrt01`, `sorted_distinct_set_unique`,
`sorted_map_same[of "\<lambda>x. x"]` and `strict_sorted_equal` each
already had a translation lemma.

Twelve new lemmas in `parityTranslationScript.sml` render eleven more
citations: `source_sorted_wrt_{drop,append,map,mono_rel,
iff_nth_Suc_transp}`, `source_sorted_iff_nth_mono`,
`source_sorted_map_remove1`, `source_set_nths`,
`source_rotate_{nil,drop_take_bounded,drop_take}`,
`source_nth_rotate`, and the two instances
`source_sorted_wrt_mono_rel_up{t,to}` that
`sorted_wrt_mono_rel[OF _ sorted_wrt_upt/upto]` names.

Eighteen citations stay unrepresented.  They fall into groups HOL4
states differently rather than incidentally: Isabelle's bit-operation
class (`bit_simps`, `bit_take_bit_iff`, `bit_iff_odd_drop_bit`,
`drop_bit_eq_div`, `drop_bit_of_nat`, `possible_bit_def`), its `asym`
predicate (`asym_lex`, `asym_less_than`, `asym_inv_image`), the
`lists` inductive set (`lists_accD`, `lists_accI[THEN ...]`),
transfer's `rel_set_def`, the Set_Interval facts
(`greaterThanLessThan_eq`, `lessThan_Suc_atMost`), and four singletons
(`idem_if_sorted_distinct`, `nth_transpose`, `ran_distinct`,
`fold_insort_key.remove`).  `parityLib.unrepresented_section` names
every goal measured without one, beside the existing withheld-citation
section.

Note for the sorted family: HOL4 splits Isabelle's one `sorted`
predicate in two -- `source_sorted le` is `SORTED` (adjacent) and
`source_sorted_wrt` is all-pairs, equal only for a transitive
relation.  A `sorted_wrt_*` fact is therefore rendered on
`source_sorted_wrt`, which is faithful but does not reach a goal
stated with `source_sorted` without the bridge the method never
names.  That is the `sorted_against_sorted_wrt` shortfall class, and
it is the same root cause as Isabelle's `sorted = sorted_wrt (\<le>)`
being definitional there and a theorem here.

## Root causes found while re-reading the listmap residuals (2026-08-31)

- **`EL_MEM` is declared to no simpset.**  Isabelle has
  `nth_mem [simp]: n < length xs ==> xs!n : set xs` (List.thy:1907).
  HOL4 states `listTheory.EL_MEM` and `src/auto/seeds` declares it
  nowhere.  The residual of `list_L5385_set_nths_subset`,
  `list_L5388_notin_set_nthsI` and `list_L5391_in_set_nthsD` is exactly
  `index < LENGTH xs |- MEM (EL index xs) xs`.  `list_L1956_nth_mem` is
  itself a corpus goal, so A1 withholds the rule from that one goal --
  the same shape as `SHORTLEX_LENGTH_LE`.  Next engine root cause;
  needs a failing-first test in `seeds/selftest.sml` and an ablation.

- **`source_nths` is primitive-recursive where Isabelle's is not.**
  Isabelle's `nths_def` is `map fst (filter (%p. snd p : A)
  (zip xs [0..<size xs]))` -- non-recursive, so `nths xs {} = []` and
  `length (nths xs A) = card {...}` fall out of the cited definition by
  rewriting.  The translation defines `source_nths` by recursion on the
  list, so the cited definition does not unfold under a list variable:
  the residuals of `list_L5334_nths_empty` and `list_L5344_length_nths`
  still name `source_nths`.  Changing the definition changes the
  ambient set for every goal, so it is an owner decision.

## Citation audit, tranche 2 (2026-08-31)

Added `source_nth_transpose`, `source_ran_distinct` and
`source_lessThan_Suc_atMost`; `nth_transpose`, `ran_distinct` and
`lessThan_Suc_atMost` now resolve in `benchNames`.  Fifteen citations
stay `unrepresented`.  `source_sorted_wrt_mono_rel_upt` was restated
with `$+ start`: the lambda spelling never matched the eta-contracted
goal of `list_L6208_sorted_upt` (probe: lambda form REMAIN, section
form PROVED).

## Owner decision D-D3 (2026-08-31): source_sorted is source_sorted_wrt

Asked with the residues of `list_L6034/6038/6042/6049/6061/6104` as
evidence (the whole goal comes back untouched while the recipe holds a
`source_sorted_wrt` lemma).  Answer: **define `source_sorted le xs =
source_sorted_wrt le xs`**, matching Isabelle's `sorted = sorted_wrt
(<=)`.  Cited `sorted_wrt` facts then apply by unfolding, with no
bridge.

Implementation notes: `source_sorted_wrt_bridge` (`transitive R ==>
(source_sorted_wrt R xs <=> SORTED R xs)`) is the way back to HOL4's
SORTED library facts, and the `WeakLinearOrder le` premise the corpus
goals carry supplies its transitivity.  Every theorem currently proved
by unfolding `source_sorted_def` to SORTED has to be re-proved through
it.  The definitional equation is ambient for every goal, so the whole
corpus must be re-measured after the change.

- **Numerals do not meet SUC-shaped cited facts.**  `list_L5964_sorted_wrt01`
  is `LENGTH xs <= 1 ==> source_sorted_wrt P xs` by
  `auto simp: le_Suc_eq length_Suc_conv`.  Probe: with the bound written
  `SUC 0` both cited facts fire and leave `(?h. xs = [h]) \/ xs = []`;
  with the numeral `1` neither fires and the goal is untouched.
  Isabelle's numeral/Suc simprocs cross that gap for free.  A HOL4
  counterpart would be a recipe-compiler step supplying the numeral
  form of a SUC-shaped citation (`numLib.SUC_RULE` and its inverse) --
  general, not recognition, but it changes what every recipe supplies,
  so it is an owner decision.  Reclassified out of
  `sorted_against_sorted_wrt` into `numeral against Suc`.

## Corpus transcription defect: set_L1982_disjnt_sym (2026-08-31)

Audited the `characterisation is the goal` members of
`benchSetShortfalls.sml` against the local Isabelle2025-2 `Set.thy`.
Lines run a constant 3-6 ahead of the corpus pin, and every method
matches verbatim -- `set_L1091`, `set_L928`, `set_L1125`, `set_L1607`,
`set_L994` -- except `set_L1982_disjnt_sym`, where the source is
`using disjnt_iff by blast` and the corpus recorded only `by blast`.
`blast` alone cannot unfold `disjnt`, so `by blast` could not have been
the proof at any revision; the `using` was dropped in transcription.
Corrected in `benchSetCorpus.sml`; `disjnt_iff` already resolves to
`pred_set$IN_DISJOINT`, and `set_L1979_disjnt_iff` is itself a corpus
goal, so A1 withholds it there and nowhere else.  The sets family needs
re-measuring after this.

## Owner decision D-D4 (2026-08-31): re-transcribe all 93 method divergences

Audit `method_audit2.txt`: 936 corpus rows -> 920 named in `src/HOL/*`
-> 851 located in Isabelle2025-2 -> **93 differences**, every one a
loss.  47 of the 93 are currently-registered shortfalls.  Decision:
re-transcribe all 93 against 2025-2, including the ones that will not
help HOL4; statements stay pinned at `f7e02b7e`, methods are noted as
re-verified against 2025-2.  Justification for treating 2025-2 as
authoritative for methods: every divergence is a dropped
`using`/`unfolding` prefix and the `by (...)` body is never different,
which is a transcription-tool signature, not version drift.

18 of the 93 need no change:
  * `using assms` / `using that` (15) -- the goal's own premises,
    already modelled as `context`.
  * `map_L568`, `map_L699` trailing Isar comments; `set_L493`
    `\<comment>`; `list_L2806/2810` `identity` for `\<lambda>x. x`;
    `option_L59` ASCII lambda -- faithful renderings.

Transcription conventions applied to the other 75 (`method_fix.tsv`):
  * `using assms` / `using that` dropped (context).
  * an attribute that only instantiates is dropped, the general name
    kept (`foldr_fold[of _ remove1]`, `inj_on_apfst[of f UNIV]`,
    `dom_map_option [of ...]`, `nth_sorted_..._greaterThanLessThan
    [of ...]`), per benchNames.sig.
  * `[OF <Isar premise name>]` is premise-discharge by context, so the
    bracket is dropped and the general name kept
    (`list_L6487`: `filter_equals_takeWhile_sorted_rev`,
    `nth_transpose`, `nth_map`).
  * an attribute that changes the theorem stays part of the key
    (`append_same_eq [of _ _ "[]"]`,
    `arg_cong2[where f=nths, OF refl]`,
    `partition_filter1/2[symmetric]`,
    `listrel_refl_on[of UNIV, OF refl_rtrancl]`).

### Newly named facts: 49 need a benchNames entry

Resolved to a HOL4 library theorem (statements checked by probe):
  Int_def -> pred_set INTER_DEF; insert_def -> pred_set INSERT_DEF;
  bij_betw_def -> pred_set BIJ_DEF; nth_map -> list EL_MAP;
  le0 -> arithmetic ZERO_LESS_EQ; list_all2_Cons1/2 -> list
  LIST_REL_CONS1/2; append_same_eq -> list APPEND_11;
  split_option_all -> option FORALL_OPTION; set_take_subset -> list
  LIST_TO_SET_TAKE; dropWhile_eq_Nil_conv -> list dropWhile_eq_nil.

Resolved to an existing translation theorem:
  distinct_adj_conv_nth, distinct_adj_mapD, distinct_adj_mapI,
  foldr_fold, hd_def, last_def, refl_on_def, remove1_commute,
  removeAll_commute, upto_rec1, upto_split1,
  sorted_list_of_set_lessThan_Suc ->
  source_sorted_list_of_set_less_than_suc.

Inlined by the translation (confirmed in the goal text):
  Sigma_def, graph_def.

Native: arg_cong2, list.distinct(1).

No counterpart yet -- translatable ones get a translation theorem,
the rest are `unrepresented` (standing owner decision "prove the
translatable ones, report the rest"):
  Pow_top, append_eq_appendI, atLeastLessThan_iff, dom_map_option,
  dropWhile_eq_Cons_conv, drop_eq_nths,
  filter_equals_takeWhile_sorted_rev, finite_dom_map_of,
  graph_eq_to_snd_dom, inj_on_apfst, inj_on_apsnd, lessThan_atLeast0,
  map_add_comm, nth_sorted_list_of_set_greaterThanLessThan, nths_nths,
  partition_filter1, partition_filter2, sorted_list_of_set_range,
  upt_Suc_append.
  inv_image_def, lex_prod_def: `source_lenlex` is defined directly as
  `list$SHORTLEX`, so Isabelle's definitional route through
  `inv_image`/`lex_prod` has no counterpart -> unrepresented.
  list.pred_transfer -> unrepresented.

### D-D4 implementation notes (2026-08-31)

Grammar gaps the verbatim transcription exposed in `benchRecipe`, all
fixed with failing-first tests in `benchmarks/selftest.sml`:
  * Isabelle's `+` repetition combinator -- `method` gains `repeated`,
    `benchLib.method_recipe` gains `Repeat`, compiled as
    `THEN (step, REPEAT step)` (one or more, as `+` means).
  * a method that takes its facts unkeyed (`metis A B`) -- new
    `benchRecipe.Facts` modifier, resolved through `benchLib.FactAdd`.
  * an indexed fact name (`list.distinct(1)`) -- only digits read as an
    index, so `by(auto ...)` still opens a method.

`simp flip: X` keys the name as `X[symmetric]`, so the name table entry
is the flipped spelling (`atLeastLessThan_iff[symmetric]`).

Level-1 result of the re-transcription: `set_L690_Int_iff` and
`set_L717_Un_iff` now solve, from `unfolding Int_def` / `unfolding
Un_def`.  Records removed.  `set_L769_insert_iff` keeps its
"excluded characterisation" record for now, but that note has to be
re-checked against the level-2 residual: with `unfolding insert_def`
the goal is handed `pred_set$INSERT_DEF`, which is not the goal, so
A1 no longer withholds anything and the recorded reason may be stale.

### D-D4 follow-up: `unrepresented` entries that can be upgraded

Committed as `unrepresented` (honest and conservative), but each has a
route.  One at a time, each with the probe that proves the lemma:

  * `atLeastLessThan_iff[symmetric]` -- already proved, as the third
    conjunct of `source_bounded_interval_membership`.  Resolving the
    citation to the whole conjunction would hand the goal
    `atLeastAtMost_iff` and `greaterThanAtMost_iff` as well, which the
    method does not name, so this needs either a `conjunct n`
    combinator beside the existing `first_case`, or a dedicated
    theorem.  The combinator is the general fix.
  * `partition_filter1[symmetric]`, `partition_filter2[symmetric]` --
    the translation inlines `partition` as the pair of `FILTER`s, so
    the projection identity is definitional in the goal.  These are
    `inlined`, not `unrepresented`; re-check once list_L1838's level-2
    residual is in.
  * `lessThan_atLeast0` -- `source_lessThan ($<) n` is already
    `count n` by `source_less_than_count`; the `atLeastLessThan` side
    needs one more step.
  * needing a new translation lemma: `Pow_top`, `append_eq_appendI`,
    `dom_map_option`, `dropWhile_eq_Cons_conv`, `drop_eq_nths`,
    `filter_equals_takeWhile_sorted_rev`, `finite_dom_map_of`,
    `graph_eq_to_snd_dom`, `inj_on_apfst`, `inj_on_apsnd`,
    `map_add_comm`, `nth_sorted_list_of_set_greaterThanLessThan`,
    `nths_nths`, `sorted_list_of_set_range`, `upt_Suc_append`.
  * genuinely unrepresented: `inv_image_def`, `lex_prod_def` (the
    translation defines `source_lenlex` as `SHORTLEX` directly) and
    `list.pred_transfer` (the transfer package has no counterpart).

### Stale over-budget labels found by the re-measurement (2026-08-31)

Five independent level-2 listmap runs (fam10, fam11, fam12, f1, f2)
agree exactly, so these are not the known budget flakiness:
  * `list_L7861_listrel1_converse` and `list_L9013_list_all_transfer`
    time out in all five, yet were recorded as "the tableau search
    exhausts its depths without a reconstructible proof".  A
    pre-existing stale note: a search that never returns has not been
    shown to exhaust anything.
  * `list_L8044_listrel1_subset_listrel` failed in fam10/11/12 and
    times out in f1/f2.  Caused by this change: its re-transcribed
    method adds `set_zip refl_on_def`, which enlarges the search past
    the budget.
All three are added to `over_budget`, which appends the correct
qualifier to their notes.

### Root cause: EL_MEM is declared to no simpset (2026-08-31)

Isabelle has `nth_mem [simp]` (List.thy:1956 @ f7e02b7e); HOL4 states
`listTheory.EL_MEM` and declares it nowhere.  It is the *entire*
residual of `list_L5385_set_nths_subset`,
`list_L5388_notin_set_nthsI` and `list_L5391_in_set_nthsD`: after
`set_nths` reduces the comprehension each is left with exactly
`index < LENGTH xs |- MEM (EL index xs) xs`.

Fixed by `export_at "simp" ("EL_MEM_AUTO", listTheory.EL_MEM)` in
`listAutoSeedScript.sml`.  Test in `seeds/selftest.sml` uses four
non-corpus consequences (append, reverse, cons, subset), each residual
before and solved after; ablation verified -- commenting the export out
turns the test red, restoring it turns it green.

`list_L1956_nth_mem` is a corpus goal, so the seed states a goal; the
A1 detector over the ambient context is what withholds it, and its
level-1 pins pass.

### D-D3 implementation inventory (2026-08-31)

`source_sorted le xs = source_sorted_wrt le xs` touches 46 lines in 28
theorems of `parityTranslationScript.sml`:

  source_sorted_bridge, source_sorted_map_bridge,
  source_sorted_length01, source_sorted_front,
  source_sorted_dropwhile, source_sorted_front_transitive,
  source_sorted_dropwhile_general, source_sorted_iff_nth_mono,
  source_sorted_same, source_strict_sorted_iff,
  source_strict_sorted_equal_unique,
  source_sorted_all_distinct_unique, source_sorted_insort_identity,
  source_sorted_sort_key, source_sort_key_id_if_sorted,
  source_sorted_transpose, source_sorted_reverse_lengths_mono,
  source_sorted_list_of_set_unique,
  source_sorted_list_of_set_nonempty,
  source_map_sorted_distinct_set_unique, source_sorted_map_remove1,
  source_sorted_remove1, source_sorted_remove1_transitive,
  source_sorted_indexed_from, source_sorted_num_upto,
  source_sorted_list_of_count,
  source_sorted_list_of_set_greater_than_at_most.

`source_sorted_wrt_def` has to move above `source_sorted_def`, and
`source_sorted_bridge` gains a transitivity premise, so every consumer
that reached `SORTED` through it has to discharge one.  Theorems with
no order premise in scope are the ones to look at first: for a
non-transitive relation the all-pairs reading is strictly stronger, so
such a statement may need a premise rather than a new proof.

`source_strict_sorted` is the same identification in Isabelle
(`strict_sorted = sorted_wrt (<)`) and has the same defect; it is a
separate step so the two can be measured apart.

### D-D7 (order axioms ambient) is falsified by measurement (2026-09-01)

Approved on the premise that it would let the ambient bridge discharge
its transitivity side condition and so close `list_L6029_sorted2`.
Measured corpus-wide it does neither:

  * `list_L6029_sorted2` still fails, and its residual got *worse*:
    with only the bridge ambient it was
    `source_sorted_wrt le tail |- le left item'` (the all-pairs
    hypothesis is right there); with the order axioms it is
    `SORTED le tail |- le left item'`, the adjacent form, from which
    the chain is no longer available.
  * `list_L6146_sorted_dropWhile` went from solved to failing, residual
    `SORTED le xs |- SORTED le (DROP n xs)` -- again the all-pairs form
    converted away.
  * `list_L6061_sorted_iff_nth_Suc` gained.

Net against D-D6 alone: +1/-1, and the goal it was justified by is
unfixed.  Cause: `source_sorted_wrt_bridge` reads left to right, so
making its side condition dischargeable everywhere rewrites
`source_sorted_wrt` into `SORTED` eagerly and discards the structure
D-D3 exists to keep.  Reverted; D-D6 (bridge ambient, side condition
undischarged where the relation is a variable) stands at +6/-1.

Worth trying next: the same correspondence oriented the other way
(`SORTED R xs <=> source_sorted_wrt R xs`), so that HOL4's
SORTED-stated ambient facts move *into* the all-pairs reading instead
of the goal moving out of it.  That is the direction Isabelle has, and
it may close `sorted2` and keep `sorted_dropWhile`.

### Phase D state at 2026-09-01

Corpus 811 -> 853 of 1070; registered shortfalls 259 -> 217.
`bin/build -t --seq=tools/sequences/upto-auto` green.

Root causes closed: corpus method fidelity (D-D4, +11), EL_MEM
undeclared (+3), source_nths defined by recursion (D-D5, +2),
source_sorted against sorted_wrt (D-D3/D-D6, +6/-1), fold across an
append undeclared (parity gain, corpus-neutral by A1).

Open, with evidence, in rough order of size:
  * `order premise left inert` (list_L6029_sorted2) -- needs the order
    axioms reachable as a *claset* chaining rule, not a rewrite; the
    rewrite form was measured and rejected (D-D7).
  * `over budget with no residual` (27) -- the budget, not a cause.
  * `simplification and search reports no proof` (15).
  * `instantiated fact citation` (11) -- the recipe compiler represents
    a citation but not its instantiation.
  * `Sigma and Times rule forms` (11), `indexing through list
    constructors` (12), `list relation lifting` (8),
    `characterisation is the goal` (8).
  * the D-D4 follow-up translations listed above.

### Next, after D-19 (2026-09-01)

  * `instantiated fact not applied` (list_L2806, list_L2810) -- the
    fact is present, in the goal's spelling, the goal is an instance,
    `excl = []`, and `by simp` does not close it.  Understand this
    before transcribing more instantiations: it may be a defect in how
    `insert_facts` interacts with `FULL_SIMP_TAC`.
  * transcribe the remaining instantiating terms: `nth_rotate[of n xs
    1]` (positional over Isabelle's `m, xs, n`, needs the Isar context
    read), `takeWhile_dropWhile_id[of P xs]` and
    `takeWhile_eq_Nil_iff[of P xs]` (both time out, so the gain is
    unknown), the `split_list_propE` family.
  * the D-D4 follow-up translations for the `unrepresented` citations.
  * `order premise left inert` -- the order axioms as a claset chaining
    rule, not the rewrite form D-D7 tried and lost with.

### sorted_list_of_set_range: partial, parked (2026-09-02)

Target: `source_sorted_list_of_set ($<=) (source_atLeastLessThan ($<=)
($<) m n) = GENLIST ($+ m) (n - m)`, the last unrendered citation of
`list_L6835`.

Route is `source_sorted_list_of_set_unique`, which after `irule` leaves
one conjunction of five.  Proved in probes:
  * `ALL_DISTINCT (GENLIST ($+ m) (n - m))` -- `ALL_DISTINCT_GENLIST`.
  * `FINITE (source_atLeastLessThan ($<=) ($<) m n)` -- `simp[GSYM
    set_interval]`.
  * `WeakLinearOrder ($<=)` -- `source_num_weak_linear_order`.
  * `set (GENLIST ($+ m) (n - m)) = source_atLeastLessThan ($<=) ($<)
    m n` -- extensionality plus `qexists_tac \`x - lower\``.

Not proved: `source_sorted ($<=) (GENLIST ($+ m) (n - m))`.  The
obvious route needs `source_sorted_wrt_upt` restated eta-contracted
(it is stated `(\left right. left <= right)` over `GENLIST (\offset.
start + offset)`, is uncited and unused, so restating it is free).  The
eta-contracted form proves by `simp[source_sorted_wrt_bridge,
SORTED_GENLIST_PLUS]`, but discharging the conjunct with it hangs --
under `simp`, under `PURE_REWRITE_TAC[source_sorted_def] >>
MATCH_ACCEPT_TAC`, and under `metis_tac`.  The same conjunct with the
*lambda-form* lemma returns a residual immediately, so the divergence
arrives with the eta-contracted lemma in scope.  Not diagnosed.

Nothing of this is in the tree; it is probe work only.

### Sigma class: SUPERSEDED, see the corrected entry below

### Sigma class: the classical layer does not reduce a pair projection

Evidence and a failed fix attempt are recorded in
`BUG_membership_behind_set_former.md`.  In short: the class note and
that bug file both said the remainder of the Sigma class is not an
engine gap; it is.  BLAST_TAC fails on the inlined-Sigma shape, proves
it with the projections reduced, and AUTO_TAC proves it either way.
Adding projection reduction to the four pterm normalisers does not fix
it, so the redex never reaches them; the reduction belongs at ingest,
where the goal is crossed into a pterm.  Up to 11 goals sit behind it.

**Corrected 2026-09-02 (second pass).**  Not blast-specific:
`FAST_TAC` fails on the probe goal too, and `AUTO_TAC` proves it only
because it is simp plus classical and the *simpset* carries
`pairTheory.FST`.  Four fixes refuted, including the decisive one --
extending `clasetNorm.reduction` leaves `FAST_TAC` still failing,
because goal-side terms never pass through it ("an instantiated rule is
reduced", per its own comment).  The fix belongs at goal entry to the
classical engine, which changes the engines' normal form corpus-wide
and is an owner decision.  Full chain in
`BUG_membership_behind_set_former.md`.

## D-33 take and drop against an append (next)

Isabelle's `take_append`, `drop_append`, `take_all` and `drop_all` are
all `[simp]` (List.thy:2215-2245 in Isabelle2025-2).  HOL4 states the
same four as `rich_list$TAKE_APPEND`, `DROP_APPEND`,
`TAKE_LENGTH_TOO_LONG` and `DROP_LENGTH_TOO_LONG` and declares none of
them to any simpset -- verified: `simp[]` does not close
`TAKE (LENGTH l1) (l1 ++ l2) = l1`.

Visible in `list_L2786_zip_append`, whose faithful `zip_append1`
rewrite leaves exactly `TAKE (LENGTH us) (us ++ vs)` and its DROP
counterpart standing.  The fix is a seed in `rich_listAutoSeed`
alongside `EL_LENGTH_APPEND_AUTO`, which is the same shape: simp in
Isabelle, declared nowhere in HOL4.  General rewrites, not a lemma for
one goal.

### D-33 implementation (edits in the tree, unmeasured)

`DROP_APPEND`, `TAKE_LENGTH_TOO_LONG` and `DROP_LENGTH_TOO_LONG` are
listTheory theorems and are seeded in `listAutoSeedScript.sml`;
`TAKE_APPEND` is rich_list's and is seeded beside
`EL_LENGTH_APPEND_AUTO`.  Each seed theory declares the theorems its
own source theory states, so loading one is enough for what it states.

Probe (`d33probe.log`, `SIMP_TAC (srw_ss())` under the benchmarks
heap) before any edit:

    take_bare NO / take_four YES
    drop_bare NO / drop_four YES
    zip_bare  NO / zip_four  YES

where `zip_*` is the exact residual `zip_append1` leaves on
`list_L2786_zip_append`.  So the four are both necessary and
sufficient for that goal, and none was already ambient.

Regression test: `src/auto/seeds/selftest.sml`, "take and drop reach
through an append", on two composed goals (`xs ++ (ys ++ zs)` cut at
`LENGTH xs`) that are neither corpus entries nor instances of any one
of the four rules.

Still to do: build seeds, run the seeds selftest, rebuild benchmarks,
re-measure all six families (new ambient simp rules are visible to
every goal, not just the one), ablate, regenerate PARITY.md.

## D-34 order solver (owner-settled 2026-09-03)

Decision: a real order-solver module in `src/auto/order/`, wired into
the clasimp stack the way `LINARITH_TAC` is, deciding goals about a
relation supplied as a premise (reflexive / transitive / antisymmetric
/ total).  Rejected: transitivity as an unsafe claset rule (a
heuristic where Isabelle has a procedure, and the classic source of
search blowup); rejected: recording it as a scope limit.

Root cause as recorded: the seeds already take a `WeakLinearOrder`
premise apart, so simplifier side conditions are discharged, but
nothing chains `le a b` and `le b c` into `le a c`.  Visible in
`list_L6029_sorted2`; plausibly `list_L6053_sorted_iff_nth_mono` and
`list_L415_strict_sorted_simps_2`, both filed under
`sortedness_beyond_the_bridge`.

## Circularity-guard correction (measured 2026-09-03)

`benchLib.statement_is_goal` compared a supplied rule taken apart
against the goal left whole, so two readings never matched: a rule
that is a goal carrying premises, and a rule that is one conjunct of a
conjunction (which the simpset splits into a rewrite that is the
goal).  Both sides are now taken apart, and a rule is read every way
the simpset reads one -- prefix off, premises accumulated, conjunction
split.

Cost: eight List/map goals, all recorded as
`a_reading_of_the_characterisation_is_the_goal`.  Seven are conjuncts
of `listTheory.EL`, `ZIP`, `LIST_REL_NIL`, `EVERY_DEF`, `EXISTS_DEF`
and the translation's own `source_measures_def` (which the cited
method unfolds); the eighth is `SHORTLEX_NIL2`.

Corpus: **874 -> 866 / 1070** by assigned tactic; ambient-set solved
827 -> 819; assigned-tactic limitations 196 -> 204.

Ablations: dropping the conjunction split fails only "A1 catches a
conjunct of a supplied theorem that is the goal"; leaving the goal
whole fails "A1 catches a supplied theorem that is a goal carrying
premises".  Markers grepped to zero and the tree restored.

## D-34 order solver: implemented, not yet wired

`src/auto/order/` builds and its eleven selftests pass:
`orderRulesScript` (12 lemmas), `orderData` (context discovery and
literal reading), `orderSolve` (weak-edge graph, transitivity chains,
antisymmetry against a distinction), `orderLib` (`ORDER_TAC`,
`ORDER_PROVE`, `ORDER_CONV`, `ORDER_REDUCER`, `ORDER_ss`,
`order_solver`).  Registered in `tools/sequences/upto-auto` and
`SRCRELNAMES`.  The clasimp wiring -- `ORDER_ss` into
`derive_clasimp_ss` and `order_solver` as a second unsafe solver -- is
held back until the guard correction is committed, so the two are
measured apart.

## D-34 order solver: measured 2026-09-04

Wired as `orderLib.ORDER_ss` into `derive_clasimp_ss`.  Six families at
level 2: only `listmap` drifted, and only by `list_L6029_sorted2`
becoming solved -- the witness D-D3 named.  Nothing was lost anywhere.
The `order premise left inert` class had that goal as its only member,
so the class is deleted rather than shrunk.

The first wiring added an unsafe solver (`order_solver`) alongside the
fragment, on the reading that Isabelle's `order_tac.ML` installs a
simproc and a solver both and that the two reach different work.  The
ablations refuted it.  Each of the two clasimp checks passed with
either mechanism alone, because a side condition is simplified with the
same simpset and the fragment's decision procedure is therefore asked
about it too.  The discriminating measurement is `list_L6029_sorted2`:

  * both wired                 -> solved
  * fragment only, no solver   -> solved
  * solver only, no fragment   -> failed
  * neither                    -> failed

So the solver decided nothing the fragment did not, and it is removed
from `orderLib` altogether rather than left exported and unconsumed.

Ablation of record: delete the `ORDER_ss` line from `derive_clasimp_ss`
and `AUTO_TAC chains a step in an order the goal supplies` fails.  Since
`die` aborts the run there, a second ablation additionally skips that
check, and `a conditional rewrite's order premise is discharged` fails
in its place -- both positions rest on the one fragment.  Markers
grepped to zero and the suite re-run green after each.

## D-35 the pair rule reaches every blast goal (2026-09-04)

`benchLib.blast_translation_args` handed `pairTheory.PAIR` to every
BLAST recipe.  It is not a claset tag, so `invocation_claset` files it
as a leftover fact and `INSERT_FACTS_TAC` puts it in the assumptions --
a universal the tableau instantiates afresh on every branch it opens.

Measured on `set_L1982_disjnt_sym`, `DISJOINT A B ==> DISJOINT B A`
with `IN_DISJOINT` supplied, whose blast residual is the goal itself:

    assumed + BLAST_TAC []                       closed in 0.032
    assumed + BLAST_TAC [PAIR]                   TIMED OUT at 20s
    assumed + BLAST_TAC [Intro SELECT_UNIQUE]    closed in 0.032
    assumed + BLAST_TAC [PAIR, Intro SELECT_UNIQUE]  TIMED OUT at 20s

Neither polymorphism nor the goal's size is behind it: the monomorphic
(`num`) reading times out too, and `p ==> p`, `!x. x = x` and a SUBSET
goal all close with PAIR supplied.  What the goal has that those lack is
a universal assumption of its own to interleave with.

The rule is support for the translation's spelling of a set of pairs --
a set former over FST and SND -- so a goal with no pair in it is given a
fact its source method does not name, against the corpus rule, and pays
for it.  Fix: supply it only when the goal mentions a pair type
(`type_mentions_pair` over every subterm's type).

Regression test: `src/auto/benchmarks/selftest.sml`, "the pair rule is
withheld from a goal with no pair in it", on a symmetry goal over an
`bench_apart` relation the goal itself characterises -- not a corpus
entry.  Ablation (restore the ungated list): that check times out at 5s
and passes at 0.28s with the gate.

Open: whether the rule is load-bearing at all.  Two pair goals that
looked like witnesses -- `!p. ?u v. p = (u,v)` and a rule about `(u,v)`
met by a pair variable -- close with PAIR withheld entirely.  So the
gate is measured against a no-PAIR variant on sets and List/map, the two
families where pairs occur, before it is kept.

### D-35 measured (2026-09-04)

Gated: six families at level 2, `set_L1982_disjnt_sym` newly solved
(0.109s, from a 30s timeout), nothing lost.  Sets 312 -> 313.

Withholding the rule from every goal instead was measured on sets and
List/map: it solves exactly what the gate solves, but four Sigma goals
-- `product_type_L1031_SigmaE`, `L1082_Times_subset_cancel2`,
`L1109_split_paired_Ball_Sigma`, `L1112_split_paired_Bex_Sigma` -- go
from a fast refusal to burning the whole budget.  So the rule is still
doing work on the goals that mention a pair, and the gate is kept
rather than the deletion.

## D-36 the blast singleton examples (2026-09-04)

`set_theory_L44`/`L48` are Paulson's own `singleton_example_1`/`_2` from
`~/.local/opt/Isabelle2025-2/src/HOL/ex/Set_Theory.thy`, both `by blast`,
and both time out for us even at a ten-fold budget.  Diagnosis, all
figures from `blastSearch.searchGoalWithStats` at fixed depth against
Isabelle2025-2's own `Blast.blast_tac` with `blast_stats`:

- Charging is faithful.  A first-order reduction of the goal --
  `(!x y. r x y ==> r y x ==> q x y) ==> (!x y. p x ==> p y ==> r x y)
  ==> ?z. !w. p w ==> q w z` -- needs **depth 13 in both engines**.
  Isabelle's `lim` arithmetic (blast.ML:975, 1114) and ours
  (`blastSearch.sml`, safe and unsafe `lim'`) agree, `instantiationPenalty`
  included.
- The gap is the cost of reaching that depth.  Isabelle deepens 0..13 in
  0.025s; we take ~110s.  On `singleton` itself Isabelle proves at depth
  4 having tried 721 branches (0.068s); we exhaust depth 4 after 3433
  branches (13.2s) and find the proof only at depth 6 (14.4s).  So we are
  ~40x slower per branch and explore ~5x more of them.
- Two contributors measured separately:
  1. **Premise rotation** (`5faeb6c36`) compounds.  Ablating the retry
     takes depth-12 exhaustion of the reduction from 7316 branches/68.7s
     to 149 branches/2.0s, and the proof is still found at depth 13.  On
     `singleton` it is only a 1.6x factor (3433 -> 2166 branches).
  2. **Rule conversion is repeated per acquisition.**  A Poly/ML time
     profile of the depth-4 `singleton` run: GC 25%, `copyRulesWith`
     `copy_term` 11.5%, and ~14% spread over `canonical_form_of`, the
     membership crossing's `REDEPTH_CONV`/`REWR_CONV`, `PART_MATCH`,
     `tymatch` and the HOL/type translation.  442,141 rule conversions in
     13.2s.  Isabelle's `fromRule` (blast.ML:503) is `Thm.prop_of` plus a
     term walk: no kernel inference at all.

### D-36 rotation measured and kept (2026-09-04)

Ablating the premise-rotation retry across all six families at level 2:
**six goals lost, none gained** -- `set_L796_insert_ident`,
`set_L869_doubleton_eq_iff`, `set_L872_Un_singleton_iff`,
`set_L875_singleton_Un_iff`, `set_L1604_Pow_singleton_iff` and
`list_L3925_set_update_distinct`; classical, linarith, presburger and
algebra unchanged.  So the search it costs is not what the corpus is
short of, and the retry stays exactly as it is.  The remaining
contributor -- the repeated rule conversion -- is the one to fix.

### D-36 conversion memo landed; the depth gap is not a rule form (2026-09-04)

The conversion memo (`4626c1473`) cut cold acquisition 6.9x and depth-4
`singleton` 2.4x (13.2s -> 5.5s), corpus unchanged at 868/1070.  It does
not close the two goals: post-memo, depth-5 *exhaustion* still exceeds
120s, so iterative deepening never reaches the depth-6 proof inside the
budget.  Speed alone cannot close them; the required depth has to come
down, or the depth-5 plateau has to shrink.

Three rule-form hypotheses were measured and three are dead:

- **`insertCI`.**  Isabelle's `insert_iff` is `[simp]` only; the
  classical half is `insertCI [intro!]`, `insertE [elim!]`.  Ours is
  `IN_INSERT` as `[iff]`, deriving `x = y \/ x IN s ==> x IN y INSERT s`.
  In a tableau the disjunctive goal is discharged by `disjCI`, a safe
  non-instantiating step that charges nothing, so the two forms cost the
  same depth.  Not the gap.
- **`subsetCE`.**  Isabelle keeps `A SUBSET B` an atom and uses
  `subsetCE [elim]` (unsafe).  Ours unfolds it with the `[iff]` dest into
  `!x. x IN s ==> x IN t` and then pays `allE` (unsafe) + `impCE` (safe).
  Removing the dest and installing `subsetCE` as an unsafe elim moves
  depth-4 `singleton` from 3433 to 3428 branches.  Not the gap.
- **`IN_UNIV` as a safe intro.**  This one is real, see below, but it
  only halves the search: 3433 -> 1799 branches at depth 4, still no
  proof before depth 6.

Our depth-6 proof has 48 steps of which 12 are charged: one `exCI`, one
instantiating safe `IN_UNIV`, and ten repetitions of `allE` (unsafe)
followed by `impCE` (safe).  Isabelle's proof of the same goal at limit 4
charges four.  So the residual gap is that our search instantiates
universal assumptions about twice as often, not that any single rule is
stated in the wrong form.

## D-37 IN_UNIV is declared safe; Isabelle declares it unsafe (2026-09-04)

`src/HOL/Set.thy:598-601` states `UNIV_I [simp]` and then, on its own
line, `declare UNIV_I [intro]` with the comment *"unsafe makes it less
likely to cause problems"*.  Our seed declared it through `export_iff`,
which makes the classical half **safe**: it fires on any `item IN ?set`
and settles `?set` on the universe before the branch's other goals are
looked at.  The search backtracks over it (`exhausted` rolls back an
instantiating safe rule and takes the next one), so this is not a
completeness defect -- it is a large amount of wasted search.

`pred_setTheory.IN_UNIV` is already `[simp]` in HOL4, so dropping the
`[iff]` and declaring `IN_UNIV_AUTO[intro]` reproduces Isabelle's pair of
declarations exactly, with no loss on the simp side.

Measured on the blast singleton examples: depth-4 exhaustion falls from
3433 to 1799 branches (13.2s -> 2.2s), `singleton2` from 2701 to 1628.

## D-38 the datatype split citations named theorems that are not split rules (2026-09-04)

`benchNames` resolved `list.split`, `list.splits`, `option.split`,
`option.split_asm`, `option.splits` and `prod.split` to HOL4's
`list_case_eq` / `option_case_eq` / `pair_case_eq`.  Those are equations
about a case term (`list_CASE x v f = v' <=> ...`), not split rules:
`splitLib.rule_parts` wants `!P. P (c a1 ... an) = ...` and rejects them
with *"Malformed split rule: P is not a variable"*.  `add_split_marker`
then drops the marker, so the `split:` element of every method citing
one never reached its goal -- the benchmark reported the goal as a
shortfall under a method it had not been given.

HOL4's actual counterpart of Isabelle's `t.split` is
`splitLib.type_split_of`, derived from TypeBase on demand and shaped
exactly like Isabelle's:

    |- !P. P (list_CASE x v f) <=>
           (x = [] ==> P v) /\ !h t. x = h::t ==> P (f h t)

but a derived rule is stored nowhere, and `split_thm_name` demanded a
database name, so `simpLib.Split (type_split_of ty)` was dropped too --
the natural fix was unreachable.  `split_thm_name` now falls back to the
split redex's head constant, which is the identity the looper wants: one
type's derivations answer to one name and no two types collide.  The
`src/simp` selftest's "unnamed Split rule" case asserted the old
contract; it now asserts the new one, and its goal is stated at the type
the instantiated rule matches -- at `:'a` the rule was inapplicable, so
"dropped" and "did not match" had looked the same.

## D-39 the extract goals were posed over a decomposition HOL4 does not reduce (2026-09-04)

Isabelle: `extract P xs = (case dropWhile (Not o P) xs of [] => None |
y#ys => Some (takeWhile (Not o P) xs, y, ys))`, and every result about
extract is proved by rewriting with the dropWhile/takeWhile equations,
which are simp because both are primrec.

Two defects, fixed as two concerns:

1. `takeWhile_def` was untagged in src/list while `dropWhile_def` carries
   `[simp]`, so only half of one decomposition was ambient.  Declared
   simp from `src/auto/seeds/listAutoSeedScript.sml`.  Corpus unchanged
   at 868/1070; it is a prerequisite for (2).  Commit 196a98d1e.

2. `source_extract_def` was a SPLITP paraphrase.  SPLITP's equations are
   not ambient (`SPLITP[nocompute]`, no simp), so the assigned method
   unfolded the definition and stopped.  Restated in the source's own
   shape; the eight SPLITP bridge theorems that existed only to support
   the paraphrase are cited by nothing and went with it.
   list_L4642_extract_Nil_code and list_L4645_extract_Cons_code now
   solve; no other listmap row moved.

Still open after (2): L4628, L4632, L4637 cite `dropWhile_eq_Cons_conv`,
which benchNames answers `unrepresented` -- HOL4 states dropWhile_eq_nil
and dropWhile_eq_DROP but nothing that reads a nonempty dropWhile back as
a decomposition.  That is D-40.

Not a defect: `source_takeWhile` duplicates `listTheory.takeWhile` in the
translation (the duplicate predates the library constant), but the owner
settled on 2026-08-20 that goal-term pins are not re-signed, so the two
goals posed over it stay.

## D-42 the decomposition citation was answered by the weaker fact (2026-09-05)

`in_set_conv_decomp` and `split_list` both resolved to
`source_split_list`, the translation of the implication.  Isabelle
states `split_list` as the implication and `in_set_conv_decomp` as the
equivalence, and HOL4 states the equivalence itself as
`listTheory.MEM_SPLIT`, so the citation now resolves there.  Two corpus
goals cite it (`list_L2589_dropWhile_last` as simp,
`list_L4628_extract_None_iff` as the metis step).  Committed b80139bb5
with a regression test that pins both halves through the table.

## D-43 (CLOSED by D-47) the ambient list normal form defeats metis

`srw_ss()` normalises a list equation's `l ++ x::t` to `l ++ [x] ++ t`
(`listSimps.LIST_EQ_SIMP_CONV`), while every list theorem in the library
is stated with `::`.  After AUTO_TAC the residual is in the normalised
form and a following first-order step cannot use the fact at all.
Measured on L4628's own residual:

    metis[MEM_SPLIT]                        no solution found
    metis[SIMP_RULE (srw_ss()) [] MEM_SPLIT]  CLOSED

Options: (A) an src/auto first-order step, new identifier, that
normalises supplied facts with the ambient simpset before calling
METIS_TAC, with the corpus `metis` backend pointed at it; (B) the same
inside benchLib's Metis backend only, which no user could type; (C)
record it as an ambient-normal-form shortfall.  Recommendation: A.
Only one corpus goal uses the metis backend today, which is the
argument against spending an engine module on it.

Closed: option A landed as `clasimpLib.AMBIENT_METIS_TAC` (`946438cf2`,
D-47), with benchLib's Metis backend pointed at it.

## D-44 the takeWhile/dropWhile results are untagged in HOL4 (2026-09-05)

Isabelle declares five of them simp -- takeWhile_dropWhile_id,
dropWhile_append1, dropWhile_append2, takeWhile_eq_all_conv,
dropWhile_eq_Nil_conv -- and HOL4 declares none.  Seeded in
`listAutoSeedScript`.  `dropWhile_id[simp]` there is a different
statement from HOL4's `dropWhile_id`, which is Isabelle's undeclared
`dropWhile_eq_self_iff`, so it is not seeded.  Closes L4628 residual (a)
and L4637 residual (a).

## D-45 (OPEN, owner question) set_takeWhileD as an ambient dest rule

L4632's only residual is `MEM item (takeWhile ($~ o predicate) xs)`,
`predicate item` |- F.  A probe with `clasetLib.Dest source_set_takeWhileD`
closes the goal.  Isabelle does not declare `set_takeWhileD`; it reaches
L4632 by a different route (its simp orients the hypothesis term ->
variable and then uses takeWhile_append1).  Declaring HOL4's
`MEM_takeWhile_IMP` an ambient dest rule is therefore strictly stronger
than Isabelle's context, which the "at least as strong" goal permits but
which is a deviation from the seed policy of transplanting Isabelle's
own declarations.

## D-46 (OPEN) takeWhile_append1 and takeWhile_append2 have no HOL4 counterpart

Both are simp in Isabelle and are what its final step for L4637 uses.
HOL4 states the two dropWhile analogues and neither takeWhile one.
Where they would live is the open question: `no-library-growth-for-benchmarks`
settles that src/list does not grow for the corpus, and proving them in
the seed theory is the same growth wearing a different hat.

## D-47 (LANDED, `946438cf2`) the first-order step's facts in the ambient form

`clasimpLib.AMBIENT_METIS_TAC`; benchLib's Metis backend points at it.
Measured alone across all six families: corpus unchanged at 870/1070,
so its value is only ever conditional on a seed that changes the goal's
normal form.

## D-48 (IMPLEMENTED) the first-order step does not lambda-lift

Isolated on L4645, whose residual after AUTO is

    ~predicate head, dropWhile (\x. ~predicate x) tail = x'::x''
    |- ?e. MEM e tail /\ predicate e

Probe (`probe3.sml`): with the membership form of `dropWhile_eq_nil`
and `NOT_CONS_NIL`, plain METIS_TAC FAILS and the same call after
naming the abstraction CLOSES.  Isabelle's metis lambda-lifts, HOL4's
carries the transformation (`normalForms.extract_lambdas`) commented
out of `min_cnf_prep`, and src/metis is out of edit scope, so the step
is `clasimpLib.LAMBDA_LIFT_TAC` in src/auto.  Three separate causes had
to be fixed together:

  1. lifting itself;
  2. `ambient_forms` normalized a fact with an ambient set containing
     that same fact, so a seeded rule normalized to `T`; the consequent
     is now normalized on its own as well;
  3. `list.distinct(1)` was classified `native` -- "the engine has it
     without an argument" -- which is true of a simplification and
     false of a first-order step, which sees no ambient context at all.
     Re-pointed to `list$NOT_CONS_NIL`.

Lifting is unconditional, as it is in Isabelle: `METIS_TAC ORELSE
(lift THEN METIS_TAC)` spends the whole goal budget on the first
attempt and never reaches the second.

L4645 1.250s, L4628 0.686s with the D-44 seeds present.

## D-49 (LANDED, `fc3db68e4`) the source fold was not a primrec

`source_fold_def` unfolded to FOLDL and `source_foldl_conv_fold`
rewrote FOLDL back; `SIMP_CONV` on `FOLDL f i xs` with both does not
return.  Isabelle's `fold` is a primrec, which is exactly why it can
carry `foldl_conv_fold` alongside.  Restated by its recursion, with
`source_fold_FOLDL` for the proofs.  +5: L3400, L3404, L3413, L3417,
L3434.

## D-50 (LANDED, `bd0fc73ff`) the ambient context had no declared results

Owner decision: **audited [simp] list**.  `benchAmbient.declared_results`
carries the results Isabelle declares simp about a constant the
translation carries, each citing its declaration; the selftest holds
the list to rule A1 (none may state a corpus goal).  First entry
`source_fold_append` (List.thy:3231 [simp]); +1: L3424.  Corpus 877.

## D-51 (OPEN) source_takeWhile is a duplicate of HOL4's takeWhile

`source_takeWhile_def` at parityTranslationScript:5647 is HOL4's
`takeWhile_def` character for character, and the translated takeWhile
results -- `source_takeWhile_append1`, `_append2`, `_eq_nil_iff`,
`_dropWhile_id` -- are stated over it.  The dropWhile side has no such
constant: `source_dropWhile_append1`/`_append2` are stated over HOL4's
`dropWhile`, and `source_extract_def` (2268) uses HOL4's `takeWhile`
and `dropWhile` both.  So an extract residual is over HOL4's takeWhile
and every translated takeWhile result is on the other side of a
spelling difference.

Two corpus goals are signed with `source_takeWhile`
(benchListCorpus:520 and :1121), and `a6-pins-not-resigned` settles
that goals keep their source_* constants, so the constant stays.  The
remedy in the shape of the existing precedent is an ambient bridge
`source_takeWhile = takeWhile`, the same move as
`source_sorted_wrt_bridge`.

Isabelle declares `takeWhile_append1` and `takeWhile_append2` simp at
List.thy:2500 and 2504 and neither is a corpus goal, so with the
bridge in place both are `declared_results` candidates -- which is the
context Isabelle's own method for L4632 has and ours does not.  This
supersedes D-46: the two results do have HOL4 statements.

`set_takeWhileD` (List.thy:2559) is **not** declared in Isabelle; it is
named `dest:` by L4637's method and the recipe already supplies it.  So
D-45's premise stands: declaring it ambient would exceed Isabelle.

## D-51 source_takeWhile is HOL4's takeWhile (implemented, measuring)

`source_takeWhile_def` restated HOL4's `takeWhile_def` clause for clause,
so `source_extract_def` (over HOL4 `takeWhile`) and every
`source_takeWhile_*` result sat on opposite sides of a spelling
difference.  The A6 pins keep the constant, so the definition became the
alias `source_takeWhile = takeWhile` and the six results were restated
over HOL4's constant.  `source_takeWhile_append1/2` are Isabelle [simp]
and are now `benchAmbient.declared_results`.

Effect on the probe goals: L2545 still solved (0.617s); L4632 went from a
30s timeout to a 0.96s precise residual; L4637 from a vague residual to
three precise ones.  No goal gained by itself.

## D-52 opposite append normal forms (owner-approved, implemented)

Root cause.  `listTheory` exports `APPEND_ASSOC` as a rewrite, which
left-nests, and `listSimps`' "list EQ" fragment turns a trailing cons
into a singleton append; Isabelle's `append_assoc` is [simp] in the
other direction and `append_Cons` keeps a cons at the front.  Every
source rule about a walk down `xs @ ys` is therefore stated of a
right-nested append and never meets a HOL4-nested goal.

Evidence, on L4637's own residual
`takeWhile ($~ o predicate) ((prefix ++ [w]) ++ suffix)`:

    clasimp_ss              + takeWhile_append2 : UNCHANGED
    source normal form      + takeWhile_append2 : prefix   (closed)

The two directions cannot both be ambient: with HOL4's still in place the
seeded reverse loops (measured, exit 124).

Owner decision 2026-09-05: **adopt the source's form**.  Implemented as
`remove_simps ["APPEND_ASSOC"]` + `remove_ssfrags ["list EQ"]` in
`derive_clasimp_ss`, with `GSYM APPEND_ASSOC` declared in
`listAutoSeedScript`.  Regression tests in `clasimp/selftest.sml` and
`seeds/selftest.sml`, both on non-corpus goals carrying their own rule.

## D-52 (final shape), 2026-09-06

Owner decision was "adopt Isabelle's form".  Implemented purely
subtractively in `derive_clasimp_ss`, plus a replacement equation
fragment; the `GSYM APPEND_ASSOC` seed in `listAutoSeed` was dropped
(probe `pi`: the subtractive simpset already reads a walk down an
append the source's way, and a `[simp]` seed would enter the global
srw_ss where `list EQ` still lives and loop for every consumer).

Measured, listmap, per-goal focus:

| variant                                   | L981 | L984 | L987 | L3481 | L1415 | L1590 | L2589 |
|-------------------------------------------|------|------|------|-------|-------|-------|-------|
| baseline                                  | ok   | ok   | ok   | ok    | fail  | fail  | fail  |
| A: `remove_simps` only                    | ok   | ok   | ok   | ok    | fail  | fail  | fail  |
| B: `remove_simps` + `exclude_ssfrags`     | fail | fail | fail | fail  | ok    | ok    | ok    |
| C: B + respelling `AUTO list EQ` fragment | ok   | ok   | ok   | ok    | ok    | ok    | ok    |

So the renesting is what blocks the three, and HOL4's cancellation is
what closes the four.  C keeps both: it runs
`listSimps.LIST_EQ_SIMP_CONV` and puts the result back into the
source's spelling (`GSYM APPEND_ASSOC` + `APPEND` as a one-shot
PURE_REWRITE_CONV on the right-hand side), reporting UNCHANGED when the
round trip lands back on the input -- which is exactly the case where
the procedure had only renested.

Residuals that made the four fail under B:
  L981  `xs ++ ys = xs ++ zs <=> ys = zs`      (APPEND_11 excluded)
  L984  `xs ++ [x] = ys ++ [y] <=> ...`        (no ambient analogue)
  L987  `ys ++ xs = zs ++ xs <=> ys = zs`      (APPEND_11 excluded)
  L3481 `SNOC j g = g ++ [j]`                  (SNOC_APPEND not simp)

Regression tests (clasimp/selftest.sml), each ablation-validated:
  - "the layer does not renest an append the way HOL4 does"
      ablate `remove_simps`+`exclude_ssfrags` -> FAILED
  - "an equation with nothing to cancel is left as it stands"
      ablate the respelling (`source_spelling_conv := ALL_CONV`) -> FAILED
  - "two equations are still matched up by their last element"
      ablate the fragment -> FAILED
  - "what cancelling leaves is spelled the way the source states it"
      ablate the respelling -> yields `(xs ++ ys) ++ zs = ds` (probe ps)
Note: a prefix/suffix cancellation check is NOT ablation-sensitive --
`list$APPEND_11` is ambient and does it.

## D-53 (open): the premise normal form

HOL4 leaves `~P \/ Q` alone; Isabelle's `HOL.thy` `disj_not1`
(`~P \/ Q <-> (P --> Q)`) is in the `lemmas [simp]` block, so a
negated-existential premise arrives as an implication there and as a
disjunction here.  A conditional rewrite's side condition can be
discharged from the implication and not from the disjunction, which is
what still blocks L4632/L4637.  Probe `pj`, on
`~(?item. MEM item prefix /\ predicate item)` with
`source_takeWhile_append2`:

    base + a2 : takeWhile ($~ o predicate) (prefix ++ w::suffix)  (stuck)
    disj_not1 + a2 : predicate w   (the goal's own premise)

`base` leaves `~a \/ b` UNCHANGED, so HOL4 carries no rewrite in the
other direction and the pair cannot loop.

## D-53 result, 2026-09-06

Implemented as [GSYM IMP_DISJ_THM] in derive_clasimp_ss.  Corpus
883/1070 (was 877): listmap 440, everything else unchanged.  Gains over
the D-52 measurement: list_L4637_extract_Some_iff and
map_L810_graph_map_add.  list_L4632_extract_SomeE is no longer over
budget -- 0.94s with a precise residual -- but still open.

## D-54 (open): Isabelle's [hd_in_set] has no HOL4 ambient analogue

src/HOL/List.thy declares [hd_in_set] simp ([xs ~= [] ==> hd xs : set
xs]); HOL4 states it as rich_list$HEAD_MEM and declares nothing.  Three
shortfalls are fastforce goals that all have to instantiate a universal
premise at [HD xs] and discharge [MEM (HD xs) xs] to get there, and all
three time out at 30s rather than returning a residual:

  list_L2576_dropWhile_id     using takeWhile_dropWhile_id,
                              takeWhile_eq_Nil_iff
  list_L5044_takeWhile_replicate  using takeWhile_eq_Nil_iff
  list_L5048_dropWhile_replicate  using dropWhile_eq_self_iff

Each cited fact is an iff whose right-hand side is [xs = [] \/ ~P (hd
xs)], so the [hd] instance is the step.  Candidate fix: seed
rich_list$HEAD_MEM at simp in listAutoSeed, which is the transplant
mechanism the layer already uses for a source [simp] declaration HOL4
does not carry.

## Not taken: completing the takeWhile/dropWhile declared set

Adding source_takeWhile_dropWhile_id, source_dropWhile_append1 and
source_dropWhile_append2 to benchAmbient.declared_results changed
nothing measurable -- list_L2585_dropWhile_append was already solved and
the three timeouts stayed timeouts -- so it was reverted rather than
landed unmeasured.

## D-54 (done, 2026-09-06): the head of a list, and of a replicate

Seeding rich_list$HEAD_MEM at simp alone changed none of the three
goals (focus probe hm1: all three still timed out at 30s).  Reading the
Isabelle block around each cited fact found the actual ambient gaps:

  takeWhile_eq_all_conv[simp]  -> listTheory.takeWhile_id      already seeded
  dropWhile_eq_Nil_conv[simp]  -> listTheory.dropWhile_eq_nil  already seeded
  hd_replicate[simp]           -> no HOL4 theorem at all
  hd_in_set[simp]              -> rich_list$HEAD_MEM           now seeded

HOL4 states hd_replicate nowhere (the only copy in the tree is a local
theorem in examples/formal-languages/regular), so it is stated in
rich_listAutoSeed the way arithmeticAutoSeed states LESS_ONE_AUTO.  The
count in these goals is a variable, so no REPLICATE clause reduces and
the head stays stuck without it.

The [dropWhile] goal needed one more thing: source_dropWhile_eq_self_iff
was stated over the translation's own source_hd where its takeWhile
counterpart uses HOL4's HD, so no library result about a head could meet
it.  The empty disjunct covers the one list on which the two heads
differ, so stating it over HD gives up nothing of the source reading.
Three dead helpers went with it -- source_hd_replicate and the two
source_replicate_hd_disjunction scaffolds, unreferenced and shaped like
the goals they were written for.

Focus after (hm2): list_L5044_takeWhile_replicate solved in 0.244s,
list_L5048_dropWhile_replicate in 0.168s, both from timeout.

## D-55 (open): list_L2576_dropWhile_id needs two things this window did not do

Isabelle's method is [using takeWhile_dropWhile_id[of P xs]
takeWhile_eq_Nil_iff[of P xs] by fastforce].  Probing (hd1, hd3, hd5)
takes the goal apart:

1. The recipe drops the [of P xs].  benchNames renders an instantiating
   attribute only where the instance mentions a constant the general
   statement does not; at plain variables it is treated as a control
   hint HOL4 recovers by matching.  Here it cannot: the fact reaches the
   goal as a universally quantified iff premise, and no safe step splits
   one -- iff splitting needs the ground instance.  With the facts
   instantiated by hand at the goal's own v_P0 and v_xs0, SAFE_TAC
   splits the iff and produces exactly Isabelle's two cases.

2. Even instantiated, the second case is lost to traversal order.
   SAFE_TAC leaves [takeWhile P xs = []] beside [takeWhile P xs ++
   dropWhile P xs = xs], and HOL4's simplifier is outermost-first
   (Traverse.sml's loop is REPEATQC high_priority THENQC descend), so
   the ambient takeWhile_APPEND_dropWhile rewrite matches the whole
   left-hand side and collapses the assumption to T before the sibling
   equation can rewrite [takeWhile P xs] inside it.  Isabelle's
   simplifier is innermost-first and gets [[] @ dropWhile P xs = xs],
   which is the goal.  Measured (hd5): SAFE_TAC, then a pass that lets
   the context equations rewrite each other (FULL_SIMP_TAC bool_ss []),
   then AUTO_TAC -- closed.  Without the middle pass -- residual.

Both are architectural: the first changes what the corpus hands a goal,
the second either adds an innermost traversal to the simplifier or an
approximation of one inside the layer's AUTO loop.  Neither is a
performance tradeoff and neither is done.

## D-55 (implemented 2026-09-06, corpus re-measure pending): the cited
## instance and the traversal order

Two root causes, both reached by taking `list_L2576_dropWhile_id`
apart:

1. The recipe dropped `[of P xs]`, so the cited iff arrived
   universally quantified and no safe step split it.  `benchNames`
   gained `at_goal_variables`, which writes the instance at the
   translated goal's variables (`P` -> `v_P0`).  Bindings name the
   HOL4 statement's variables, not the method's positions: the
   translation reorders the source's schematics, and a positional peel
   put the list where the predicate belongs -- that mistake regressed
   `list_L2585_dropWhile_append` before it was caught.
2. HOL4's simplifier is outermost-first.  The ambient
   `takeWhile_APPEND_dropWhile` collapsed the inserted decomposition
   premise to T before the sibling `takeWhile P xs = []` could rewrite
   inside it.  `clasimpLib.asm_full_simp` now runs the same step
   against the goal's own equations (empty simpset) first.

Focus after both: L2545 0.610, L2576 0.173, L2585 0.369, L5044 0.244,
L5048 0.168 -- all solved.

Tests: `benchmarks/selftest.sml` "an instantiating citation resolves
to the instance it names" (exact instance statements);
`clasimp/selftest.sml` "a context equation refines a term the ambient
rule would collapse" (TAKE/DROP, controlled simpset, not a corpus
goal).  Both ablated: each failed exactly its own check, markers
removed.

### D-55 correction: the context pass reads assumptions, it does not
### trust them

The first shape of the context pass ran `simpLib.empty_ss`.  That
regressed `list_L4628_extract_None_iff` and `list_L4637_extract_Some_iff`
to timeouts.  Two wrong diagnoses on the way: instrumentation appeared
to show a single inert call (stdout was buffered and lost when the
timeout killed the process -- `TextIO.flushOut` fixed the reading), and
`simpLib.limit 50` did not stop it (the limit bounds one traversal;
`GEN_GLOBAL_SIMP_TAC`'s outer fixpoint re-enters).

The cause: `empty_ss` has `mk_rewrs = fn x => [x]`, so an assumption is
read as a rewrite with no `IMP_EQ_CANON` canonicalisation and hence no
`Cond_rewr.loops` check.  A case analysis on a walk leaves
`xs = takeWhile ($~ o P) xs ++ x::r` among the assumptions, an equation
that reproduces its own left-hand side, and raw it rewrites forever.
The pass now uses `simpLib.clear_rules ss`: rules, decision procedures
and loopers go, the canonicalisation stays.  Covered by
`clasimp/selftest.sml` "a context equation that reproduces itself does
not rewrite forever" (30s bound, ablated).

## D-45 (implemented 2026-09-06): what a walk kept satisfies its
## predicate

`list_L4632_extract_SomeE`'s residual asks that a member of
`takeWhile P l` satisfies `P`.  Isabelle carries it as
`set_takeWhileD` (List.thy:2559) and declares it to no simpset and no
claset; `extract_SomeE` names it only through `dropWhile_eq_Cons_conv`
and `auto`'s own search.  HOL4 states the membership half as
`MEM_takeWhile_IMP` and buries the predicate half inside
`EVERY_takeWhile`, where no declared rule takes it apart.

Measured before deciding: Isabelle's own declarations
(`takeWhile_idem[simp]`, `takeWhile_eq_all_conv[simp]`) do not close
the residual; the fact as a simp rule does not either; as a Dest rule
(safe or unsafe) it does, as does `FASTFORCE_TAC [EVERY_takeWhile]`.
So the shortfall is the declaration, not the rule set.  Owner chose to
seed it: `MEM_takeWhile_HOLDS_AUTO[dest]` in `listAutoSeed`, a
declaration Isabelle does not make, justified by the strength target --
what is declared is a schema about the walk, not a lemma for a goal.

Test: `seeds/selftest.sml` "what a walk kept satisfies the predicate it
walked by", on two goals that are not the rule and not corpus entries
(a monotone implication across the walk, and the walk met with a FILTER
against the negation).  Ablated by dropping `[dest]`: exactly that
check failed.  Focus after seeding: L4632 0.944, L4628 0.668, L4637
1.097.

## D-56 (implemented 2026-09-06): an equation between functions is not
## decided pointwise

Six shortfalls stopped at an equation between two functions or sets --
`source_rotate 0 = I`, `source_rotate (l+r) = source_rotate l o
source_rotate r`, `CURRY (\x. f (FST x) (SND x)) = f`, `(\p. FST p = x
/\ SND p = y) = {(x,y)}`, `(\i. MEM i xs /\ P i) = set (FILTER P xs)`,
`UNCURRY f = g`.  The source never needs extensionality for these: it
states its laws at the function level (`f ^^ 0 = id`, `set (filter P
xs) = {x : set xs. P x}`) where HOL4 states the same facts applied, so
the cited rewrite and the goal are the same fact at different arities
and can never meet.

Owner chose a terminal extensionality step in the simp route over
declaring `FUN_EQ_THM` ambient (which fires inside terms, and which
Isabelle deliberately does not do) and over seeding the unapplied form
of each law (a patch per law).  `clasimpLib.with_extensionality`:
where simplification leaves a goal whose conclusion -- under its
leading quantifiers and implications, which is where simplification
leaves it -- is an equation at function type, take it pointwise and
simplify again.  Terminal, so nothing that already closes changes
route; the safe cascade does not take it, Isabelle's `ext` being a
plain intro rule and not a safe one.

Two call sites, one definition: `clasimpLib.asm_full_simp`, and the
corpus's own simp method, which builds on HOL4's simplifier directly.

Measured: 11 newly solved, none lost.  sets +4 (`set_L76_Collect_cong`,
`set_L595_UNIV_def`, `set_L687_Int_def`, `set_L714_Un_def` -- the
"equality between two abstractions" and "Isabelle lattice instance"
classes both empty out), listmap +7 (`list_L5191_rotate0`,
`list_L5197_rotate_add`, `product_type_L469_cond_case_prod_eta`,
`product_type_L797_curry_case_prod`,
`product_type_L1184_sing_Times_sing`, and unexpectedly
`map_L372_map_add_upds` and `map_L420_restrict_map_empty`, which
empties out "beta redex in a branch").

Tests in `clasimp/selftest.sml`: "an equation between functions meets
the applied law that settles it" (`FUNPOW SUC 0 = I` put to
`asm_full_simp` alone -- through `CS_AUTO_TAC` it closes without the
step, which the first ablation caught) and "the equation is found under
the quantifiers the goal carries".  Ablated at the shared definition
(`with_extensionality simplify = simplify`), each failing in turn.

Left where they were, with the classification corrected:
`product_type_L785_curry_conv` moves to "characterisation is the goal"
(the focus report shows `pair$CURRY_DEF` excluded by A1);
`list_L8638_filter_set` now stops at `set (FILTER P xs) x`, membership
written applied; `product_type_L600_case_prodI2_` needs the UNCURRY
clause at a variable pair.  `list_L5194_rotate_Suc` needs `FUNPOW_SUC`
declared where Isabelle declares `funpow.simps(2)`, and
`list_L5207_rotate1_rotate_swap`'s cited `funpow_swap1` resolves to
`FUNPOW_COMM`, which cannot fire on the goal's single step.

Placement correction, found by genparity: the step was first put
*inside* `asm_full_simp`, which `clasetLib.add_simp_wrapper` installs
as the classical cascade's unsafe wrapper -- so the extra
simplification ran at every node of every search.  The corpus did not
show it (its simp recipes are not searches; 67 min either way), but
genparity's restricted-ambient pass sends far many more goals into
search and went from 65 min to over 3h33m before being killed.  The
step now wraps the *method*: `auto_with`, `force_with`, and the
corpus's simp method call `with_extensionality` around their
simplification, and `asm_full_simp` is back to what it was.  genparity
returned to 65 min.

## D-57 (implemented 2026-09-07): a filter does not split at an append

Root cause: Isabelle declares `filter_append` simp (List.thy:1616)
together with the two rules that collapse a filter whose predicate the
list itself settles, `filter_True` (1635) and `filter_False` (1638).
HOL4 states all three -- the collapses as the equivalences
`FILTER_EQ_ID` and `FILTER_EQ_NIL` against an EVERY -- and declares
none, so a goal that filters across an append kept the append whole
and the half the context already decides stayed a filter beside the
list it reduces to.  The rest of that family (`length_filter_le`,
`distinct_filter`) was already seeded in rich_listAutoSeed; these were
the omission.

Seeded in `listAutoSeedScript`: `FILTER_APPEND_DISTRIB` as simp, and
the two collapses in the conditional form the source declares
(`EVERY (\x. ~P x) l ==> FILTER P l = []` and `EVERY P l ==> FILTER P
l = l`), so a filter reduces wherever its predicate is settled and not
only inside an equation against `[]` or the list itself.

Measured: 2 newly solved, none lost -- `list_L1789_filter_eq_Cons_iff`
(the split of `FILTER P (us ++ x::vs)` then the left half away) and
`list_L4906_inter_list_set_append`.  Corpus 898 -> 900.

`filter_filter` (List.thy:1622, simp there) was seeded too and then
withdrawn: the ablation showed the check written for it passing
without the declaration.  The collapses read the inner walk's elements
through the ambient `MEM_FILTER`, so a composite filter is settled
before the rule that writes two walks as one is reached, and no
constructed goal isolates it.  Left undeclared with that noted in the
seed file.

Tests in `seeds/selftest.sml`: "a filter splits at an append and each
half is settled", two goals, neither a corpus entry nor a rule.
Ablated by dropping the three declarations (`(* ABLATION *)`), the
check fails; restored, it passes, and no marker remains.

## D-58 (2026-09-07): the over-budget annotation was stale

`benchLibraryShortfalls.over_budget` carried 24 goals from the
2026-08-28 measurement, and the note it appends says the search did
not return within the budget.  Re-measured with the focus probe: ten
of them now return in under 5 s with a residual, so the record was
saying something false about them.

Still over budget (13): `list_L1460`, `list_L1484`, `list_L1511`,
`list_L5325_bij_rotate1`, `list_L6138`, `list_L8044`, `list_L9013`,
`map_L723`, `map_L730`, `map_L899`, `product_type_L1133`,
`string_L34`, `string_L357`.

Back inside the budget, with the class its residual says it belongs
to: `list_L1921_in_set_conv_nth` -> characterisation is the goal (its
citation `set_conv_nth` resolves to `source_set_conv_nth`, which is
this goal up to the order of a conjunction, and the recipe's
self-citation filter withholds it, leaving the recipe with no fact at
all); `list_L4065` -> take and drop arithmetic; `list_L4406` and
`list_L7998` -> simplification and search reports no proof;
`list_L8705_set_relcomp` -> predicate and set representation (its
residual is `set (FLAT (MAP f xys)) (a, b)`, membership written
applied, the same shape as `list_L8638`); `list_L6669` and
`list_L6847` -> a new class, sorted list of a set.  `list_L7861`,
`product_type_L1031` and `product_type_L1109` were already in classes
of their own and only lose the annotation.

Not a performance finding: the goals that do time out are eight
methods that churn, three of them plain `simp` recipes
(`map_L899_map_add_subsumed1`, `string_L34_of_char_Char`,
`string_L357_integer_of_char_code`), which is a simplifier that does
not terminate on the translated definitions rather than a hard goal.
Still to work.

## D-59 (implemented 2026-09-07): the take and drop family's declarations

Root cause: five rules Isabelle declares to its simpset and HOL4
declares to none, which between them are the whole "take and drop
arithmetic" class.

  * `take_take` (List.thy:2247) -> `listTheory.TAKE_TAKE_MIN`, and
    `drop_drop` (2256) -> `rich_listTheory.DROP_DROP_T`.
  * `min.absorb1`/`absorb2` with their MAX halves (Lattices.thy:556)
    -> `arithmeticTheory.MIN_EQ_LE` and `MAX_EQ_GE`, which is what
    reduces the MIN a take of a take leaves.
  * `length_take` (List.thy:2209), which is unconditional there and
    stated with a min; HOL4 declares only the conditional reading and
    states the unconditional one as a conditional expression, so a
    bound on the length of a take reaches nothing.  Seeded as
    `LENGTH_TAKE_MIN_AUTO`.
  * `diff_diff_left` (Nat.thy:2632).  HOL4 agrees on the normal form
    and puts it in `numSimps.ARITH_ss`, which this layer's ambient
    simpset does not carry; the layer's own reading, `SUB_PLUS`, is
    the opposite orientation, and a simpset holding both does not
    terminate -- seeding it as a proved theorem with `simp[SUB_PLUS]`
    OOMed the build at 32 GB, because `bossLib.simp` is srw_ss plus
    ARITH_ss.  Seeded as `GSYM SUB_PLUS`, ARITH_ss's orientation.

Measured on the class: all five goals solve
(`list_L2396_butlast_take`, `list_L2400_butlast_drop`,
`list_L2403_take_butlast`, `list_L2406_drop_butlast`,
`list_L4065_set_take_disj_set_drop_if_distinct`).

Isabelle's comparison rules against a MIN (`le_inf_iff`,
`min_less_iff_conj` and the MAX halves, HOL4's `CONJUNCT2 MIN_LE` etc.)
were seeded and then withdrawn: with them removed both the constructed
test and `list_L4065` still close, the layer's side-condition solver
reading a bound against a MIN without them.

Tests in `seeds/selftest.sml`: "a take of a take is the shorter take",
"two subtractions are one and their order stops mattering", "an index
inside a take reaches the list it was taken from", "a drop of a drop
does not depend on the order".  Five ablation rounds, one per
declaration group, each failing the check that names it.

## D-61 (implemented 2026-09-07): membership in a mapped or flattened list

Focus probes on the "predicate and set representation" and "pair
membership after flattening" classes returned residuals that all have
the same shape: `MEM (p_1,p_1) (MAP (\v. (v,v)) xs)` from `MEM p_1 xs`,
`MEM (p_1,p_2) (FLAT (MAP ...))` in both directions.  Excluded ambient
analogues were `[]` in every case, so nothing was withheld.

Root cause: Isabelle declares all four of `set_append`, `set_filter`,
`set_map` and `set_concat` simp (List.thy:1323,1351,1348,1521).  HOL4's
`MEM_APPEND` and `MEM_FILTER` are ambient; `MEM_MAP` and `MEM_FLAT` are
declared to no simpset, so a membership in `MAP f xs` or `FLAT xss` is
inert in both directions.

The two halves are declared differently, following the source.  For the
union Isabelle has a rewrite (`UN_iff`, Complete_Lattices.thy:1052,
simp), so `MEM_FLAT` is seeded simp.  For the image it has none:
`image_iff` (Set.thy:904) is declared to nothing and the work is done by
`image_eqI [intro]` and `imageE [elim!]` (Set.thy:882,893).  Seeding
`MEM_MAP` as a rewrite instead was tried first and regressed the
pre-existing "interval and zip seed views are usable" check: HOL4's
simplifier reaches the enclosing `MEM _ (MAP SND (ZIP ...))` before the
conditional zip projection beneath it, so the projection never fires.
Declaring the two classical rules in `image_eqI`'s first-order shape
(`y = f x /\ MEM x xs ==> MEM y (MAP f xs)`, `[intro]`; the converse
`[sdest]`) leaves the simplifier alone and closes the same goals.

The elimination is declared `[dest]`, not `[sdest]`.  Declared safe it
cost `set_L1610_Pow_Compl` of the sets corpus, whose recipe is a bare
`BLAST_TAC` that has to guess the witness the source method supplies:
88 tableau branches / 0.151 s unsafe, 3638 branches and past budget as
`[sdest]`, 2816 as `[selim]`.  Flipping the pre-existing, unrelated
`MEM_takeWhile_HOLDS_AUTO` to `[sdest]` costs the same goal the same way
(4295 branches), so it is the safety class and not this rule or its
shape: a safe elimination is applied at every node and its major premise
is entirely schematic, so it meets the undetermined literals a
witness-guessing branch leaves behind.

Regression checks in seeds/selftest.sml: "an element of a mapped list is
the image of one of its own" (sdest), "what the flattened list omits
every inner list omits" (MEM_FLAT), "a pair of elements sits in the list
of their pairings" (intro + MEM_FLAT).

Ablation matrix (rebuild + probe, ab62):

    variant     mapped    flattened  pairings
    no_flat     CLOSED    residual   residual
    no_intro    CLOSED    CLOSED     residual
    no_selim    residual  CLOSED     CLOSED
    restored    CLOSED    CLOSED     CLOSED

The seeds selftest also fails in each of the three ablations; under
no_intro it fails in the seed audit, which cannot certify the safe
elimination's invertibility without the introduction rule.

`clasetLib.Del "listAutoSeed.MEM_MAP_IMAGE_AUTO"` is silently ignored --
in-process claset ablation by that key does not work, so the file-level
ablation is the only reliable one here.

Still open on this family after D-61: `list_L8638_filter_set`, whose
recipe is `simp` and whose residual is
`!x. MEM x xs /\ P x <=> set (FILTER P xs) x` -- the pointwise step
produces an application where every list rule is stated on `IN`/`MEM`.
That is a separate root cause (candidate D-62): `pointwise_conv` should
produce `!x. x IN s <=> x IN t` for a boolean-valued function equation,
from a theorem derived at module init from `boolTheory.IN_DEF` and
`boolTheory.FUN_EQ_THM`.  Probed: `AUTO_TAC` closes the goal, the `simp`
recipe does not; rewriting the root equation with that theorem turns the
applied residual into `MEM`-form.

## D-62 (implemented 2026-09-07): the pointwise reading of a set equation

Root cause.  `pointwise_conv` and `extensional_normalize` took every
function equation through `FUN_EQ_THM`, which produces an application
`set (FILTER P xs) x`.  Every set and list fact HOL4 states is headed by
`IN` -- `MEM x l` *is* `x IN set l`, verified by `aconv` -- so the
applied form meets nothing that is not a comprehension underneath (an
intersection unfolds and reaches membership anyway; `set l` is opaque
and stays put).  Fix: `membership_extensionality`, proved at module init
from `IN_DEF` + `FUN_EQ_THM` + beta, is used in place of `FUN_EQ_THM`
when the equation is between sets.

Which reading is chosen is decided by the sides.  The first form of the
fix used membership for every boolean-valued equation and cost
`set_L76_Collect_cong` (sets 334 -> 333): that goal is
`(!x. P x <=> Q x) ==> P = Q` over predicate *variables*, and its premise
arrives applied, so a membership conclusion is out of the premise's
reach.  A side headed by a constant is one HOL4 states facts about, and
states them on the membership; where neither side is, there is no such
fact to meet and the applied reading is the one the context is in.

Regression checks in clasimp/selftest.sml: "an equation between sets
meets the rules stated on membership" and "the search tactics reach the
membership reading as well" (both on a `set (FILTER ...)` equation, with
MEM_FILTER named because it is not ambient in the bare simpset the
layer's own tests use), and "an equation between predicates keeps the
reading its context has" for the other side of the choice.

Two-sided ablation (rebuild + `selftest.exe`): with the membership
reading removed the two membership checks fail; with the constant-headed
test removed (membership unconditional) the predicate check fails.  No
markers remain.

Corrected while here: two committed claims in the D-61 seed comment were
false.  MEM_FILTER is not ambient -- it is seeded in that same file as
`MEM_FILTER_AUTO` -- and there is no `IN_LIST_TO_SET` rewrite carrying
`x IN set l` to `MEM x l`, the two being the same term.  A set-level
rewrite *does* meet a membership: `REWRITE_CONV [LIST_TO_SET_MAP]` turns
`MEM e (MAP f xs)` into `e IN IMAGE f (set xs)`.  The membership form is
still the right declaration -- it leaves the membership where it stood
rather than an image or union membership -- but the stated reason was
wrong.

Still open after D-62: `list_L8638_filter_set` now reduces to
`!e. MEM e xs /\ P e <=> P e /\ MEM e xs`.  Isabelle's
`set_filter [simp]` states `set (filter P xs) = {x. x : set xs /\ P x}`
-- membership first -- while HOL4's MEM_FILTER, seeded verbatim as
`MEM_FILTER_AUTO`, states the predicate first, and Isabelle declares
`conj_assoc` simp but not `conj_commute`, so neither system's
simplifier closes the reordering.  Candidate D-63: state
`MEM_FILTER_AUTO` in the source's orientation.

## D-63 (implemented 2026-09-07): the orientation of the filter seed

Root cause.  Isabelle's `set_filter [simp]` reads a membership in a
filtered list as `x : set xs /\ P x` -- the membership first -- and a
goal translated from the source states its own comprehensions the same
way round.  HOL4's MEM_FILTER states the predicate first, and the seed
exported it verbatim, so the two sides of `filter_set` met as an iff
between the same two conjuncts in opposite orders.  Neither system's
simplifier closes that: Isabelle declares `conj_assoc` and `disj_assoc`
simp (HOL.thy:1429) and `conj_commute` to nothing.  MEM_FILTER_AUTO now
states the source's orientation and is proved from MEM_FILTER.

Corpus: 907 -> 908.  `list_L8638_filter_set` is solved (0.192 s); no
family drifts.

Regression check in seeds/selftest.sml, "a filtered membership is read
the way the source states it": a context stating what holds of the
list's own elements the source's way round, and a filtered membership
that has to meet it.  The tactic is simplification alone -- a search is
free to reorder the conjunction the check is about.  Ablated by stating
the HOL4 orientation and rebuilding: the check fails.

Shortfall accounting: `predicate and set representation` is retired.
Its three goals were the two applied-set residuals D-62 dissolved and a
pair one; what remains is `membership through a guarded flatten`
(list_L8705_set_relcomp) and `pair taken apart at a variable`
(product_type_L600_case_prodI2_).

## Found while measuring D-63: a check that passes having tested nothing

`benchmarks/selftest.sml:2708`, "level-2 generated parity report matches
the committed file outside its timings", begins
`Option.isSome (OS.Process.getEnv "HOLBENCHFAMILY") orelse ...`, so
every per-family run prints it green without comparing anything.  The
per-family sweep is the only way the corpus is run here, so PARITY.md
has never been certified by it -- only by `genparity`, which is the
same `parityLib.render ()`.  Candidate follow-up: register the check
only when it can run, or have it report a skip, so a green row always
means a comparison happened.

`parityLib.measure_family` runs each family twice -- `run 2` with the
battery, then `strict_solved` over the same goals under the cut-back
ambient context -- so `genparity` is about twice a battery-on sweep.
Measured this session: classical 7m12 -> 9m50 and sets 15m22 -> 26m
with the battery, and the whole `genparity` over five hours.  The
"~65 min" figure carried in earlier notes was wrong.

## D-64 (implemented 2026-09-07): a conditional is opaque to the arithmetic

Root cause.  `string_L34_of_char_Char` and `string_L357_integer_of_char_code`
went over the 30s budget with no residual.  They are not loops: at a 300s
budget the assigned `simp` recipe closes the first in 87.999s.  The route
is HOL4's char representation -- a subtype of the naturals below 256 --
so `of_char (Char b0 ... b7)` reduces only through `ORD (CHR n) = n`,
whose side condition is `n < 256` on the horner sum of eight
`if bit then 1 else 0` terms.  The layer's linear arithmetic is the
simpset's unsafe side-condition solver, and it declines that in 0.002s:
a conditional is an atom to the decomposition, carrying no arithmetic at
all.  The simplifier then lifts and splits the eight conditionals
instead, re-simplifying the whole equation in each of 256 branches.

Measured, before the fix, with the bits fixed to F from the top down:

    2 free bits   0.575s     6 free bits    6.586s
    4 free bits   1.141s     8 free bits   87.999s

Supplying the bound in the shape the goal has by then reached -- the
statement of `source_horner8_bound` rewritten by the two definitions the
ambient context has already unfolded -- closes the 8-bit goal in 0.974s,
which fixes the side condition as the whole of the cost.

Rejected: registering a COND rule with the operator splitter.  Splitting
duplicates the whole formula per conditional and turns the rule's two
implications into disjunctions to split again; at the default split
limit it reports no proof in 0.215s, and at a limit of 20 it explores
31815 nodes and 26.091s and still reports no proof.

Fix.  `linarithLib.conditional_bounds`: where both branches of a
conditional are literals of a registered carrier the atom lies between
them whatever the condition is, which is a linear fact and costs no
split.  Contributed through the existing atom-fact augmentation, from
the registry rather than from any one instance, so every carrier has it.
The operator constant is read off the kit's `add_mono` as replay reads
it.  With it, linarith proves the eight-bit bound in 0.043s and the
corpus goal closes in 0.994s -- and the 2/4/6/8-bit series becomes
0.525 / 0.661 / 0.817 / 0.994s, linear where it was exponential.

Isabelle has no such bound: Tools/lin_arith.ML splits the operators
`is_split_thm` lists (min, max, abs, nat subtraction, div, mod) and a
conditional is not among them.  It never meets this side condition,
its char being a datatype of eight booleans.

Regression checks (none of the goals is a corpus entry):
  - linarith/selftest.sml, "LINARITH_TAC bounds a conditional by its
    literal branches" -- a three-bit horner below eight, the same goal
    below seven refused, and the branches the other way round;
  - linarith/selftest.sml, "neither branch of a conditional is taken for
    its bound" -- a false goal that a one-sided bound would prove;
  - linarith/instances/selftest.sml, "a conditional between int literals
    is bounded by both branches" -- the registry claim, on a carrier with
    a negative branch.

Ablation: `(* ABLATION *) [] @` in place of `conditional_bounds tm @` in
`facts_for`; the selftest dies on the first new check with "linear
arithmetic found no proof" (exit 1).  Restored, 132 OK, exit 0.  Marker
grepped out (0 occurrences).

Selftests after the fix: linarith 132, instances 49, rules 113,
classical 200, blast 188, clasimp 105, aesop 126 -- all exit 0.

## D-65 reconnaissance (read-only, 2026-09-07)

The 13 goals classified "simplification and search reports no proof"
do not all do that.  Running each at the default budget:

  reports no proof (the search tactic fails):
    list_L2178_snoc_eq_iff_butlast, list_L2814_map_zip_map,
    list_L2818_map_zip_map2, list_L5409_nths_drop, list_L7247_lex_conv,
    list_L7321_lex_append_rightI, list_L8999_set_Cons_transfer,
    string_L178_card_UNIV_char
  returns residual goals:
    list_L4406_distinct_adj_Cons_Cons -- three branches all of the shape
      `adjacent (y::xs) r r, !r. ~adjacent (x::y::xs) r r |- F`
    list_L7998_listrel_rtrancl_refl -- the supplied refl_on fact is
      left as an assumption beside the LIST_REL goal over the reflexive
      transitive closure
  over budget:
    list_L4707_foldr_fold_remove1, list_L4781_foldr_fold_removeAll,
    map_L519_map_upds_twist

The three timeouts were measured beside a running genparity, so they
have to be re-measured on a quiet host before they are moved; if they
hold, the class note is wrong for them and they belong with the other
over-budget goals.

## D-65 (implemented 2026-09-08): two maps over one list are never compared

The two goals `list_L2814_map_zip_map` and `list_L2818_map_zip_map2`
state `MAP f (ZIP (MAP g xs, ys)) = MAP (\(x,y). f (g x, y))
(ZIP (xs, ys))` and its mirror.  The recipe supplies
`source_zip_map1`/`source_zip_map2`, so the left side becomes a map of
a map; the right side is a single map over the same list.  Neither
side moves after that.

`src/HOL/List.thy:1106` declares `map_map` simp and `:1115` declares
`map_eq_conv` simp.  HOL4 states both -- `listTheory.MAP_MAP_o` and
`listTheory.MAP_EQ_f` -- and declares neither to any simpset, and
`src/auto/seeds/listAutoSeedScript.sml` seeded neither.  Without the
first the map of a map stays two walks; without the second an equality
between two maps over one list is left as it stands and the two mapped
functions are never brought together.

Measured, each alone is not enough and the two together are (probe on
the corpus goals, default budget):

    base   list_L2814_map_zip_map -> failed
    +MAP_EQ_f                     -> failed
    +MAP_MAP_o                    -> failed
    both                          -> solved 0.329
    base   list_L2818_map_zip_map2 -> failed
    both                           -> solved 0.327

Seeded, both goals solve from the plain recipe: 0.328 and 0.327.

Regression test: seeds/selftest.sml, "a map of a map meets a single map
through its elements" -- a goal that is not a corpus entry and is
neither rule, whose elements are pairs so that the seeded pair
quantifier has to take them apart before either lambda evaluates.

Ablation: the seed's theorem list replaced by `[]` behind an
`(* ABLATION *)` marker; the seeds selftest dies on the new check
(45 OK, exit 1).  Restored, 46 OK, exit 0.  Marker grepped out (0
occurrences).

## Remaining causes in the class, found while reading it (not yet worked)

- `list_L7247_lex_conv` and `list_L7321_lex_append_rightI` cite
  `lexn_conv` (methods `force simp add: lex_def lexn_conv` and
  `fastforce simp: lex_def lexn_conv`).  Isabelle's `lexn` is the
  length-indexed lexicographic order and the translation renders no
  counterpart, so the cited fact has nothing to supply and the goal is
  measured without the step that carries the source proof.  That is the
  "facts the translation does not render" category, where
  `list_L7256_lenlex_conv` already sits -- to be confirmed against the
  report's list before moving them.
- `list_L4406_distinct_adj_Cons_Cons` leaves three branches all of the
  shape `adjacent (y::xs) r r, !r. ~adjacent (x::y::xs) r r |- F`.
  Closing one needs the search to exhibit an adjacent pair; HOL4 states
  `adjacent_rules` and `adjacent_thm`, and `src/auto/seeds` declares
  nothing about `adjacent` at all, so the search can only rewrite a
  pair that is already there.
- `list_L4707_foldr_fold_remove1` and `list_L4781_foldr_fold_removeAll`
  are equalities between two functions of two arguments, with
  `source_foldr_fold` and the commutation lemma supplied.  Both went
  over budget beside a running genparity and have to be re-measured on
  a quiet host before anything is concluded.

## D-66 (implemented 2026-09-08): the predecessor's two spellings

Reading the "indexing through list constructors" class: its note names
the obstacle as an index written `[n - 1]` or `[PRE n]`, and a probe
supplying `rich_listTheory.EL_CONS` -- Isabelle's `nth_Cons_pos`,
simp at src/HOL/List.thy:1807 -- to the class's goals left exactly that
residual:

    EL_CONS list_L1856_nth_Cons_pos -> failed
      residual: [0 < n |- EL (PRE n) xs = EL (n - 1) xs]

Isabelle has no predecessor constant, so a translated goal always
writes `n - 1` while HOL4's own rules about the same index write
`PRE n`, and no simpset carries a step between them.  Seeding
`arithmeticTheory.PRE_SUB1` closes the gap towards the source's
spelling, which is also the one the num linarith instance decomposes
(`NUM_SUB_SPLIT` in its `pre_split`; there is no rule for PRE, which is
an atom to it).

Probe, with the rules supplied to the recipe rather than seeded:

    PRE_SUB1        list_L2163_last_list_update -> solved 0.343
    PRE_SUB1        list_L1851_nth_Cons_Suc     -> failed
    EL_CONS         list_L1851_nth_Cons_Suc     -> solved 0.277
    EL_CONS+PRE_SUB1 list_L1856_nth_Cons_pos    -> solved 0.311
    EL_CONS+PRE_SUB1 list_L2163_last_list_update -> solved 0.342
    EL_CONS+PRE_SUB1 list_L1851_nth_Cons_Suc    -> solved 0.284

The two are separate causes with separate evidence, so `EL_CONS` is
held back as its own root cause.

CORRECTION (read, not yet measured): the note here previously said
that seeding `EL_CONS` could not close `list_L1856_nth_Cons_pos`,
which states it, because `clean_simpset` filters every simpset rewrite
whose statement is the goal.  That filter is `benchLib.theorem_is_goal`,
and its comparison (`statement_is_goal`) is syntactic: `same` is
aconv, two-way `match_term`, or equality under `statement_normal_form`
= beta/eta + free renaming + symmetry.  None of those relates
`EL (PRE n) l` to `EL (n - 1) xs`, so the filter does not fire and
`EL_CONS` would close L1856 by supplying its statement, bridged by the
predecessor seed.  That is recognition, which the layer forbids.

To measure before doing anything with EL_CONS:

  * `PRE_SUB1` alone on `list_L1856_nth_Cons_pos` -- if it fails and
    `EL_CONS+PRE_SUB1` solves, the supplied `EL_CONS` was not filtered
    and the hole is real.
  * whether any goal already solved is closed the same way, i.e.
    whether the committed `PRE_SUB1` seed opened the hole for a rule
    other than `EL_CONS`.

The principled fix, if the hole is real, is in the comparison rather
than in the seed: `statement_normal_form` is the harness's account of
"the same statement written two ways", and the predecessor's two
spellings belong in it beside beta/eta and symmetry.  D-67 is blocked
on that.

Regression test: seeds/selftest.sml, "a list splits at an index written
both ways" -- a split of one list at one index, spelled `PRE n` on one
side and `n - 1` on the other, which the rule that rejoins the halves
can only use once the two are one term.  An earlier candidate that read
the element through the seeded membership rule was dropped: its side
condition needs general linear arithmetic, which the layer's own
`AUTO_TAC` does not carry outside the benchmark harness -- measured,
the goal fails with the seed in place.

Ablation: the export replaced by an empty list behind an
`(* ABLATION *)` marker; the seeds selftest dies on the new check (46
OK, exit 1).  Restored, 47 OK, exit 0.  Marker grepped out (0
occurrences).

## Report generation date (its own concern, not a root cause)

`parityLib.render` spelled the run date as the literal `"2026-08-28"`
in the report prose.  Last written in a67c600b9 (2026-08-28); the
thirty-two PARITY.md re-measures since then changed the numbers and
left the sentence dating them up to eleven days early -- the report as
committed at d6b1b96ee says 2026-08-28 for a run made on 2026-09-08.

Fix: `generation_date ()` from the clock.  That makes the date
measurement, like the times, so `selftest`'s "the report matches the
committed file" comparison has to read past it: `without_date`
replaces the fixed-width date after the fixed prefix `"The report was
generated on "`, and `without_measurement = without_date o
without_costs` is what the comparison uses.

Unit test in benchmarks/selftest.sml: two synthetic reports differing
in date and costs compare equal under `without_measurement`, and one
differing in the tail compares unequal.  (The report comparison itself
runs only in an unfiltered level-2 run, so the reader needed a test
that does not.)

## Circularity guard: a rule that quantifies again after its premise

Found while checking whether D-67 could seed `rich_listTheory.EL_CONS`.
`benchLib.statement_is_goal` read a statement by taking its quantifier
prefix off once and then accumulating premises.  A rule that quantifies
what its premise speaks about, discharges it, and quantifies again over
what is left keeps that second prefix inside the conclusion, where it
is nothing the goal says -- so the rule read as no reading of the goal
at all and the guard did not withhold it.

Measured over the whole ambient set (2283 rewrites, 1110 of them of
that shape) against all 1070 goals, asking the real predicate twice,
once with the rule prenexed by `RIGHT_IMP_FORALL_CONV`:

    LEAK set_L1139_subset_insert <- !x s. x NOTIN s ==> !t. s SUBSET x INSERT t <=> s SUBSET t
    LEAK set_L1676_image_mono    <- !s t. s SUBSET t ==> !f. IMAGE f s SUBSET IMAGE f t

Neither goal carries a shortfall record, so both were counted solved
with their own statement left in the simpset.

The first attempt made `parts` recurse, which *replaced* the shallow
reading and broke `raw validation rejects an implication with the
measured conclusion`: a supplied `p ==> goal` is the goal by the
reading whose conclusion is the whole goal, and reading past its prefix
loses that.  The fix is additive -- `readings` keeps the reading that
stops at the premises and appends the ones that go on past them.

Regression tests (benchmarks/selftest.sml, neither goal a corpus
entry): `arithmeticTheory.DIVISION` binds the divisor, asks it to be
positive, then binds the dividend, so it exercises the second prefix
and the conjunction split together.  `!n k. 0 < n ==> k MOD n < n` is
caught; `!n k. 0 < n ==> k MOD n < SUC n` is left alone.

EL_CONS against the two goals it would reach, under the guard as it
stands and under the readings above:

    list_L1851_nth_Cons_Suc  plain=false prenex=false prenex+pre=false
    list_L1856_nth_Cons_pos  plain=false prenex=false prenex+pre=true

So L1856 is EL_CONS's own statement and needs the predecessor spelling
in `statement_normal_form` before EL_CONS could be seeded; L1851 is not
its statement under any reading, and gaining it would be search.

## Harness: preparation charged to the tactic's clock and budget

Found while explaining the cost-table shift in the D-67 re-measure
(915 -> 916, but Total <0.1s 177 -> 113 and List/map <0.1s 4 -> 0 with
the search-work columns identical).

`run_goal` took `Time.now ()` before `compile_recipe`, and every
simpset-building clause of `tactic_for` called `clean_simpset goal`
there -- which runs `theorem_is_goal` over the whole ambient rewrite
set.  Measured: 4.891 s for 40 goals x the ambient set = **0.122 s a
goal**, and Auto/Force built one twice.  So the reported time carried a
fixed harness toll larger than the table's shortest bucket, and the
30 s budget was spent on it as well.

Fix: `clean_simpset` runs once per `run_goal` before the clock starts
and is threaded through `compile_recipe` into `tactic_for` and
`processed_clasimp`.  Behaviour-neutral by construction -- compiling a
recipe reads the goal and the ambient declarations and changes
neither, so the same simpset is built either way, only earlier and
once.

Regression test (benchmarks/selftest.sml, "the time reported for a
goal is not the time spent preparing it") names no time: it brackets
the whole `run_goal` call and asserts the reported time is under half
of it.  Reported and total coincide when preparation is timed.

Not pursued: the guard recomputes the goal's normal form for every
ambient rule inside `statement_is_goal`.  Off the budget now, and
~2-4 min on a 64-min genparity -- efficiency, not measurement.

## D-68: adjacent_iff (the successively cons-cons equation)

Isabelle src/HOL/List.thy:254-257 defines `successively` as a fun, so
its three equations are simp by construction; the third is what
`auto simp: distinct_adj_def` uses.  HOL4 has no such constant -- the
translation goes through `adjacent`, and `adjacent_thm[simp]` covers
nil, singleton, and a pair *at the head* only.  The general case is
`adjacent_iff`, declared to no simpset.

Seeded at simp in listAutoSeedScript (terminating: recurses into the
tail).  Family run: List/map 469 -> 470, gain exactly
`list_L4406_distinct_adj_Cons_Cons`, nothing lost.  Retired from
"simplification and search reports no proof" -- that record named the
symptom, not the cause.

Commits: 78f4347be (seed), 3c981a805 (retirement).

Corpus after D-68 re-measure: **917** (List/map 470), limitations 153.

Observed once and not reproduced: genparity went quiet for ~15 min on
`list_L7823_append_listrel1I` (30 s budget), CPU pegged, RSS creeping
past 21 GB.  A second run reported `timeout` on that goal normally.
`Tactical.REPEAT` is not the culprit -- its `ORELSE` catches HOL_ERR
only, so an interrupt propagates through it.  The phenomenon is now
documented in benchmarks/README.md (commit 3ee43a3a3), which is where
`within_budget` had been pointing at a note that did not exist.

## D-69 — the symmetry citation is rendered as an equivalence

`list_L7978_listrel_sym`, method `by (simp add: listrel_iff_nth sym_def)`.

Isabelle's `sym_def` (src/HOL/Relation.thy:456 @ Isabelle2025-2) is
`sym r <-> (!x y. (x,y) : r --> (y,x) : r)` -- an implication.
`benchNames` rendered it as `relationTheory.symmetric_def`, which is
`symmetric R = !x y. R x y = R y x` -- an equivalence.  Rewriting with
the equivalence turns the goal body into an equivalence between two
spellings of one statement (`LENGTH x = LENGTH y` against
`LENGTH y = LENGTH x`, and the bound each carries), and neither
simplifier reads one side of an equivalence as context for the other.
The implication hands the antecedent to the consequent, which both do.

Probes (scratchpad `probe_sym*.sml`, run against the corpus goal):

  simp + relationTheory.symmetric_def   open (the manifest residual)
  simp + the implication form           CLOSED
  auto + relationTheory.symmetric_def   open

Discriminating synthetic goal (not a corpus entry):

  !(g : 'a -> num) (R : num -> num -> bool).
    symmetric (\a b. g a = g b /\ !n. n < g a ==> R n n)

  simp + symmetric_def  open: g b = g a /\ (!n. n < g b ==> R n n)
                              <=> g a = g b /\ !n. n < g a ==> R n n
  simp + implication    CLOSED

Fix: state Isabelle's lemma in the translation as `source_sym_def` and
map `sym_def` to it.  Regression check in benchmarks/selftest.sml on the
synthetic goal, in the shape of "the decomposition citation resolves to
the equivalence".

Side observation, not chased: `AUTO_TAC [symmetric_def, LIST_REL_EL_EQN]`
leaves `symmetric (LIST_REL relation)` unfolded, where `SIMP_TAC` with
the same list unfolds it.

## D-70 (opened, mechanism identified, fix not started) -- a cited map lemma makes simp diverge

`map_L899_map_add_subsumed1`, method `by (simp add: map_add_le_mapI
map_le_antisym)`, times out at 30s with no search statistics: a simp
that does not terminate.

Established by probe (scratchpad `probe_varlhs.sml`, `probe_eqt.sml`,
on the corpus goal):

  simp + both cited lemmas              does not return
  simp + source_map_le_antisym          open, fast
  simp + source_map_add_le_mapI         does not return
  simp + eq-True canonicalised add_le   does not return

So the divergence is `source_map_add_le_mapI`, and it survives an
eq-True canonicalisation of that rule's conclusion.  A 25s
`Timeout.apply` around the tactic does not cut it off either -- the
loop is not interruptible, which is the swallowed-interrupt shape the
benchmarks README describes.

Mechanism, established (scratchpad `probe_canon.sml`, printing
`Cond_rewr.mk_cond_rewrs` on the rule): HOL4 installs it as a
conditional eq-True rewrite whose *condition* is existentially
quantified over the two variables the conclusion does not mention --

  (?left right.
     (!key value. left key = SOME value ==> upper key = SOME value) /\
     (!key value. right key = SOME value ==> upper key = SOME value) /\
     option_CASE (right key) (left key) SOME = SOME value) ==>
  (upper key = SOME value <=> T)

and a flipped copy of it.  So every equation of the form `X = SOME Y`
anywhere in the goal fires the rule, and discharging its condition
means proving an existential whose body contains equations of that same
form, which fires the rule again.  `Cond_rewr.QUANTIFY_CONDITIONS` is
what introduces the existential; the variables are undetermined because
the conclusion `upper key = SOME value` mentions neither `left` nor
`right`.

`source_map_le_antisym` installs the same way -- its left-hand side
`left = right` matches every equation -- but its condition carries no
undetermined variable, so it fails fast and the goal comes back open.

Why the conclusion mentions neither: the translation inlines `<=m` and
`++`, so what Isabelle states as

  !key value.
    option_CASE (right key) (left key) SOME = SOME value ==>
    upper key = SOME value

-- where Isabelle's `f ++ g <=m h` fixes `f` and `g` in the conclusion
itself.  That is why the eq-True canonicalisation probe changed
nothing: HOL4 already installs the eq-True form.  The undetermined
condition variables, not the orientation, are the defect.

For the record, HOL4's own guard against a degenerate left-hand side is
narrower than Isabelle's: `Cond_rewr.IMP_EQ_CANON`'s `safelhs` refuses a
bare *boolean* variable left-hand side only, where Isabelle's
`mk_rrule` refuses any Var left-hand side and its `default_reorient`
refuses any Var *head* (`~/.local/opt/Isabelle2025-2/src/Pure/`
`raw_simplifier.ML:196-214`).  Isabelle never meets this rule anyway:
its `map_add_le_mapI` concludes `f ++ g <=m h`, headed by a constant.
Whether the translation should carry constants for Map.thy's `<=m` and
`++` is a representation decision for the owner, and it moves the map
family's A6 pins.

## D-71 (opened, not started) -- no propositional normal form

Four goals fail on a residual that is one statement written twice, the
two spellings differing only in the order of a conjunction or the
orientation of an equation:

  list_L5001_in_set_replicate
    y = x /\ 0 < n <=> x = y /\ 0 < n
  list_L5012_Bex_set_replicate
    0 < n /\ P a <=> P a /\ 0 < n
  list_L5008_Ball_set_replicate
    0 < n ==> P a <=> P a \/ n = 0
  option_L111_map_option_eq_Some
    (?z. xo = SOME z /\ y = f z) <=> ?z. xo = SOME z /\ f z = y

Isabelle never meets these: its rule and its goal come from the same
source and already agree, so its simplifier needs no AC step and
carries none.  Ours does meet them, because the HOL4 counterpart states
the fact in its own order.  The layer's target is strength, not
Isabelle's exact rule set, so a propositional normal form is a fair
addition: permutative rewrites for the associativity and commutativity
of /\ and \/ and for the orientation of an equation, ordered by the
simplifier's own term order (`Cond_rewr` already carries `is_var_perm`
and `ac_term_ord`).

Cost has to be measured, not assumed -- every conjunction in every goal
would be ordered.  The corpus is the measurement: run it with the
fragment in the layer's simpset and read the delta both ways, as the
empty-normal-form question was settled.

## D-72 (opened, not started) -- an index through a ZIP is not declared

`list_L2834_set_zip`, method `by(simp add: set_conv_nth cong:
rev_conj_cong)`.  Residual:

  ?index. (p1 = FST (EL index (ZIP (xs,ys))) /\
           p2 = SND (EL index (ZIP (xs,ys)))) /\
          index < LENGTH xs /\ index < LENGTH ys
  <=>
  ?i. (p1 = EL i xs /\ p2 = EL i ys) /\ i < LENGTH xs /\ i < LENGTH ys

src/HOL/List.thy:2789-2790 @ f7e02b7e declares

  nth_zip [simp]:
    [| i < length xs; i < length ys |] ==> zip xs ys ! i = (xs!i, ys!i)

so the source's simp step takes the index through the zip without the
method naming anything.  HOL4's `EL_ZIP` asks for `LENGTH l1 = LENGTH
l2` -- the two-bound form the truncating ZIP actually supports is not
in the library and is declared to no simpset.  The translation already
proves it as `source_el_zip_min` (with MIN) and its two projections.

The route is `benchAmbient.declared_results`, which is exactly "results
Isabelle declares simp about a constant the translation carries", with
`nth_zip` as the cited declaration and the rule stated in Isabelle's own
two-bound form.  The conditions sit as sibling conjuncts, which is why
the source method names `rev_conj_cong` -- the recipe already carries
that as `simpLib.Cong source_rev_conj_cong`, so the conditions should be
in context once the rule is there.  To be confirmed by probe, not
assumed.

## Owner decisions, 2026-09-08

D-70: **translation constants**.  Define `source_map_le` and
`source_map_add` so translated Map.thy lemmas are constant-headed as
Isabelle's are.  The map family's goal statements move and their A6
pins are re-signed.

Ambient set: **follow Isabelle exactly**, in two steps.

  1. Replace the recursion proxy with the fact.  For every constant the
     translation introduces, determine from the Isabelle sources
     whether it was introduced by `fun`/`primrec`/`function` (Isabelle
     makes it ambient) or by `definition`/`abbreviation` (it does not),
     and record that in the corpus.  A first grep pass over 97
     constants: 11 look fun-only, 46 definition-only, 6 ambiguous, 34
     unmatched by name -- the unmatched are translation-invented names
     and renamings, and need adjudication one by one.  Known proxy
     error: `rotate1` is a non-recursive `fun`, so Isabelle makes it
     ambient and the proxy does not.

  2. Make that set *the* ambient set.  The headline moves from 919
     solved to 864 (List/map 472 to 418), and each of the 55 goals that
     falls out is registered with a root cause.  Confirmed with the
     number stated.

The order matters: the exactness pass changes what the strict set is,
so it lands before the flip and the flip is measured once.

## Ambient set: mined, 2026-09-08

Owner: "Proceed, strict is the number" + "Mine it, make it exact".

Mined every `source_X_def` in `parityTranslationScript.sml` against the
local Isabelle2025-2 sources.  100 definitions; 51 ambient, 49 withheld.
Three arrive by a form the `Definition source_X_def:` scan misses:
`source_takeWhile_def[simp]`, `source_alookup_def[simp]`, and
`source_literal_bij` from `define_new_type_bijections`.

The recursion proxy selected **12 of 96** — far stricter than the truth.
The 919/864 spread in PARITY.md was therefore an artefact of the proxy,
not a measurement of the `fun`/`definition` line.

Kinds and the rule that decides them:

  Fun, Primrec, Datatype (selector/predicator)  -> ambient
  Simp        a [definition] whose characterisation Isabelle declares
              simp/iff ([sort_key_simps], [atLeast_iff], [in_measures],
              [enumerate_simps], [lexordp_simps], [ntrancl_Zero/Suc],
              [unit_le]/[unit_lt] [iff], [can_select_iff], [superset_iff],
              [abort], [abort_empty_set], [Literal'])            -> ambient
  Notation    Isabelle writes the term inline; no constant exists
              (INF/SUP binders, add_image, list_relation, unrotate1)
                                                                 -> ambient
  Representation  the translation's own encoding (bool_num, horner8,
              int_horner8, literal_valid, of_nat)                -> ambient
  Definition, Function (no automatic simps), Inductive_set       -> withheld
  Constructor Char, Literal: opaque to Isabelle's simpset, so the
              translation's equation goes beyond the source        -> withheld

Abbreviations resolve to what they abbreviate: [sorted] -> sorted_wrt
(fun, ambient), [insort] -> insort_key (primrec, ambient), [sort] ->
sort_key ([sort_key_simps], ambient), [insort_insert] ->
insort_insert_key (definition, withheld), [sym]/[asym] -> sym_on/asym_on
(definition, withheld).

Table: `benchIsabelleAmbient.sml`, one row per definition with the
Isabelle line that decides it.  It replaces `benchAmbient.recursive_*`
and `benchDerive.restrict_ambient`; PARITY.md loses its second column.

## Ambient set: the nine that fell out, 2026-09-08

Level 2 under the mined ambient set left 138 List/map failures, 129 of
them registered.  The nine new ones, adjudicated one at a time against
the Isabelle sources:

- `list_L6363/6371/6375/6389_insort_insert*` — `insort_insert` is an
  Isabelle `abbreviation` (List.thy:432), not a definition.  The
  parser expands it, so an Isabelle goal carries
  `insort_insert_key (\<lambda>x. x)` and there is nothing to unfold.
  `source_insort_insert_def` is the translation naming that inline
  term: `Notation`, not `Definition`.  Same for `source_insort_def`
  (List.thy:431), `source_sort_def` (430) and `source_sorted_def`
  (409), which were already ambient but for the wrong reason — the
  earlier rule cited the abbreviated constant's introduction, which
  answers a different question.  `source_insort_insert_key_def`,
  `source_insort_key_def`, `source_sort_key_def` and
  `source_sorted_wrt_def` keep their own rows and their own answers.
  Sharpened rule: an abbreviation bridge is `Notation` only when the
  translated equation's right-hand side *is* the expansion.
  `source_asym_def` inlines `asym_on`'s body instead, so it stays
  `Definition`.

- `string_L34_of_char_Char`, `string_L357_integer_of_char_code` —
  both name `of_char_def`, which is supplied; what they lack is
  `source_Char_def`.  Isabelle's `char` is a datatype whose selector
  equations `digit0 (Char b0 ...) = b0` are simp, so its simpset does
  take a `Char` application apart.  HOL4 states `char` differently and
  has no selectors: `source_Char_def` is the encoding, not a source
  definition, and belongs with `source_horner8_def` and
  `source_bool_num_def` at String.thy:24.  `Constructor` →
  `Representation`.  `source_Literal_def` stays `Constructor`:
  `String.Literal` is a `code_datatype` constructor with no ambient
  selector equations.

- `list_L8009_listrel_Cons` — needs `Image`.  Isabelle's `Image` is a
  plain definition, but `Image_singleton_iff` is declared `[iff]`
  (Relation.thy:1572) and every image in the goal is of a singleton.
  Transplanting the declared result is exact where unfolding the
  definition would be broader, so `source_rel_image_def` stays
  `Definition` and the new `source_rel_image_singleton` joins
  `benchAmbient.declared_results`.

- `string_L131_char_of_eq_iff` — does not name `char_of_def`, and
  Isabelle does not carry it either.  What Isabelle had is the
  roundtrip pair it declares simp: `char_of_char` (String.thy:63) and
  `of_char_of` (String.thy:89).  Neither line was mined into the
  corpus, so `source_char_roundtrip` and `source_code_roundtrip` go
  into `declared_results` without handing any goal its own statement.

- `list_L5201_rotate_rotate` — `rotate` is a genuine plain definition
  and Isabelle proved this from `rotate_add` alone.  `benchNames`
  pointed `rotate_add` at `arithmetic$FUNPOW_ADD`, a fact about
  FUNPOW that reaches the goal only through `rotate_def`; that mapping
  survived only because every definition used to be ambient.  Isabelle
  states `rotate_add` about `rotate`, so the translation now does too
  (`source_rotate_add`) and `benchNames` points there.  Citing a
  translated theorem that is also another corpus entry is established
  practice — `list_L6363` cites `insort_insert_key_triv`, which is
  entry `list_L6359`.

### Outcome, 2026-09-09

Level 2 green under the mined set.  920/865 becomes **921**; List/map
473 -> 474; limitations 150 -> 149.  `string_L68_char_of_comp_of_char`
retired: it is Isabelle's `char_of_comp_of_char`, proved from
`char_of_char [simp]`, which the ambient set now carries.

`string_L131` needed one more thing, and the diagnostic named it: the
residual was `number MOD 256 = ORD (source_char_of number)` -- the
ambient alias had already replaced `source_of_char` with ORD, so
`source_code_roundtrip`, stated on the alias, matched nothing.
`benchAmbient.through_aliases` reads every ambient lemma through the
alias definitions first.  Ablation: removing the `map through_aliases`
fails exactly `a declared result is read through the ambient aliases`
and nothing else.

Commits: 87099bbec, ed5296921, e2cb46775, 227037440.

## D-72 (implemented 2026-09-09): an index through a ZIP is now declared

`nth_zip` is List.thy:2789 `[simp]`; the translation states Isabelle's
two-bound form as `source_nth_zip` and it joins
`benchAmbient.declared_results`.  `list_L2834_set_zip` solves in 0.06s;
level 2 shows no new failures anywhere and exactly that one
retirement.  Ablation: dropping the entry from `declared_results` fails
only `the ambient set takes an index through a zip`.

Corpus 921 -> **922**; List/map 474 -> 475; limitations 149 -> 148.
Commits 8e77560a8, 52c9b25b0, dfcedbb01.

Left in the class deliberately: `list_L2480_take_update_cancel`,
`list_L2483_drop_update_cancel`, `list_L3168_list_eq_iff_zip_eq`,
`list_L3919_bij_betw_nth`, `list_L6487_nth_nth_transpose_sorted`,
`list_L6873_nth_sorted_list_of_set_greaterThanAtMost` -- none of them
is a missing ZIP declaration.

## D-70 (implemented 2026-09-09)

Owner decision: *translation constants.  Define `source_map_le` and
`source_map_add` so translated Map.thy lemmas are constant-headed as
Isabelle's are.  The map family's goal statements move and their A6
pins are re-signed.*

Implemented:

- `parityTranslationScript.sml` gains `source_map_add_def` (stated at
  two arguments, as Isabelle states `map_add`) and `source_map_le_def`.
  `source_map_le_antisym`, `source_map_add_le_mapI` and
  `source_map_add_subsumed_step` are restated on them.
- `benchMapCorpus.sml`: 19 `map_le` and 18 `map_add` beta-redexes folded
  across 22 entries.
- `benchNames.sml`: `map_le_def` and `map_add_def` move from `inlined`
  to the translated definitions.
- `benchIsabelleAmbient.sml`: both rows are `Definition` -- Isabelle
  introduces them with a plain `definition`, so its simpset does not
  carry them and neither does the ambient set.  A method reaches them
  only by naming `map_le_def` / `map_add_def`, exactly as in Isabelle.
- A6 List/map pin `5BCE22FA` -> `67E009B3` (measured; no other family
  hash moved).

Level 1 after the change: only the A6 pin failed.

### Measured fall-out, level 2 (run 1: D-70 alone)

`expected - solved = [map_L372_map_add_upds, map_L611_dom_map_add,
map_L810_graph_map_add, map_L887_map_le_map_add]`; nothing gained.
Three distinct causes, each read off the residual rather than guessed:

- **map_L887** `f ⊆m g ++ f`, residual
  `∀k v. f k = SOME v ⇒ source_map_add g f k = SOME v` -- exactly
  Isabelle's `map_add_find_right [simp]` (Map.thy:363), which is *not*
  a corpus entry.  Transplanted as `source_map_add_find_right` in
  `declared_results`.  In scope, fixed.
- **map_L611** residual is three `map_add_None` instances
  (`n x = NONE, m x = NONE, source_map_add m n x = SOME v ⊢ F` and the
  two converses).  `map_add_None [iff]` *is* corpus goal map_L366.
  **map_L810** wants `map_add_Some_iff` (map_L355) the same way, and
  **map_L899**'s residual `source_map_le f g ⇒ ∀x. source_map_add f g x
  = g x` wants `map_le_refl` (map_L877) and `map_le_map_add`
  (map_L887).  All blocked by the same rule: the ambient set carries no
  declared result that states a corpus goal.
- **map_L372** residual carries `source_map_add` beside the *inlined*
  `map_upds` lambda.  Isabelle defines `map_upds m xs ys = m ++ map_of
  (rev (zip xs ys))` (Map.thy:100) and closes the goal by
  `map_add_assoc [simp]`; the translation inlines `map_upds` as an
  `option_CASE` lambda, so the unfolding never exposes an associativity
  instance.

map_L899 no longer overruns the budget: it now fails fast with the
residual above, so it moves out of `over_budget_with_no_residual`.

### Open architectural question (for the owner)

May the ambient set carry a declared result that states a corpus goal,
excluded on that one goal the way a *citation* already is?  The corpus
entry already has an exclusion field and the measurement already drops
a self-stating citation; the ambient route is the one place where it
does not.  Deciding yes retires map_L611, map_L810 and map_L899.

### Owner decisions, 2026-09-09

- **Ambient ban**: *carry it, excluded on the stating goal.*  The
  measurement already withholds a citation that states its goal
  (`benchLib.permitted_for`, which the ambient arguments pass through
  too), so nothing new was needed in the engine: the selftest's ban was
  the only thing forbidding it, and it is replaced by a check that the
  withholding happens and that the same rule is still offered
  elsewhere.
- **map_upds**: *do it now as part of D-70.*  `source_map_upds` is
  defined through `source_map_add`, as Isabelle defines it.

### Final state after both

Declared results added, each citing its Isabelle declaration:
`map_add_find_right` (:363 simp), `map_add_assoc` (:352 simp),
`map_add_None` (:366 iff), `map_le_refl` (:846 simp),
`map_le_map_add` (:856 simp).

Solved again: **map_L372** (source_map_upds + map_add_assoc) and
**map_L899** (map_le_refl + map_le_map_add) -- the latter was a
registered shortfall since before D-70.

Still short, with root causes:

- **map_L887** -- `map_add_find_right`'s translated statement *is*
  map_L887 once `map_le` unfolds, so the measurement withholds it
  there.  Two Isabelle facts onto one HOL4 theorem; the withholding is
  correct and the goal is under-credited by construction.
- **map_L611, map_L810** -- the residual states the map sum under
  `= SOME x`, and `map_add_None` matches only under `= NONE`.  Open
  question for the owner: how an Isabelle `[iff]` declaration should
  reach a HOL4 method, given HOL4's own `[iff]` attribute in
  `src/auto/clasimp`.

List/map 475 -> 473; A6 pin `5BCE22FA` -> `67E009B3` -> `16B90F27`.

### D-70 fall-out, root causes traced (2026-09-09, after commit 448d903a6)

`map_L611_dom_map_add` — method `by (auto simp: dom_def)`.
Residual: `[v_n0 x = NONE, v_m0 x = NONE,
source_map_add v_m0 v_n0 x = SOME x'] |- F`.

My earlier reading (the `[iff]` declaration of `map_add_None` reaching a
HOL4 method) is wrong.  `map_add_None`'s LHS is `_ = NONE` and cannot
match the `= SOME x'` assumption in either system.  What closes it in
Isabelle is **Map.thy:359 `map_add_SomeD [dest!]`**:

    (m ++ n) k = Some x ==> n k = Some x \/ n k = None /\ m k = Some x

a *safe destruction rule* in Isabelle's ambient **claset**.  Applied to
the residual it yields `n x = SOME x' \/ (n x = NONE /\ m x = SOME x')`,
both disjuncts contradicting the two NONE assumptions.

The `= SOME x'` form itself is not a HOL4 divergence: Isabelle declares
`Option.thy:33 not_None_eq [iff]` exactly as `src/auto/seeds/
optionAutoSeedScript.sml` declares `OPTION_NOT_NONE_EXISTS[iff]`.  Both
systems normalise `t <> NONE` to `?y. t = SOME y`.

So the real gap: `benchAmbient` models Isabelle's ambient **simpset**
only.  `benchIsabelleAmbient` records `Simp`/`Notation`/... kinds and
`declared_results` transplants `[simp]`/`[iff]` results about withheld
constants -- all as `RewriteAdd`.  Nothing models the ambient
**claset**, though `benchLib.method_arg` already has
`IntroAdd`/`ElimAdd`/`DestAdd of rule_strength * named_thm`.

Scale of the omission, classical attributes in the six source theories:
Set.thy 29, List.thy 21, Product_Type.thy 15, Map.thy 3 (one real:
`map_add_SomeD`), Option.thy 1, String.thy 0.  Only those about
constants whose definition the ambient set withholds need transplanting.

Map.thy:359 is not a corpus goal, so transplanting it hands no goal its
own statement.

`map_L810_graph_map_add` — method `unfolding graph_def using
map_add_comm by force`.  Separate cause: its own citation
`map_add_comm` (Map.thy:610) is `unrepresented` in `benchNames.sml:647`
and is listed in PARITY.md's "Facts the translation does not render".
It was unstatable while `map_add` was a beta-redex; with
`source_map_add` a constant it is statable, and Map.thy:610 is not a
corpus goal.  Rendering it needs no owner decision -- it is a fact the
source proof names.  Whether it is *sufficient* is untested; `force`
also reads the ambient claset.

### Survey: other inlined definitions carried as goal redexes

Same shape as D-70's `map_add`/`map_le`.  Counted by the `b_<name>_`
bound-variable prefix the translation gives each inlined body, against
whether the entry's Isabelle method names the definition:

    sigma     53 entries, 0 name it      update  25 /  4
    dom       24 / 17                    nth     23 / 19
    pair      15 / 11                    graph   15 / 13
    restrict  13 / 12                    upt     11 /  4
    coset      8 /  0                    apfst    7 /  2
    apsnd      7 /  2                    scomp    7 /  5
    swap       5 /  1                    lists    4 /  0

Only the "does not name it" half is a fidelity problem: where the method
names `dom_def` the unfolded body is what Isabelle sees too.  Two
treatments are already on the branch and the choice is per constant:
beta-reduce the redex (212bfb5da, Sigma and graph) where the body is
what the method effectively works on, or make it a constant (D-70) where
Isabelle's ambient facts are stated about the constant.  Not opened as a
task; sized here so it is not rediscovered.

### D-71 (implemented 2026-09-09): the ambient claset half

Owner decision: **"Claset half, same restriction"** -- carry only the
classical declarations Isabelle makes about a constant whose definition
the ambient set withholds, the same restriction `declared_results`
already uses.

Implementation:
* `parityTranslationScript.sml` -- `source_map_add_SomeD`, Map.thy:359
  `[dest!]`.
* `benchAmbient.declared_rules` (new, exported) -- the claset half, each
  entry citing its Isabelle line and carrying Isabelle's own safety;
  `arguments` is now the rewrites followed by these.
* `benchLib.consults_claset` and `benchLib.claset_argument` (new).
* `benchRecipe` gates each argument by the half it belongs to, so a
  claset rule never reaches `simp` and a rewrite never reaches `blast`.
* `selftest.sml` -- "the ambient claset takes a map sum apart under a
  witness".  Two nested `source_map_add` instances, not a corpus entry;
  the ablation is the gating itself, `by simp` being the same
  measurement with the claset half removed.  Green, with the negative
  half holding.

Measured: `map_L611_dom_map_add` 0.107s (was a residual `[v_n0 x = NONE,
v_m0 x = NONE, source_map_add v_m0 v_n0 x = SOME x'] |- F`);
`map_L355_map_add_Some_iff` unaffected at 0.062s.

Also in the same change: `source_map_add_comm` (Map.thy:610), statable
now that `map_add` is a constant, and `benchNames` re-points
`map_add_comm` from `unrepresented` to it.

### Next root cause: map_L810 search discipline

`unfolding graph_def using map_add_comm by force`.  With the citation
rendered the goal stopped failing outright and started running out the
budget: expansions=4, tableau_depth=8, **tableau_branches=4254**,
inferences=17349, elapsed 30.45s.  `map_add_comm` enters as a
`FactAdd`, so it stands as a universal assumption with a set-equality
condition and the tableau instantiates it on every branch.  Isabelle
inserts the same fact and its `force` closes the goal, so this is a
search-discipline gap, not a missing fact.  Registered as
`map_sum_commuted_under_a_fact`.

### D-71 fall-out: the blast preprocess gate (fixed in the same change)

The first whole-corpus run after the claset half lost
`classical_L803` -- `using a b d by blast`, a Hilbert-system goal with
no map in it -- from 0.029s to past fifteen minutes (the 30s budget
does not preempt).  Not the safety class: `UnsafeRule` was just as bad.

Cause, in `benchLib.tactic_for ... Blast`:

    val preprocess =
      if null args then TRY (SET_EQ_TAC THEN simplify)
      else THEN (TRY SET_EQ_TAC, simplify)

`a`, `b`, `d` are `Context` in `benchNames`, so they resolve to
nothing and `classical_L803`'s argument list was empty.  The ambient
claset made every blast goal's argument list non-empty at once, which
turned an unconditional `SIMP_TAC` on for the whole family -- the
"simplification pass the Isabelle proof never had" the module's own
comment warns about.

Fix: gate on `null simps`, not `null args`.  The pass exists for the
`unfolding` the method asked for, so it runs where there is a rewrite
to run it with; a `dest:` the method named, or the ambient claset it
did not name, no longer turns it on.  `classical_L803` back to 0.029s.

Regression test, four rows in `selftest.sml` on
`LENGTH [bench_gate_a; bench_gate_b; bench_gate_c] = 3` (not a corpus
entry): tableau alone leaves it open, simpset alone closes it, a blast
recipe carrying a classical rule leaves it open, a blast recipe
carrying a rewrite closes it.  Ablation: restoring `null args` fails
exactly the third row (verified 11:18).

`source_map_add_SomeD` is transplanted `UnsafeRule` on the seeds'
measured rule, not because of `classical_L803`; `map_L611` closes at
0.107s safe and 0.100s unsafe.

## D-72 (implemented 2026-09-09): the applied paired abstraction

`product_type_L600_case_prodI2_` is Isabelle's `case_prodI2'`.  Diagnosed
from its residual, not from its name:

```
- Outcome: failed:residual goals:
    [v_c0 (FST v_p0) (SND v_p0) v_x0 ==> UNCURRY v_c0 v_p0 v_x0]
```

The antecedent was normalised to the components of the pair variable and
the conclusion was not.  `src/auto/seeds/pairAutoSeedScript.sml` carried
`UNCURRY_AUTO_IFF` -- `UNCURRY c p <=> !x y. p = (x,y) ==> c x y` --
citing Product_Type.thy:604-637, which covers `case_prodI2`/`case_prodE`
only.  Isabelle states `case_prodI2'` (:600) and `case_prodE'` (:607)
*separately* and declares both safe, because a paired abstraction can be
applied to further arguments: `UNCURRY c p` is a proposition there and a
predicate here, so one rule cannot do both.  The seed had no counterpart
for the applied form, so `UNCURRY c p z` was a normal form nothing
touched.

Fix: `UNCURRY_APPLIED_AUTO_IFF[iff]`, the applied form.  L600 solves in
0.051s.

Ruled out on the way:

- *The dropped meta-binder.*  Isabelle writes `⋀p.` explicitly in both
  :596 and :600 and the corpus renders it as a free variable, so
  `split_paired_all` -- which the method names -- has nothing to act on.
  That is a real translation infidelity, and re-stating the goal with a
  `!` would also close it, at the cost of moving an owner-signed A6
  hash.  It is not the root cause: with the seed in place the goal
  closes with the binder still dropped, i.e. HOL4 closes what Isabelle's
  own method could not have.  The affected set is tiny in any case --
  Product_Type.thy:596, :600 and :628 are the only statements in the six
  theories with a proof-relevant leading `⋀`, and :628 is not a corpus
  entry.
- *Isabelle's `case_prod_beta` simproc* (Product_Type.thy:581).  It does
  not do this: it matches `case_prod (λ..) arg` where the body applies
  something to the reassembled tuple, and substitutes `arg` for it.  It
  never turns `case_prod c p` into `c (fst p) (snd p)`.

The seed's intro direction states L600 itself.  Nothing had to be done
about that: `benchLib.prepare_goal` derives the exclusion automatically
from the claset and `exclusions_effective` raises if the withholding
does not bite.  The run shows it withheld
`pairAutoSeed$UNCURRY_APPLIED_AUTO_IFF.__clasimp_iff_intro` and solved
anyway.

Ablation: `[iff]` removed from the seed, seeds rebuilt, the new
`selftest.sml` check fails (exit 1); restored, it passes (exit 0).  The
first draft of that check was *not* ablation-valid -- it quantified the
pair, and `FORALL_PROD_AUTO` took it apart without the new seed.  The
pair has to be left free, as the corpus leaves it.

## D-75 (2026-09-11): the ambient context is theory-ordered

D-73 rendered Sigma as `source_Sigma` and carried `SigmaI`/`SigmaE`
ambiently.  Measured: `product_type_L1031_SigmaE` 0.004s,
`L1082_Times_subset_cancel2` 0.025s, `L1109_split_paired_Ball_Sigma`
0.025s, `L1112_split_paired_Bex_Sigma` 0.039s, and
`set_L928_subset_image_iff` 3.979s -- against `set_L1610_Pow_Compl`
0.036s -> timeout.

Attribution (s11, ablation on `declared_rules`): without the two Sigma
rules L1610 solves at 88 branches / depth 3 / 0.038s and the three
Product_Type gains vanish; with them L1610 goes to 1181 branches /
depth 4 and overruns.  L1031 solves either way -- it is the
`unfolding Sigma_def` simp pass, not the rules, and the recipe
diagnostic confirms `source_SigmaE` is withheld there as the
self-analogue.

Safe vs unsafe (s10): safe is right and Isabelle's class is right.
Unsafe gives L1082/L1109/L1112 timeouts and swaps which sets goal dies
(L928 timeout, L1610 0.042s).

Root cause: `Pow_Compl` is `Set.thy:1610` and `Sigma` is
`Product_Type.thy:1005`; Product_Type imports Fun, Fun imports Set.
Isabelle's proof never had those rules.  The measurement handed the
same flat ambient set to every goal.  Owner chose "Theory-ordered
ambient context".

Implemented: `benchIsabelleAmbient.{declaring_theories,ancestry,
in_scope,location}` (import closure read off Isabelle2025-2),
`benchAmbient.{declaration_sites,declaration_site,arguments_at}`,
`benchRecipe.resolver.ambient : string -> method_arg list` and
`to_recipe {goal, source}`, `benchDerive.recipe_of`/`self_supplied_of`
taking the source line.  Two regression checks in
`benchmarks/selftest.sml`, both ablation-validated separately
(neutralising the first so the second could run).

Measurement (s12, per family): classical, linarith, presburger,
algebra, sets all exit 0 -- the 338 Set.thy goals lose 51 List.thy and
19 String.thy definitions and the Map.thy rule with no drift at all,
and L1610 keeps its proof.  listmap 468 vs 474 expected: +4 (the Sigma
gains) and -10 --- L1085_Times_eq_cancel2, L1115/L1118 Sigma_Un_distrib,
L1121/L1124 Sigma_Int_distrib, L1127/L1130 Sigma_Diff_distrib,
L1159_times_eq_iff, L1184_sing_Times_sing, L1241_member_product.

Diagnosis of the -10: Isabelle declares more than the two classical
rules about the withheld Sigma -- `mem_Sigma_iff [iff]` at :1069 above
all, then Sigma_empty1/2, UNIV_Times_UNIV, Compl_Times_UNIV1/2,
Collect_case_prod, split_paired_Ball/Bex_Sigma, Times_empty,
fst/snd_image_times, insert_Times_insert, all [simp].  The corpus used
to get all of that for free from the inlined projection body.  s13
measures `mem_Sigma_iff` alone.

## D-76 (2026-09-11): an ambient [iff] declares into both halves

s13 (mem_Sigma_iff as a rewrite) recovered 2 of the 10: listmap 470 vs
474.  The remaining 8 are all `by blast` or `blast elim:`, and blast
reads no simpset -- so a declaration carried as a rewrite alone reaches
them only through the harness's blast "unfolding" pre-pass, never as a
rule.  Isabelle's `[iff]` is one attribute with two effects: the
equivalence goes to the simpset, the rules derived from it to the
claset.

Implemented: `benchLib.IffAdd of named_thm`, `iff_argument`,
`argument_reaches` (claset-only args to claset methods, simpset-only to
simpset methods, an [iff] to either), `benchAmbient.iff_declarations`
(map_add_None, rel_image_singleton, mem_Sigma_iff -- the three mined
entries Isabelle declares [iff]) and `ambient_argument`.

Two defects found by the first run and fixed:

  * `class_args` may pass `clasetLib.Iff` on, because a clasimp front
    end holds a simpset; `classical_arg` and `blast_arg` may not ---
    `clasetLib.invocation_facts` raises "Iff marker requires a tactic
    with a simpset", which is right and matches Isabelle (its
    `cla_modifiers` are intro/elim/dest/del, with `iff` only in
    `clasimp_modifiers`).  An ambient [iff] is a *theory declaration*,
    not a method modifier, so `benchLib.iff_markers` expands it through
    `clasetLib.iff_rules` into the derived intro/elim/dest markers for
    a claset-only front end.
  * `simp_arg` returned NONE for an IffAdd, which silently dropped the
    simpset half from `simp`, `force`'s prepare pass and blast's
    unfolding pass.  That is what broke the D-75 regression check:
    `Product_Type.thy:1082` stopped closing `ambient_order_goal`.

New regression check "an ambient [iff] reaches a method that reads no
simpset": `by safe` over two `source_rel_image` singletons at
List.thy:9999.  `Image_singleton_iff` is declared [iff] and nothing
else, safe never simplifies, so the claset half is the only route.
Ablation-validated (`classical_arg (IffAdd _) = []` -> FAILED).

Also: `crossed_arg` now crosses an IffAdd like a RewriteAdd, and
selftest's local `argument_theorem`/`argument_name` gained IffAdd
clauses (a missing clause there is a runtime Match, not a warning).

## D-77 (2026-09-11): a primitive set operation is carried by its
## membership rewrite, not by its definition

The remaining 8 of the D-75 -10 were all `by blast`, and all of them
carried a `UNION`, `INTER` or `DIFF` in the domain argument of
`source_Sigma`.  With `HOLBENCHBLASTRESIDUAL=1` the goal the tableau
receives for `product_type_L1115_Sigma_Un_distrib1` is

    !p_1 p_2.
      (p_1,p_2) IN source_Sigma {x | x IN v_I0 \/ x IN v_J0} v_C0 <=>
      (p_1,p_2) IN source_Sigma v_I0 v_C0 \/
      (p_1,p_2) IN source_Sigma v_J0 v_C0

-- the union has become a set comprehension.  Bisection: the same
`SET_EQ_TAC THEN SIMP_TAC (clean_simpset goal) []` composition run by
hand leaves `v_I0 UNION v_J0` standing.  The difference is
`simp_controls`, which the hand composition did not pass: its
`translation_base` fragment carried `pred_setTheory.UNION_DEF`,
`INTER_DEF` and `DIFF_DEF` as unconditional rewrites.

Root cause: those are *definitions*.  Isabelle's Set.thy carries the
membership rewrites -- `Un_iff`, `Int_iff`, `Diff_iff` are `[simp]`
there -- and not the defining equations, and the difference is not
cosmetic.  Unfolding a definition replaces the operator by a
comprehension, and every rule that takes a union apart, in the claset
and in the simpset alike, keys on the operator.  Where the union sits
under a constant no membership rewrite reaches into -- `Sigma (I UNION
J) C` -- the comprehension is lost work, and blast is left with a goal
it has no rule for.  The old inlined Sigma spelling hid this: with the
projection body in the goal the membership rewrites reached the union
and put it back.

Fix: `benchLib.primitive_definitions` pairs each definition with the
membership rewrite Isabelle states it by, and `withheld_primitives`
supplies a definition exactly where the goal being measured *is* that
membership rewrite -- which withholds it and leaves the definition the
only thing to reason from.  `simp_controls` therefore takes the goal.
`set_L690_Int_iff`, `set_L717_Un_iff` and `set_L743_Diff_iff` are the
goals that need it, and they still solve (0.006s, 0.005s, 0.006s).

Recovered 8 of the 10: L1115 0.050s, L1118 0.084s, L1121 0.096s,
L1124 0.064s, L1127 0.050s, L1130 0.049s, L1159 0.253s, L1184 0.009s.
Still open: `product_type_L1085_Times_eq_cancel2` (timeout) and
`product_type_L1241_member_product` (the inlined `product` spelling).

New regression check "a set operation the goal does not state survives
the blast pre-pass": `source_Sigma (A DIFF (B DIFF A)) C = source_Sigma
A C` at Product_Type.thy:9999, `by blast`.  It has to be a set
*equality* -- a `SUBSET` goal never reaches the pre-pass, because
`SET_EQ_TAC` declines it and the `TRY` swallows the whole composition;
the first draft was a `SUBSET` and passed under the ablation.
Ablation (`withheld_primitives` returning every definition
unconditionally): the row FAILED, selftest exit 1; restored, exit 0.

Probe note: a probe that loads only `benchDerive` has no definitional
context or correspondences installed and times out on *every* one of
these goals, ablated or not.  `length benchListMap.goals` at the top of
the probe is what makes its image comparable to the selftest's.

## D-78 (2026-09-11): `product` is a constant, like every other `×`

`product_type_L1241_member_product` and `list_L8687_product_code` were
the last two goals carrying the inlined projection body D-73 retired
everywhere else.  Isabelle's Product_Type.thy:1238 has

    qualified definition product where [code_abbrev]: "product A B = A * B"

and `member_product` is `by (simp add: product_def)`.  The translation
inlined `product_def` and then inlined the `Sigma` its right side
unfolds to, so the lemma stated a Sigma against its own unfolding: with
D-73 spelling the right side `source_Sigma`, the two sides stopped
matching and the goal was lost.  `list_L8687_product_code` carried the
same body.

Fix: `parityTranslation$source_product_def` (a Definition, as Isabelle's
is, so it is withheld from the ambient simpset), a mined introduction
row at Product_Type.thy:1238, `benchNames` resolving `product_def` and
`Product_Type.product_def` to it instead of `Inlined`, and both goals
re-spelled through the constant.  The methods name `product_def`, so
each recipe carries the definition and unfolds it exactly where
Isabelle does.  Measured before committing to it: L8687 in the
`source_Sigma` spelling solves in 0.092s, so nothing rested on the
inlined body.

A6: the List/map goal-term pin moves E668BCC8 -> 9CB5FD16.

## L1085: an ambient safe elim the tableau pays for and cannot use

`product_type_L1085_Times_eq_cancel2` (`by (blast elim: equalityE)`) is
the one goal D-73 cost that is not recovered.  Attribution, by ablating
the recipe's arguments one at a time (searchWork figures):

    equalityE only                       timeout  depth 19, 17927 branches
    equalityE + mem_Sigma_iff            0.091s   depth  4,    25 branches
    equalityE + mem_Sigma_iff + SigmaI   0.074s   depth  4,    25 branches
    equalityE + mem_Sigma_iff + SigmaE   timeout  depth 12,  8226 branches
    all four (the ambient set)           timeout  depth 12,  8226 branches

So `source_SigmaE` alone is what stops it.  It is `[elim!]` in Isabelle
and safe here, and D-75's s10 already settled that safe is the right
class (unsafe costs L1082/L1109/L1112).  Isabelle's blast proves the
goal with the same four rules.

Mechanism: `SigmaE` splits every Sigma membership into two fresh
parameters and an equation between the member and their pair.
`blastSearch`'s `destEqWith` orients an equation only when one side is
a `Skolem` or an `Fvar`; `(?p_1,?p_2) = (x,y)` is neither, so the
equation is never substituted and the forced safe step is pure cost.
The goal turns on a witness -- the second component, named only by the
side hypothesis `x0 IN C` -- and the search no longer reaches it inside
the deepening budget.  Micro-probes confirm the step itself is cheap
where the equation is not needed (`(a,b) IN Sigma A B ==> a IN A` is
11 inferences with SigmaE) and that the core subset inference is 7
branches with any rule set: the cost is the unusable equation, not the
rule.

Registered as `benchLibraryShortfalls.safe_elim_eigenvariable_equation`,
EngineLimitation, 2026-09-11.  Fixing it means teaching the tableau to
decompose an equation between two applications of the same constructor
(Isabelle carries `prod.inject [iff]` for exactly this; adding
`PAIR_EQ` as a recipe argument was measured and does not reach the
premise, so the fix is in the search and not in the seeds).

## D-71 measured (2026-09-11): what a propositional normal form costs

Isabelle states `conj_ac`, `disj_ac` and `eq_ac` in HOL.thy and
declares none of them `[simp]` (HOL.thy:1059-1079), so the note's
premise holds: this would be a strength addition, not parity.

Measured on the four residuals, with the fragment in `arith_ss`:

    AC of /\ and \/ only          L5012 closes; the other three do not
    AC + EQ_SYM_EQ                L5001, L5012, L111 close
    tautLib.TAUT_PROVE / DECIDE   L5012 only

`L5008` (`0 < n ==> P a <=> P a \/ n = 0`) closes under none of them:
it needs `n = 0 <=> ~(0 < n)` as well, which is arithmetic and not a
propositional step.  A propositional closer that fires only to `T` --
the design that would change no term -- reaches only `L5012`, because
`L111`'s two spellings differ under an existential and `L5001`'s differ
inside an atom, and both want a rewrite that goes everywhere rather
than a decision at the top.

Cost, measured by putting the fragment in `derive_clasimp_ss` and
running `src/auto/clasimp`'s own selftest:

  - AC alone: one failure, and it is a spelling assertion -- "two
    equations are still matched up by their last element" expects
    `xs = ys /\ x = y` and gets `x = y /\ xs = ys`.  The cancellation
    it is about still happens.  Its neighbour "what cancelling leaves
    is spelled the way the source states it" would move the same way.
  - AC + EQ_SYM_EQ: "AUTO_TAC reads [arith] facts dynamically and
    leaves the set clean" fails.  That check asks the tactic to *fail*
    on `x ** 2 <= y |- MIN x y = x` without the fact in scope, and with
    the orientation rewrite ambient the tactic reorients the equation
    instead, which is progress.  The contract is not violated -- AUTO
    fails exactly when nothing changed, as Isabelle's does -- but an
    ambient orientation makes roughly half of all stuck equation goals
    into non-closing successes.

That is the trade to put to the owner, and the corpus delta for the
AC + EQ_SYM_EQ form is still to be measured on a quiet host (the
genparity run for the Sigma/ambient-context batch was in flight).

The experimental patch is kept at `d71_ac_only.patch` in the session
scratchpad; the tree is back at HEAD.

## D-71 settled by measurement (2026-09-11): an ambient AC breaks the
## conjunctive congruence

Putting the fragment in `derive_clasimp_ss` and rebuilding the layer
fails the translation theory's own build, at

    Theorem source_set_zip
      simpLib.SIMP_TAC (clasimpLib.clasimp_ss ())
        [... source_el_zip_min, source_fst_el_zip_min,
         source_snd_el_zip_min, simpLib.Cong source_rev_conj_cong]

leaving

    index < LENGTH xs /\ index < LENGTH ys /\
    p_1 = xs[index] /\ p_2 = ys[index]

unclosed.  **AC alone does it** -- the `EQ_SYM_EQ` half is not needed
for the failure.  The reason is the congruence: `rev_conj_cong` carries
the left conjuncts into the right one's context, which is how
`index < LENGTH xs` is in scope when `EL index (ZIP (xs,ys))` is
reduced, and reordering the conjunction is exactly what takes that
context away.  Isabelle does not declare `conj_ac` simp for the same
reason -- its own `conj_cong` reasoning would go the same way -- so the
"fair strength addition" reading of the note was wrong: an ambient
propositional AC is not a free addition, it is in direct conflict with
the context mechanism both provers use, and the corpus names
`rev_conj_cong` itself.

What is still open is a step that *decides* rather than rewrites: close
a boolean equivalence whose two sides have one statement normal form,
firing only to `T` and changing no term otherwise.  `benchLib` already
computes such a normal form for the circularity guard
(`statement_normal_form`).  That reaches `L5001`, `L5012` and `L111`
if their two sides do normalise alike, and cannot reach `L5008`, whose
gap is arithmetic (`n = 0 <=> ~(0 < n)`) and not propositional.

## map_L810: what Isabelle's `force` does that ours does not (2026-09-11)

Measured in Isabelle2025-2 itself, on the split goal
`dom m1 \<inter> dom m2 = {} ==> m1 a = Some b ==> (m1 ++ m2) a = Some b`
(sessions under `scratchpad/isaprobe`):

    using map_add_comm by force            closes
    using map_add_comm by fastforce        closes
    using map_add_comm [of m1 m2] by simp  closes
    by (metis map_add_comm map_add_find_right)  closes
    by force                               fails
    using map_add_comm by simp             fails
    using map_add_comm by auto             fails
    using map_add_comm by (clarify, simp)  fails
    using map_add_comm by blast            600s timeout
    using map_add_comm by best             600s timeout

`blast` and `best` both time out, so the tableau is not where Isabelle
closes it either.  What separates `force`/`fastforce` from `best` is
`Provers/clasimp.ML`'s `addss`: `force_tac` runs
`Classical.first_best_tac (addss ctxt)`, and `addss` is
`Classical.addbefore "asm_full_simp_tac"` -- the simplifier as an
unsafe wrapper, run at every unsafe step of the classical search.  So
the closing sequence is: the search instantiates the inserted
`map_add_comm` at the goal's own `m1`, `m2`; the wrapper's simplifier
then reads that instance as a rewrite and turns `m1 ++ m2` into
`m2 ++ m1`; `map_add_find_right` (`[simp]`, conditional on
`n k = Some xx`) closes what is left.  `map_add_comm [of m1 m2] by simp`
closes for exactly that reason and is the cheapest witness of it.

The instance matters.  Stated schematically the rule is permutative and
both simplifiers refuse it in the increasing direction; instantiated at
Isabelle's *fixed* `m1` and `m2` it has no schematic variables left, so
it is not permutative and rewrites left to right, and it cannot loop
because its left-hand side no longer occurs afterwards.

HOL4 has no Free/Var distinction, so the same instance still reads as a
variable permutation (`Cond_rewr.is_var_perm` quantifies over all free
variables) and the ordered-rewriting guard refuses it.  That is the
gap, and it is upstream of the corpus: the guard is right about a
schematic rule and wrong about an instantiated one, and HOL4 has no way
to tell them apart.  `Cond_rewr.COND_REWR_CONV_WITH_CONTEXT` already
has the escape -- a **bounded** rewrite bypasses the permutative check
(`isperm andalso ... andalso not bounded`) -- so offering an
instantiated permutative equation as a bounded rewrite is the shape a
fix would take.

Measured on our side (`d79probe`, 30s budget): the full recipe times
out; dropping the `map_add_comm` fact makes it *fail* rather than run
out, so the fact is what the search is spending on; declaring
`source_map_add_SomeD` safe (Isabelle's `[dest!]`) changes nothing.
`AUTO_TAC` leaves

    m1 p1 = SOME p2,
    !x. (?y. m1 x = SOME y) ==> m2 x = NONE,
    !l r. (!i. (?y. l i = SOME y) ==> r i = NONE) ==>
          source_map_add l r = source_map_add r l
    |- source_map_add m1 m2 p1 = SOME p2

which is the residual that instance would close.

Note also that `benchAmbient`'s rationale for carrying
`source_map_add_SomeD` unsafe describes it as "a safe elimination whose
major premise is entirely schematic".  Its major premise is
`source_map_add left right key = SOME value`, which names two
constants; the Pow_Compl measurement the paragraph cites was of a seed
rule of that shape, not of this one.  The unsafe reading may still be
right on its own measurement, but the reason given for it is not.

## Permutative instances: what HOL4's Free/Var analogue actually is (2026-09-12)

Isabelle's ordered rewriting is refused for a schematic permutative
rule and allowed for its instance at fixed terms.  The first attempt
here was to hand the simplifier `Ntimes instance 1` -- a bounded
rewrite bypasses `Cond_rewr`'s permutative guard.  That does not work
as stated, and the reason is the point of the whole exercise: a term's
free variables are *not* fixed in HOL4, so the "instance"
`a - b = b - a` is matched by `HO_PART_MATCH` against `x - y` just as
the schematic rule was, and the bound is spent on the rule's own
statement inside the assumption.  Measured: with the permutative
assumption present the goal needed `Ntimes ... 2`, without it
`Ntimes ... 1`; the simplifier trace shows the extra firing rewriting
`x - y` in the assumption.

HOL4's Free/Var distinction is at the level of a *theorem*, not a term:
`PART_MATCH` and `HO_PART_MATCH` compute `lconsts` as the intersection
of the pattern's variables with `Thm.hyp_frees`, so a variable free in a
hypothesis cannot be matched away.  Discharging the rule's conditions
from the goal's own assumptions is therefore exactly Isabelle's
instantiation: the terms the condition speaks of become local constants,
and the rewrite applies only at the redex.  A rule with no condition to
discharge yields nothing, which is right -- Isabelle refuses an
uninstantiated permutative rule too.

The instance is still `is_var_perm`, so it goes in bounded, once per
occurrence of the redex.  Landed in `clasimpLib.asm_full_simp` (the
unsafe wrapper's step, which is where Isabelle's `addss` sits), with
two clasimp selftest checks and an ablation: with the pass removed,
`AUTO_TAC` raises `CHANGED_TAC: no change` on the positive goal.

map_L810 itself: the residual branch *does* now get the rewrite (trace
shows `source_map_add v_m10 v_m20 = source_map_add v_m20 v_m10` offered
and applied), but the corpus goal still times out on its recipe -- the
budget goes on the set-extensionality search around it, not on this
step.  So the root cause is addressed and the goal stays a shortfall
for a separate, measurable reason.

### map_L810 after the instance mechanism (2026-09-12)

Measured, not inferred:

- `probe813`: goal `m1 p1 = SOME p2`, dom-disjointness, `map_add_comm`
  |- `source_map_add m1 m2 p1 = SOME p2`, with
  `source_map_add_find_right` supplied as the ambient rule.  Both
  `FORCE_TAC` (the assigned tactic's engine) and `AUTO_TAC` close it,
  0 goals, after the trace reports
  `permutation instances: source_map_add v_m10 v_m20 = source_map_add v_m20 v_m10`.
  Without the ambient rule (`probe812`) the same goal leaves exactly
  `source_map_add v_m20 v_m10 p1 = SOME p2`, i.e. the commutation is
  the only step the fact has to contribute.
- `focus810b`: the whole corpus goal still times out at
  `HOLBENCHBUDGET=300`, ten times the measurement's 30 s.  So the
  remaining cost is not "slow but solvable"; it sits in the set
  equality the goal is stated as, not in reaching the fact.
- The old note's "4254 branches and 17349 inferences at depth 8" could
  not be reproduced (`HOLBENCHBLASTRESIDUAL=1 HOLBENCHBLASTTRACE=1`
  emits no such lines), so the restated note quotes no counts.

The shortfall stays registered; its cause is restated, not retired.

### list_L4707 / L4781 under the ambient claset (2026-09-12)

Measured, not inferred.  Goal: the assumptions the recipe supplies
(`foldr_fold` at `remove1`, `remove1_commute`) with conclusion
`source_foldr source_remove1 = source_fold source_remove1`.

- Ours, layer claset only (56 rules): closed, 52 expansions, 0.15 s.
- Ours, seeded claset (325 rules): no proof; 11 586 expansions in 30 s,
  and the corpus recipe still fails at a 300 s budget.
- Isabelle 2025-2, full `Main` claset, `Clasimp.fast_force_tac` with a
  counting `step_tac`: **293 steps, 0.37 s** (removeAll twin 1.44 s).
  So the per-step cost is comparable (ours ~2.5 ms, Isabelle ~1.3 ms);
  the divergence is the number of nodes, not the cost of one.
- `AUTO_TAC` closes the seeded goal in 1.42 s through the tableau
  backend (depth 4, 2794 inferences).  `FORCE`, `BESTSIMP`, `SLOWSIMP`
  all time out like `FASTFORCE`.

Where the two searches fork (rule trace at classical level 4 against
Isabelle's state dump): both start `allE`, then `impCE`.  At the third
rule application Isabelle keeps unpacking the quantifiers and reaches
its contradiction; ours takes the seeded `MEM ?x (REPLICATE ?n ?y)`
elimination, binding the still-undetermined list metavariable to
`REPLICATE ?n ?y`, and explores that subtree instead.  Isabelle cannot
take that step: `in_set_replicate` is `[simp]` there, so no such rule
is in its claset at all.

Seed declarations that promote to the claset what Isabelle keeps out
of it (checked against the local Isabelle sources):

| seed | Isabelle | there | here |
|---|---|---|---|
| `MEM_FILTER_AUTO` | `set_filter` List.thy:1351 | simp | iff |
| `MEM_REPLICATE_AUTO` | `in_set_replicate` 4947 | simp | iff |
| `REPLICATE_NIL_AUTO` | `replicate_empty` 4977 | simp | iff |
| `APPEND_EQ_APPEND_EQ_AUTO` | `append_eq_append_conv` 968 | simp | iff |
| `LIST_REL_CONS1/2_AUTO` | `list_all2_Cons1/2` 2987,2991 | none | iff |
| `EVERY_MEM_AUTO` | `Ball_set` 8593 | code | iff |
| `FORALL_PROD_AUTO`, `EXISTS_PROD_AUTO` | `split_paired_All/Ex` Product_Type.thy:520,524 | simp | iff, deliberately (documented in the seed) |

Dropping both halves of the misaligned iffs from the claset does *not*
close the goal: the search then reaches states where a single expansion
costs ~164 ms (183 expansions in 30 s), so the membership rules were
masking a second bottleneck rather than being the whole of it.  The
alignment is therefore a parity-accuracy question in its own right, not
a fix for this goal, and it is the owner's call.

### Guess-free candidate order: implemented, measured (2026-09-12)

Owner decision "order guess-free steps first" implemented in
`clasetStep`: a candidate is a *guess* when it leaves an unknown the
node's goals already carry standing for a term built out of the rule's
own fresh metavariables (`guessed_meta`); the fast rung reads its
classes guess-free-first
(`[guess-free inst, guess-free unsafe, guessing inst, guessing unsafe]`
under the existing `first_nonempty` cut), the slow rung and the depth
rung defer the guesses stably, and a node with no undetermined unknown
takes the plain rung unchanged.

First attempt deferred only *within* `first_nonempty [inst, unsafe]` and
measured as a no-op (11 497 expansions vs 11 631).  Reason, from the
level-4 candidate trace: the four guessing candidates at the fork are
all `inst_cascade` results -- the seeded `[iff]` membership rules are
*safe* rules applied in Unify mode -- so the ORELSE cut kept the
guess-free `unsafe_cascade` alternatives out of reach.  Ordering the
classes across the cut is what makes the mechanism bite.

It bites, and it is still not enough.  With the classes ordered the
search leaves `MEM left ?817` / `MEM right ?817` alone and works the
conclusion (nodes 3-12 of the trace: `EQ_EXT`, `o_THM`, down to
`remove1 right (remove1 left x'') = remove1 left (remove1 right x'')`)
instead of guessing `?817 := REPLICATE ?n ?y` at node 4.  The goal
still times out: at node 12 the cited `remove1_commute` instance is no
longer among the assumptions, the guess-free class is empty, and the
rung falls through to the guesses again (`?817 := REPLICATE ...`, then
`FILTER ...`, then `[]`).

Remaining cause to work, one level down: the ∀-fact is consumed at its
first instantiation (fast mode has no `dup` rung, matching Isabelle's
`step_tac`), and the metavariables that instantiation creates cannot
later be bound to eigenvariables introduced after them, so a branch
that instantiates the fact before `EQ_EXT` introduces `x''` is doomed
-- and the doomed branch is exactly where the guessing regress has no
guess-free competition, so depth-first search never returns from it.

### Both guesses counted: L4707 / L4781 won (2026-09-12)

The remaining cause above is the *second* way a step leaves an unknown
undetermined, and the criterion did not see it: instantiating the ∀-fact
at metavariables of its own settles nothing the goal fixes, yet
`guessed_meta` read only "refines an unknown the goal already carries".
Extended to also count a created metavariable that survives undetermined
in the step's children (`#1 (direct_result direct)`), the instantiation
becomes a guess, `EQ_EXT` goes first, and the doomed branch is not
entered at all.

Measured under the seeded (ambient) claset, 30 s budget:

| goal | before | after | Isabelle |
|---|---|---|---|
| `list_L4707_foldr_fold_remove1` | timeout, 10 753 expansions | closed, 9 expansions, 0.368 s | 293 steps, 0.37 s |
| `list_L4781_foldr_fold_removeAll` | timeout, 10 770 expansions | closed, 9 expansions, 0.059 s | 1.44 s |

Ablation (the children clause removed, `List.exists refines metas`
alone): the synthetic test fails and both goals time out again at
10 753 / 10 770 expansions.  Classical selftest 203 OK;
`bin/build -t --seq=tools/sequences/upto-auto` exit 0.  Shortfall
`search under the ambient claset` retired.

Structure of the rung, unchanged by the extension: the cut stands at a
node carrying no undetermined unknown (`first_nonempty [inst, unsafe]`),
and where every unifying alternative guesses, the guess-free unsafe
steps are offered in front with the guesses behind them.  Widening that
to "offer the whole rung wherever the goal carries unknowns" was
measured and is worse: both goals time out, the extra alternatives
widening the deeper subtrees.

### list_L1213: the union membership rules were missing (2026-09-12)

Measured, not inferred.  The recorded cause ("blast needs a pass
Isabelle does not run") was wrong: the goal was not expensive, it was
unreachable.

- `l IN set xs, xs IN A |- l IN BIGUNION (IMAGE set A)` under the
  recipe's claset: **fails in milliseconds**.  Nothing in the ambient
  claset says anything about a membership in a BIGUNION.
- Isabelle's claset carries four such rules (Complete_Lattices.thy @
  f7e02b7e): `UnionI [intro]` :950, `UnionE [elim!]` :955,
  `UN_I [intro]` :1055, `UN_E [elim!]` :1060.  `Union_iff` is [simp]
  beside them, which is where ours lived: the blast recipe's
  simplification pass was carrying the goal until the pass was gated
  away, which is why the goal was once counted as a solve.
- Decomposition under the ambient claset: `inj_onD` alone closes
  (0.017 s); the inner `INJ f (set xs UNION set ys) UNIV` closes once
  the union rules are present (0.489 s); the membership is the only
  step that fails.

Seeded (owner decision: the faithful mirror, all four) in
`pred_setAutoSeedScript`.  Measured on the goal itself:

| claset | fixed depth 10 | recipe (iterative deepening, 30 s) |
|---|---|---|
| ambient | no proof | timeout, 37 144 branches |
| + indexed pair only | closed 6.98 s | **closed 6.88 s** |
| + all four | closed 13.70 s | timeout, 45 branches at depth 4 |

So with the faithful set the proof is *found* well inside the budget at
a fixed depth, and the deepening never gets there: exhausting the
depth-5 iteration costs more than the whole depth-10 search.  The
shortfall stays, with that as its cause, and the next root cause to
work is the cost of exhausting a shallow iteration -- the depth charge
itself is Paulson's (`lim - 1` per unsafe rule, more when it
instantiates), so what to look at is the breadth an exhausted shallow
iteration is asked to cover.

### list_L1213: the deepening pays for levels Isabelle never exhausts (2026-09-12)

Measured against Isabelle itself (`Blast.depth_tac` at fixed `lim`,
`~/.local/opt/Isabelle2025-2`, session HOL, same rules the method
names):

| lim | Isabelle | ours (ambient + supplied) |
|---|---|---|
| 3 | no proof, 0.001 s | no proof, 0.002 s, 7 branches |
| 4 | no proof, 0.006 s | no proof, 0.009 s, 25 branches |
| 5 | **closed, 0.004 s** | no completion in 120 s |
| 6-8 | closed, 0.004-0.009 s | -- |

So the shallow iterations are not inherently expensive: Isabelle
exhausts lim 4 in 6 ms with the same rules in its claset.  What
differs is that Isabelle *finds the proof at lim 5*, and iterative
deepening never exhausts the level at which it succeeds.  Our proof
needs a larger lim, so the deepening is asked to exhaust exactly the
levels Isabelle skips.

Which rule makes that exhaustion unaffordable, at fixed lim 5 (60 s):

| claset | outcome |
|---|---|
| indexed pair only (`UN_I`/`UN_E`) | no proof, 20 branches, 0.005 s |
| indexed + plain elim | no proof, 20 branches, 0.004 s |
| indexed + plain intro (`UnionI`) | no completion |
| all four | no completion |

`BIGUNION_I_AUTO` is the amplifier: its second premise is
`item IN ?s` with the set undetermined, and every membership
introduction in the claset unifies with that.  Isabelle's `UnionI` has
the identical shape and the identical subtree -- it just never has to
enter it.

Not the cause: `INJ_DEF_AUTO`.  Dropping the ambient unfolding of
`INJ` (which Isabelle does not have -- `inj_on_def` is not a claset
rule there, and `inj_onI` is `[intro?]`, which does not declare) leaves
lim 5 through 8 unfinished at 60 s each.

Correction to the paragraph above: `INJ_DEF_AUTO` *is* implicated, and
the earlier reading of its ablation was wrong.  Dropping it with the
whole union set still leaves lim 5 unfinished, but that is the plain
intro's subtree, not the depth.  With the indexed pair alone:

| claset | lim 5 | lim 6 | lim 7 | lim 8 |
|---|---|---|---|---|
| ambient (INJ unfolded) | no proof | no proof | no proof, 0.186 s | no proof, 0.344 s |
| ambient minus `INJ_DEF_AUTO` | **closed 0.012 s** | closed 0.017 s | closed 0.025 s | closed 0.031 s |

Isabelle closes the same goal at lim 5 in 0.004 s.  So the ambient
unfolding of `INJ` is what puts our proof out of the deepening's reach:
`inj_on` is opaque to Isabelle's claset (`inj_on_def` is not declared,
and `inj_onI` is `[intro?]`, which does not add to the claset), so its
`inj_onD` is one unsafe step, while ours replaces the hypothesis with
two quantified conjuncts that must then be instantiated.

Exhaustion cost of the same false goal (`INJ (MAP g) A UNIV` from the
same hypothesis), same supplied rules:

| lim | Isabelle | ours |
|---|---|---|
| 3 | 0.001 s | -- |
| 4 | 0.006 s | -- |
| 5 | 0.035 s | (measuring) |
| 6 | 4.166 s | -- |

Claset sizes: Isabelle's `Main` claset carries 630 declarations (231
safe intro, 153 safe elim, 87 unsafe intro, 19 unsafe elim); our
ambient claset carries 327.  So the fan-out is not ours being
over-seeded.

Where the exhaustion cost actually comes from, measured on both sides.
Isabelle's depth charge for an instantiating step is
`lim - (1 + log4 (number of rules the net returns for this formula))`,
and ours is the same expression.  The counts are not:

| query | Isabelle | ours |
|---|---|---|
| `?x IN ?s`, unsafe intro | 18 | 4 |
| `?x IN ?s`, safe intro | 36 | 14 |
| `?x IN BIGUNION (IMAGE set A)`, unsafe intro | 2 | 2 |
| whole claset | 630 | 334 |

So at the wildcard node Isabelle charges `1 + log4 18 = 3` and we
charge `1 + log4 4 = 2`.  One charge less per step in a subtree whose
branching is ~100 is the whole difference: exhausting lim 5 on the
false goal costs Isabelle 0.035 s and us more than 900 s.

Ablation (`instantiationPenalty n = 2 + log4 n`, engine rebuilt):
the lim-5 exhaustion drops from >900 s to **0.011 s**, 49 branches --
the mechanism is confirmed.  It is not the fix: the same extra charge
prices the real proof out of lim 5 (no proof, 225 branches) and the
deepening then stalls exhausting lim 6.  A uniform bump moves the wall
up a level.

Isabelle's 18 unsafe membership introductions are `UnionI`, `UN_I`,
`image_eqI`, `vimageI`, `UNIV_I`, `ImageI`, `IdI`, `DomainI`,
`RangeI`, `relcompI`, `r_into_trancl`, `r_into_rtrancl`, ... -- most of
the surplus is Relation/Transitive_Closure/Product_Type/Sum_Type
content that an opt-in per-theory seeding has no reason to carry.  So
the charge, ported faithfully, is calibrated to a library-wide claset
and reads differently under a sparse one.

## D-L1213 fix: rules are not selected where the formula is unknown

Owner decision (this window): *refuse to expand too-flexible goals*.
Implemented in `blastRule.sml` as a per-candidate test, not a
per-formula one.  Two versions were built and measured before the
third was kept:

1. *all arguments undetermined* (`?x IN ?s` only).  Blast selftest
   green, L1213 unchanged (lim 5 still >120 s): the offending formula
   is `item IN ?s`, whose element is a Skolem, so the guard never
   fired.
2. *candidates equal the bare head's candidates*.  Rejected: it is a
   claset-density test, not a selection test -- a claset holding one
   conjunction rule makes `?p /\ T` "unselective", and the cache test
   `cache keeps the newest alpha-equivalent entry` failed.
3. **kept**: a rule *guesses* for a formula when the formula holds an
   undetermined unknown at an argument where the rule's pattern is
   rigid.  A guessing rule with premises is dropped at acquisition; one
   that closes the branch outright (`x IN UNIV`) is kept, as is
   closure by unification, which runs before rules.  Claset-density
   independent, and it prices exactly the step that enumerates sets.

Measured on `list_L1213_inj_on_mapI` (fixed depths, 120 s budget):

| claset | before | after |
|---|---|---|
| all four union seeds, no `INJ_DEF_AUTO`, lim 5 | >120 s, no proof | **closed 0.016 s, 73 steps** |
| same, lim 8 | >120 s | closed 0.038 s |
| union seeds dropped, no `INJ_DEF_AUTO`, lim 5 | closed 0.012 s | closed 0.014 s |
| union seeds dropped, `INJ_DEF_AUTO` in, lim 8 | none 0.344 s | none 0.399 s |
| **full ambient claset (with `INJ_DEF_AUTO`), lim 5-8** | >120 s | **>120 s** |

So the union seeds are no longer a cost at all (Isabelle closes the
same goal at lim 5 in 0.004 s), and the remaining blocker on L1213 is
`INJ_DEF_AUTO[iff]`, which unfolds `INJ` ambiently where Isabelle
keeps `inj_on` opaque (`inj_on_def` is not a claset rule; `inj_onI` is
`[intro?]`, i.e. not automatic).  That is the next measurement.

Regression test: `unselective goals keep only the rules that close
them` in `src/auto/blast/selftest.sml` -- a goal `?x IN ?s` against a
claset holding `x IN s ==> x IN s UNION t` and `x IN UNIV` keeps only
the second; the control `x IN s UNION t` keeps the first.  Ablated
(`guessesMeasured` forced false, rebuilt): the test fails.

### Refusal was measured and replaced by a charge

Running the sets family at level 2 with the refusal in place lost four
goals and gained one:

| goal | refusal | why |
|---|---|---|
| `set_theory_L18`, `set_theory_L22` | timeout (also in isolation) | the proof *is* the choice of a set for the `!v` witness |
| `set_theory_L36` | timeout | same, over `BIGUNION (IMAGE ...)` |
| `set_L928_subset_image_iff` | timeout | `?B ⊆ IMAGE f ?A` has to be built |
| `set_L1610_Pow_Compl` | solved 1.597 s | was a budget shortfall |

So the choice has to stay available.  What replaced it (commit
"Charge a level for a shape chosen rather than matched"): a step whose
assignments leave a *branch* unknown bound to a term with a rigid head
is charged one level beyond `instantiationPenalty`; assignments to the
rule's own variables are matching and cost nothing extra.  Exported as
`blastSearch.guessedShape` beside the other focused heuristics.

Measured: `all4` exhausts lim 5 in 0.022 s (was >120 s) and lim 6 in
3.9 s; `all4-noINJDEF` closes at lim 5 in 0.016 s.  Regression tests in
`src/auto/blast/selftest.sml`: `a shape is chosen only outside the
rule's own variables` (the predicate) and `a chosen shape costs a level
and bounds the enumeration` (branches_created 12 at depth 5 and 87 at
depth 8, against 42 and 1095 with the charge ablated).  **All six
families re-measured at level 2 with no drift.**

### A duplicating elim replayed out of order (found under L1213)

Bisecting `list_L1213_inj_on_mapI` in the (refuted) INJ_DEF_AUTO-removed
configuration showed the search closing at limit 5 in 0.014 s while
`CS_BLAST_DEPTH_TAC` reported no proof: the single depth-5 proof had
`blastReconstruct.reconstructWith` returning `NONE`.  Instrumenting the
replay located the step -- the 73-step script died at step 21, an
elimination whose recorded major was 11 while the engine's matching
assumption sat at 10.

Cause, in `clasetRules.rev_dup_prem`: `REV_DUP_ELIM_RULE` pushed the
duplicated major to the inner end of a minor premise, past any
quantifier.  A replay goal discharges a premise's outer `!`-prefix and
the implication chain below it and leaves a further quantified premise
standing in the conclusion, so for a swapped introduction -- premise
`~r ==> (!x y. ...)` -- the duplicate never became an assumption at all.
`blastReconstruct.move_children` then moved the hidden `~F` to the back
instead of the major, and every assumption position below it was out by
one for the rest of the replay.  The fix stops the duplicate at the end
of the discharged prefix.

Failing-first regression tests: `reverse elim duplication stops above a
premise's inner quantifier` (`src/auto/rules/selftest.sml`, exact premise
shape) and `a duplicating elim replays a quantified premise in order`
(`src/auto/blast/selftest.sml`) -- the minimal reproduction is
`[!x1 x2. f x1 = f x2 ==> x1 = x2] |- ONE_ONE f` against a claset holding
only the `ONE_ONE` iff rules declared unsafe: the search finds a
three-step proof at depth 1 which did not replay.

L1213 itself is *not* closed by this.  Re-measured in the restored
configuration (INJ_DEF_AUTO back): the search reports no proof through
depth 6 (5.0 s) and does not finish depth 7 in 120 s, so the goal's own
cause is still the search space, not the replay.

### L1213 closed: INJ_DEF_AUTO becomes a rewrite only (2026-09-13)

`probeM` (recipe claset + ambient) at depth 5, goal
`list_L1213_inj_on_mapI`:

| ambient INJ rules | result |
|---|---|
| intro + dest (`[iff]`) | no proof d5/d6, budget exhausted d7/d8 |
| intro only | same |
| dest removed | proof, 283 steps, replay SOME, 0.571 s |
| both removed | proof, 73 steps, replay SOME, 0.048 s |

The blocker is the safe `__clasimp_iff_dest` half: it unfolds every
`INJ` assumption before the recipe's `source_inj_onD` can apply to it.
Isabelle states `inj_on` as a definition (`src/HOL/Fun.thy:140`,
classified `Definition` in `benchIsabelleAmbient.sml`) and declares it
to neither simpset nor claset, so the claset half was a divergence;
the simpset half is what the nine goals that name `inj_on_def` use,
because `benchNames.sml` resolves that citation to
`source_inj_on_def`, stated over `source_inj_on` and matching nothing
in goals written with `INJ _ _ UNIV`.

`Theorem INJ_DEF_AUTO[simp]` (was `[iff]`), measured at level 2 across
all six families: sets, classical, linarith, presburger, algebra clean;
listmap drifts by exactly one goal, `list_L1213_inj_on_mapI` newly
solved at 0.049 s.  No goal is lost in any family.  Its
`blast_needs_a_pass_isabelle_does_not_run` record is removed and
listmap re-runs clean.

### L1085 closed: the replay must honour the search's substitution side (2026-09-13)

Registered cause (`safe_elim_eigenvariable_equation`, EngineLimitation,
2026-09-11) was stale: the search *does* find a proof for
`product_type_L1085_Times_eq_cancel2` -- depth 4, 14 branches, 97
inferences, 0.011s, using the ambient pair-injectivity elimination.  The
kernel replay was what failed, with
`Replay failed at rule(plain,elim) ... the selected assumption misses the
major premise` on SigmaE, which `blastSearch.PROOF_FAILED` turns into
"blast search found no reconstructible proof".

Mechanism (instrumented `perform_with` probe):

  - the search records a `HypSubst` on the equality `meta1279 = first`;
    `blastSearch.destEqWith`'s `orient` (Skolem, then Fvar -- Isabelle
    `blast.ML:749--755` exactly) eliminates the RIGHT side, `first`;
  - a later `CloseContradiction` assigns `meta1279 := x`;
  - `clasetReplay.ground` then presents the equality as `x = first`, and
    `blast_hyp_orientation`'s left-first `suitable` test eliminates the
    LEFT side, `x` -- the reverse substitution.

    probe: `eq of step 15: recorded RIGHT first | now LEFT x  (x = first)`
           `eq of step 26: recorded RIGHT first' | now LEFT x (x = first')`

The recorded `changed` mask is imposed regardless, so the surviving name
and the assumption order diverge from the ones the rest of the script --
including the instantiated rules it replays -- was recorded against.

Fix: `hyp_subst_side = EliminateLeft | EliminateRight` recorded in the
`HypSubst` script step and threaded `blastSearch` -> `blastReconstruct` ->
`clasetStep` -> `clasetReplay`.  It is a *preference*, not a constraint:
the search orients a beta-reduced equality where the goal still has a
redex (`clasetGoal.from_goal` normalizes), so the recorded side can be
unsubstitutable at the kernel, and then the other side is the only
choice.  A hard constraint fails the pre-existing test "recorded
beta-redex hyp-subst and close replay exactly".

Result: L1085 solves in 0.109s; shortfall record removed.

### L2751 / L3014 / L3017 closed: ZIP's one-sided nil equations (2026-09-13)

`list_L2751_zip_Cons1` residual was `ZIP (v_x0::v_xs0,[]) = []`.
Isabelle's `zip` is primrec on its second argument, so `zip xs [] = []`
is simp there and `zip_Nil` / `zip_Cons_Cons` are declared beside it
(src/HOL/List.thy:174-176,2700-2703 @ f7e02b7e); only `zip_Cons`, the
case split, is simp del.  HOL4 exports `listTheory.ZIP`, which is the
cons/cons equation together with the nil/nil instance of the other two,
so a zip against a list empty on one side only stays whole.  Both
general equations are conjuncts of `ZIP_def`; seeded at `[simp]` as
`ZIP_NIL_LEFT_AUTO` / `ZIP_NIL_RIGHT_AUTO`.

Side effect of the same cause: `list_L3014_list_all2_Nil` and
`list_L3017_list_all2_Nil2`, whose cited `list_all2_iff` expands to a
`set (zip xs ys)` condition that the seeded equations now empty.
Measured: listmap gained exactly those three and lost none.

### L1569 root cause: premises stated as antecedents miss mut_impc

`by (simp add: concat_eq_concat_iff)` on List.thy:1542.  The cited rule
is conditional -- its two side conditions are the source lemma's second
and third premises -- and it applies to the first premise.  Isabelle's
`asm_full_simp_tac` runs mutsimp (`raw_simplifier.ML` `mut_impc`,
1382-1420), simplifying each premise with all the others, so the rule
fires on premise 1 with premises 2 and 3 discharging its conditions.

The layer already had that fixpoint -- `clasimpLib.asm_full_simp_config`
over `simpLib.GEN_GLOBAL_SIMP_TAC` -- but it is mutual over the goal's
assumptions, and a translated source result states its premises as the
antecedents of its conclusion, where HOL4's implication congruence
offers an antecedent only the antecedents before it.

Probes (faithful simpset: `mk_simpset (rev (ssfrags_of (clasimp_ss ())))`
with `set_cond_depth 40`, benchLib's safe solver and the linarith unsafe
solver -- rebuilding a simpset from its fragments drops the solvers and
the condition depth, and a probe that skips them measures nothing):

  - goal as stated, `FULL_SIMP_TAC`:          unchanged
  - goal as stated, `asm_full_simp`:          unchanged
  - `REPEAT DISCH_TAC` first, either of them: CLOSED

Fix: `imp_premises` in `simpLib.xsimptac_config` discharges the
conclusion's leading implications into the assumptions before the
fixpoint; `asm_full_simp_config` sets it, `cascade_simp_config` does not
(the cascade's own implication introduction gets there first).  The
corpus `Simp` recipe moves from `simpLib.FULL_SIMP_TAC` to
`clasimpLib.asm_full_simp`, which is the analogue of the method it
measures.

Result: `imp_premises` in `simpLib.xsimptac_config`, set by
`asm_full_simp_config` and not by `cascade_simp_config`; the corpus
`Simp` recipe now runs `clasimpLib.asm_full_simp`.  Six families
measured: L1569 gained, nothing lost.  Committed in 2cb2efb45; the
`zip against map` class is gone with its last member.

### Conditional list rewrites closed: three primrec cons equations (2026-09-13)

`conditional list rewrites` was TL, LAST and nub, and in each case the
equation Isabelle declares simp is one HOL4 states and declares nowhere,
or does not state at all:

  - `last (x # xs) = (if xs = [] then x else last xs)` is primrec at
    List.thy:70-71 and simp; HOL4 has it as `LAST_CONS_cond`, undeclared,
    and declares `LAST_CONS` instead, which settles a tail spelled `[]`
    or spelled as a cons and leaves a variable tail alone.
  - `remdups (x # xs) = (if x : set xs then remdups xs else x # remdups
    xs)` is primrec at List.thy:262-264 and simp; HOL4 has it as the
    second conjunct of `nub_def` and declares only the first.
  - `tl_append2` (List.thy:1007) is simp; HOL4 states no equation about
    `TL` of an append at all, so the seed proves it.

Seeded at `[simp]` as `LAST_CONS_COND_AUTO`, `NUB_CONS_AUTO` and
`TL_APPEND2_AUTO`.  Six families measured: L1010, L2100 and L4481
gained, nothing lost.  Committed in c3d9a36fc.

## L8236 root cause: the bound of an unfolded bounded existential is not context

`list_L8236_list_ex_cong` is `xs = ys ==> (!x. MEM x ys ==> (f x <=> g x))
==> (EXISTS f xs <=> EXISTS g ys)`, method `using that by (simp add:
list_ex_iff)`.  With `imp_premises` both antecedents are assumptions and
the cited `EXISTS_MEM` has fired on both sides, leaving

    [!b_x. MEM b_x ys ==> (f b_x <=> g b_x), xs = ys]
    |- (?e. MEM e ys /\ f e) <=> (?e. MEM e ys /\ g e)

Isabelle closes this because `list_ex_iff` states `list_ex P xs` as
`Bex (set xs) P` and `bex_cong_simp` (Set.thy:471) is a default
congruence: the body is simplified with `x : set ys` in context, so the
cited premise rewrites `f e` to `g e`.  HOL4's `EXISTS_MEM` states the
same thing unfolded, `?e. MEM e l /\ P e`, and the layer's CONGWEAK
fragment carried `RES_EXISTS_CONG` -- which matches only the `RES_EXISTS`
spelling -- so nothing offered the body its bound.

Probed four candidates on a faithful simpset (benchLib's `clean_simpset`
rebuild) with `EXISTS_MEM` supplied:

| candidate | result |
| --- | --- |
| baseline | residual, both sides untouched |
| `(!x. P x <=> Q x) ==> (!x. Q x ==> (f x <=> g x)) ==> ((?x. P x /\ f x) <=> (?x. Q x /\ g x))` | rewrites `f e` to `g e` but leaves `(\e. MEM e ys) e` |
| `boolSimps.CONJ_ss` (`AND_CONG`) | SOLVED |
| `LEFT_AND_CONG` (= Isabelle's `conj_cong`) | SOLVED |

The higher-order shape fails for an engine reason, not a parity one:
`Opening.CONGPROC` instantiates the conclusion's genvar with an
abstraction (`MK_ABSL_CONV`) and never beta-reduces the `Q x` occurrences
the conclusion applies it at, so the rebuilt term keeps a redex and the
two sides never become syntactically equal.  Existing HOL4 congruences do
not hit this because they mention the genvar unapplied (`MAP_CONG`'s
`MAP f' l2`).  The first-order conjunction congruence has no genvar under
a binder and so no redex.

`LEFT_AND_CONG` (Isabelle's `conj_cong` verbatim, the rule Isabelle
proves `bex_cong_simp` from) was measured and rejected.  Ambient in
`weak_cong_ss` it closes L8236 and gains three further listmap goals with
no listmap loss, but it takes `groebner_L72` -- the four-square identity,
method `by (algebra add: sq_def)` -- from 0.911s to 483.477s against a
30s budget, measured with the simpset as the only difference.  Every
conjunctive side condition of the ring rewrites acquires a context.  This
is exactly why Isabelle declines `conj_cong` as a default congruence, so
taking it would be buying a corpus goal with a divergence from the source
automation.

A congruence over *any* conjunction under an existential was measured
too, and rejected for the same reason one step down: it closes both
goals, but takes `groebner_L72` from 0.903s to 8.887s.  The trace says
where it goes.  `submonoid_element` in src/algebra is
`!g h. h << g ==> !x. x IN H ==> x IN G`, declared `[simp]`, so it
reaches the rewriter as `(?h. h << g /\ x IN H) ==> (x IN G <=> T)` --
a side condition whose submonoid no match can determine.  Opening that
existential puts `h << g` in context and re-enables the very rewrite
that raised the condition, on `x IN H`; the search then recurses to the
conditional depth, 44450 congruence firings for one goal.

Taken: the same congruence restricted to a conjunction that *bounds* the
quantified variable, which is what Isabelle carries a congruence for.
One schema, generated once per membership (`MEM`, `IN`) and once per
side, since HOL4 spells the bound quantifier unfolded and puts the
membership on either side -- `EXISTS_MEM` leaves `?e. MEM e l /\ P e`,
`IN_IMAGE` leaves `?x. (v = f x) /\ MEM x xs`:

    (!x. L x = L' x) ==> (!x. L' x ==> (R x = R' x)) ==>
    (!x. (L' x /\ R' x) = h x) ==> ((?x. L x /\ R x) = (?x. h x))

with the membership in the L or the R slot.  Both directions are needed
and neither subsumes the other: L8236 wants the membership's context for
the body, L6367 wants the body's context (`f v = f x`) for the
membership, whose assumption `!x. f v = f x ==> ~MEM x xs` then fires.
The bound stays rigid, so the rule never meets an existential a rewrite
is merely conditional on -- `?h. h << r* /\ sq IN h.carrier` binds a
submonoid, not an element -- and `groebner_L72` measures 1.19s, against
0.90s with the rule gone.

The third premise is what keeps the rule from taking the conjunction
away from everything else.  A congruence decides the descent at the node
it matches -- `Traverse.FIRSTCQC_CONV` turns a congproc's `UNCHANGED`
into `failwith` and never falls through to `EQ_CONGPROC` -- so without
it the node is owned permanently: a caller-supplied `Cong` over a
conjunction stops applying (this broke `parityTranslationScript`'s
`source_set_zip` at gate time) and the bound itself stops being
rewritten, `?e. MEM e (v::vs) /\ p e` standing unchanged.  Handing the
rebuilt conjunction back to the traversal restores both, at one further
pass over a body already in normal form.

The bounded universal needs nothing: it unfolds to an implication, which
`IMP_CONG` in the same fragment already opens.

Three `Opening.CONGPROC` defects had to be fixed; all are general, and
each has a failing-first test in `src/simp/src/selftest.sml`:

  - A genvar the conclusion *applies* (`L' x`, `R' x`) is instantiated
    with the abstraction the sub-rewrite was generalised into, leaving a
    beta redex in the rebuilt term, which is never traversed again.
    Existing HOL4 congruences miss this because they mention the genvar
    unapplied (`MAP_CONG`'s `MAP f' l2`).  Fixed by beta-reducing
    applications of the instantiating abstraction.  Test: "congruence
    rebuilds a beta reduced term".
  - `genvars` was read off the conclusion's RHS only
    (`free_vars (rand conc)`), so an antecedent stating an *intermediate*
    result -- one a later antecedent consumes rather than the conclusion
    naming, as `L'` and `R'` are here -- was misclassified as a side
    condition and handed to the solver with an unknown in it.  Fixed by
    reading them off the whole instantiated rule.  Test: "congruence
    threads an intermediate result"; ablated it fails with `UNCHANGED`.
  - The beta reduction above ran over the whole instantiated rule, the
    conclusion's left-hand side included.  That side is the term the
    traversal asked about, and a goal can put a redex there itself, so
    the congruence answered about a term nobody asked for and whoever
    composed the answer rejected it.  Found by `bin/build -F -t`:
    `examples/probability`'s `central_limitScript` abbreviates a
    conditional and applies it to its own index, and
    `existence_of_indep_vars` died with `Thm.EQ_MP` in `Traverse`'s
    side-condition solver -- a solved condition came back reduced.
    Fixed by descending the conclusion's remaining implications and
    reducing only the rebuilt term.  Test: "congruence answers about
    the term it was given"; before the fix it reports the left-hand
    side became `?x. x = x /\ D T`.

Measured on all six families with the rules installed: `list_L8236`
closes in 0.042s and `list_L6367_insort_insert_insort_key` comes with it
-- its hypothesis is `f v NOTIN IMAGE f (set xs)`, which unfolds to the
same bounded existential with the membership on the other side -- and
every family's accounting matches with nothing lost.  Both shortfall
records retired; the "congruence rules" class is gone entirely and
`list_L6367` leaves "definitional unfolding stops short".
`set_L928_subset_image_iff` sits at 28.4s against its 30s budget, but
that is the host: with the rules ablated the same goal timed out on the
same host the same afternoon.

## Candidate root cause: linear arithmetic decides side conditions, not atoms

`arithmetic_residual_after_unfolding` (`list_L3509_tl_upt`,
`list_L3646_upto_rec1`) records that what is left after the interval
equation unfolds is a linear-arithmetic fact about num --
`~(m < n) ==> ~(SUC m < n)` and `!i j. j < i ==> ~(i <= j)` -- and that
the assigned simp method carries linarith as a *side-condition solver*,
which discharges the conditions of conditional rewrites and not the goal
it is left with.

Isabelle carries it both ways.  `Fields.thy:55` declares

    simproc_setup fast_arith_nat
      ("(m::nat) < n" | "(m::nat) \<le> n" | "(m::nat) = n") = K Lin_Arith.simproc

and `Int.thy:1204` the same for `linordered_idom`, so the default simpset
decides an arithmetic atom wherever the traversal meets one.  The comment
attached to that declaration says so outright: the arithmetic *solver* is
"really only useful to detect inconsistencies among the premises for
subgoals which are *not* themselves (in)equalities, because the latter
activate fast_nat_arith_simproc anyway".  `clasimp_ss` has only the
solver half (`add_unsafe_solver linarithLib.linarith_solver`).

The other half already exists and is unused outside its own selftest:
`linarithLib.LINARITH_ss` wraps `LINARITH_REDUCER`, a `Traverse.REDUCER`
whose `apply` is `CACHED_LINARITH` over the traversal's context.  A
reducer is asked about an atom wherever the traversal meets one, which is
the argument `derive_clasimp_ss` already makes for `orderLib.ORDER_ss`
two lines above the solver it installs.

To do: install it, then measure all six families -- the cost question is
real, since the reducer is offered every boolean subterm and the
`linarith`, `presburger` and `algebra` families are where an arithmetic
decision procedure is hot.

### What installing it cost, and the second half it exposed

Installed, the reducer turns `src/auto/seeds`' "two subtractions are one
and their order stops mattering" red.  The collapse mode, read off a
`simplifier` trace of the two worlds:

    without the reducer   more context:  [.] |- !m n. m + n = n + m
                          New rewrite:   [.] |- m + n = n + m
    with the reducer      m + n = n + m via Inserting into cache:
                                             simplifies to: T

`AUTO_TAC [ADD_COMM]` inserts its fact as a goal assumption
(`INSERT_FACTS_TAC` in `clasetLib.with_invocation_args`), which is
`using ADD_COMM by auto`.  The assumption pass simplifies an assumption
before reading it as a rewrite, so a reducer that *proves* the assumption
leaves nothing to read: the ordered rewrite that oriented `1 + n` against
`n + 1` is gone.  `with_permutation_instances` does not rescue it --
deliberately, since it only makes instances of rules that have conditions
to pin them down, and `ADD_COMM` has none.

The test only ever passed by that assumption surviving.  The goal itself
needs the two spellings of the same linear term to meet, and stock HOL4
closes it with no fact at all:

    ASM_SIMP_TAC arith_ss []   ([], "!n l. TAKE (LENGTH l - n - 1) l =
                                            TAKE (LENGTH l - 1 - n) l")
    -> no subgoals

because `numSimps.ARITH_DP_ss` normalises the *term*:

    std_ss ++ ARITH_DP_ss  |- LENGTH l - 1 - n = LENGTH l - (n + 1)
    std_ss ++ ARITH_AC_ss  |- 1 + n = n + 1
    clasimp_ss             |- LENGTH l - 1 - n = LENGTH l - (1 + n)

So HOL4's arithmetic simproc layer both decides atoms and normalises
linear terms, and this layer took only the deciding half.  Measured with
the reducer installed and `numSimps.ARITH_AC_ss` added to `clasimp_ss`,
the goal closes with no supplied fact, with or without the reducer.

Decision D-E1: `clasimp_ss` gains `numSimps.ARITH_AC_ss` beside
`LINARITH_ss`.  The parity argument is the one already made for the
reducer -- Isabelle's default simpset carries the linear-arithmetic
simprocs -- applied to the half of that layer that normalises rather
than decides.  Carrier scope: num only, which is where the unsolved
families are; the int and real instances have no AC fragment to hand and
that is recorded as a limit, not closed.

### The reducer measured, all six families (2026-09-14)

Against the 866-goal baseline at `2f098fad4`, `LINARITH_ss` in
`clasimp_ss` and nothing else:

| family | base | reducer | change |
|---|---|---|---|
| sets | 320 | 319 | `set_L928_subset_image_iff` 28.210 s -> timeout |
| listmap | 489 | **493** | +4 |
| classical | 24 | 24 | total 1.2 s -> 1.1 s |
| linarith | 45 | 45 | total 0.66 s -> 0.65 s |
| presburger | 33 | 33 | total 1.9 s -> 1.9 s |
| algebra | 1 | 1 | unchanged |

The four gained are `list_L3509_tl_upt` and `list_L3646_upto_rec1` --
the two the `arithmetic_residual_after_unfolding` record predicted --
and `list_L2480_take_update_cancel` and
`list_L2483_drop_update_cancel` out of
`indexing_through_list_constructors`, each at about 0.05 s.

Cost: none measurable.  The families where an arithmetic decision
procedure is hottest are flat to a hundredth of a second, and the sets
family's remaining goals total 12.2 s against 13.0 s of base minus the
goal below.

The one loss, measured in isolation at a 300 s budget so the outcome is
a time rather than a verdict, on the same host within ten minutes:

| build | `set_L928_subset_image_iff` |
|---|---|
| reducer ablated | solved 28.275 s |
| reducer installed | solved 30.618 s |

That reads as 2.34 s, 8.3%, on a goal sitting at 94% of the 30 s
budget.  The simpset reaches a `blast` recipe at all because
`hurdUtils.SET_EQ_TAC` is an `ONCE_DEPTH_CONV`: the goal's own
`v_B0 = IMAGE v_f0 b_AA` is a set equality, so the `preprocess` pass
fires and simplifies.

But a third run settles it the other way.  The *ablated* build, run
twice with no rebuild between, gave 28.275 s and 33.019 s -- a 4.7 s,
17% spread, twice the delta being attributed.  The goal's time
straddles its own budget, so which side of 30 s it lands on is the
host's answer and not the reducer's, and no run of it can attribute
anything at this resolution.  What the corpus records for it is a coin
toss dressed as a measurement.

The durable fix is the goal's cost, not the reducer's share of it: the
residual `blast` is handed is

    (!x. x IN B ==> ?x'. x = f x' /\ x' IN A) <=>
    ?AA. (!x. x IN AA ==> x IN A) /\
         (!x. x IN B <=> ?x'. x = f x' /\ x' IN AA)

-- the pointwise unfolding of `B SUBSET IMAGE f A`, in which the
supplied `subset_imageE` (`source SUBSET IMAGE function target ==> ...`)
matches nothing at all.  The method handed the search its witness and
the pre-pass unfolded the vocabulary that witness is stated in, so the
search guesses a set instead, which is the 28 s.

## D-E1's two regression tests, each ablation-validated (2026-09-14)

`src/auto/clasimp/selftest.sml` now pins both halves at the simpset
level, which is where the difference lives -- `AUTO_TAC` reaches these
goals by its classical route too, so a tactic-level test passes in both
worlds and pins nothing:

| test | ablation | result |
|---|---|---|
| the simpset decides an arithmetic atom rewriting leaves standing | `LINARITH_ss` line commented out, rebuilt | FAILED (AC test still OK) |
| the simpset gives two spellings of a sum one normal form | `ARITH_AC_ss` line commented out, rebuilt | FAILED (reducer test still OK) |

Both ablations are source edits and rebuilds: `ARITH_AC_ss` is built by
`ac_ss`, which names no fragment, so `remove_ssfrags` cannot reach it.

The AC witness started as the corpus's own `LENGTH l - 1 - n` against
`LENGTH l - n - 1` and failed in the clasimp selftest while passing in a
probe run from `benchmarks/`.  The diagnostic print says why: in
clasimp's own environment neither term moves at all,

    DIAG A: LENGTH l - 1 - n
    DIAG B: LENGTH l - n - 1

because `SUB_PLUS` is not in the ambient simpset that early in the
build, so no `+` is ever exposed for the AC fragment to order.  The
witness is now two spellings of a sum, `x + (y + z)` and `z + (y + x)`,
which is the fragment's own property and needs nothing ambient.

## The stranded rule, measured and fixed (2026-09-14)

`set_L928_subset_image_iff` is the sets family's only movement under
D-E1, and its 28-33s was never the reducer's: it is the blast recipe's
own pre-pass.  Three runs of the D-E1 build at a 120s budget give
31.647s, 30.286s and 30.819s -- consistently just over the 30s default,
where `base` measured 28.210s and a rerun 33.019s.  The goal sat on the
budget line in every build; D-E1 pushed it across.

Two hypotheses, both measured:

1. *The pass should not fire here.*  `SET_EQ_TAC` is
   `ONCE_DEPTH_CONV SET_EQ_CONV`, so it fires on the goal's nested
   `v_B0 = IMAGE v_f0 b_AA` although the goal itself is an iff, while
   the comment above it claimed the pass runs "only where the goal is
   the set equality [SET_EQ_TAC] takes apart".  Gating it on the goal's
   own conclusion makes that claim true -- and **loses the goal**: with
   the stated vocabulary reaching `BLAST_TAC` (residual traced:
   `v_B0 SUBSET IMAGE v_f0 v_A0 <=> ?b_AA. ...`), the search does not
   return inside 120s.  The unfolding is what makes the goal provable
   at all.  REJECTED; the comment is the thing that was wrong, and it
   now records this measurement.

2. *The pass strands the rule the method supplied.*  `subset_imageE`'s
   major premise is `source SUBSET IMAGE function target`, and the pass
   leaves the goal with no `SUBSET` in it, so the rule matches nothing
   and the search guesses the set it would have named.  Sending the
   supplied intro/elim/dest rules through the same pass as the goal,
   and only where that pass runs (tested on the goal, exactly as the
   tactic tests it), gives **3.872s, 3.537s, 3.247s** -- an 8-9x drop,
   and the goal is no longer anywhere near its budget.  ACCEPTED.

The rule normalisation is `ONCE_DEPTH_CONV SET_EQ_CONV` followed by the
pre-pass's own `SIMP_CONV`, applied under `Lib.total` so a rule the
simpset cannot keep in rule shape is passed through untouched.

### Carrying the rule, not replacing it

Replacing the stated rule with the rewritten one solved
`set_L928_subset_image_iff` (3.872/3.537/3.247s) and cost three goals
that all supply `equalityE`: `set_L1499_Diff_triv` (0.004s -> failed),
`set_L869_doubleton_eq_iff` (0.087s -> failed) and
`product_type_L1085_Times_eq_cancel2` (0.112s -> failed).  The pass is
`ONCE_DEPTH_CONV`, so it rewrites the outermost set equality on a path
and leaves what is under it; those three need `equalityE` on an
equality it did not reach.  Both forms now reach the search -- the
carried form only where it differs from the stated one -- and
`set_L928` measures 3.840/3.675/3.745s.

One new warning comes with it: `set_L1790_vimage_image_eq` reports
`clasetRules.extend_decl: Rule already declared as a different safe
introduction rule`, the carried form's conclusion meeting an ambient
declaration of another kind.  `base` already prints that warning once
(`set_L1101_psubset_trans`), so it is the existing diagnostic firing
once more and not a new class; the invocation layer has no
`add_derived_rule` path that would suppress it.

### Why both forms was not enough

Carrying both forms did not restore the three `equalityE` goals: they
failed with `clasetRules.ext_info: Ill-formed elimination rule`, an
exception out of the claset rather than a search that ran and lost.
`equalityE` is
`left = right ==> (left SUBSET right ==> right SUBSET left ==>
conclusion) ==> conclusion`, whose minor premise follows from its
major, so simplifying the two together -- the simplifier carries an
antecedent into its consequent -- leaves `T`, and a rule with no
premises is not an elimination rule.  A carried rule is now offered
only where `clasetRules.ext_info` accepts it for the kind the method
declared, which is the claset's own test; `set_L928` holds at
3.399/4.503/3.809s.

## D-E1 and the pre-pass fix, committed (2026-09-14)

- `d116dc5cf` record accuracy (dated `sdest` contrast, prefix cause)
- `7ba242ac5` blast pre-pass carries the supplied rules
- `4119d8fb1` `clasimp_ss` gains `LINARITH_ss` and `ARITH_AC_ss`

Six families measured against `base` on the final code: listmap
489 -> 493, sets unchanged in count with `set_L928` at 3.4-4.5s instead
of 28-31s, classical/linarith/presburger/algebra flat to a tenth of a
second.  `arithmetic_residual_after_unfolding` is retired and
`indexing_through_list_constructors` loses `list_L2480` and
`list_L2483`.  Gate and `bin/build -F -t` green.

## The interval's ambient facts, transplanted

Isabelle states `enumerate_eq_zip` over `[n..<n + length xs]` and its
simpset carries `length_upt`, `nth_upt`, `distinct_upt`, `take_upt`,
`drop_upt` and `sorted_upt` as `[simp]`, so a source proof about an
indexed list never names any of them.  HOL4's `listRangeTheory` carries
only `LENGTH_listRangeLHI` and `listRangeLHI_ALL_DISTINCT` as simp; its
`EL_listRangeLHI` is not simp and it has no TAKE, DROP or SORTED law at
all.

Restating `source_indexed_from_bridge` on `listRangeLHI` was measured
first and is the wrong move: listmap 492 -> 490.  The corpus's interval
vocabulary is GENLIST throughout — `source_sorted_upt_section`,
`source_sorted_wrt_mono_rel_upt`, `source_upt_rec`, `source_upt_suc_
append` are all stated on it, and `list_L5140`'s own statement spells
its right-hand side that way — so the bridge alone moved four goals out
of the vocabulary their ambient facts are stated in: `list_L5140`,
`list_L5163` and `list_L6433` broke where `list_L5176` closed.

What was missing was not the spelling but the three Isabelle `[simp]`
declarations HOL4's interval vocabulary has no counterpart for.
`source_distinct_upt` (List.thy:3788), `source_take_upt` (:3478) and
`source_drop_upt` (:3485) are now translated and registered in
`benchAmbient.declared_results`, stated in the eta-contracted
`$+ start` form the goals arrive in.  Each needs a `declaration_sites`
row as well as the `declared_results` entry: without one the ambient
argument raises at `benchIsabelleAmbient.location`, and the failure is
reported against whatever family loads first (algebra), not against the
entry.

Measured six families against `wffam`: listmap 492 -> 494
(`list_L5176_distinct_indexed_from` 0.033s and
`list_L5180_indexed_from_append_eq` 0.041s, both previously shortfalls),
sets 319 -> 319, classical, linarith, presburger and algebra flat.
`distinctness_through_a_zip` and `zip_over_an_append` retired from
`benchLibraryShortfalls`.

`count` is `pred_setTheory.count`: a theorem stating a variable of that
name silently gets `count'`, and a `by` subgoal that spells `count`
then names the constant and cannot be proved.  The failure prints no
unsolved sub-goal, only "Proof of ... failed".

## strict_sorted is sorted_wrt, one constant later

`list_L412_sorted_simps_2` — the all-pairs cons law for `source_sorted`
— closed while its exact twin `list_L415_strict_sorted_simps_2` did
not.  The contrast was the whole diagnosis: `source_sorted_def` reads
onto `source_sorted_wrt`, whose own `fun` equations are ambient, while
`source_strict_sorted_def` read straight onto HOL4's adjacent `SORTED`.
Isabelle has no `strict_sorted` constant at all — List.thy:415 states
`strict_sorted_simps` about `sorted_wrt (<)` and proves it `by auto`
from `sorted_wrt`'s own equations — so the translation was handing that
goal the adjacent predicate where the source had the all-pairs one, and
the cons equation it is proved from was not there.

`source_strict_sorted_def` now reads onto `source_sorted_wrt (STRORD
le)` and is classified Notation rather than Fun.
`source_strict_sorted_bridge` gains the transitivity premise its
`source_sorted` counterpart already carried.  Its one consumer,
`source_strict_sorted_iff`, has to cross to SORTED *before* the
induction: crossing inside leaves the induction hypothesis stated on
the source constants, where `fs` with a conditional bridge does not
reach it.

listmap 494 -> 495, sets flat.  `list_L415_strict_sorted_simps_2`
retired from `sortedness_beyond_the_bridge`.

## fun_upd is a constant (D-75)

`map_L473_map_upds_Cons` was the whole diagnosis.  Its residual, after
`map_of_Nil` and `map_add_empty` closed `map_L467`/`map_L470`, was a
pointwise equation whose only gap sat inside an `if` branch:
`source_map_add v_m0 (λkey. ALOOKUP [] key) key` against `v_m0 key`.
`clasimp_ss` will not rewrite there, and that is not a defect --
Isabelle declares `if_weak_cong [cong]` at HOL.thy:1462 and
`clasimpLib.sml:25` already documents following it.

The cause was upstream of the engine.  Isabelle's `fun_upd` (Fun.thy:831)
is a plain `definition`; Map.thy:74 makes `m(a |-> b)` syntax for it, and
Map.thy states result after result of the *unapplied* constant simp --
`map_add_upd` :369, `restrict_fun_upd` :441, `dom_fun_upd` :581,
`fun_upd_None_if_notin_dom` :707, and `map_of.simps(2)` :92 itself.  The
corpus inlined the body, so every one of those was unstatable: the body
is a conditional and the transplanted rule would have to match under a
branch.

D-75 (owner, 2026-09-14): render it as `source_fun_upd`, as D-70 did for
`map_add` and D-73 for `Sigma`.  `fun_upd_apply` (:872), `fun_upd_upd`
(:883) and `fun_upd_triv` (:869) join `benchAmbient.declared_results` --
Isabelle's own three declarations, and the first is what restores the
inlined reading wherever a method reaches a point.  17 goals move; the
List/map A6 hash is re-signed 9CB5FD16 -> F922626C.

`map_of_Cons` is restated as Isabelle states it, an update of the tail's
map rather than a conditional, which is the step that makes the chain
run: `map_of_append` splits the reversed zip, `map_add_assoc`
reassociates, `map_add_upd` lifts the update out of the sum and
`map_add_empty` drops what is left.  `map_upd_upds_conv_if` -- named by
`map_L519`'s method -- is likewise restated on the two constants instead
of writing the option case out on both sides.

Six families: listmap 497 -> 498, sets 319, classical 24, linarith 45,
presburger 33, algebra 1, all flat.  `finite_map_update` retired.
Ablating `source_map_add_upd` out of `declared_results` leaves exactly
`source_map_add (source_map_add v_m0 (source_fun_upd (λkey. NONE) v_a0
(SOME v_b0))) ... = source_map_add (source_fun_upd v_m0 v_a0 (SOME
v_b0)) ...` -- the chain runs to that point and stops, so all three of
the transplants that gained nothing against the inlined body are
load-bearing against the constant.

Still open: `map_L519_map_upds_twist`, `map_L723_ran_map_upd` and
`map_L730_ran_map_upd_Some` time out, unchanged by the constant.

## Subset folded (D-76), and what it took

`SUBSET_DEF` was seeded `[iff]`, which put the membership reading of
`SUBSET` in the simpset.  Isabelle keeps it out: `subset_eq`
(Set.thy:505) and `subset_iff` (:1631) carry no attribute, and a subset
is settled classically by `subsetI [intro!]` (:484), `subsetD [elim]`
(:493) and `subsetCE [elim]` (:501).  With the reading in the simpset a
quantified subset among the assumptions becomes a conditional rewrite
whose condition carries a variable its left-hand side does not --
`set (TAKE i l) SUBSET set l` rewrites to `MEM x l` conditional on
`MEM x (TAKE i l)` -- and since the left-hand side is a membership at
two variables it matches every membership while discharging the
condition reproduces the shape.  `map_L519_map_upds_twist` did not
return in five minutes; with the three declarations it closes in 0.065s.

D-76 (owner, 2026-09-14): adopt Isabelle's declarations and work the
three goals the change costs, landing only at a net of zero or better.


## lists is a set of declarations, not a definition

`list_L6972_mono_lists` was the diagnosis.  `benchIsabelleAmbient`
carried `source_lists_def` as a `Simp` ambient rewrite, justified by the
`[simp]` on the inductive set's introduction rules.  The two are not the
same reading: `lists.Nil`/`lists.Cons` take a nil or a cons apart and
never touch a `lists` at a list variable, while unfolding the definition
rewrites every occurrence and erases the vocabulary the classical rules
are stated in.

`inductive_set lists` (List.thy:6857) leaves the definition folded.  The
nine declarations that follow are what the simpset and claset get, and
they are now transplanted onto the encoding: `lists.Nil` :6861
(`[intro!, simp]`), `lists.Cons` :6862 (`[intro!]`), `listsE` :6864
(`[elim!]`), `lists_Int_eq` :6890 (`[simp]`), `Cons_in_lists_iff` :6892
(`[simp]`), `append_in_lists_conv` :6898 (`[iff]`), `in_listsD` :6909
(`[dest!]`), `in_listsI` :6914 (`[intro!]`), `lists_empty` :6922 and
`lists_UNIV` :6925 (`[simp]`).  Carrying `Cons_in_lists_iff` as an
`[iff]` is exactly the union of its own `[simp]` and the two halves
`lists.Cons` and `listsE`.

Probe: with the definition out and the declarations in, `list_L6972`
goes failed -> solved 0.051s; `list_L7995` is unchanged (still failing
both ways) and the `schema-lists-membership-mono` selftest goal is
unaffected (0.046s both ways), so the definition was carrying nothing
the declarations do not.

## A product parameter splits before any safe rule (split_all_tac)

`product_type_L1220_subset_fst_snd`'s AUTO residual was
`item IN v_A0 |- item IN source_Sigma (IMAGE FST v_A0) (\_. IMAGE SND
v_A0)`: the product variable `item` had been introduced by the
universal's own introduction and never taken apart, so `mem_Sigma_iff`
and `SigmaI`, both stated on a pair, matched nothing.

Product_Type.thy:518 installs `split_all_tac` as a *safe claset wrapper*
(`addSbefore`), so Isabelle replaces every product parameter by one
parameter per component before any safe rule is tried.  We had
`FORALL_PROD` only as an `[iff]` rewrite, and the universal's
introduction always won the race.  The engine now offers a `SplitPaired`
built-in step ahead of the `Gen` branch in `builtin_results`, which is
what both `safe_cascade` and `clarify_cascade` read, so SAFE, CLARIFY,
FAST, AUTO, FORCE and FASTFORCE all get it.  `blast_gen_step` reads
`gen_results` and is untouched, matching Isabelle, where blast does not
run claset wrappers.

What counts as a parameter took two attempts.  Splitting a leading
universal is not enough: the variable this goal needs split is a rule's
own bound variable, which `try_rule` strips into an eigenvariable, so no
universal is ever there to rewrite.  Reading the step off the engine's
parameter list is not enough either -- `CS_CLARIFY_TAC` is `NREPEAT
CS_CLARIFY_STEP_TAC`, and each step re-enters through
`clasetGoal.from_goal`, so a parameter is an ordinary free variable by
the time the next step looks at it.  Measured: with the parameter list
`SAFE_TAC` splits and `FORCE_TAC` does not.

A metavariable is not a parameter, and that had to be said in the step.
The engine's metavariables are the schematic variables Isabelle's
`split_all_tac` never reaches -- it splits the subgoal's parameters --
and one of product type is free in the rendered goal like any other
variable.  Splitting it would commit the search to a pair before it has
chosen the witness, and the eigenvariables it would name carry the
reserved metavariable prefix, so `clasetGoal.register_fresh` raises
rather than answering.  `product_type_L1100_Collect_split_mono_strong`
is the goal that found it: an exception out of the recipe, not a
shortfall.  With metavariables excluded it closes in 0.144s, against
0.159s before the split step existed.

D-77 (owner, 2026-09-14): a HOL4 subgoal's free variables are Isabelle's
parameters -- the goal claims its conclusion for all of them -- so the
step splits any product-typed free variable of the subgoal.  With it
`FORCE_TAC` closes `product_type_L1220_subset_fst_snd` in 0.009s.

## hyp-subst may not restate a branch over an unknown

`set_L1959_pairwise_mono` is `fastforce`, and our FORCE closed it while
FAST and FASTFORCE reported no proof -- after exhausting, not after a
budget: `fast` 5.2s, `best` 3.8s, `slow` 24.3s, `slow-best` 12.8s,
`first-best` 6.3s all report no proof, while `deepen` (the one `{dup =
true}` driver) solves in 10.3s and `tableauLib.BLAST_TAC` in 0.058s.

The shape reduces to `(!l. l <> a ==> q l) ==> b <> a ==> q b`, which
Isabelle's plain `fast` closes and ours did not.  Neither the subset
reasoning nor the two variables were the cause: `~(r l)` as the guard
solves, `l <> a` does not.

The step trace names it.  After the universal elimination and the
classical implication split, the branch that assumes the guard's
negation holds `?m = a`, and `subst_orientation` refused to *eliminate*
the metavariable but happily substituted the goal's own variable `a` by
it, leaving `[~q b; b <> ?m] |- F`: the branch is now stated over an
unknown the search has not chosen, and the `b <> a` the contradiction
needed is gone.  src/Provers/hypsubst.ML:83 refuses an equality with a
schematic variable on either side for the same reason; the guard is now
ours too.  All eight shapes of the probe ladder and all six of the
chaining ladder close after it.

## What the four changes cost, measured

Six families against the baseline taken before any of them (rows
solved): sets 338 -> 338, listmap 506 -> 507, classical 25 -> 25,
linarith 46 -> 46, presburger 34 -> 34, algebra 2 -> 2.  Net +1, and
no goal that solved before fails after, which is the condition D-76 was
landed under.  `map_L519_map_upds_twist` is the gain (timeout ->
0.070s); it is retired from `over_budget` and from
`over_budget_with_no_residual`.

Two goals stay solved and get dearer.  `set_L1959_pairwise_mono` goes
0.009s -> 6.861s: it was already closed by FORCE, and the hyp-subst
guard sends FAST down the route that closes it rather than the
substitution that lost the guard.  `product_type_L1100_Collect_split_mono_strong`
goes 0.159s -> 3.134s, which is the split step working through the
membership variables of an `('a # 'b) set`.  Both are well
inside the corpus budget and neither is a shortfall.

## The tableau's cost past depth five

`map_L723_ran_map_upd` and `map_L730_ran_map_upd_Some` are the two
`over_budget` records left in the map family, and the cause is not the
goal.  `unfolding ran_def by force` reduces, under our AUTO, to

    [ v_m0 x' = SOME element
    ; !k. (k = v_a0 ==> v_b0 = element) ==>
          k <> v_a0 /\ v_m0 k <> SOME element
    ; v_m0 v_a0 = NONE ]
    |- v_b0 = element

which Isabelle's `force` closes (measured) and ours does not return
from in 300s.  `FIRST_BEST_TAC` reports no proof on it in 0.007s and
`DEEPEN_TAC` in 0.719s, so the budget is going somewhere else:
`force_with` runs `staged_auto_search {blast = 8, depth = 4}` before
`CS_FIRST_BEST_TAC`, and the tableau leg never returns.  Measured on
that residual, `BLAST_DEPTH_TAC` costs 0.003s at depth three, 0.005s at
four, 0.603s at five and more than 40s at six -- about two orders of
magnitude a level.  Isabelle's `blast 8` on the same goal reports no
proof in about two seconds.

The shape is what drives it, not the option constructors: replacing
`SOME`/`NONE` by two free constants keeps the cliff (4.665s at depth
five, over 30s at six), while dropping the implication premise from the
universal makes it trivial at every depth.  Isabelle's unsafe step
decrements `lim` even when nothing was instantiated (blast.ML:1116) and
so does ours, so that is not the difference; the safe side's premise
reordering (`sharedLeads`/`retry`), which Isabelle has no counterpart
for, is the first thing to ablate.

## Correction: the tableau is not where map_L723 goes (2026-09-15)

The section above blamed the premise reordering.  Ablation refutes it.
`reorder_limit = 0` (the reordering removed outright, rebuilt) leaves
`map_L723_ran_map_upd` and `map_L730_ran_map_upd_Some` timing out in the
level-2 listmap run, and costs five goals elsewhere -- `set_L796`,
`set_L869`, `set_L872`, `set_L875` and `map_L155`.  A per-path budget of
one reordering keeps the blast selftest green and cuts the depth-five
cost tenfold, and still leaves depth six over budget.  So the reordering
is neither the cause of these two timeouts nor safe to drop, and none of
it was committed.

Two measurement traps produced the earlier wrong reading.

  - `tableauLib.BLAST_DEPTH_TAC` and `metisTools.METIS_TAC` read the
    goal's assumptions, but every probe that builds a goal from separate
    ``...`` quotations gets a *different* free variable in each one
    wherever the type is inferred rather than written: `v_m0 v_a0 = NONE`
    invents its own option type variable, so it is not the `v_m0` of
    `v_m0 x' = SOME element`.  The goal then genuinely is unprovable and
    the engine genuinely reports no proof.  Build the whole state as one
    conjunction and take it apart with `dest_conj`.
  - `[~X, ...] |- X` is not a tautology.  A probe asserting that a
    tactic "cannot close an explicit contradiction" is asserting
    nothing.

## Where map_L723's budget actually goes (2026-09-15)

With the state built consistently, the goal `force` faces after its own
prefix (`clarify`, `extensional_normalize`, `FULL_SIMP_TAC`,
`with_extensionality`, `safe`) is

    [ v_m0 x' = SOME element
    ; v_m0 v_a0 = NONE
    ; ~?k. (k = v_a0 ==> v_b0 = element) /\
           (k <> v_a0 ==> v_m0 k = SOME element) ]
    |- ?k. (k = v_a0 ==> v_b0 = element) /\
           (k <> v_a0 ==> v_m0 k = SOME element)

Call this state `gf`, and `gw` the same state without the third
assumption (the negated conclusion, which the corpus branch legitimately
carries).  Measured:

    CS_FIRST_BEST_TAC search_cs  on gw : solved,  0.006s
    CS_FIRST_BEST_TAC search_cs  on gf : TIMEOUT, 25s
    CS_BLAST_DEPTH_TAC cs 4      on gw : no proof, 0.009s
    CS_BLAST_DEPTH_TAC cs 6      on gw : TIMEOUT, 25s
    FORCE_TAC []                 on gw : TIMEOUT, 60s
    FORCE_TAC []                 on gf : TIMEOUT, 60s

Isabelle closes both by `force` and by nothing else: `simp`, `clarsimp`,
`fastforce`, `blast 8`, `fast`, `best` and `auto` all fail on `gw`, and
`blast 8` and `fastforce` fail on `gf` (Isabelle2025-2, measured).
`force_tac` is `clarify_tac (addss) THEN IF_UNSOLVED asm_full_simp THEN
ALLGOALS (first_best_tac (addss))` -- best-first search under the
unsafe-before simp wrapper, and no tableau leg at all.

Two defects of ours, then, both real and independent:

  1. `force_with`'s search is `staged_auto_search {blast = 8, depth = 4}
     ORELSE CS_FIRST_BEST_TAC`.  On `gw` the first leg does not return
     and the second, which closes the goal in six milliseconds, is never
     reached.  A leg we add beyond Isabelle's method must not be able to
     starve the leg that carries the parity.
  2. The tableau diverges past depth five on a goal Isabelle's `blast 8`
     refutes in about two seconds, and best-first diverges on `gf` where
     Isabelle's converges.

## Best-first re-expands states it has already expanded (2026-09-15)

Tracing `CS_FIRST_BEST_TAC search_cs` on `gf` at level 3 shows the
divergence outright.  Expansions 2, 3, 4 and expansions 5, 6, 7 are the
same three states -- character for character in the trace's own
rendering, save for the genvar number of a metavariable created afresh
each round:

    exp 2 : [m a = NONE, !k. (k = a ==> b = element) ==>
                             k <> a /\ m k <> SOME element] |- m x' <> SOME element
    exp 3 : the same with m x' = SOME element restored and the goal F
    exp 4 : the universal instantiated at %%claset_meta%%%%genvar%%830
    exp 5 : identical to exp 2
    exp 6 : identical to exp 3
    exp 7 : exp 4 with %%claset_meta%%%%genvar%%1021

Size stays at 29 or 31 throughout, so the frontier never deprioritises
the cycle: 1929 expansions in twelve seconds, all of them one of three
states.  The states at expansions 2 and 5 carry no metavariable at all,
so plain equality of the canonical rendering already separates the loop
from progress.

The frontier searches (BEST_FIRST, ASTAR) expand a state every time it
reaches the frontier.  A state's provability does not depend on the path
that reached it, so re-expanding one can only repeat work already
enumerated -- the closed set of ordinary graph search.  DEPTH_SOLVE is a
different matter: it commits and backtracks, and its pruning test is
already the blast trail analogue.

Next: a visited set on the frontier drivers, keyed on the canonical
rendering with metavariable names normalised, and measured across the
six families before anything else in this file is touched.

## map_L730 is two defects, neither of them search budget (2026-09-15)

`map_L730_ran_map_upd_Some` is Isabelle's `ran_map_upd_Some`,
`by(force simp add: ran_def domI inj_onD)`.  Isabelle closes the whole
theory -- simp, auto, fastforce and the closing force -- in 0.325s
cumulated, and needs all three facts: dropping any one of `domI`,
`inj_onD` or keeping only `ran_def` makes `force` fail outright
(measured, Isabelle2025-2, four one-lemma sessions).

Our corpus run reports `timeout` at 30.5s with
`expansions=0, tableau_depth=0, inferences=0`: no search engine ever
started.  Overriding the tactic on the same goal and arguments:

    simp       all args          timeout 60s
    simp       minus inj_onD     returns, residual, < 1s
    force      all args          timeout 120s
    force      minus inj_onD     timeout 120s
    blast      minus inj_onD     timeout 60s
    fastforce  minus inj_onD     solved 0.592s
    clarify    minus inj_onD     returns, residual, 0.7s
    safe       minus inj_onD     returns, six subgoals, 0.8s

### Defect 1: inj_onD becomes an existential side condition

`inj_onD` is `⟦inj_on f A; f x = f y; x∈A; y∈A⟧ ⟹ x = y`.  Isabelle's
`Simplifier.mksimps` keeps it as one conditional rewrite whose left-hand
side is the schematic `?x` (printed: `⟦inj_on ?f1 ?A1; ?f1 ?x = ?f1 ?y;
?x ∈ ?A1; ?y ∈ ?A1⟧ ⟹ ?x ≡ ?y`).  That works there because the side
conditions carry metavariables the subgoaler instantiates by unifying
`inj_on ?f1 ?A1` against an assumption.

HOL4 prepares it differently.  `Cond_rewr.IMP_EQ_CANON` sees a
right-hand side variable the left-hand side and the theorem's own
hypotheses do not bind, so it takes the eq-True branch and the rewrite
becomes `(left = right) <=> T`; `QUANTIFY_CONDITIONS` then closes the
variables the conclusion does not mention existentially.  The installed
rule is therefore

    (?function source.
       INJ function source UNIV /\ left IN source /\ right IN source /\
       function left = function right) ==> ((left = right) <=> T)

whose left-hand side matches every equation, and whose side condition is
an existential the simplifier tries, and fails, to prove at each one.
Sound, and hopeless: 60s on this goal, where dropping the argument
returns in under a second.

The shape is rare.  A scan of every rewrite argument in the six corpus
families finds the loose-variable condition on exactly one: `inj_onD`
here.  The others that look like it are not it -- `LIST_EQ` and
`source_map_le_antisym` have conditions the two sides of the conclusion
do determine, and both are what closes their goal (`list_L3569` in
0.039s, `map_L899` in 0.133s, and both fail without it), while
`source_rotate1_inj` and `source_map_inj_on` reach their goal as
`using` facts, not as rewrites.

Routing `inj_onD` to the claset as an unsafe dest rule is the faithful
analogue of what Isabelle's simplifier does with it, but on this goal it
changes nothing: force still times out, because defect 2 is what blocks
it.  Nothing else in the corpus is waiting on the routing, so it is not
worth an owner decision yet.

### Defect 2: force diverges where fastforce closes in 0.6s

With `inj_onD` dropped, `FASTFORCE_TAC` closes the goal in 0.59s and
`FORCE_TAC` does not return in 120s.  It is not the `TRY safe` step our
`force_with` adds beyond Isabelle's `force_tac`: `safe` returns in 0.8s
and `safe` followed by fastforce closes the goal in 0.57s, as does
`clarify` followed by fastforce.  What is left is the search leg --
`CS_FIRST_BEST_TAC` on the six subgoals `safe` leaves, where the
depth-first `fast` leg closes each.  Isabelle's `force_tac` ends in
`first_best_tac` too and closes this goal, so this is our best-first
being weaker than Isabelle's, not a method difference.

Next: instrument `CS_FIRST_BEST_TAC` on those six subgoals and find
which one it does not return on.

#### Defect 2 answered and fixed (2026-09-15)

The subgoal is the fifth of the six `safe` leaves:

    [v_m0 x' = SOME item', item' <> v_y0,
     ~?b_ran_key. v_m0 b_ran_key = SOME item',
     !b_ran_key. v_m0 b_ran_key <> SOME v_z0,
     !left right. ..., v_m0 v_x0 = SOME v_y0] ?- item' = v_y0

`CS_FIRST_BEST_TAC` reports no proof on it in 5.8s; at classical trace
1 it says why -- the engine *finds* a proof and the kernel replay is
rejected:

    Replay failed at hyp-subst on [v_m0 ARB <> SOME v_z0,
      v_m0 v_x0 = SOME item', item' <> v_y0, v_m0 v_x0 = SOME v_y0]
      ?- v_z0 = item'

Instrumenting `clasetStep`'s two hyp-subst slots with the state each
step was recorded on, and the state its replay was applied to, gives the
mismatch exactly.  Three internal hyp-subst steps were recorded:

    #1 on [v_x0 = v_x0, ?15844 = v_x0, v_m0 ?12376 <> SOME v_z0, ...]
       -> [?15844 = v_x0, v_m0 ?12376 <> SOME v_z0, ...]
    #3 on [x' = v_x0, v_m0 ?12376 <> SOME v_z0, ...]
       -> [v_m0 ?12376 <> SOME v_z0, v_m0 v_x0 = SOME item', ...]

Step #1 deleted the reflexive `v_x0 = v_x0` and stopped: `?15844 =
v_x0` carries a metavariable, which the step refuses
(src/Provers/hypsubst.ML:83 @ Isabelle2025-2 refuses a schematic the
same way).  The search then bound `?15844 := x'`, and step #3 is the
substitution of the very equality #1 had refused.

Replay runs against the grounded goal, where `?15844` is already `x'`,
so step #1's replay saw both equalities at once.  Its action was
`clasetReplay.HYP_SUBST_TAC`, which is `VAR_EQ_TAC THEN REPEAT
VAR_EQ_TAC` -- a fresh saturation, which ate both:

    replay #1 on [v_x0 = v_x0, x' = v_x0, v_m0 ARB <> SOME v_z0, ...]
    replay #3 on [v_m0 ARB <> SOME v_z0, v_m0 v_x0 = SOME item', ...]

and #3 had nothing left to eliminate, so `FIRST_ASSUM` raised and the
found proof was thrown away.

The fix is the one blast's hyp-subst slot already uses: the step records
what it eliminated.  `clasetReplay` gains `hyp_subst_elimination`
(`DeleteReflexive of int` / `SubstituteAt {position, side}`),
`COMPUTE_CLASET_HYP_SUBST_TAC` (the engine's saturating step, returning
its eliminations), and `CLASET_HYP_SUBST_TAC_AT` (replay of exactly
those).  `clasetStep.internal_hyp_subst_results` now calls the compute
form and records `claset_hyp_subst_action_at`.  The materialized slot
keeps `HYP_SUBST_TAC`: it runs only on a metavariable-free goal, where
grounding is the identity and a fresh saturation cannot diverge.

Measured on the corpus goal through `benchLib.run_goal`, 60s budget:

    full recipe            TIMEOUT      (unchanged)
    recipe minus inj_onD   SOLVED 5.54s (was: does not return in 120s)

Earlier probes that passed `#theorem` of each recipe argument straight
to `FORCE_TAC` are not faithful and should not be repeated: unmarked
theorems are not simp arguments, they are `process_claset_tags`
leftovers and reach the goal as inserted assumptions.  Only
`benchLib.run_goal` on a rewritten recipe measures the method.

#### Defect 1 is now the only blocker, and routing does close the goal

With defect 2 fixed, the earlier "routing changes nothing" measurement
is stale.  Re-measured, `benchLib.run_goal` at a 60s budget with
`inj_onD` moved out of the simpset:

    dest-unsafe   SOLVED 5.52s
    dest-safe     SOLVED 5.61s
    elim-unsafe   SOLVED 5.62s
    fact          SOLVED 5.63s

Every routing closes it; the rewrite is the only form that does not.
So the remaining question is a translation one and belongs to the owner:
what a `simp add:` argument becomes in HOL4 when HOL4's rewrite
preparation cannot make a usable rewrite of it.

#### Defect 1: owner decision and shape (2026-09-15)

Asked and settled: the automation layer handles it, not the corpus
translation.  A `simp` argument HOL4's rewrite preparation cannot make a
firing rewrite of is declared to the invocation claset instead of the
invocation simpset, in `clasimpLib.extend_invocation`, so every
`AUTO_TAC`/`FORCE_TAC`/`FASTFORCE_TAC`/`CLARSIMP_TAC` caller gets it and
not only the parity corpus.

The class is **unsafe introduction**, measured rather than assumed.  On

    [INJ f s t, x IN s, y IN s, f x = f y] ?- x = y

with the `inj_onD`-shaped fact supplied as the named argument:

    Simp      no proof      Dest (unsafe)   no proof
    Elim      no proof      Forward         no proof
    Intro     0.009s        SIntro          0.016s

A destruction rule does not reach it: its conclusion `x = y` carries
variables the major premise does not, so the search would have to guess
them.  As an introduction rule the goal's own equation determines them
and the premises resolve against the assumptions -- which is what
Isabelle's subgoaler does with the rewrite.  Unsafe, because it is
offered on every equality goal and only some are its own.

The test reads the prepared rewrite, not the name: the rule is routed
only when every rewrite HOL4 prepares from it has the shape

    (?vs. conditions) ==> (left = right <=> T)   with left, right variables

-- a pattern that matches every equation in the goal whose condition the
match determines nothing of.  A conditional equation between variables
whose conditions the two sides do determine (`LIST_EQ`) carries no
existential and keeps its rewrite.

Scanned over all six corpus families, the narrow test flags three
arguments: `source_inj_onD`, `source_map_inj_on` and
`source_sorted_all_distinct_unique`.  The broader "any existentially
closed condition" test flags fourteen, including `source_domI`, whose
condition a context can actually supply -- which is why the test is the
narrow one.

#### Defect 1: corrected diagnosis and the shipped fix (2026-09-15)

Two claims in the section above were wrong, and measurement corrected
both.

1.  **The class is Dest, not Intro.**  The first class measurement was
    made against a hand-written uncurried `inj_onD`
    (`A /\ B /\ C /\ D ==> E`), on which only `Intro` closes.  The
    corpus theorem `source_inj_onD` is *curried*, and on that shape
    every class closes the isolated goal (intro 0.010s, dest 0.028s,
    sdest 0.017s, elim 0.005s).  The corpus goal discriminates:
    `map_L730_ran_map_upd_Some` with `inj_onD` as an unsafe dest rule
    solves in 5.7s, as an unsafe intro rule it does not return in 60s,
    and as both it does not return in 60s.  An intro rule is offered on
    every equality goal with its premises' witnesses left to the search;
    a dest rule fires where an assumption matches its first premise --
    and `dest: inj_onD` is Isabelle's own declaration for this family.
    Shipped: unsafe Dest.

2.  **The rewrite is not inert, it is ruinous.**  Measured with
    `FULL_SIMP_TAC (clasimp_ss()) [source_inj_onD]` on the four-assumption
    isolated goal: no return in 60s, against 0.000s for the same call
    without the argument.  The pattern matches every equation and the
    simplifier calls its solver on the existential condition at each one.

That second point is why the clasimp-level routing alone did not close
the corpus goal.  `benchLib.tactic_for` gives `force`, `auto`, `blast`
and `simp` a `FULL_SIMP_TAC`/`SIMP_TAC` pass of their own, built from
`simp_arg`, which installed the rewrite the front end had just refused.
`clasimpLib` now exports the decision as `simp_argument_can_fire`, and
`benchLib.simp_arg` asks it before handing a `RewriteAdd` to a simpset.

Measured after both: `map_L730_ran_map_upd_Some` SOLVED 5.60s at the
default 30s budget (TIMEOUT before, at 30s and at 60s).  Its records are
retired from `over_budget` and `over_budget_with_no_residual`.

Scan correction: the narrow test flags exactly one *recipe argument*
across all six families -- `source_inj_onD` in `map_L730`.  The earlier
"three arguments" count was over named theorems, not over the
`RewriteAdd` arguments recipes actually carry.

Failing-first: with `clasimpLib.sml` reverted the new clasimp test
"a simp argument no rewrite of which can fire reaches the search" does
not come back (killed at ~6 minutes); with the change it is OK in
0.03s.

Side finding, unfixed: `Timeout.apply` does not preempt inside
`selftest.exe`.  A 30s budget around that tactic never fired in six
minutes, where the same call in a `bin/hol` session preempts at exactly
60.000s.  Budgets elsewhere in these selftests label overruns; they do
not stop them.

#### Defect 2: a condition variable the left-hand side leaves open (2026-09-15)

`EVERY2_LENGTH` (`LIST_REL P l1 l2 ==> LENGTH l1 = LENGTH l2`) prepares
to `(?P. LIST_REL P l1 l2) ==> (LENGTH l1 = LENGTH l2 <=> T)`:
`QUANTIFY_CONDITIONS` closes the condition variables the left-hand side
does not determine, where Isabelle leaves a schematic the subgoaler
unifies against an assumption.  Nothing in the layer answered the
existential, so `list_L3089_list_all2_appendI` -- whose cited
`LIST_REL_APPEND_EQ` asks for exactly that length equation -- came back
with the goal untouched.

`clasimpLib.witness_subgoaler` is the missing `assume_tac` step: the
condition is matched against the context assumptions with the goal's own
variables held fixed, and a rewrite with several premises (one
existential over their conjunction) has its conjuncts matched in turn
under what the earlier ones named.  It is the simpset's **subgoaler**,
not a solver: the solvers are also the final goal solver of an unsafe
simplification tactic, and as a solver it closed `[P a] |- ?x. P x`
through `safe_asm_full_simp`'s context-first pass, which the clasimp
selftest pins shut.  A simpset rebuilt from `ssfrags_of` keeps no
subgoaler, so `benchLib.clean_simpset` restates it beside the solvers
and the condition depth it already restates.

Measured before: `AUTO_TAC`/`FULL_SIMP` leave `2 asms |- LIST_REL P
(a ++ c) (b ++ d)`.  After: closed, in the harness-style rebuild too.

#### Defect 3: `source_LIST_REL_in_lists` stated in the applied form

Its conclusion was `source_lists carrier xs`, where `source_equiv_def`
and `source_LIST_REL_refl_on` spell the same fact `xs IN source_lists
carrier`.  The two terms are the same through `IN_DEF` and no simpset
normalises between them, so the citation met no goal:
`list_L7995_equiv_listrel` was left with
`!left right. LIST_REL relation left right ==> left IN source_lists
domain /\ right IN source_lists domain` and nothing to apply.  Isabelle
states `listrel_subset` as a subset, whose pointwise rendering is
membership, so the `IN` form is also the faithful one.

With the statement changed and the conjunctive witness solver in place
the goal closes; with either alone it does not.

#### D-D8 (owner): the leading universals come off in the harness

The generated corpus files state a source result with free variables;
the hand-written `entry` files close it under `!` (~160 goals).
Isabelle's proof state fixes a lemma's variables, so `benchLib.run_goal`
now runs `fix_parameters` (`REPEAT GEN_TAC`) before the recipe, for
every recipe.  Options weighed: extending `imp_premises` in `simpLib`
(rejected -- it would change residual shapes for every clasimp user, and
Isabelle's own simp does not strip an object-level `!`), restating the
~160 entries (rejected -- every one an A6 statement change).

#### D-D9 (owner): `list_L7401`'s premise is restated as the source states it

The source premise is `(!a. (a,a) ~: r)`, unfolded; the neighbouring
`lexord_same_pref_if_irrefl` is the lemma stating `irrefl r`, and it
cites `irrefl_def` to close.  Rendering the premise as HOL4's
`relation$irreflexive` asked the method to unfold a constant it does not
name.  The statement becomes `(!item. ~relation item item)` and the
List/map A6 pin is re-signed on this decision.

Measured: with the premise pointwise and the parameters fixed the goal
closes; with either alone it does not -- `irreflexive relation` leaves
`[irreflexive relation, relation item item, MEM item prefix] |-
source_lexord relation xs ys`.

#### Defect 4: `imp_premises` takes the implication apart before any rule sees it

Found by D-D8: with the parameters fixed, the unit check *period-zero
implication normalization is operation-generic* went red.  The recipe's
rewrite is stated on the whole implication
(`(n MOD p = 0 ==> FUNPOW f n v = v) <=> (n MOD p = 0 ==> FUNPOW f
(n MOD p) v = v)`), and `imp_premises` discharges the antecedent into
the assumptions before the fixpoint, so no rule ever meets it.
`imp_rebuild` re-forms the implication afterwards, but on the conclusion
the fixpoint has left: `FUNPOW f n T = T` simplifies to its left-hand
side, and the rebuilt term is no longer what the rewrite spells.  The
`!`-closed form had escaped only because a leading universal blocks
`imp_premises` -- the goal stated with a free parameter failed before
D-D8 too.

Two parts, both in the branch `imp_premises` selects (no tactic outside
this layer turns it on):

* `simpLib`: `root_first` offers the conclusion's root to the rules
  before `strip_implications` runs, which is the traversal's own
  outside-in order.
* `clasimpLib`: `context_first` ran `ambient_simp`, whose config has
  `imp_premises = true`, so it stripped the antecedents before the step
  that carries the invocation's rules ever saw them.  It now runs
  `context_simp`, the same config with `imp_premises = false`.

Measured: main pass alone closed the goal once `root_first` was in;
`asm_full_simp` needed the `context_first` half as well.

#### Phase D state after these six commits

Level 2, all six families, exit 0: listmap, classical, sets, linarith,
presburger, algebra.  Closed shortfalls: L7508 (alias correspondences),
L7401 (D-D9), L3089 (witness subgoaler), L7995 (membership form).

## The "simplification and search reports no proof" class, read out

Seven goals under one note that named no cause.  Each residual was
measured (recipe retargeted to `Simp` and to `Safe`, then the recipe
augmented) and the class is now four, one goal having left it.

| goal | cause | evidence |
|---|---|---|
| L7998 listrel_rtrancl_refl | **closed** | the citation is `listrel_refl_on[of UNIV, OF refl_rtrancl]`; supplied resolved, the recipe closes it in 0.077 s |
| L2178 snoc_eq_iff_butlast | ambient asymmetry | `FRONT (xs ++ [x])` has no ambient reduction; `LAST` does, via `LAST_APPEND_CONS[simp]` |
| L5409, L7247, L7321 | every citation unrepresented | the recipes carry the ambient context and nothing else |
| L8999 set_Cons_transfer | `SET_REL` stated by its graph | with `SET_REL_def` supplied the failure becomes a budget overrun |
| string L178 card_UNIV_char | the injectivity premise | `SIMP_TAC` closes it from an *assumption* of that shape and not from a rewrite of it |

Three changes came out of it, all name-table or translation:

* `listrel_refl_on[of UNIV, OF refl_rtrancl]` resolves to a new
  `source_LIST_REL_rtrancl_refl_on`, the instance the method cites.
  `[of UNIV]` fixes a carrier occurring in neither side of the
  conclusion, so matching cannot recover it; the file's own precedent
  for a resolved citation is `sorted_wrt_mono_rel[OF _ sorted_wrt_upt]`.
* `lexn_conv` was mapped to `source_lex_def`, which is not that fact.
  HOL4 has no `lexn` and no prefix characterisation of `LLEX`, so it is
  `unrepresented`.  Only L7247 and L7321 cite it, both unsolved.
* `rel_set_def` was `unrepresented` though HOL4 defines the very
  constant the translated goal is stated with; it is `SET_REL_def`.

### What is left, and why it is not opened here

`string_L178` and `L2178` both ask the same question: may the ambient
layer carry a HOL4 restatement of a law Isabelle has as `[simp]`, when
HOL4's own statement of it is in another vocabulary (`SNOC` for the
append form; an unfolded implication, or `INJ f s t`, for `inj_on`)?
`no-library-growth-for-benchmarks` settled the neighbouring question
against growth, and `benchAmbient`'s `declared_results` is for results
Isabelle declares simp *about a translated constant* -- neither `FRONT`
nor `CHR` is one.  Owner decision.

## The type variables of a supplied fact (2026-09-15)

Reading out the "blast search reports no proof" and "over budget with
no residual" classes turned up one cause behind several of them.

A fact supplied to an engine reaches the goal through
`clasetLib.INSERT_FACTS_TAC`, which is `ASSUME_TAC`: the kernel fixes an
assumption's type variables.  The same statement declared to the claset
is instantiated freely.  Measured, on a 46-rule claset with no seeds:

| what is supplied | outcome |
|---|---|
| `bijI : INJ f s t ==> SURJ f s t ==> BIJ f s t` (at `:'a -> 'b`) | FAILED 0.05 s |
| the same, `INST_TYPE`d to the goal's `:'a -> 'a` | SOLVED 0.004 s |
| `BIJ_DEF` as an assumption | does not return in four minutes |
| a polymorphic *claset* rule at a goal's own types | SOLVED 0.002 s |

`benchNames.sml`'s `instantiated` comment had already located it -- "the
fix belongs where a supplied fact reaches the goal" -- and D-D10 settles
it there: `INSERT_FACTS_TAC` now matches the fact's constant-headed
subterms against the goal's and inserts the instances the goal
determines, leaving a fact the goal determines nothing for as written.
Only a fact carrying a type variable the goal never mentions is
instantiated; one the goal's own type variables cover goes in as
written.  A match then contributes only where it leaves alone the type
variables the fact shares with the goal through a free variable of its
own.

Two earlier forms of the rule were measured and rejected:

* *every goal type variable is fixed*, so a binding may touch only the
  alien ones.  Too strong -- `bijI` at `[:'a -> 'b]` meets a goal
  carrying `[:'a]`, and the instance it needs binds that very `'a`.
* *instances alongside the fact as written* rather than in place of
  it, which keeps whatever the citation itself could do.  It costs
  search: the frozen general form is a gamma formula the tableau
  expands for nothing, and the `blast/` bijI test goes from depth 3 to
  depth 6.  Restricting the rule to facts with an alien type variable
  makes the general form redundant instead -- at a type no term of the
  goal is at, none of its atoms can meet any of the goal's.

The trigger is what keeps `set_L972_image_cong_simp`: `image_cong`'s
type variables are the goal's, and the equalities in the goal match its
`s = s'` atom at the element type *and* at the image type, so every
"determined" instance there is a wrong guess and the citation itself is
the instance wanted.

The harness inserted facts through a copy of the tactic
(`benchLib.insert_facts = MAP_EVERY ASSUME_TAC o rev`), which bypassed
the fix; it is now `clasetLib.INSERT_FACTS_TAC`, so the corpus measures
what a caller gets.

With insertion specialising, `benchNames.instantiated` no longer has to
keep the instantiating term's type variables shared with the cited
theorem's: the theorem is renamed apart first, so `[of ... "\<lambda>x.
x" ...]` binds only what the method instantiates and does not collapse
the identity's type variable onto an unrelated component.  That is what
the old comment there called "measured twice and costs three or four
goals to gain none" -- it cost them because insertion froze the fresh
variables, and it does not now.

Failing-first: the `rules/` test "a fact is inserted at the types the
goal determines for it" fails with the pre-fix insertion restored
(measured), and the `blast/` test "a supplied fact applies at the types
the goal fixes" is the engine-level form.

### The goals this was found from

* **list_L5325_bij_rotate1** -- `using bijI inj_rotate1 surj_rotate1 by
  blast`.  `bijI` resolved to `BIJ_DEF`, an equivalence a safe step does
  not take apart, and the two rotate1 facts were translated as the
  *unfolded* injectivity and surjectivity where Isabelle's are atoms
  (`inj rotate1`, `surj rotate1`).  Both are now stated at `INJ` and
  `SURJ` over `UNIV` -- the library forms of `inj_on f UNIV` and
  `range f = UNIV`, and the vocabulary the goal's own `BIJ` is in --
  and `bijI` resolves to a translated `source_bijI`.
* **map_L828_finite_graph_map_of** -- both citations were
  `unrepresented` though both are statable: `graph` and `dom` are
  inlined, so they are stated of the sets the translation writes out
  (`source_graph_eq_to_snd_dom`, `source_finite_dom_map_of`).  The
  unfolding now fires and leaves `FINITE (IMAGE _ _)` with the
  finiteness of the underlying set as a fact.  What is left is ambient:
  Isabelle closes it from `finite_imageI [simp, intro]`, and the HOL4
  seeds declare no counterpart of `IMAGE_FINITE`.
* **list_L7861_listrel1_converse** -- closed.  The definition was stated
  pointwise (`source_listrel1 r xs ys <=> ...`) where the source states
  it of the set (`listrel1 r = {(xs, ys). ...}`), so `unfolding
  listrel1_def` met no occurrence in a goal that equates two relations.
  Stated at the source's argument, the goal closes; the whole list/map
  family is unchanged otherwise (516 solved against 515).
* **list_L7771_wf_measures** -- closed (0.012s), and
  **list_L7775_in_measures_2** with it (0.054s).  `unfolding
  measures_def by blast`.  The source defines `measures fs = inv_image
  (lex less_than) (map ...)`, and blast assembles `wf_inv_image`,
  `wf_lex` and `wf_less_than`; the translation defined it by recursion
  on the list of measure functions, so the same citation left clauses
  that said nothing about `WF`, and `benchIsabelleAmbient` recorded the
  recursion as the ambient `Simp` -- a divergence of its own, since
  Isabelle's `measures_def` is a plain definition and `in_measures` is
  the simp rule.

  Restated as the source's composite over the translation's own
  `source_lex`, with `source_in_measures` transplanted as the ambient
  simp rule at List.thy:7719.  The three well-foundedness rules blast
  assembles are now where each belongs: `wf_inv_image [simp,intro!]`
  and `wf_less_than [iff]` have HOL4 carriers and are seeded
  (`WF_inv_image_AUTO`, `WF_LESS_AUTO`); `wf_lex [intro!]` has none --
  HOL4 has no equal-length lexicographic order -- so it is stated in
  the translation as `source_wf_lex` and declared through
  `benchAmbient.declared_rules`.

  `WF_inv_image_AUTO` is seeded `[simp, intro]` and not `[sintro]`:
  Isabelle's `intro!` is safe, but seedAudit's inversion obligation for
  a safe intro is `WF (inv_image R f) ==> WF R`, which is false (a
  constant `f` empties the inverse image).  This follows the
  `wf_lenlex` note already in `listAutoSeedScript`.

  The same divergence hid three more: Isabelle's ambient context for
  `lex` is `Nil_notin_lex [iff]` (:7227), `Nil2_notin_lex [iff]`
  (:7230), `Cons_in_lex [simp]` (:7233) and `lexl_not_refl [simp]`
  (:7295), none of which HOL4's LLEX (prefix order) or SHORTLEX
  (length first) can carry.  All four are stated of `source_lex` and
  declared; without them the unfolded composite is opaque and
  `in_measures` does not close.  Measured after: all five measures
  goals solve (0.012 / 0.045 / 0.054 / 0.046 / 0.061).
* **list_L2806_zip_map1**, **list_L2810_zip_map2** -- closed, the
  `instantiated fact not applied` class in full.  `zip_map_map[of f xs
  "\<lambda>x. x" ys]` matched the quoted identity against the theorem as
  written, identifying the identity's `[:'a]` with the theorem's
  unrelated `[:'a]`; renaming the theorem apart and specialising at
  insertion closes both (0.038s, 0.006s).
* **list_L7256_lenlex_conv**, **list_L7318_lenlex_length**,
  **list_L7570_asym_lenlex** and **list_L7300_Nil_lenlex_iff2** --
  closed (0.053 / 0.054 / 0.047 / 0.044), and with them the whole
  `list relation lifting` class except `list_L7922_wf_listrel1_iff`,
  which has a cause of its own and is re-classed
  `well-foundedness through the accessible part`.

  The same defect family as `measures` and `listrel1`, D-D11: the
  source *composes* `lenlex` -- `inv_image (less_than <*lex*> lex r)
  (%xs. (length xs, xs))` -- and every source result about it is
  proved by `unfolding lenlex_def`, so a translation that states it
  as `SHORTLEX` (the same order) leaves that citation nothing to
  unfold.  `source_lenlex_def` is now the source's composite over the
  translation's own `source_lex`; `benchIsabelleAmbient` reclassifies
  it `Alias -> Definition`, which is what keeps the constant folded in
  a goal until a method names `lenlex_def`, exactly as in Isabelle;
  and `inv_image_def` and `lex_prod_def` map onto
  `relationTheory.inv_image_def` and `pairTheory.LEX_DEF`.

  Isabelle's ambient context for `lenlex` came across with it:
  `wf_lenlex [intro!]` (:7197) and `lenlex_transI [intro]` (:7223) as
  `declared_rules`, `Nil_lenlex_iff1/2 [simp]` (:7244, :7245) as
  `declared_results`.  `asym_lex_prod [simp]` (Wellfounded.thy:1318)
  joins them, and the three unattributed facts L7570's method names --
  `asym_inv_image` (Relation.thy:1677), `asym_less_than`
  (Wellfounded.thy:987), `asym_lex` (List.thy:7511) -- are stated in
  the translation and mapped, where they had been `unrepresented`.
  `in_lex_prod [simp]` and `wf_lex_prod [intro!]` have HOL4 carriers
  and are seeded instead (`LEX_APPLIED_AUTO`, `WF_LEX_AUTO`), as is
  `in_inv_image [simp]` (`IN_INV_IMAGE_AUTO`); `wf_lex_prod` is seeded
  `[intro]` and not `[sintro]` because seedAudit's inversion
  obligation `WF (R LEX Q) ==> WF R /\ WF Q` is not closed by its
  prover stack.

  `Wellfounded.thy` had to be added to `declaring_theories` and to the
  Option/List/Map/String `ancestry` lists, which the mined closures
  confirm.

  The two compensating seeds in `listAutoSeedScript`,
  `LENGTH_LT_SHORTLEX_AUTO [intro]` and `SHORTLEX_LENGTH_LE_AUTO
  [dest]`, are deleted: their own comment said they existed only
  because the translation's `lenlex` was HOL4's recursion rather than
  the source's length comparison, and that is no longer so.
  `SHORTLEX_TRANSITIVE_AUTO` stays -- it mirrors Isabelle's
  `lenlex_transI` on HOL4's own carrier, which is the seeds' job; the
  corpus reaches the transplanted `source_lenlex_transI` instead
  because the goals wear the folded constant, as Isabelle's do.

  Two generalization tests are new rather than restored:
  `schema-asym-lenlex-iterated` and `schema-lenlex-length-iterated`
  state L7570's and L7318's recipes over `source_lenlex (source_lenlex
  r)`, which the corpus does not contain.

## The measurement's own simpset (2026-09-18)

`benchLib.clean_simpset` rebuilt the ambient simpset from `ssfrags_of`,
which drops every history item that is not an `ADDFRAG` -- including
`derive_clasimp_ss`'s `remove_simps ["APPEND_ASSOC"]`.  Every goal in
every family was therefore measured on a simpset whose appends loop.
Diagnosis, evidence and the fix (`simpLib.filter_rewrites`, owner's
choice among three options) are in
`parity1_phaseD_harness_simpset.md`.  First consequence measured:
`list_L7823_append_listrel1I`, recorded as needing "an existential
witness splitting a list at a member", closes in 0.425s.  The whole
level-2 corpus is being re-measured against it.

## The set-extensionality candidate is refuted (2026-09-18)

The queued candidate root cause above -- "the predicate encoding drops
set extensionality", measured 2026-08-28 at **+20 / -9** with
`FUN_EQ_THM` installed ambiently -- was re-measured on the current
engine, at the corpus budget, over all six level-2 families against
HEAD's records:

| family | drift |
|---|---|
| sets | +0 / -11 |
| classical, linarith, presburger, algebra | none |
| listmap | +0 / -6 |

**+0 / -17.**  Every gain the old measurement recorded is already
solved without the rule -- the engine work since overtook all twenty --
and only the damage is left: the congruence and set-equality goals
whose shape the expansion destroys (`set_L456_ball_cong`,
`set_L461_ball_cong_simp`, `set_L466_bex_cong`,
`set_L471_bex_cong_simp`, `set_L535_equalityD1`, `set_L538_equalityD2`,
`set_L548_equalityE`, `set_L554_eqset_imp_iff`, `set_L972_image_cong_simp`,
`set_L1604_Pow_singleton_iff`, `set_theory_L36`, `list_L2834_set_zip`,
`list_L3340_inter_coset_fold`, `list_L8619_compl_coset`,
`list_L8638_filter_set`, `product_type_L1133_Sigma_Union`,
`product_type_L1184_sing_Times_sing`).

So this is not an owner decision after all: the measurement settles it.
Isabelle does not declare `fun_eq_iff` simp, and on the current engine
neither should the layer.  Probe was `PROBE-FUNEQ` in
`benchLib.clean_simpset`, reverted; grep returns nothing.

## A segment of a SORTED list (2026-09-19)

`list_L6104_sorted_butlast`'s method is `by (simp add: assms
butlast_conv_take)`: the citation rewrites the front into
`TAKE (LENGTH xs - 1) xs`, and Isabelle then closes the residual with
`sorted_wrt_take`, which it declares `[simp]` in the same block as
`sorted_wrt_drop` (List.thy:5882).  HOL4 states neither, so the residual
`SORTED le (TAKE (LENGTH xs - 1) xs)` had nothing to close it.

Isabelle's `sorted_wrt` is all-pairs and HOL4's `SORTED` adjacent, but
the segment rules hold for the adjacent reading with no side condition
on the relation either -- `SORTED_APPEND_GEN` is unconditional in HOL4,
and `TAKE_DROP` splits the list:

    metis_tac[sortingTheory.SORTED_APPEND_GEN, listTheory.TAKE_DROP]

proves both.  Added as `SORTED_TAKE_AUTO[simp]` and
`SORTED_DROP_AUTO[simp]` in `seeds/sortingAutoSeedScript.sml`.

Three earlier attempts went through `SORTED_EL_SUC` and `EL_TAKE` /
`EL_DROP`; the TAKE half went through, the DROP half failed all three
times.  The append route proves both in one line and is the route
Isabelle itself takes (`unfolding sorted_wrt_append`).

Selftest check: "a segment of a sorted list is sorted" in
`seeds/selftest.sml`, on two non-corpus goals (a segment of a segment,
and a segment under a stripped head).  Ablation: with the two `[simp]`
attributes removed the check FAILED; restored, OK.

## The ambient model classes a [function] wrong (2026-09-19)

`benchIsabelleAmbient.ambient` maps `Function => false`, and the
header comment gives the reason as Isabelle's simpset carrying only a
`fun`'s, a `primrec`'s and a datatype's equations.  That premise is
false.  Probe (Isabelle2025-2, a session on top of HOL):

    function myshuffle :: "nat => nat => nat" where ...
      by pat_completeness auto
    termination by lexicographic_order

    lemma "myshuffle (Suc 0) 0 = Suc 0" by simp   -- closes

Nothing else is stated about the constant, so the equations are in the
default simpset from the `termination` block.  The three rows:

  - `source_upto_def` -- Isabelle does `declare upto.simps[simp del]`
    (List.thy:3577).  Non-ambient is right, for that reason and not
    for the one recorded.
  - `source_shuffles_def` -- termination at List.thy:318, so ambient
    there.  This is what leaves `list_L5527_Nil_in_shufflesI` unsolved.
  - `source_transpose_def` -- `termination transpose` at List.thy:5643,
    ambient there.  But the translation states the constant by its
    index reading -- Isabelle's own `nth_transpose` (5657) and
    `length_transpose` (5650), which it declares nowhere -- so the two
    sides share no equation, and handing this one over would hand a
    goal what the source did not have.

Owner decision (2026-09-19): fix shuffles, record transpose.  The
translation restates `source_shuffles` by Isabelle's three equations;
`upto` and `transpose` get introduction constructors of their own
carrying their reasons.

## Parked: [unfolding] is not a pre-pass (2026-09-19)

`list_L5470_subset_subseqs`'s method is `unfolding subseqs_powset by
simp`.  Isabelle's `unfolding` rewrites the goal with the named
equation before the method runs; the residual here is
`?x. subset = set x /\ MEM x (source_subseqs xs)`, which is what is
left once the ambient `IN_IMAGE` has taken the membership apart first
and the citation's left-hand side is gone.  HOL4 rewrites
outermost-first, so a citation handed to the simpset alongside the
ambient set is not the same thing as Isabelle's separate unfolding
phase.  Worth measuring as its own root cause.

### Outcome

`list_L5527_Nil_in_shufflesI` solves in 0.037s.  The other twelve goals
in the diagnostic are unchanged, `list_L6453_sorted_transpose` included
(it still reports CHANGED_TAC: no change, which is its recorded
outcome).  Ablation: with `Function => false` restored behind an
`ABLATION-FUNCTION-AMBIENT` marker the new selftest check
"the ambient set carries a function's equations" FAILED; marker
removed, OK.

Two things the fix needed beyond the flag:

  - `benchAmbient.declaration_sites` raises on an ambient argument it
    has no row for, so `source_shuffles_nil_right` needed one.
  - HOL4's `WF_REL_TAC` leaves the measure goals; `>> simp[]` closes
    them.  The equations come out exactly as Isabelle states them, with
    the second row taken apart to a cons.

## The default reading pre-empts the method's (2026-09-19)

`list_L8247_anon_L8247`, method `by (auto simp: fun_eq_iff
list_all_iff)`, goal `source_superset xs = (\ys. source_list_all
(\value. MEM value xs) ys)`.

Diagnosis.  `clasimpLib.auto_with`'s script begins with
`TRY extensional_normalize`, which rewrites the goal's equation into
the reading `extensional_rule` picks: membership wherever a side is
constant-headed at `-> bool`.  `source_superset xs` is constant-headed
and is no set -- it is a predicate short of an argument -- so the goal
becomes `element IN source_superset xs`, and the ambient equation
`source_superset xs ys <=> set ys SUBSET set xs`, stated applied, can
never fire again.  The method names `fun_eq_iff`, i.e. the source
chose the applied reading, and the layer's default overrode it.

Bisect (p14, seeded claset, `fix_parameters` first as the harness does):

  - `AUTO_DEPTH_TAC {blast=4,depth=2}` alone: residual
    `MEM value e, e IN source_superset xs |- MEM value xs`
  - `TRY SET_EQ_TAC` first: same residual (SET_EQ_TAC is innocent)
  - `FULL_SIMP_TAC` first, then the same search: closes, 0 residual

Without `fix_parameters` the goal is still under its binder, where the
root-only normalisation declines, and plain `AUTO_TAC` closes it (p12).
That is why the probe and the harness disagreed.

Decision (owner, one question): the supplied rewrite outranks the
default.  `extensional_normalize` takes the invocation's simpset and
stands down when one of its rewrites takes the equation at its root.
Uniform across `auto_with`, `force_with` and `search_with_simp`.

### Two sites, not one

The engine fix alone did not move the goal: the harness's own `Auto`
recipe prepends `TRY hurdUtils.SET_EQ_TAC` to its `prepare`, and that
pass imposes the same membership reading before `FULL_SIMP_TAC` runs
the method's rewrites.  So the same precedence had to be applied at
the harness's copy: `benchLib.set_equality_pass` stands the pass down
where a rewrite the method named takes the goal's statement at its
root.  Applied to `Auto` (both branches), `Force` and `Fastforce`;
`Blast`'s `preprocess` keeps its own gate, which is separately
reasoned as the `unfolding` the method asked for.

### Outcome

`list_L8247_anon_L8247` solves in 0.065s.  The other six goals in the
diagnostic are unchanged.  clasimp's selftest: the new check
"a supplied rewrite decides the reading of an equation" was the only
failure before the engine fix (EXIT=1) and the suite is green after it
(EXIT=0).

### The first veto was far too broad

Stated as "a supplied rewrite takes the equation at its root", the test
is true almost everywhere: the ambient set is appended to every goal's
args, so between them some rewrite matches nearly any statement.  The
first sweep lost ~200 listmap goals and 7 sets goals with nothing newly
solved.  Narrowed to a rewrite that can actually decide the question --
`clasimpLib.states_a_reading`, true only where the rewrite's own
left-hand side is an equation between function-typed terms, which is
what `fun_eq_iff` and a membership reading are and no other rewrite is.

### The harness regression test needed a constant the simpset cannot unfold

The first witness for the harness gate was stated on `EVERY`, and it
was vacuous: with the gate ablated the check still passed.  The reason
is that the membership reading is recoverable for a constant the
corpus simpset already unfolds -- `x IN EVERY p` gets back to
`EVERY p x`, and `EVERY_MEM` closes it from there.  It is not
recoverable for `source_superset`, which is defined applied to both
arguments and has no simpset entry: the residual keeps
`x IN source_superset xs` on both branches for good.

Witness now in `benchmarks/selftest.sml`:

    !xs zs. source_superset (xs ++ zs) =
            \ys. source_list_all (\v. MEM v xs \/ MEM v zs) ys

with `fun_eq_iff`, `list_all_iff` and the two definitions as the
method's rewrites.  Not a corpus entry (the entry is the un-appended
`source_superset xs`).  Ablation of `set_equality_pass`
(`ABLATION-SUPPLIED-READING`): solved in 0.015s with the gate, and
without it the residual is
`[MEM v x, x IN source_superset (xs ++ zs) |- MEM v xs; ...]`.

## Option `these` goals: not a claset gap

`option_relations` records the cause as "OPTREL and the option-set
constructions carry no claset rules".  That is false for
`option_L317_these_empty_eq` and `option_L320_these_not_empty_eq`: with
`benchAmbient` loaded the claset carries 229 iff-derived rules, ten of
them `optionAutoSeed$...`, including both halves of `not_None_eq` and
`not_Some_eq`.

The residual the assigned `auto` leaves on L317 is

    [x' IN B, x IN B, !x. SOME x NOTIN B |- x' = NONE;
     x IN B, !x. SOME x NOTIN B |- NONE IN B]

and the first of those is closed by `CCONTR_TAC THEN auto` and by
`auto` once `x' <> NONE` is among the assumptions; neither `auto` nor
`CS_BLAST_DEPTH_TAC` at depth 20 closes it as it stands.  The step
missing is the goal's own negation: `x' = NONE` is atomic, the
iff-derived rules for options are an intro on `!y. x <> SOME y` and a
dest from it, and neither meets the goal until it is negated.

This is *not* a parity gap.  Isabelle2025-2's `auto` fails on the same
subgoal (measured 2026-09-19):

    lemma "[| x' : B; ALL x. Some x ~: B |] ==> x' = None"  -- auto fails
    lemma "[| x : B; ALL z. Some z ~: B |] ==> None : B"    -- auto fails

while `auto simp add: Option.these_def` closes the source lemma.  So
Isabelle's route never reaches this subgoal and ours does: the
divergence is upstream of the residual, in how the set equation is
taken apart, not in a rule the claset lacks.

## Next candidate: linear arithmetic in the simplifier's context

`HOLBENCHDIAGNOSTICS=1` with `HOLBENCHGOAL=<ids>` prints each goal's
recipe, residual and working classification -- the cheapest way to read
a shortfall.  Three of the six goals read that way come back to one
cause:

- `list_L5008_Ball_set_replicate` (`simp`):
  `0 < n ==> (P a <=> P a \/ n = 0)`.  The two sides agree once `n = 0`
  is read as the complement of `0 < n`.
- `list_L6053_sorted_iff_nth_mono` (`auto simp: ... nat_less_le`):
  hypothesis `!l r. l < r ==> ...`, assumption `left <= right`, goal at
  `(left, right)`.  Closing needs `left < right \/ left = right`.
- `list_L5301_nth_rotate1`: `1 + index` on one side, `SUC index` on the
  other.

Isabelle's simpset carries linear arithmetic: its `nat` simprocs decide
such atoms against the simplifier's own context.  Ours has a linarith
*solver*, which discharges a rewrite's side condition and never looks
at an atom standing in the goal.  A decision-procedure fragment over
the context -- what `numSimps.ARITH_ss` is for `num` -- is the shape of
the fix, stated on this layer's own `linarith/` so it is not one
carrier's.

## The harness's reading test must reach where SET_EQ_TAC reaches

`set_equality_pass` gated the whole pass on
`clasimpLib.reads_as_membership simpset statement`, with `statement`
the goal after stripping `!`.  `hurdUtils.SET_EQ_TAC` is
`ONCE_DEPTH_CONV SET_EQ_CONV`: it takes an equation between sets
wherever it stands.  `set_L872_Un_singleton_iff` and
`set_L875_singleton_Un_iff` are iffs *between* set equations
(`A ∪ B = {x} ⇔ …`), so the goal's own conclusion is an equation
between booleans, the root-level test said "not a membership", and the
pass stood down on goals every one of whose equations is a membership.
Residuals kept `v_A0 ∪ v_B0 = {item}` as an unexploded assumption.

Fix: the pass decides per equation it reaches, not once for the goal —
`ONCE_DEPTH_CONV` of a conv that runs `SET_EQ_CONV` where
`reads_as_membership` holds of *that* equation and fails elsewhere.
`reads_as_membership` is now eta-reduced so the head scan happens once
per simpset rather than once per subterm.

## The reading is read off the invocation, not the simpset it starts from

With the pass deciding per equation, `product_type_L1159_times_eq_iff`
was lost: its goal is an iff between two `source_Sigma` equations, and
`source_Sigma` was not among the collected heads.  The whole of what a
Sigma has stated on its membership is `mem_Sigma_iff`, which the corpus
carries as one of Isabelle's `[iff]` declarations — a method *argument*,
not part of the simpset the pass is handed.  `set_equality_pass` now
reads against the simpset extended with the invocation's own rewrites.

Both mechanisms are ablation-validated at the corpus level in the final
code state:

  - argument-sourced heads removed → L1159 fails, residual
    `… , source_Sigma v_A0 (λb_uu_. v_B0) = source_Sigma v_C0 (λb_uu_. v_D0) |- item' ∈ v_A0`
    (the equation sits unconverted among the assumptions);
  - per-equation depth removed (root-only gate) → sets loses exactly
    `set_L872_Un_singleton_iff` and `set_L875_singleton_Un_iff`.

Unit witnesses for either were tried and are vacuous: on a goal small
enough to state as a unit test the equation reaches the search as an
assumption, and the engine's own reading step — whose simpset *is* the
extended one — takes it from there.  Only a goal that keeps the equation
strictly inside its conclusion, where the conclusion is no set equation
at all, needs the pass.  Two such tests were written, measured against
both ablations, found to pass under each, and removed; the regression
net for both mechanisms is the level-2 family accounting.

## The invocation's own rewrites must reach a subterm before the ambient rules

`list_L5008_Ball_set_replicate` left
`(0 < n ⇒ P a) ⇔ (P a ∨ n = 0)` standing.  Measured facts:

- Isabelle's own `simp` fails on that residual, in both spellings of
  the antecedent (`0 < n` and `n ≠ 0`; Isabelle's `neq0_conv`
  normalises the second into the first exactly as HOL4 does).  So the
  residual is not the gap -- the route to it is.
- The method names `set_replicate_conv_if`.  Its redex
  `set (REPLICATE n a)` sits under `MEM b_x (REPLICATE n a)`, which
  ambient `MEM_REPLICATE` matches whole; HOL4 rewrites outermost-first,
  so the ambient rule consumes it and the `if` is never built.
  Isabelle rewrites innermost-first and never has the choice.
- With the `if` built, the case split lifts `n = 0` over the whole
  equation and settles both sides at once
  (`DEPTH_CONV (REWR_CONV conv_if)` then the method: goal closed).

Fix: `context_first` now carries the invocation's rewrites, not just
the goal's assumptions -- the same pass, against what the invocation
states rather than only what the goal states.  Probe: the context pass
with the rule closes the goal, without it leaves the residual.

Two kinds of supplied rewrite must stay out of that pass, measured on
the corpus (unfiltered: +2 / -9):

- one the ambient simpset has a rule about at the same redex
  (`disjnt_def` beside `DISJOINT_INSERT`): they compete at one node,
  which is not the traversal-order divergence -- `set_L2015` lost;
- one that reproduces its own left-hand side (`upt_rec`): it makes
  progress only against a simpset that reduces what it builds, and the
  early pass has none -- the seven `upt`/`upto` goals and
  `list_L7537_lexord_irrefl` lost.

With both filtered out: +2 (`list_L5008_Ball_set_replicate`,
`list_L5470_subset_subseqs`), 0 lost, all six families re-measured.

## Miniscoping laws, and the closure they reshape

Isabelle declares the twelve miniscoping laws (`ex_simps`, `all_simps`,
`src/HOL/HOL.thy:1396-1414,1442-1443 @ f7e02b7e`) simp; HOL4 proves all
twelve and declares none.  Declared plainly `[simp]` they measured
sets +2 / listmap -2: HOL4 reaches a quantifier before its body, so a
law fired there pushes the quantifier past a side the body's own
antecedent had not yet been read with.  Declared through a new
`simp_bottom_up` -- clasimpLib's existing low-priority reducer, the one
`[iff_bottom_up]` already uses, matched higher-order because the laws
are higher-order patterns -- they measured sets +2 / listmap -1.

The remaining loss, `list_L7995_equiv_listrel`, bisected to one law:
`BOOL_AUTO_EX_AND_RIGHT`, `(?x. P /\ Q x) <=> P /\ (?x. Q x)`.  Traced
(simplifier trace at level 4, plus prints inside the subgoaler):

- `source_LIST_REL_in_lists` leaves `ys` undetermined, so
  `QUANTIFY_CONDITIONS` closes the condition:
  `?relation ys. (!l r. relation l r ==> ...) /\ LIST_REL relation xs ys`.
- The first traversal pass reaches the rewrite before the implication
  congruence has put the goal's own antecedent
  (`LIST_REL v_R0 left right`) in context, so the witness match fails
  there for want of the assumption, not for want of the shape.
- On the pass that does have it, the reducer has since miniscoped the
  condition to
  `?relation. (!l r. ...) /\ ?ys. LIST_REL relation xs ys`, and the
  conjunct that names the witness now sits under its own existential,
  which no assumption matches.

Fix, in `witness_subgoaler`: the condition is read with the
existentials pulled back out of the conjunction (`GSYM
LEFT_EXISTS_AND_THM`, `GSYM RIGHT_EXISTS_AND_THM`, higher-order,
top-down), and the pulled form is what the tactic proves -- the
conversion theorem discharges the original.  Only the conjunctive
readings are undone: the closure is a conjunction of premises, and
those two laws are the readings of it the declaration can reshape.

Regression test (`src/auto/clasimp/selftest.sml`, not a benchmark
entry): a rule with two premises, one carrying a relation the
conclusion does not determine, against a goal whose second premise is
its own antecedent -- so the context arrives only after the descent,
as in the corpus.  Ablation: with the pull disabled the row fails and
`list_L7995` fails; with it, both pass.

A synthetic goal that states both premises as assumptions proves
nothing here: the condition is then matched on the first pass, before
the reducer has miniscoped it, and passes under the ablation too.

Measured with the subgoaler fix, all six families at level 2: sets
342/353 (+2: `set_L421_ball_triv`, `set_L425_bex_triv`), listmap
540/602, classical 25/25, linarith 46/46, presburger 34/34, algebra
8/10 -- every family but sets exits 0, and sets drifts only by the two
gains.  Visible corpus 993 -> 995.  The `bounded-quantifier one-point`
shortfall class is retired by this.

## Definite description (sets) — two causes, neither an engine gap

Re-measured 2026-09-20 (commit 86115d2aa).

- `set_L1844_the_elem_eq` (`CHOICE {x} = x`, method `simp add:
  the_elem_def`).  Harness diagnostics: recipe
  `simp[rewrite(pred_set$CHOICE_DEF), ...]`, outcome
  `failed:residual goals: [CHOICE {v_x0} = v_x0]`, elapsed 0.102 —
  the goal comes back untouched, so nothing was searched.  Cause:
  `CHOICE_DEF` is `∀s. s ≠ ∅ ⇒ CHOICE s ∈ s` (new_specification), not
  an equation; Isabelle's `the_elem_def` is one.  The equation that
  would close it, `CHOICE_SING`, is the goal, withheld by A1.
  Isabelle's own simp fails identically on an axiomatized choice
  constant.  No engine action.
- `set_L1847_is_singleton_the_elem`.  The assigned tactic and its
  rewrites close the goal **as stated** in 0.012 s (probe p78).  The
  harness's `set_equality_pass` converts both equations to their
  membership reading first (probe p78: `reads` is true of the
  right-hand equation), and on
  `(?b. !x. x IN A <=> x IN {b}) <=> (!x. x IN A <=> x IN {CHOICE A})`
  the search does not return (>115 s, probe p77; harness timeout at
  300 s).  Isabelle's `auto` does not return on that reading either
  (killed at 54 s).  The loss is the corpus pass, not engine strength;
  narrowing the pass is a corpus decision needing a six-family
  measurement, and Phase D is engine scope.

Sets family re-run after the note rewrite: exit 0 (accounting holds).

## The citation's instantiation (listmap) — traced, then represented

Diagnosis (2026-09-20).  `list_L1460_split_list_propE`,
`list_L1484_split_list_first_propE`, `list_L1511_split_list_last_propE`
were filed as "search returns nothing at ten times the budget".  The
search is not what stands in the way:

- harness diagnostics for L1460: recipe
  `BLAST_TAC[fact(parityTranslation$source_split_list_prop), ...]`,
  outcome `timeout`, elapsed 31.786;
- probe p85, goal with the fact as an assumption:
  - fact instantiated at the goal's list **and** predicate
    (`ISPECL [v_xs0, v_P0]`) — closes at depth 4 in 0.005 s;
  - list bound, predicate fixed — closes at depth 8 in 0.020 s;
  - predicate bound (list fixed or not) — nothing at depth 8, and the
    cost grows with depth (0.001 s at 4, 0.32 s at 10), which is what
    `BLAST_TAC`'s deepening to `depth_limit = 20` spends the budget on;
  - probe p86 variant D: even with a *constant* predicate in the goal,
    a universally bound predicate in the fact is not instantiated.
- Isabelle scratch session: handed the general fact with `using`,
  Isabelle's own `blast` reports "Failed to apply initial proof method"
  rather than searching.  The engine is at parity; no Phase D action.

The loss is the recipe: the method cites `split_list_prop [OF assms]`,
the fact already resolved against the goal's own assumption, and the
name table answered the whole citation with the general theorem.

Owner decision (asked 2026-09-20): implement `[OF assms]` only, as a
corpus-side commit, then re-measure all six families.  `[of ...]` and
`[where ...]` stay recorded.

Change: `benchRecipe.to_recipe` now reads a citation ending in
`[OF assms]` as the fact at the instance the goal's own leading
antecedents determine — premises matched against antecedents in the
order both are written, longest matching prefix, hard error naming the
citation when the first premise matches nothing.  The premises stay
(the goal's antecedent discharges them), so the argument says no more
than the citation does.  Regression test in
`benchmarks/selftest.sml` on a goal that is not a corpus entry, plus
the negative case.

Evidence and result (commits 1a555de80, 5ad32da32):

- six-family sweep sw1 after the change: sets 0, listmap **exit 1**
  with `newly solved: [list_L1460, list_L1484, list_L1511]`, `lost: []`,
  classical 0, linarith 0, presburger 0, algebra 0;
- records removed, listmap re-run: exit 0.  Visible corpus 995 -> 998
  (sets 342, listmap 543, classical 25, linarith 46, presburger 34,
  algebra 8);
- ablation (`if false (* ABLATION *) andalso ...` in `cited`): the new
  selftest row FAILED and the suite exited 1; marker removed, rebuilt,
  both rows OK and `./selftest.exe` exit 0;
- detectors, `HOLGUARDSFAMILY="List/map"` on the three goals: A1 3,
  A2 3, A3 0, A4 0 -- **identical with the change ablated**, and the A1
  rows are the ones parity1_phaseA_findings.md:388 already records.
  METIS instantiates the predicate variable that blast does not, which
  is why A1 fired on these entries all along.

## 2026-09-20 -- scouting the remaining listmap classes

Four classes read, three of them measured.  None is an engine gap; the
notes they carry are being sharpened to what the measurement says.

### `an injectivity premise no ambient fact reaches` (string_L178)

Probe q1 (corpus-shaped simpset: filtered clasimp_ss, cond_depth 40,
benchmark safe solver, linarith unsafe solver, witness subgoaler):

- the goal with both cited rewrites reduces to
  `CARD (IMAGE CHR (count 256)) = 256` and stops;
- the condition `CARD_IMAGE_INJ` asks for reduces to
  `!x y. x < 256 /\ y < 256 /\ CHR x = CHR y ==> x = y` -- membership
  normalised, `CHR_11` (ambient, [simp], conditional on both bounds)
  never fires, because its conditions stand as *earlier conjuncts of
  the same antecedent* and no conjunction congruence carries them.

Isabelle, measured on the same shape (scratch session, a conditional
simp rule `x < 256 ==> y < 256 ==> (f x = f y) = (x = y)`):

- `ALL x y. x < 256 & y < 256 & f x = f y --> x = y` -- **simp fails**,
  no progress at all;
- the same with `x : {..<256}` -- simp normalises the memberships and
  **fails**;
- `x < 256 ==> y < 256 ==> f x = f y ==> x = y` (premises as
  assumptions) -- simp closes it.

So HOL4's condition solver is at parity: Isabelle's simplifier does not
discharge this condition shape either.  Isabelle closes the source goal
because `card_image`'s premise is the atom `inj_on char_of_nat {..<256}`
and `inj_on_char_of_nat` rewrites it to T.  The gap is the premise's
shape in HOL4's two counterparts, not the solver's strength.

### `injectivity and surjectivity` (three goals, residuals measured)

- `list_L6690_distinct_if_distinct_map`: residual
  `ALL_DISTINCT (MAP function' xs) |- ALL_DISTINCT xs` in 0.156s, 0
  expansions.  Isabelle's `distinct_map` is an *iff* whose left side is
  the goal's antecedent, so rewriting the antecedent closes it.  HOL4's
  bundle answers with `ALL_DISTINCT_MAP` -- which is this goal, withheld
  by A1 -- and `ALL_DISTINCT_MAP_INJ`, whose premise is injectivity
  everywhere where Isabelle's is injectivity on the list's elements.
  Nothing decomposes the antecedent.  Not "an INJ claim the tactic does
  not decompose".
- `product_type_L1329_bij_betw_map_prod`: the BIJ *was* decomposed --
  the residual carries both INJ halves unfolded -- and what is left is
  the SURJ half on a Sigma.  Isabelle's `bij_betw_def` leaves an image
  *equation*, `f ` A = B`, which auto reads through membership; HOL4's
  `BIJ_DEF` leaves the atom `SURJ f s t`, and the method's citations
  name no unfolding for it (Isabelle has no `surj_on` to cite).
- `product_type_L988_bij_swap`: the source states it of the constant
  `prod.swap`, whose `inj_swap [simp]` and `surj_swap [simp]`
  (Product_Type.thy:978,984) are ambient there; `simp add: bij_def`
  closes it from those two atoms.  The translation inlines swap as
  `\p. (SND p, FST p)`, and measured in Isabelle on that inlined form:
  `simp add: bij_def` leaves `inj ... /\ surj ...`, and `auto` fails.
  Parity holds; the loss is the inlined constant.

### `transitive closure from a step list` (list_L7054) -- live candidate

Isabelle's `set (trans_list_step ps) <= (set ps)^+` after unfolding:
`auto` closes it, `blast` alone does **not** (measured).  What closes it
is ambient machinery HOL4's layer has no counterpart for:
Transitive_Closure.thy:1603-1606 adds four *unsafe simp solvers*
(`Trancl`, `Rtrancl`, `Tranclp`, `Rtranclp` -- the decision procedure in
`src/Provers/trancl.ML`), and `r_into_trancl` is declared `[intro]` at
the inductive definition.  Measured there: plain `simp` closes
`(a,b) : set ps ==> (b,c) : set ps ==> (a,c) : (set ps)^+`.

HOL4 declares nothing at all about `set_relation$transitive_closure`:
no simp rule, no claset rule, no solver.  `tc_rules` states both
introduction rules in membership form.  Probe q4 asks whether declaring
them (unsafe intro) closes the goal.

### list_L7054 measured (probes q5-q9, 2026-09-20)

Transcribed the failing residual (two memberships the tableau is left
holding) and ran the corpus's own AUTO under varied claset and bounds:

| world | bound | result |
|---|---|---|
| ambient as shipped | blast 4, depth 2 | fails |
| + `tc_rules` unsafe intro | 4, 2 | fails |
| + `tc_rules`, edges given (core) | 4, 1 | **closes**, 0.009s |
| + `tc_rules` | 4, 3 / 4, 4 | fails |
| + `tc_rules` | 4, 5 | **closes** |
| + `tc_rules` | 12, 2 | fails (46s) |
| + `tc_rules` + `MEM_MAP_CASES_AUTO` **safe** | 4, 2 | **closes** |

`auto_tac ctxt = mk_auto_tac ctxt 4 2` (src/Provers/clasimp.ML:161), so
blast 4 / depth 2 is Isabelle's own bound and not a corpus choice.

Reading: the closure costs one stage once the edges are in hand; the
decomposition of a membership in a FLAT over a MAP over a FILTER costs
the rest.  Isabelle spends nothing there -- `set_map`/`set_concat` are
simp and `imageE` is `elim!` -- while listAutoSeed declares the mapped
reading unsafe.  That deviation was bought with a measurement
(`set_L1610_Pow_Compl` 88 branches against 3638 and past its budget),
and `set_L1610_Pow_Compl` has since become a shortfall of its own
(`witness the method supplies`: the source method supplies a witness the
recipe compiler cannot represent), so the cost that justified the
deviation may no longer be a cost.  A transitive-closure solver --
Isabelle's four unsafe simp solvers, Transitive_Closure.thy:1603-1606 --
stands in for the one stage, not the four.

Change under measurement (sweep r1):

- `seeds/listAutoSeedScript.sml`: `MEM_MAP_CASES_AUTO` `[dest]` ->
  `[sdest]`, which is Isabelle's `imageE [elim!]`;
- `seeds/set_relationAutoSeedScript.sml` (new): `TC_STEP_AUTO` and
  `TC_JOIN_AUTO`, the inductive definition's own rules, both `[intro]`;
- `seeds/autoSeedScript.sml`: the new unit in the ancestry.

## 2026-09-20 -- list_L7054 closed by the safety class alone

Sweep r1 (six families, seeds change = MEM_MAP_CASES_AUTO [dest] ->
[sdest] plus a new set_relationAutoSeed unit with TC_STEP_AUTO and
TC_JOIN_AUTO): classical, linarith, presburger, algebra and sets all
exit 0, i.e. no goal changed status; listmap drifts by exactly one --
solved 544 against an expected 543, newly solved
list_L7054_set_trans_list_step_subset_trancl, nothing lost.  Visible
corpus 998 -> 999.

Ablation a1, that goal alone:
  A  [dest] + the closure rules      failed, same residual as before
  B  [sdest], closure unit removed   solved 0.093s
  C  [sdest] + the closure rules     solved 0.090s
So the safe class is necessary and sufficient and the closure rules earn
nothing; the set_relationAutoSeed unit is deleted (its stale .hol
artefacts too -- Holmake fails with "Don't know how to build necessary
target(s)" until .hol/objs, .hol/make-deps, .hol/docs and .hol/logs are
cleaned of the removed script).

Confirms the sharpened shortfall note: the closure was never the gap.
HOL4 reaches the closure join from the facts the recipe supplies; what
stood past the bound was the decomposition of a membership in a FLAT
over a MAP over a FILTER.

### Correction: the closure rules are load-bearing after all

Ablation a1 stage B (safe elimination, closure unit "removed") reported
the goal closing without the closure rules.  That world still had them:
deleting set_relationAutoSeedScript.sml and its ancestry line leaves
.hol/objs, .hol/make-deps, .hol/docs and .hol/logs entries behind, and
the rules stay in force until those are cleaned.  Once cleaned, the goal
fails at the closure join -- in the family run (conf1), in a focus
single-goal run (chk1) and under stage B's exact selftest command (chk2)
alike, with residual

  MEM (x',item_2) pairs, MEM (item_1,x') pairs
    |- (item_1,item_2) IN transitive_closure (set pairs)

So the two mechanisms are complementary: the safe elimination takes the
memberships apart, the closure rules close the join, and each alone
leaves the goal open.  Landed as cb7ddc1d5 (elimination + seeds rows),
7cab49dbd (closure unit), c5cc211e7 (record retired).  Visible corpus
999.

## Next: list_L8705_set_relcomp (membership through a guarded flatten)

With the safe elimination the run now leaves two residuals in 0.798s
(expansions=4, depth=4, branches=80):
  1. the backward direction -- the pair has to be placed in the branch
     the test selects, inside FLAT (MAP (\xy. FLAT (MAP (\yz. if
     SND xy = FST yz then [(FST xy,SND yz)] else []) yzs)) xys);
  2. from MEM (x,p_2) yzs and MEM (p_1,x) xys, prove
     ?m. MEM (p_1,m) xys /\ MEM (m,p_2) yzs -- the witness stands in
     the assumptions as the variable the eliminations introduced.
searchWork is measurement only, so (2) is not a starved-budget story;
the candidate reading is metavariable/eigenvariable ordering.  Probe
nx2 measures (2) standalone, behind an elimination, and beside a hard
branch.

## list_L8705_set_relcomp: root cause found (2026-09-21)

Ruled out by measurement, in order: starved shared budget (`searchWork` is
measurement only); shared metavariables and eigenvariable ordering (nx4, all
variants close in 0.011-0.019s); the large guarded-flatten equivalence in the
context (nx6, closes in 0.002-0.010s); the set existential `?s` left by the
image unfolding (nx8 `one_point`, still OPEN:1); the pointwise reading of
`s = set x` (nx7, all three forms close).  Deepening makes it worse, not
better: AUTO(4,4), (8,6) and (12,8) all run past 60s where the assigned
bound finishes in 0.8s.

What fails is the **second** layer of the flatten.  One guarded flatten
closes (nx10 `inner_flatten`, 0.034s); two nested do not (nx11
`two_layer_coupled`, OPEN:1 0.153s).  After `MEM_FLAT_AUTO` the goal is
`?l. MEM l (MAP f xs) /\ MEM y l`, and `l` is fixed only by an equation
under a further existential.  Measured on both provers: **neither HOL4's
simp nor Isabelle's eliminates a quantifier so fixed** (probe Probe.thy,
`ISA nested_one_point` comes back unchanged).  So the layer beneath is
never exposed, and the search has to guess the list `l` names.

Isabelle never reaches that shape.  Its simp alone takes the whole nest to
normal form:

    (p1,p2) : set (concat (map (%xy. concat (map (%yz. if snd xy = fst yz
      then [(fst xy, snd yz)] else []) yzs)) xys))
    ==>  EX x:set xys. p1 = fst x /\ (EX x:set yzs Int {yz. snd x = fst yz}.
           p2 = snd x)

because `UN_iff` (Complete_Lattices.thy:1052) and the image clause of
`bex_simps` (Set.thy:1663) are simp there: the first reads a membership in
`BIGUNION (IMAGE B A)` by naming A's element and **applying** B to it, the
second does the same for an image a quantifier binds.  Applying the
function is what beta-exposes the next layer.  HOL4 reaches the same
membership as IN_BIGUNION and IN_IMAGE separately, which leaves the
undetermined set standing instead.

Fix (seeds): `IN_BIGUNION_IMAGE` and `EXISTS_IN_IMAGE` declared [simp] in
pred_setAutoSeed (`FORALL_IN_IMAGE` was already [iff]), and their membership
reading for lists, `EXISTS_MEM_MAP_AUTO`/`FORALL_MEM_MAP_AUTO`, in
listAutoSeed -- the reading HOL4 needs because it states list membership as
MEM, not as `IN set`.  These are not the image rewrite listAutoSeed declines:
a bare `MEM y (MAP f xs)` is untouched; only a membership a quantifier binds
is taken.  Measured with the rules in force, SIMP_CONV takes the corpus
membership to Isabelle's normal form exactly (nx16).

## set_L968_image_cong: root cause found (2026-09-21)

Ruled out first: the goal runs with `expansions = 0` -- its method is simp
alone and the search never fires, so no search-order or depth hypothesis
can be the cause.

Cause: **conjunct order inside the image membership**.  Isabelle's
`image_def` (Set.thy:883-884) exposes the bounded-domain premise before the
value equality; `pred_set`'s `IN_IMAGE` states it after.  The simplifier
carries a conjunct's left siblings into it as context, so stated the
source's way the membership `item IN collection` is in hand when the
equality's right-hand side is simplified, and the goal's own premise
`x IN N ==> f x = g x` applies there.  Stated HOL4's way it never does.

Probe im1, decisive: `hol4-order` leaves the goal unchanged; `source-order`
closes it outright (`[]`).

Fix (seeds): `IN_IMAGE_AUTO` restated in the source's conjunct order, still
`[iff]`, same content.  `set_L968_image_cong` -> `solved:0.017`.

Sweep sw2: sets 343 solved vs 342 expected, the single difference being this
goal, nothing lost; listmap, classical, linarith, presburger, algebra all
exit 0.  Visible corpus 1000 -> 1001.  Commits 317d623bf (engine),
6cc39cd92 (corpus, retiring the `image_comprehension` record whose note
-- "IMAGE is not unfolded to its comprehension" -- was the wrong diagnosis).

Regression row: `seeds/selftest.sml`, "an image membership rewrites under
its domain premise", through SIMP_CONV.  A first attempt through AUTO_TAC on
a SUBSET goal **passed under the ablation** and was discarded: the search
strips the existential into assumptions, where both conjuncts stand side by
side and the order cannot matter.  What the order decides is the rewriter's
reach, so the check has to be at the rewriter.

## set_theory_L168: root cause found (2026-09-21)

Goal: `a < b /\ b < c ==> ?A. a NOTIN A /\ b IN A /\ c NOTIN A` (int).

Cause: **the witness is a singleton the search must settle before it can
name**.  The ambient claset already derives a safe intro from `IN_SING`'s
`[iff]`: `x = y ==> x IN {y}`.  Against an undetermined set it settles the
set on `{?y}` and leaves the equation naming the element standing, so the
branch denying the other membership is offered a set the equation has not
fixed, and the arithmetic that would decide the denial is handed a literal
carrying an unsolved variable.  Isabelle declares `singletonI [intro!]`
(Set.thy:824) alongside, and its own comment there says why: "Redundant?
But unlike insertCI, it proves the subgoal immediately!"

Probe p51: ambient OPEN in 1.2s; with `!a. a IN {a}` as a safe intro CLOSED
in 1.35s; with `insertCI`'s classical form (Set.thy:778) alone, still OPEN.

Probe p52, eight variants: every goal whose denial comes from an order
premise flips OPEN -> CLOSED, including the minimal `a < b ==> ?s. a NOTIN s
/\ b IN s`; both whose denial is an explicit disequality close either way,
the disequality matching an assumption and fixing the variable directly.
That is why the regression goal's premise is an order and not a
disequality -- the first two attempts used disequalities and passed under
the ablation.

Fix (seeds): `IN_SING_I_AUTO[sintro]` in pred_setAutoSeed.  `insertCI` is
NOT added: it closes nothing here, and a safe intro is not free.

## list_L8187 / list_L8195: root cause found (2026-09-21)

Root cause #4, the list reading of the `ball_simps`/`bex_simps` insert
clause.

Diagnosis.  dg3 diagnostics put both goals at `expansions = 0` -- the
assigned method is simp alone, the search never runs -- with residuals

    (!e. e = x \/ MEM e xs ==> P e) <=> P x /\ !e. MEM e xs ==> P e

and the existential counterpart.  In Isabelle `set (x # xs)` *is*
`insert x (set xs)`, so a bounded quantifier over a cons meets the
insert clauses of `ball_simps` (Set.thy:1650) and `bex_simps` (:1660),
both `[simp]`, and the head splits off above the membership.  HOL4
spells list membership as `MEM`, whose own cons equation is a simp rule
too, and outermost-first a quantified membership descends into *that*
instead; the bound becomes a disjunction and nothing stated on the
quantifier matches it again.

Ruled out: a missing distributive law (the residual is not closed by
the ambient simpset in the corpus world -- measured); a search-order or
depth issue (expansions = 0, nothing searched); the goal's own
characterisation being the only route (A1 withholds `EVERY_DEF` /
`EXISTS_DEF`, but the cited `list_all_iff` / `list_ex_iff` translate to
`EVERY_MEM` and are supplied).

Decisive probe (p55), run in the exact corpus exclusion world
(`markerLib.Excl "list$EVERY_DEF"`, `markerLib.Excl "rich_list$ALL_EL"`,
plus the cited `EVERY_MEM`):

    CONV corpus-all:        the residual, reproduced exactly
    CONV corpus-all-clause: T
    CONV corpus-ex-clause:  T
    CONV clause-alone-all:  P x /\ !e. MEM e xs ==> P e
    CONV clause-alone-ex:   P x \/ ?e. MEM e xs /\ P e

The last two are what settles the order question: stated on the
quantifier the clause is reached before MEM's cons equation.

Fix: `FORALL_MEM_CONS_AUTO[simp]` and `EXISTS_MEM_CONS_AUTO[simp]` in
`seeds/listAutoSeedScript.sml`, the list reading of the same clause root
cause #1 took to images.

Regression row: "a bounded quantifier over a cons splits off the head"
in `seeds/selftest.sml`.  The first draft restated the rule itself and
was discarded; the row now asks for the clause twice over, at a list of
two whose tail is a variable, which is a consequence and not the
statement.  Ablation ab4: row FAILED with the `[simp]` attributes off,
OK restored, marker count 0, suite green both ways.

## Next candidates, read off dg3 (2026-09-21, pre-probe)

`list_L6761_anon_L6761` -- expansions = 0, and the residual is the
statement of the cited `strict_sorted_equal` itself, on
`source_sorted_wrt (STRORD le)`.  The name table does resolve it
(`benchNames.sml:510`, `source_strict_sorted_equal_unique`), so the
question is why the recipe does not carry it; if A1 withholds it as the
goal's own characterisation the goal is a corpus record, not an engine
gap.  Probe before classifying.

`list_L6053_sorted_iff_nth_mono` -- expansions = 3, 61 branches, and
the residual is

    right < LENGTH xs, left <= right,
    !l r. l < r ==> r < LENGTH xs ==> le xs[l] xs[r],
    WeakLinearOrder le |- le xs[left] xs[right]

No induction is needed, contrary to the class note: what is needed is
the split of `left <= right` into `left < right \/ left = right`, the
quantified fact on the first and reflexivity of `le` from
`WeakLinearOrder` on the second.  Isabelle gets the split from the
cited `nat_less_le` as a rewrite; the name table pins that citation
`Native` (`benchNames.sml:747`, pinned in `benchmarks/selftest.sml`
under "only the documented citations resolve as engine-native"), i.e.
claims HOL4's engine does it without being told.  Two things to
measure: whether the ambient layer performs that split at all, and
whether reflexivity is reachable from the `WeakLinearOrder` assumption.
If the split is the miss, this is an engine gap in the subgoaler and in
scope; if the pin is simply wrong, it is a corpus record.

`fold_direction` (`list_L3421`, `list_L3427`, `list_L3430`) -- Isabelle
closes L3421 on ambient `rev_append [simp]` (List.thy:1222) and
`fold_append [simp]` (:3231).  The HOL4 counterpart
`source_fold_append` exists (`parityTranslationScript.sml:2057`) and is
declared to no simpset; the recipe supplies it as a rewrite (visible in
the dg3 recipe dump), so the missing piece is not the citation.  Needs
a residual read.  Translation-layer either way, so out of Phase D's
engine-only scope.

## list_L6053 / list_L6761: diagnosed, both corpus records (2026-09-21)

Probe p60, against the ambient claset and `clasimp_ss` with the corpus
Auto configuration:

    RUN residual-as-stated:          OPEN 1
    RUN split-handed-over:           CLOSED in 0.102
    RUN reflexivity-from-the-premise CLOSED in 0.006
    RUN the-order-split-alone:       CLOSED in 0.010
    CONV nat_less_le:                <unchanged>

So `list_L6053_sorted_iff_nth_mono` needs no induction -- the class
note that said so was wrong for it -- and no reflexivity work either.
The one missing step is taking a `<=` standing in the assumptions to
`< \/ =`.  Owner decision D-D12: the `nat_less_le` pin stays and the
goal keeps a shortfall record, in a new class *the order split the
citation supplies*.

`list_L6761_anon_L6761` never reaches the engine at all: its goal is
`source_strict_sorted_equal_unique` word for word, `benchLib`'s
`permitted_for` refuses a recipe argument that states the goal, and
`validate_raw_goal` raises on one, so the recipe is authored without
the only fact-bearing citation the method names.  Moved to *the only
citation states the goal*, whose note now names both roads to that
place.

Commit `cce2cb7de` (corpus).  listmap exit 0 against the reclassified
records.

## dg4: eleven more listmap shortfalls read (2026-09-21)

Only one of the eleven searched at all; nine ran at `expansions = 0`.

- `list_L5194_rotate_Suc` -- residual is exactly
  `FUNPOW f (SUC n) xs = f (FUNPOW f n xs)`, which is Isabelle's
  `funpow.simps(2)` (`funpow (Suc n) f = f o funpow n f`, Nat.thy:1472)
  and ambient simp there.  HOL4 defines FUNPOW with the *other*
  association -- `FUNPOW f (SUC n) x = FUNPOW f n (f x)`, which is
  Isabelle's `funpow_Suc_right` and is *not* simp there -- and states
  the Isabelle form as `arithmeticTheory.FUNPOW_SUC`, declared to
  nothing.  Best engine candidate of the eleven; probe p61.
- `list_L5207_rotate1_rotate_swap` -- residual
  `f (FUNPOW f n xs) = FUNPOW f n (f xs)`, the cited `funpow_swap1`.
  Its recipe does carry `arithmetic$FUNPOW_COMM` as a rewrite, so the
  citation is supplied and something else is in the way.
- `list_L6315_sort_replicate` -- not a residual but an **exception**:
  `intLib.COOPER_TAC ... IntDP_Munge: Uneliminable natural number term
  remains`.  The method is `by presburger` over a goal carrying list
  terms; Isabelle's presburger abstracts a non-arithmetic subterm to an
  atom, HOL4's raises.  A real boundary question, but COOPER is intLib
  and outside `src/auto`.
- `list_L3381_anon_L3381`, `list_L3385_anon_L3385` -- the hypothesis is
  universally quantified over lists and the goal states the aggregate
  over an IMAGE; closing it means using the hypothesis at `MAP f xs`,
  which is in neither the goal nor the hypothesis.
- `list_L3919_bij_betw_nth` -- the only one that searched (expansions 4,
  55 branches), and it leaves two goals: nth's injectivity on a
  distinct list, and the surjective half.
- `list_L6487`, `list_L6873`, `list_L5441`, `list_L8701`, `list_L6835`
  -- residuals stand on the translated constants with their cited facts
  supplied; each needs its own reading.

## list_L5194: root cause found (2026-09-21)

Root cause #5, the successor clause of `funpow`.

Probe p61, at the ambient `clasimp_ss`:

    CONV funpow-at-suc:                <unchanged>
    CONV funpow-at-zero:               x
    CONV L5194 ambient:                <unchanged>
    CONV L5194 + FUNPOW_SUC:           T
    CONV L5207 ambient:                <unchanged>
    CONV L5207 + FUNPOW_COMM:          <unchanged>
    CONV L5207 + FUNPOW_SUC:           <unchanged>
    CONV L5207 + both:                 <unchanged>
    CONV numeral-3 ambient:            <unchanged>
    CONV numeral-3 + FUNPOW_SUC:       f (f (f x))

Isabelle's `funpow` is a primrec whose successor clause associates the
new application outermost -- `(f ^^ Suc n) x = f ((f ^^ n) x)` --
and its equations are simp.  HOL4 defines FUNPOW with the *other*
association, which is Isabelle's `funpow_Suc_right` and is not simp
there, and states the source's form as `arithmeticTheory.FUNPOW_SUC`,
declared to nothing.  So an iteration at a successor is inert and no
fact about the iterated function reaches the application the successor
adds.

Fix: `FUNPOW_SUC_AUTO[simp]` in `seeds/arithmeticAutoSeedScript.sml`,
in the source's association only -- the other association is HOL4's own
definition and the two would rewrite against each other.

Side effect to watch in the sweep: HOL4 normalises a numeral to a
successor for a rule that asks for one, so the declaration also expands
`FUNPOW f 3 x` to `f (f (f x))`, which the ambient layer leaves alone
and which Isabelle's own rule does not do (its numerals are not `Suc`).
The six-family measurement is what decides whether that costs anything.

`list_L5207_rotate1_rotate_swap` is untouched and stays a shortfall:
its cited `funpow_swap1` has no HOL4 statement under any name, and the
name table's `arithmetic$FUNPOW_COMM` is the commuting law between two
iterations, not the single step.  The class note already said so.

Ablation ab5: the new row FAILED with the `[simp]` attribute off, OK
restored, marker count 0, suite green both ways.

## list_L3919_bij_betw_nth: next candidate (2026-09-21, pre-probe)

The only one of the dg4 eleven whose search ran (expansions 4, 55
branches), and both of its citations are supplied: the recipe carries
`intro-safe(source_inj_on_nth)` and `rewrite(source_set_conv_nth)`
alongside `rewrite(pred_set$BIJ_DEF)`.  The residual is nevertheless
fully pointwise --

    right < LENGTH xs, left < LENGTH xs, xs[left] = xs[right],
    !x. x IN B <=> ?i. x = xs[i] /\ i < LENGTH xs,
    ALL_DISTINCT xs |- left = right

plus the SURJ half -- so the goal was taken past the shape
`source_inj_on_nth` concludes with before the safe intro could meet it.
That is D-40's family (a supplied rule losing its redex to an ambient
one above it), at the claset rather than the rewriter.  Probe: withhold
the ambient INJ decomposition and see whether the intro then fires.

### list_L3919_bij_betw_nth: measured (2026-09-21, probes p62-p66)

The pre-probe reading above is half right and half wrong, and the goal
has two independent residuals, one per conjunct of `BIJ_DEF`.

*The SURJ half.*  Isabelle states no constant for surjectivity onto a
set: `bij_betw_def` unfolds to `inj_on f A /\ f ` A = B` and `surj` is
an abbreviation for `range f = UNIV`, so the claim always arrives as an
image equation that the ambient image membership reads.  HOL4's
`BIJ_DEF` hands the method the atom `SURJ f s t` and nothing reduces
it.  p66 run A: the half closes in 0.013s with `IMAGE_SURJ` supplied.
Closed as D-49.

*The INJ half.*  The pre-probe reading named the right mechanism and
the wrong rule: what takes the goal past `source_inj_on_nth` is this
layer's own `INJ_DEF_AUTO[simp]`, which dissolves every INJ literal
before a rule concluding one can be offered it.  But withholding it is
not enough (p65): the supplied fact concludes `INJ f s UNIV`, the
translation of Isabelle's codomain-free `inj_on`, and the goal's INJ
carries the real codomain `set xs`, so the two do not unify and the INJ
literal stands untouched.  The bridge that joins them --
`(!x. x IN s ==> f x IN t) ==> INJ f s UNIV ==> INJ f s t`, the
codomain obligation HOL4's INJ carries and Isabelle's `inj_on` does
not -- cannot be a rewrite: stated as one its right-hand side contains
an INJ its own left-hand side matches, and both p62 runs using it timed
out at 40s.  As an unsafe introduction it terminates: p66 run C closes
the INJ half in 0.026s with the seed withheld, and run D closes the
whole goal in 0.046s alongside D-49's SURJ bridge.  Runs B and E show
the retraction is required, not optional: with the seed standing the
residual `index = index'` survives either way.

Isabelle declares nothing ambient about `inj_on`: `inj_on_def`
(Fun.thy:140-141) is a plain definition, `inj_onI` (:218) is `[intro?]`
and so outside the default claset, and `inj_onD` (:228) is
unattributed.  The retraction is therefore the faithful reading as well
as the measured one -- but it changes behaviour for every INJ goal and
every INJ assumption in the corpus, so it is measured before it is
kept.

Settled as D-D13: the unfolding stays and the goal keeps a record, in
a new class *the codomain the source predicate has not*.  The
retraction was tried and refuted within the layer's own suite before
any corpus measurement -- `seeds/selftest.sml:239` asserts AUTO_TAC
closes `INJ (\x. x) s UNIV`, which Isabelle closes from `inj_on_id2`
(Fun.thy:199, simp) and which nothing here closes once the blanket
rewrite is gone.  That is the shape of the divergence: Isabelle keeps
`inj_on` opaque and declares specific facts about it simp, and this
layer put one unfolding where that set of facts stands.

## dg5: ten listmap shortfalls read (2026-09-21)

`list_L1367_append_eq_append_conv_if_disj`,
`list_L1838_partition_filter_conv`, `list_L1921_in_set_conv_nth`,
`list_L3566_map_nth_upt0`, `list_L3695_upto_aux_rec`,
`list_L5301_nth_rotate1`, `list_L8167_list_all_iff`,
`list_L8642_image_set`, `list_L8660_card_set`,
`option_L317_these_empty_eq`.

Five report `expansions=0`: the recipe's rewrites leave a residual the
search is handed and reports on without expanding, so the cause is a
missing equation and not the search.  `list_L1921` (`MEM x xs |- ?i.
i < LENGTH xs /\ EL i xs = x`), `list_L8660` (`CARD (set xs) =
LENGTH (nub xs)`) and `list_L3566` (`count <= LENGTH xs |-
GENLIST (\i. EL i xs) count = TAKE count xs`) each need an induction
the assigned method does not carry.  `list_L8167`'s residual is
`EVERY P xs <=> !e. MEM e xs ==> P e`, which is HOL4's `EVERY_MEM`
word for word, so rule A1 withholds the only ambient fact that states
it.

### option_L317_these_empty_eq is parity, not a gap (settled)

Its two residuals are

    x' IN B, x IN B, !y. SOME y NOTIN B |- x' = NONE
    x IN B, !y. SOME y NOTIN B |- NONE IN B

Both are true and neither engine closes them -- and **Isabelle does
not either**: measured on Isabelle2025-2, `by auto` fails on both, and
`by blast` fails on both as well as on `x = None \/ (?y. x = Some y)`.
The missing step is the same in both systems: an atom `x' = None` is
not negated into a hypothesis, and no rule concludes it.  This layer
already declares what Isabelle declares -- `OPTION_NOT_NONE_EXISTS`
from `not_None_eq[iff]` and `OPTION_ALL_NOT_SOME` from
`not_Some_eq[iff]`, each installing a safe intro and a safe dest,
printed out of the claset to check.  Given the negation as a
hypothesis instead, both engines close it at once: BLAST 0.058s, AUTO
0.030s.  The divergence on this goal is upstream of the residual, in
the reading that produced it, and its `these set equality route`
classification is right as it stands.

### list_L5301_nth_rotate1 needs a translation declaration too

Measured on the residual: ambient leaves it whole; `+ source_rotate_def`
alone leaves the successor spelling; `+ ADD1` alone leaves
`source_rotate1` against `source_rotate 1`; both together close it in
0.014s.  Isabelle bridges the second from `rotate_Suc` and `rotate0`,
simp at List.thy:5135,5138, where the translation defines
`source_rotate` through FUNPOW and declares neither clause -- a
declaration on a translation constant, so corpus work rather than the
engine work this phase is scoped to.  Its class note said only the
successor half; corrected.

## dg6: the fold direction class read out (2026-09-21)

Probe fold1, the three goals of the class with diagnostics, residuals
verbatim:

    list_L3421_foldr_append
      source_fold f (REVERSE (xs ++ ys)) a =
      source_fold f (REVERSE xs) (source_fold f (REVERSE ys) a)

    list_L3427_foldr_map
      source_fold (\value. g (f value)) (REVERSE xs) a =
      source_fold (g o f) (REVERSE xs) a

    list_L3430_foldr_filter
      !x. source_fold (\value current.
                         if P value then f value current else current)
                      (REVERSE xs) x =
          source_fold (\b_x. if P b_x then f b_x else I) (REVERSE xs) x

Each ran 0.18-0.26s with no search (expansions=0), so none of them is
a cost question.  All three carry `source_fold_append` in the recipe --
it is one of `benchAmbient`'s declared results -- which refutes the
class note's claim that the append law was withheld by A1.  What the
first needed was `rev_append`, simp at List.thy:1222 and declared to
no HOL4 simpset; seeded, and the goal leaves the class.

The other two are one cause and it is not the engine's.  Isabelle
states `fold_map` and `fold_filter` at the function level, and the
translation states both applied to the accumulator; the residual is
the goal's own point-free right-hand side against a lambda agreeing
with it pointwise, in an argument position of the fold.  The layer's
extensionality step has already fired -- the filter residual carries
the `!x` it leaves -- and cannot reach inside an argument.  Restating
the two translated laws the way the source states them is corpus work.
For the filter the bridge already exists in the translation theory and
is ambient nowhere: `source_fold_filter_eta` is that residual, clause
for clause.  For the map there is none -- `source_fold_map_eta`
takes the applied form to `\value. g (f value)`, which is where the
residual already stands.  What closes it from there is unfolding the
composition, `combin$o_DEF`; HOL4's `o_ABS_L` and `o_ABS_R` are
oriented that way too and neither matches `g o f`, both variables.
Neither system declares the unfolding -- Isabelle's `comp_def` is no
more simp there than `o_DEF` is here, and Isabelle's own proofs cite
it by hand where they need it (List.thy:3399).  This goal's method
does not, because with `fold_map` stated point-free there is nothing
left to unfold.  The faithful fix is the translated law, not a
declaration.

## dg7: the sets over_budget entries read out (2026-09-21)

Four sets goals are recorded `over_budget`.  Two are now settled and
one has an exact diagnosis.

`set_L1607_Pow_insert` and `set_L1610_Pow_Compl` were recorded as
needing the witness instantiation their source method supplies,
`image_eqI [where ?x = "u - {a}" for u]`, which the recipe compiler
cannot represent.  Measured against Isabelle itself: with the witness
its `blast` closes `Pow_insert` in under a second; with the method
reduced to bare `blast` it does not return in 300s.  The
instantiation is load-bearing, not decoration, so the recipe
compiler's inability to represent it is the whole of the gap and the
existing records are right.

`set_L1125_image_Pow_surj` is a different cause, and it is the
harness's, not the engine's.  Three measurements, same recipe family:

    set_L1122_image_Pow_mono   IMAGE f A SUBSET B ==> ...
      residual: unchanged          solved 0.011s, 11 branches
    set_L928_subset_image_iff  B SUBSET IMAGE f A <=> ...
      residual: v_B0 SUBSET IMAGE v_f0 v_A0 <=> ...
                                   solved 0.068s, 118 branches
    set_L1125_image_Pow_surj   IMAGE f A = B ==> ...
      residual: (!x. (?item. item IN v_A0 /\ x = v_f0 item) <=>
                     x IN v_B0) ==>
                !x. (?item. item SUBSET v_A0 /\ x = IMAGE v_f0 item)
                    <=> x SUBSET v_B0
                                   timeout 30.1s, 3055 branches

L1122 is L1125 with SUBSET for equality and it closes at once, so the
rules are not missing.  What separates them is the Blast recipe's
set-equality pre-pass.  It is the one recipe that runs
`hurdUtils.SET_EQ_TAC` raw where every other goes through the guarded
`set_equality_pass`, and its `ONCE_DEPTH_CONV` reaches the *hypothesis*
`IMAGE f A = B` and dissolves it into a pointwise equivalence.  Two
things go with it.  The engine's own `HypSubst` step
(`blastSearch.sml:1575`, oriented by `orient` at `:770` on a variable
side) loses the equation it would have eliminated; and the last
`IMAGE` standing under a `SUBSET` disappears, which is exactly the
major premise of the method's own supplied `source_subset_imageE`.
The rule cannot match anywhere in that residual -- the 3055 branches
are blind search.  Isabelle's `blast` closes the goal in under a
second and never unfolds an equation at all; it substitutes it.

In L928 the same pass takes only the inner `v_B0 = IMAGE v_f0 b_AA`
and leaves `v_B0 SUBSET IMAGE v_f0 v_A0` standing, so the rule matches
and the goal closes.  The pass helps there and is fatal here.

`set_L1847_is_singleton_the_elem`, the third `over_budget` entry, is
the same cause under a different recipe: its record already says the
membership reading is what loses the goal and that standing the pass
down "is a corpus decision to be measured across the families".  Its
method is `auto`, so it runs the guarded `set_equality_pass` rather
than the Blast branch's raw pass, and the measurement below does not
reach it.

The repair under measurement: the Blast pre-pass leaves an equation
with a variable on one side not occurring in the other -- the engine's
own `orient` test for what `HypSubst` can eliminate.  `benchLib.sml` is
harness code and Phase D's scope is the engines, so this is a corpus
change or a shortfall record, not an engine fix; the owner decides
which once the number is in.

### dg7 addendum: the stranded-rule row was vacuous either way

Ablating the rule-carrying (`ABLATION D-51B`, `carried` never
consulted) left the whole unit suite green, so `stranded_rule_goal`
was asserting nothing about carrying.  It was vacuous in both worlds:
on its original statement the D-51 guard stands the pass down, so the
rule matches the untouched goal and the goal closes at 0.047s without
being carried; restated on a singleton it closed anyway.

Two restatements were measured before one worked.  An intersection
keeps the pass on, but the search cannot close the goal at all with
it -- still failing at a 60s budget, so the row would have been red
rather than discriminating.  An empty union keeps the pass on for the
same reason and costs nothing: `UNION_EMPTY` is `[simp]`, so the
simplification the pass runs after itself takes the union back off
and the search sees the membership reading of the goal as stated.

## dg8: list_L6138 read out -- a supplied fact is never a rule (2026-09-21)

`list_L6138_map_sorted_distinct_set_unique` is the one listmap entry
whose record says nothing but "the assigned tactic did not return
within the budget".  Source method
`using assms map_inj_on sorted_distinct_set_unique by fastforce`;
recipe
`FASTFORCE_TAC[fact(source_map_inj_on), fact(source_sorted_all_distinct_unique), ...]`;
outcome `timeout` at 30.651s with `expansions=596`,
`tableau_branches=0` -- the search never reaches a tableau.

Isabelle's proof is two cited facts in a chain: `sorted_distinct_set_unique`
at the mapped lists gives `map f xs = map f ys`, and `map_inj_on`
takes that to `xs = ys`.  Both citations are represented and both
reach the recipe, so the gap is not a missing fact.

Measured, one step at a time (`clasimpLib.FASTFORCE_TAC`, ambient
seeds loaded, each step stated as its own goal):

    injectivity step, source_map_inj_on as shipped   failed  1.338s
    injectivity step, the same fact on source_inj_on SOLVED  0.006s
    set xs = set ys ==> set (MAP f xs) = set (MAP f ys)
      with no extra rule at all                      SOLVED  0.047s
    sorted step, source_sorted_all_distinct_unique   failed  0.467s

So there is no missing `set_map` seed -- the ambient set already makes
that step -- and there are two separate causes.

### The first: one Isabelle predicate, two corpus spellings

Isabelle's `map_inj_on` has premise `inj_on f (set xs Un set ys)`,
which is the goal's own hypothesis, so `fastforce` matches it.  The
translation spells Isabelle's single `inj_on` two ways: `source_inj_on`
(19 sites, and this goal's hypothesis) and `INJ f S UNIV` (15 sites,
and `source_map_inj_on`'s premise).  `source_inj_on_def` is classed
`Definition` in `benchIsabelleAmbient`, so it is not ambient and the
two never meet.  The residual shows the split directly: the supplied
fact arrives with its `INJ ... UNIV` premise unfolded to a pointwise
`MEM` statement, while the goal's hypothesis stands folded as
`source_inj_on function (set ys)`.

Restating that one fact on `source_inj_on` turns the step from a
1.338s failure into a 0.006s proof.  The change is in the translation,
not an engine.

### The second: a supplied fact is inserted, never declared

The sorted step fails with everything it needs in front of it.  Its
residual, under `CLARSIMP_TAC [source_sorted_all_distinct_unique]`,
carries `transitive le`, `antisymmetric le`, both `source_sorted`
premises, both `ALL_DISTINCT` premises and
`set (MAP f xs) = set (MAP f ys)` as assumptions, with the rule itself
beside them and the goal exactly its conclusion.  `FASTFORCE_TAC`
still fails in 0.394s.

    same goal, rule supplied as a fact           failed  0.702s
    same goal, nothing supplied                  failed  0.042s
    same goal, rule declared unsafe Intro        failed  0.047s
    same goal, rule declared unsafe Dest         SOLVED  0.020s
    same goal, AMBIENT_METIS_TAC [rule]          SOLVED  0.005s
    same goal, rule pre-specialised to it        SOLVED  0.293s

The rule's conclusion is an equation between two of its own bound
variables, which is the shape `clasimpLib`'s `declare_undetermined`
was written for: it declares such a rule as an unsafe destruction
rule, `undetermined_dest_spec` at `clasimpLib.sml:1630`, and the
measurement above says that declaration closes the goal in 20ms.

It never runs.  `clasetLib.classify_simp_args` (`clasetLib.sml:1260`)
buckets an unmarked theorem as `Plain`; `with_invocation_args`
(`:1460`) routes `Plain` to `INSERT_FACTS_TAC` and sends only the
`SimpRule` bucket through `extend_invocation` ->
`route_simp_argument` -> `declare_undetermined`.  A recipe's
`fact(...)` is unmarked, so it is inserted as an assumption and is
never offered to the claset at all.

Isabelle's classical reasoner turns the goal's own premises into
tableau rules, which is why `using ... by fastforce` closes there.
This search makes rules of its assumptions too -- the same theorem,
inserted and never declared, does close the goal when the conclusion's
two sides are plain list variables -- but on this instance that route
is lost, and the declared destruction rule the invocation never makes
closes it in 20ms.

The shape matters and the failure is not universal.  With the
conclusion's two sides plain list variables the assumption route does
close it (0.018s); with them `MAP f xs` and `MAP f ys` it does not
(0.363s).  `REVERSE xs` closes (0.528s), so it is not compound
conclusions as such.

### Scope

The first cause is a translation change and the second is an engine
change (`clasimp/`, or `blast/` if the tableau's use of an assumption
as a rule is where it belongs).  They are separate root causes and
separate commits.

### Read further (2026-09-21): the second cause is a type freeze

The shape rows above name it.  `REVERSE xs` keeps the goal at the
fact's own `:'a` and closes; `MAP f xs` puts the equation at `:'b` and
does not.  `clasetLib.goal_type_instances` tested the goal's cover of a
fact's type variables by name, so a fact at `:'a` meeting a goal that
mentions `'a` and `'b` was assumed at `:'a`, where the kernel fixes it
and nothing the goal states can meet it.  That also explains why the
declared rule and `metis` close the goal -- both instantiate per use --
so "a supplied fact is never declared" is a true observation about
`with_invocation_args` but not the cause.  Fixed as D-52 in
`src/auto/rules/clasetLib.sml`; the sorted half goes 0.698s failed ->
0.019s solved.  A third blocker remains: with both repairs applied the
full corpus goal still fails, at 8.338s, so the chaining of the two
applications plus the derived side condition is not yet diagnosed.

## dg9: the `inj_on` split is measured and refuted (2026-09-21)

Both repairs of the split dg8 named were built and run through the
corpus, one at a time.  Neither moves `list_L6138`, and one is a net
loss; the table and the costs are in `parity1_rootcauses.md` under
D-55.  What the pair leaves behind is a reading worth keeping: the hand
probe and the recipe disagree, because the recipe carries some fifty
ambient rewrites the probe did not, so a probe that supplies only a
method's citations is not measuring the recipe.  Probes in this queue
that were read that way should be re-read before they are trusted.

Next to read out: the thirteen listmap shortfalls that have never been
diagnosed at all -- `list_L2740_zip_Cons_Cons`,
`list_L5441_distinct_set_subseqs`,
`list_L6384_sorted_insort_insert_key`,
`list_L6444_stable_sort_key_sort_key`,
`list_L6669_sorted_key_list_of_set_eq_Nil_iff`,
`list_L6770_sorted_key_list_of_set_unique`,
`list_L6835_sorted_list_of_set_lessThan_Suc`,
`list_L6847_sorted_list_of_set_nonempty`, `list_L8673_these_set_code`,
`list_L8683_can_select_set_list_ex1`, `list_L8701_trancl_set_ntrancl`,
`option_L361_equal_None_code_unfold_1`, `string_L728_anon_L728`.
Script staged as `dg9.sh`.

### dg9 readout (2026-09-21)

All thirteen run, diagnostics on.  None is an engine gap.

    list_L2740_zip_Cons_Cons        exp=0   residual is the ZIP clause
      ambient excluded: rich_list$ZIP, list$ZIP -- A1 withholds the
      rule that states the goal, correctly
    list_L6384_sorted_insort_insert_key   exp=0
    list_L6444_stable_sort_key_sort_key   exp=0
    list_L6669_sorted_key_list_of_set_eq_Nil_iff   exp=4
    list_L6770_sorted_key_list_of_set_unique       exp=12
    list_L6835_sorted_list_of_set_lessThan_Suc     exp=0
    list_L6847_sorted_list_of_set_nonempty         exp=2
      the five above are the sorted-list-of-a-set family: every
      residual is stated over source_sorted_key_list_of_set or
      source_sorted_list_of_set, whose characterisation Isabelle reads
      from the locale lemmas of the fold that builds it and HOL4
      states on no constant of its own.  Corpus, as the class says.
    list_L5441_distinct_set_subseqs exp=0   needs an induction
    list_L8673_these_set_code       exp=0
    list_L8683_can_select_set_list_ex1     exp=0
    list_L8701_trancl_set_ntrancl   exp=0
    string_L728_anon_L728           exp=0   eight-argument constructor
    option_L361_equal_None_code_unfold_1   exp=3
      residual [IS_NONE x |- x = NONE].  Settled against Isabelle:
      Option.thy:183, [is_none_def] *is* [is_none x <-> x = None], so
      the source proof is its citation unfolded.  HOL4's IS_NONE_DEF,
      which the name table answers with, is the pair of code equations
      (Isabelle's own [is_none_code], Option.thy:190) and not that
      equivalence; the HOL4 theorem with the cited content is
      IS_NONE_EQ_NONE, which is the goal, and A1 withholds it -- it is
      the run's one excluded ambient simp analogue.  The class
      "characterisation is the goal" is right either way.

Nine of the thirteen report `expansions=0`: the recipe's rewrites
leave a residual the search never expands, so the cause is a missing
equation and not the search.  With dg5's ten and dg6's three read the
same way, the listmap shortfalls that remain are corpus and
translation work, not engine work.

## dg10: the sets shortfalls read out (2026-09-21)

    set_theory_L79        timeout 30.1s, 5771 tableau branches
      method `using lfp_unfold [OF monoI, of F] by blast` -- an
      instantiated citation, the same recipe-compiler limit that
      set_L1607 and set_L1610 are settled on
    set_L994_image_add_0  failed 0.782s, exp=4
      residual leaves source_add_image folded; the recipe its `by auto`
      compiles to is AUTO_TAC[rewrite(source_image_def)] and carries no
      equation for source_add_image at all.  The existing record had
      this right in substance and said "stands unfolded", which the
      residual contradicts; corrected in place.
    set_L1844_the_elem_eq residual [CHOICE {x} = x]
      ambient excluded: pred_set$CHOICE_SING
    set_L1988_disjnt_insert1 / set_L1991_disjnt_insert2
      ambient excluded: pred_set$DISJOINT_INSERT, DISJOINT_INSERT'
      each residual is the membership reading of the withheld rule,
      under a simp-only method, so no search runs (exp=0)

The last three are rule A1 working: the ambient rule that would close
the goal is the goal.  None of the five is an engine gap.
