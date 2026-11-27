## sets

### set_theory_L79

- Source method: `using lfp_unfold [OF monoI, of F] by blast`
- Assigned recipe: `all-goals(simp[rewrite(parityTranslation$source_mem_bigunion_image), fact(parityTranslation$source_predicate_set_witness), rewrite(parityTranslation$source_nonempty_predicate_set), rewrite(parityTranslation$source_set_separates_image), rewrite(parityTranslation$source_nonnegative_neq_negative), rewrite(parityTranslation$source_set_separates_two), rewrite(parityTranslation$source_exists_singleton_superset)], BLAST_TAC[rewrite(parityTranslation$source_mem_bigunion_image), fact(parityTranslation$source_predicate_set_witness), rewrite(parityTranslation$source_nonempty_predicate_set), rewrite(parityTranslation$source_set_separates_image), rewrite(parityTranslation$source_nonnegative_neq_negative), rewrite(parityTranslation$source_set_separates_two), rewrite(parityTranslation$source_exists_singleton_superset)])`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `timeout`
- Elapsed: `30.000`
- Search statistics: not exposed by assigned backend
- Working classification: `HigherOrderReasoningGap`

### set_theory_L180

- Source method: `by force`
- Assigned recipe: `all-goals(simp[rewrite(parityTranslation$source_mem_bigunion_image), fact(parityTranslation$source_predicate_set_witness), rewrite(parityTranslation$source_nonempty_predicate_set), rewrite(parityTranslation$source_set_separates_image), rewrite(parityTranslation$source_nonnegative_neq_negative), rewrite(parityTranslation$source_set_separates_two), rewrite(parityTranslation$source_exists_singleton_superset)], FORCE_TAC[rewrite(parityTranslation$source_mem_bigunion_image), fact(parityTranslation$source_predicate_set_witness), rewrite(parityTranslation$source_nonempty_predicate_set), rewrite(parityTranslation$source_set_separates_image), rewrite(parityTranslation$source_nonnegative_neq_negative), rewrite(parityTranslation$source_set_separates_two), rewrite(parityTranslation$source_exists_singleton_superset)])`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `timeout`
- Elapsed: `30.000`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchWitnessGap`

### set_theory_L199

- Source method: `by auto`
- Assigned recipe: `all-goals(simp[rewrite(parityTranslation$source_mem_bigunion_image), fact(parityTranslation$source_predicate_set_witness), rewrite(parityTranslation$source_nonempty_predicate_set), rewrite(parityTranslation$source_set_separates_image), rewrite(parityTranslation$source_nonnegative_neq_negative), rewrite(parityTranslation$source_set_separates_two), rewrite(parityTranslation$source_exists_singleton_superset)], AUTO_TAC[rewrite(parityTranslation$source_mem_bigunion_image), fact(parityTranslation$source_predicate_set_witness), rewrite(parityTranslation$source_nonempty_predicate_set), rewrite(parityTranslation$source_set_separates_image), rewrite(parityTranslation$source_nonnegative_neq_negative), rewrite(parityTranslation$source_set_separates_two), rewrite(parityTranslation$source_exists_singleton_superset)])`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `timeout`
- Elapsed: `30.000`
- Search statistics: not exposed by assigned backend
- Working classification: `HigherOrderReasoningGap`

### set_L869_doubleton_eq_iff

- Source method: `by (blast elim: equalityE)`
- Assigned recipe: `all-goals(simp[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), rewrite-delete(pred_set.EXTENSION), rewrite-delete(bool.FUN_EQ_THM), definition(pred_set$DISJOINT_DEF), elim-unsafe(parityTranslation$source_set_equality_elim)], BLAST_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), rewrite-delete(pred_set.EXTENSION), rewrite-delete(bool.FUN_EQ_THM), definition(pred_set$DISJOINT_DEF), elim-unsafe(parityTranslation$source_set_equality_elim)])`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `timeout`
- Elapsed: `30.000`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### set_L928_subset_image_iff

- Source method: `by (blast elim: subset_imageE)`
- Assigned recipe: `all-goals(simp[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF), elim-unsafe(parityTranslation$source_subset_imageE)], BLAST_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF), elim-unsafe(parityTranslation$source_subset_imageE)])`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `timeout`
- Elapsed: `30.000`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### set_L1125_image_Pow_surj

- Source method: `by (blast elim: subset_imageE)`
- Assigned recipe: `all-goals(simp[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF), elim-unsafe(parityTranslation$source_subset_imageE)], BLAST_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF), elim-unsafe(parityTranslation$source_subset_imageE)])`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `timeout`
- Elapsed: `30.000`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchWitnessGap`

### set_L1593_ex_bool_eq

- Source method: `by (auto intro: bool_contrapos)`
- Assigned recipe: `all-goals(simp[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF), intro-unsafe(parityTranslation$source_bool_contrapos), dest-safe(parityTranslation$source_forall_iffD1), dest-safe(parityTranslation$source_forall_iffD2)], AUTO_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF), intro-unsafe(parityTranslation$source_bool_contrapos), dest-safe(parityTranslation$source_forall_iffD1), dest-safe(parityTranslation$source_forall_iffD2)])`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:
Exception raised at benchLib.run_goal:
  all-goals(simp[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF), intro-unsafe(parityTranslation$source_bool_contrapos), dest-safe(parityTranslation$source_forall_iffD1), dest-safe(parityTranslation$source_forall_iffD2)], AUTO_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF), intro-unsafe(parityTranslation$source_bool_contrapos), dest-safe(parityTranslation$source_forall_iffD1), dest-safe(parityTranslation$source_forall_iffD2)]) on set_L1593_ex_bool_eq: 
Exception raised at Tactical.VALID:
  Invalid tactic: theorem has wrong conclusion $? v_P0 ⇔ v_P0 T ∨ v_P0 F

`
- Elapsed: `0.113`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchControlGap`

### set_L1604_Pow_singleton_iff

- Source method: `by blast (* somewhat slow *)`
- Assigned recipe: `all-goals(simp[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF)], BLAST_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF)])`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `timeout`
- Elapsed: `30.000`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### set_L1610_Pow_Compl

- Source method: `by (blast intro: exI [where ?x = "- u" for u])`
- Assigned recipe: `all-goals(simp[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF), intro-unsafe(parityTranslation$source_complement_exI)], BLAST_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF), intro-unsafe(parityTranslation$source_complement_exI)])`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `timeout`
- Elapsed: `30.000`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchWitnessGap`

### set_L1844_the_elem_eq

- Source method: `by (simp add: the_elem_def)`
- Assigned recipe: `simp[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF)]`
- Excluded ambient simp analogues: [pred_set$CHOICE_SING]
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [CHOICE {v_x0} = v_x0]`
- Elapsed: `0.033`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchControlGap`

### set_L1967_pairwise_image

- Source method: `by (force simp: pairwise_def)`
- Assigned recipe: `all-goals(simp[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF)], FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF)])`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:
Exception raised at benchLib.run_goal:
  all-goals(simp[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF)], FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$SUBSET_DEF), definition(pred_set$EXTENSION), rewrite(bool$FUN_EQ_THM), definition(pred_set$DISJOINT_DEF)]) on set_L1967_pairwise_image: 
Exception raised at Tactical.FAIL_TAC: NO_TAC

`
- Elapsed: `0.753`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchControlGap`

## listmap

### list_L8167_list_all_iff

- Source method: `by (simp add: list.pred_set)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [EVERY v_P0 v_xs0 ⇔ ∀b_set. MEM b_set v_xs0 ⇒ v_P0 b_set]`
- Elapsed: `0.032`
- Search statistics: not exposed by assigned backend
- Working classification: `RepresentationNormalizationGap`

### list_L5241_rotate_conv_mod

- Source method: `by (simp add: rotate_drop_take)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀count xs. source_rotate count xs = source_rotate (count MOD LENGTH xs) xs]`
- Elapsed: `0.033`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L5409_nths_drop

- Source method: `by force`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀count xs indices.
  source_nths (DROP count xs) indices =
  source_nths xs (IMAGE (λindex. count + index) indices)]`
- Elapsed: `0.043`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6101_sorted_remove1

- Source method: `using sorted_map_remove1 [of "\<lambda>x. x"] by simp`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [source_sorted le xs, WeakLinearOrder le |- source_sorted le (source_remove1 value xs)]`
- Elapsed: `0.068`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6104_sorted_butlast

- Source method: `by (simp add: assms butlast_conv_take)`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [source_sorted le xs, WeakLinearOrder le |- source_sorted le (FRONT xs)]`
- Elapsed: `0.066`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6138_map_sorted_distinct_set_unique

- Source method: `using assms map_inj_on sorted_distinct_set_unique by fastforce`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀x. MEM x xs ⇔ MEM x ys, ALL_DISTINCT (MAP function' ys), source_sorted le (MAP function' ys), ALL_DISTINCT (MAP function' xs), source_sorted le (MAP function' xs), source_inj_on function' (set xs ∪ set ys), WeakLinearOrder le |- xs = ys]`
- Elapsed: `0.103`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6146_sorted_dropWhile

- Source method: `by (auto dest: sorted_wrt_drop simp add: dropWhile_eq_drop)`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [source_sorted le xs, WeakLinearOrder le |- source_sorted le (dropWhile predicate xs)]`
- Elapsed: `0.083`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6211_sorted_upto

- Source method: `by(simp add: sorted_wrt_mono_rel[OF _ sorted_wrt_upto])`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀lower upper. source_sorted $<= (source_num_upto lower upper)]`
- Elapsed: `0.031`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6292_sorted_insort

- Source method: `using sorted_insort_key [where f="\<lambda>x. x"] by simp`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [source_sorted le (source_insort le value xs), WeakLinearOrder le |- source_sorted le xs; source_sorted le xs, WeakLinearOrder le |- source_sorted le (source_insort le value xs)]`
- Elapsed: `0.073`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6298_sorted_sort

- Source method: `using sorted_sort_key [where f="\<lambda>x. x"] by simp`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [WeakLinearOrder le |- source_sorted le (source_sort le xs)]`
- Elapsed: `0.064`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6312_sorted_sort_id

- Source method: `by (simp add: sort_key_id_if_sorted)`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [source_sorted le xs, WeakLinearOrder le |- source_sort le xs = xs]`
- Elapsed: `0.067`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6315_sort_replicate

- Source method: `using sorted_replicate sorted_sort_id by presburger`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [WeakLinearOrder le |- source_sort le (REPLICATE count' value) = REPLICATE count' value]`
- Elapsed: `0.070`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6384_sorted_insort_insert_key

- Source method: `using assms by (simp add: insort_insert_key_def sorted_insort_key)`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [source_sorted le (MAP function' xs), WeakLinearOrder le |- source_sorted le
  (MAP function' (source_insort_insert_key le function' value xs))]`
- Elapsed: `0.075`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6389_sorted_insort_insert

- Source method: `using assms sorted_insort_insert_key [of "\<lambda>x. x"] by simp`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [source_sorted le xs, WeakLinearOrder le |- source_sorted le (source_insort_insert le value xs)]`
- Elapsed: `0.069`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6433_sorted_indexed_from

- Source method: `by (simp add: indexed_from_eq_zip)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀start xs. source_sorted $<= (MAP FST (source_indexed_from start xs))]`
- Elapsed: `0.031`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6444_stable_sort_key_sort_key

- Source method: `by (simp add: stable_sort_key_def sort_key_stable)`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [WeakLinearOrder le |- source_stable_sort_key le source_sort_key]`
- Elapsed: `0.074`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6453_sorted_transpose

- Source method: `by (auto simp: sorted_iff_nth_mono rev_nth nth_transpose length_filter_conv_card intro: card_mono)`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [source_sorted $<= (REVERSE (MAP LENGTH (source_transpose rows)))]`
- Elapsed: `0.059`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6487_nth_nth_transpose_sorted

- Source method: `by (simp add: takeWhile_nth)`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [row < LENGTH (FILTER (λitems. column < LENGTH items) rows), column < LENGTH (source_transpose rows), source_sorted $<= (REVERSE (MAP LENGTH rows)) |- (source_transpose rows)❲column❳❲row❳ = rows❲row❳❲column❳]`
- Elapsed: `0.086`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6690_distinct_if_distinct_map

- Source method: `using inj_on by (simp add: distinct_map)`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [ALL_DISTINCT (MAP function' xs) |- ALL_DISTINCT xs]`
- Elapsed: `0.063`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6761_anon_L6761

- Source method: `by (simp add: Uniq_def strict_sorted_equal)`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀x. MEM x ys ⇔ x ∈ domain', source_strict_sorted le ys, ∀x. MEM x xs ⇔ x ∈ domain', source_strict_sorted le xs, WeakLinearOrder le |- xs = ys]`
- Elapsed: `0.108`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6770_sorted_key_list_of_set_unique

- Source method: `by (auto simp: strict_sorted_iff card_distinct idem_if_sorted_distinct)`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [LENGTH target = CARD domain', ∀x. MEM x target ⇔ x ∈ domain', source_strict_sorted le (MAP function' target), FINITE domain', ∀x. x ∈ domain' ⇒ x ∈ source, source_inj_on function' source, WeakLinearOrder le |- source_sorted_key_list_of_set le function' domain' = target; FINITE domain', ∀x. x ∈ domain' ⇒ x ∈ source, source_inj_on function' source, WeakLinearOrder le |- source_strict_sorted le
  (MAP function' (source_sorted_key_list_of_set le function' domain')); MEM x (source_sorted_key_list_of_set le function' domain'), FINITE domain', ∀x. x ∈ domain' ⇒ x ∈ source, source_inj_on function' source, WeakLinearOrder le |- x ∈ domain'; x ∈ domain', FINITE domain', ∀x. x ∈ domain' ⇒ x ∈ source, source_inj_on function' source, WeakLinearOrder le |- MEM x (source_sorted_key_list_of_set le function' domain'); FINITE domain', ∀x. x ∈ domain' ⇒ x ∈ source, source_inj_on function' source, WeakLinearOrder le |- LENGTH (source_sorted_key_list_of_set le function' domain') = CARD domain']`
- Elapsed: `0.164`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6835_sorted_list_of_set_lessThan_Suc

- Source method: `by presburger`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [source_sorted_list_of_set $<= (source_lessThan $< (SUC bound)) =
source_sorted_list_of_set $<= (source_lessThan $< bound) ++ [bound]]`
- Elapsed: `0.064`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6839_sorted_list_of_set_atMost_Suc

- Source method: `by fastforce`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [source_sorted_list_of_set $<= (source_atMost $<= (SUC bound)) =
source_sorted_list_of_set $<= (source_atMost $<= bound) ++ [SUC bound]]`
- Elapsed: `0.067`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6847_sorted_list_of_set_nonempty

- Source method: `by (auto simp: less_le simp flip: sorted_list_of_set.sorted_key_list_of_set_unique intro: Min_in)`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `timeout`
- Elapsed: `33.600`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6873_nth_sorted_list_of_set_greaterThanAtMost

- Source method: `by (simp add: greaterThanAtMost_def greaterThanLessThan_eq lessThan_Suc_atMost)`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [index < upper − lower |- (source_sorted_list_of_set $<= (source_greaterThanAtMost $<= $< lower upper))❲
  index
❳ = SUC (lower + index)]`
- Elapsed: `0.134`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L3349_anon_L3349

- Source method: `by simp`
- Assigned recipe: `BLAST_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:
Exception raised at benchLib.run_goal:
  BLAST_TAC on list_L3349_anon_L3349: 
Exception raised at tableauLib.run_depths: blast search found no reconstructible proof

`
- Elapsed: `2.069`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L3381_anon_L3381

- Source method: `by (simp add: fold_map)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀aggregate operation top function xs.
  (∀ys. aggregate (set ys) = source_fold operation ys top) ⇒
  source_INF aggregate function (set xs) =
  source_fold (λvalue current. operation (function value) current) xs top]`
- Elapsed: `0.122`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L3385_anon_L3385

- Source method: `by (simp add: fold_map)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀aggregate operation bottom function xs.
  (∀ys. aggregate (set ys) = source_fold operation ys bottom) ⇒
  source_SUP aggregate function (set xs) =
  source_fold (λvalue current. operation (function value) current) xs bottom]`
- Elapsed: `0.115`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L5527_Nil_in_shufflesI

- Source method: `by simp`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [[] ∈ source_shuffles [] []]`
- Elapsed: `0.065`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L5470_subset_subseqs

- Source method: `unfolding subseqs_powset by simp`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀xs subset.
  (∀x. x ∈ subset ⇒ MEM x xs) ⇒
  ∃x. subset = set x ∧ MEM x (source_subseqs xs)]`
- Elapsed: `0.065`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L5441_distinct_set_subseqs

- Source method: `by (simp add: assms card_Pow card_distinct distinct_card length_subseqs subseqs_powset)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀xs. ALL_DISTINCT xs ⇒ ALL_DISTINCT (MAP set (source_subseqs xs))]`
- Elapsed: `0.060`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L6972_mono_lists

- Source method: `unfolding mono_def by auto`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [x ∈ source_lists left, ∀x. x ∈ left ⇒ x ∈ right |- x ∈ source_lists right]`
- Elapsed: `0.129`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L8673_these_set_code

- Source method: `by (simp add: Option.these_eq Option.is_none_def set_eq_iff map_filter_def)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀xs. source_these (set xs) = set (source_map_filter I xs)]`
- Elapsed: `0.059`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L8701_trancl_set_ntrancl

- Source method: `by (simp add: finite_trancl_ntranl)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀pairs.
  (source_list_relation pairs)⁺ =
  source_ntrancl (CARD (set pairs) − 1) (source_list_relation pairs)]`
- Elapsed: `0.061`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L7922_wf_listrel1_iff

- Source method: `by (auto simp: wf_iff_acc intro: lists_accD lists_accI[THEN Cons_in_lists_iff[THEN iffD1, THEN conjunct1]])`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [WF (source_listrel1 relation') |- WF relation'; WF relation' |- WF (source_listrel1 relation')]`
- Elapsed: `0.099`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L7771_wf_measures

- Source method: `unfolding measures_def by blast`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀functions. WF (source_measures functions)]`
- Elapsed: `0.029`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L7247_lex_conv

- Source method: `by (force simp add: lex_def lexn_conv)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀relation xs ys.
  source_lex relation xs ys ⇔
  LENGTH xs = LENGTH ys ∧
  ∃prefix left right xs' ys'.
    xs = prefix ++ [left] ++ xs' ∧ ys = prefix ++ [right] ++ ys' ∧
    relation left right]`
- Elapsed: `0.048`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L7256_lenlex_conv

- Source method: `by (auto simp add: lenlex_def)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀relation xs ys.
  source_lenlex relation xs ys ⇔
  LENGTH xs < LENGTH ys ∨ LENGTH xs = LENGTH ys ∧ source_lex relation xs ys]`
- Elapsed: `0.037`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L7387_lexord_same_pref_if_irrefl

- Source method: `by (simp add: irrefl_def lexord_same_pref_iff)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀relation.
  irreflexive relation ⇒
  ∀prefix xs ys.
    source_lexord relation (prefix ++ xs) (prefix ++ ys) ⇔
    source_lexord relation xs ys]`
- Elapsed: `0.037`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L7508_lexord_trans

- Source method: `by (auto simp: trans_def intro: lexord_partial_trans)`
- Assigned recipe: `AUTO_TAC`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [transitive relation', source_lexord relation' ys zs, source_lexord relation' xs ys |- source_lexord relation' xs zs]`
- Elapsed: `0.077`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L7537_lexord_irrefl

- Source method: `by (simp add: irrefl_def lexord_irreflexive)`
- Assigned recipe: `AUTO_TAC[definition(relation$irreflexive_def)]`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `timeout`
- Elapsed: `30.000`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L7570_asym_lenlex

- Source method: `by (simp add: lenlex_def asym_inv_image asym_less_than asym_lex)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀relation. source_asym relation ⇒ source_asym (source_lenlex relation)]`
- Elapsed: `0.030`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L7054_set_trans_list_step_subset_trancl

- Source method: `unfolding trans_list_step_def by auto`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀pairs p_1 p_2.
  MEM (p_1,p_2) (source_trans_list_step pairs) ⇒
  (p_1,p_2) ∈ transitive_closure (set pairs)]`
- Elapsed: `0.037`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L7954_listrel_iff_nth

- Source method: `by (auto simp add: all_set_conv_all_nth listrel_iff_zip)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀relation xs ys.
  LIST_REL relation xs ys ⇔
  LENGTH xs = LENGTH ys ∧
  ∀index. index < LENGTH xs ⇒ relation xs❲index❳ ys❲index❳]`
- Elapsed: `0.042`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L7995_equiv_listrel

- Source method: `by (simp add: equiv_def listrel_subset listrel_refl_on listrel_sym listrel_trans)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀domain relation.
  source_equiv domain relation ⇒
  source_equiv (source_lists domain) (LIST_REL relation)]`
- Elapsed: `0.035`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L8709_wf_set

- Source method: `by (simp add: wf_iff_acyclic_if_finite)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀pairs. WF (reln_to_rel (set pairs)) ⇔ acyclic (set pairs)]`
- Elapsed: `0.033`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### list_L8999_set_Cons_transfer

- Source method: `unfolding rel_fun_def rel_set_def set_Cons_def by fastforce`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [∀relation.
  (SET_REL relation |==> SET_REL (LIST_REL relation) |==>
   SET_REL (LIST_REL relation)) source_set_Cons source_set_Cons]`
- Elapsed: `0.034`
- Search statistics: not exposed by assigned backend
- Working classification: `MissingSourceDependency`

### map_L519_map_upds_twist

- Source method: `by (fastforce simp add: map_upd_upds_conv_if)`
- Assigned recipe: `simp`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [¬MEM v_a0 v_as0 ⇒
(λb_upds_key.
     option_CASE (ALOOKUP (REVERSE (ZIP (v_as0,v_bs0))) b_upds_key)
       (if b_upds_key = v_a0 then SOME v_b0 else v_m0 b_upds_key) SOME) =
(λb_update_query.
     if b_update_query = v_a0 then SOME v_b0
     else
       option_CASE (ALOOKUP (REVERSE (ZIP (v_as0,v_bs0))) b_update_query)
         (v_m0 b_update_query) SOME)]`
- Elapsed: `0.142`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchControlGap`

### map_L723_ran_map_upd

- Source method: `by force`
- Assigned recipe: `FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq)]`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:
Exception raised at benchLib.run_goal:
  FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq)] on map_L723_ran_map_upd: 
Exception raised at Tactical.VALID:
  Invalid tactic: theorem has wrong conclusion v_m0 v_a0 = NONE ⇒
(λb_ran_value.
     ∃b_ran_key.
       (if b_ran_key = v_a0 then SOME v_b0 else v_m0 b_ran_key) =
       SOME b_ran_value) =
v_b0 INSERT (λb_ran_value. ∃b_ran_key. v_m0 b_ran_key = SOME b_ran_value)

`
- Elapsed: `0.077`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchWitnessGap`

### map_L810_graph_map_add

- Source method: `by force`
- Assigned recipe: `FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq), split(parityTranslation$source_option_split), rewrite(parityTranslation$source_option_overlay_not_none)]`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:
Exception raised at benchLib.run_goal:
  FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq), split(parityTranslation$source_option_split), rewrite(parityTranslation$source_option_overlay_not_none)] on map_L810_graph_map_add: 
Exception raised at Tactical.VALID:
  Invalid tactic: theorem has wrong conclusion (λb_dom_key. v_m10 b_dom_key ≠ NONE) ∩ (λb_dom_key. v_m20 b_dom_key ≠ NONE) =
∅ ⇒
(λb_graph_pair.
     option_CASE (v_m20 (FST b_graph_pair)) (v_m10 (FST b_graph_pair)) SOME =
     SOME (SND b_graph_pair)) =
(λb_graph_pair. v_m10 (FST b_graph_pair) = SOME (SND b_graph_pair)) ∪
(λb_graph_pair. v_m20 (FST b_graph_pair) = SOME (SND b_graph_pair))

`
- Elapsed: `0.110`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchWitnessGap`

### map_L816_fst_graph_eq_dom

- Source method: `by force`
- Assigned recipe: `FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq)]`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:
Exception raised at benchLib.run_goal:
  FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq)] on map_L816_fst_graph_eq_dom: 
Exception raised at Tactical.FAIL_TAC: NO_TAC

`
- Elapsed: `0.849`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchWitnessGap`

### map_L822_snd_graph_ran

- Source method: `by force`
- Assigned recipe: `FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq)]`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:
Exception raised at benchLib.run_goal:
  FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq)] on map_L822_snd_graph_ran: 
Exception raised at Tactical.FAIL_TAC: NO_TAC

`
- Elapsed: `0.850`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchWitnessGap`

### map_L828_finite_graph_map_of

- Source method: `by blast`
- Assigned recipe: `BLAST_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq)]`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:
Exception raised at benchLib.run_goal:
  BLAST_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq)] on map_L828_finite_graph_map_of: 
Exception raised at tableauLib.run_depths: blast search found no reconstructible proof

`
- Elapsed: `0.986`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchWitnessGap`

### map_L849_inj_on_fst_graph

- Source method: `by force`
- Assigned recipe: `FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq)]`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:
Exception raised at benchLib.run_goal:
  FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq)] on map_L849_inj_on_fst_graph: 
Exception raised at Tactical.FAIL_TAC: NO_TAC

`
- Elapsed: `0.082`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchWitnessGap`

### map_L857_upd_None_map_le

- Source method: `by (force simp add: map_le_def)`
- Assigned recipe: `FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq)]`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:
Exception raised at benchLib.run_goal:
  FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq)] on map_L857_upd_None_map_le: 
Exception raised at Tactical.VALID:
  Invalid tactic: theorem has wrong conclusion ∀b_le_key b_le_value.
  (if b_le_key = v_x0 then NONE else v_f0 b_le_key) = SOME b_le_value ⇒
  v_f0 b_le_key = SOME b_le_value

`
- Elapsed: `0.084`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchControlGap`

### map_L863_map_le_imp_upd_le

- Source method: `by (force simp add: map_le_def)`
- Assigned recipe: `FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq)]`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:
Exception raised at benchLib.run_goal:
  FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(bool$FUN_EQ_THM), rewrite(parityTranslation$source_range_update_none), rewrite(option$option_case_eq)] on map_L863_map_le_imp_upd_le: 
Exception raised at Tactical.VALID:
  Invalid tactic: theorem has wrong conclusion (∀b_le_key b_le_value.
   v_m10 b_le_key = SOME b_le_value ⇒ v_m20 b_le_key = SOME b_le_value) ⇒
∀b_le_key b_le_value.
  (if b_le_key = v_x0 then NONE else v_m10 b_le_key) = SOME b_le_value ⇒
  (if b_le_key = v_x0 then SOME v_y0 else v_m20 b_le_key) = SOME b_le_value

`
- Elapsed: `0.126`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchControlGap`

### product_type_L785_curry_conv

- Source method: `by (simp add: curry_def)`
- Assigned recipe: `simp[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(pred_set$IN_IMAGE), rewrite(pred_set$IN_BIGUNION), rewrite(parityTranslation$source_choice_unique_pair), rewrite(parityTranslation$source_mem_bigunion_image), rewrite(bool$LEFT_EXISTS_AND_THM), rewrite(parityTranslation$source_exists_swapped_conj), definition(pred_set$BIJ_DEF), definition(pred_set$INJ_DEF), definition(pred_set$SURJ_DEF), intro-safe(parityTranslation$source_pair_map_inj), intro-safe(parityTranslation$source_pair_map_surj), intro-safe(parityTranslation$source_bij_intro), dest-safe(parityTranslation$source_bij_components)]`
- Excluded ambient simp analogues: [pair$CURRY_DEF]
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [CURRY v_f0 v_a0 v_b0 = v_f0 (v_a0,v_b0)]`
- Elapsed: `0.034`
- Search statistics: not exposed by assigned backend
- Working classification: `RepresentationNormalizationGap`

### product_type_L797_curry_case_prod

- Source method: `by (simp add: curry_def case_prod_unfold)`
- Assigned recipe: `simp[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(pred_set$IN_IMAGE), rewrite(pred_set$IN_BIGUNION), rewrite(parityTranslation$source_choice_unique_pair), rewrite(parityTranslation$source_mem_bigunion_image), rewrite(bool$LEFT_EXISTS_AND_THM), rewrite(parityTranslation$source_exists_swapped_conj), definition(pred_set$BIJ_DEF), definition(pred_set$INJ_DEF), definition(pred_set$SURJ_DEF), intro-safe(parityTranslation$source_pair_map_inj), intro-safe(parityTranslation$source_pair_map_surj), intro-safe(parityTranslation$source_bij_intro), dest-safe(parityTranslation$source_bij_components), rewrite(pair$ELIM_UNCURRY)]`
- Excluded ambient simp analogues: [pair$CURRY_UNCURRY_THM]
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [CURRY (λx. v_f0 (FST x) (SND x)) = v_f0]`
- Elapsed: `0.033`
- Search statistics: not exposed by assigned backend
- Working classification: `RepresentationNormalizationGap`

### product_type_L800_case_prod_curry

- Source method: `by (simp add: curry_def case_prod_unfold)`
- Assigned recipe: `simp[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(pred_set$IN_IMAGE), rewrite(pred_set$IN_BIGUNION), rewrite(parityTranslation$source_choice_unique_pair), rewrite(parityTranslation$source_mem_bigunion_image), rewrite(bool$LEFT_EXISTS_AND_THM), rewrite(parityTranslation$source_exists_swapped_conj), definition(pred_set$BIJ_DEF), definition(pred_set$INJ_DEF), definition(pred_set$SURJ_DEF), intro-safe(parityTranslation$source_pair_map_inj), intro-safe(parityTranslation$source_pair_map_surj), intro-safe(parityTranslation$source_bij_intro), dest-safe(parityTranslation$source_bij_components), rewrite(pair$ELIM_UNCURRY)]`
- Excluded ambient simp analogues: [pair$UNCURRY_CURRY_THM]
- Excluded ambient claset analogues: []
- Outcome: `failed:residual goals: [(λx. v_f0 x) = v_f0]`
- Elapsed: `0.033`
- Search statistics: not exposed by assigned backend
- Working classification: `RepresentationNormalizationGap`

### product_type_L1162_fst_image_times

- Source method: `by force`
- Assigned recipe: `FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(pred_set$IN_IMAGE), rewrite(pred_set$IN_BIGUNION), rewrite(parityTranslation$source_choice_unique_pair), rewrite(parityTranslation$source_mem_bigunion_image), rewrite(bool$LEFT_EXISTS_AND_THM), rewrite(parityTranslation$source_exists_swapped_conj), definition(pred_set$BIJ_DEF), definition(pred_set$INJ_DEF), definition(pred_set$SURJ_DEF), intro-safe(parityTranslation$source_pair_map_inj), intro-safe(parityTranslation$source_pair_map_surj), intro-safe(parityTranslation$source_bij_intro), dest-safe(parityTranslation$source_bij_components)]`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:
Exception raised at benchLib.run_goal:
  FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(pred_set$IN_IMAGE), rewrite(pred_set$IN_BIGUNION), rewrite(parityTranslation$source_choice_unique_pair), rewrite(parityTranslation$source_mem_bigunion_image), rewrite(bool$LEFT_EXISTS_AND_THM), rewrite(parityTranslation$source_exists_swapped_conj), definition(pred_set$BIJ_DEF), definition(pred_set$INJ_DEF), definition(pred_set$SURJ_DEF), intro-safe(parityTranslation$source_pair_map_inj), intro-safe(parityTranslation$source_pair_map_surj), intro-safe(parityTranslation$source_bij_intro), dest-safe(parityTranslation$source_bij_components)] on product_type_L1162_fst_image_times: 
Exception raised at Tactical.FAIL_TAC: NO_TAC

`
- Elapsed: `19.942`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchWitnessGap`

### product_type_L1165_snd_image_times

- Source method: `by force`
- Assigned recipe: `FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(pred_set$IN_IMAGE), rewrite(pred_set$IN_BIGUNION), rewrite(parityTranslation$source_choice_unique_pair), rewrite(parityTranslation$source_mem_bigunion_image), rewrite(bool$LEFT_EXISTS_AND_THM), rewrite(parityTranslation$source_exists_swapped_conj), definition(pred_set$BIJ_DEF), definition(pred_set$INJ_DEF), definition(pred_set$SURJ_DEF), intro-safe(parityTranslation$source_pair_map_inj), intro-safe(parityTranslation$source_pair_map_surj), intro-safe(parityTranslation$source_bij_intro), dest-safe(parityTranslation$source_bij_components)]`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:
Exception raised at benchLib.run_goal:
  FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(pred_set$IN_IMAGE), rewrite(pred_set$IN_BIGUNION), rewrite(parityTranslation$source_choice_unique_pair), rewrite(parityTranslation$source_mem_bigunion_image), rewrite(bool$LEFT_EXISTS_AND_THM), rewrite(parityTranslation$source_exists_swapped_conj), definition(pred_set$BIJ_DEF), definition(pred_set$INJ_DEF), definition(pred_set$SURJ_DEF), intro-safe(parityTranslation$source_pair_map_inj), intro-safe(parityTranslation$source_pair_map_surj), intro-safe(parityTranslation$source_bij_intro), dest-safe(parityTranslation$source_bij_components)] on product_type_L1165_snd_image_times: 
Exception raised at Tactical.FAIL_TAC: NO_TAC

`
- Elapsed: `19.965`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchWitnessGap`

### product_type_L1168_fst_image_Sigma

- Source method: `by force`
- Assigned recipe: `FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(pred_set$IN_IMAGE), rewrite(pred_set$IN_BIGUNION), rewrite(parityTranslation$source_choice_unique_pair), rewrite(parityTranslation$source_mem_bigunion_image), rewrite(bool$LEFT_EXISTS_AND_THM), rewrite(parityTranslation$source_exists_swapped_conj), definition(pred_set$BIJ_DEF), definition(pred_set$INJ_DEF), definition(pred_set$SURJ_DEF), intro-safe(parityTranslation$source_pair_map_inj), intro-safe(parityTranslation$source_pair_map_surj), intro-safe(parityTranslation$source_bij_intro), dest-safe(parityTranslation$source_bij_components)]`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `failed:
Exception raised at benchLib.run_goal:
  FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(pred_set$IN_IMAGE), rewrite(pred_set$IN_BIGUNION), rewrite(parityTranslation$source_choice_unique_pair), rewrite(parityTranslation$source_mem_bigunion_image), rewrite(bool$LEFT_EXISTS_AND_THM), rewrite(parityTranslation$source_exists_swapped_conj), definition(pred_set$BIJ_DEF), definition(pred_set$INJ_DEF), definition(pred_set$SURJ_DEF), intro-safe(parityTranslation$source_pair_map_inj), intro-safe(parityTranslation$source_pair_map_surj), intro-safe(parityTranslation$source_bij_intro), dest-safe(parityTranslation$source_bij_components)] on product_type_L1168_fst_image_Sigma: 
Exception raised at Tactical.FAIL_TAC: NO_TAC

`
- Elapsed: `11.784`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchWitnessGap`

### product_type_L1171_snd_image_Sigma

- Source method: `by force`
- Assigned recipe: `FORCE_TAC[rewrite(pred_set$SPECIFICATION), definition(pred_set$EXTENSION), definition(pred_set$SUBSET_DEF), rewrite(pred_set$IN_IMAGE), rewrite(pred_set$IN_BIGUNION), rewrite(parityTranslation$source_choice_unique_pair), rewrite(parityTranslation$source_mem_bigunion_image), rewrite(bool$LEFT_EXISTS_AND_THM), rewrite(parityTranslation$source_exists_swapped_conj), definition(pred_set$BIJ_DEF), definition(pred_set$INJ_DEF), definition(pred_set$SURJ_DEF), intro-safe(parityTranslation$source_pair_map_inj), intro-safe(parityTranslation$source_pair_map_surj), intro-safe(parityTranslation$source_bij_intro), dest-safe(parityTranslation$source_bij_components)]`
- Excluded ambient simp analogues: []
- Excluded ambient claset analogues: []
- Outcome: `timeout`
- Elapsed: `30.000`
- Search statistics: not exposed by assigned backend
- Working classification: `SearchWitnessGap`

