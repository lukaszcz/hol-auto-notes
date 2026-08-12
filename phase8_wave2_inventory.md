# Phase 8 wave-2 theorem inventory

Date: 2026-08-10.  Isabelle mirror commit:
`f7e02b7e1f311d9c41ee075d22ff788b3e0de6db` (`f7e02b7e` below).

This is the theorem-search artifact requested by
`PLAN_phase_8.md` section 2.3 for `finite_map`, `integer`, `real`,
`string`, `rich_list`, and `sorting`.  Existing HOL4 statements were
read from the generated `*Theory.html` indexes and checked against the
corresponding `*Script.sml` export.  An entry headed **local** is an
exact statement to prove in the seed theory, not a theorem claimed to
exist already.

Classification notation:

- `sintro`, `sdest`: safe claset rule, subject to the D65 audit;
- `intro`, `dest`: unsafe claset rule;
- `iff`: the Phase-3 iff set;
- `arith`, `arith_split`: the Phase-5 arithmetic sets;
- `forward`: sparse Aesop forward metadata, not a claset declaration;
- `algebra_simps`, `field_simps`: the D69 named collections;
- `existing simp`: useful evidence, but no seed declaration because it
  is already in the source theory's simpset.

The inventory is intentionally a **seed-action inventory**.  A raw
`[simp]` declaration whose HOL4 analogue is already a source-theory
`[simp]` theorem is represented by its family and representative exact
members rather than copied hundreds of times.  No new default-simpset
declaration is proposed.

## 1. `finite_mapAutoSeed`

Isabelle map addition is right-biased.  HOL4 `f1 ⊌ f2` is left-biased,
as witnessed by `FLOOKUP_FUNION`, so translate Isabelle `m ++ n` as
HOL4 `n ⊌ m`.

### Seed declarations

| HOL4 theorem or local theorem | Exact HOL4 statement | Class | Provenance |
|---|---|---|---|
| **local** `FMAP_AUTO_FUNION_SOME_D` | `FLOOKUP (n ⊌ m) k = SOME x ⇒ FLOOKUP n k = SOME x ∨ FLOOKUP n k = NONE ∧ FLOOKUP m k = SOME x` | `sdest` | `src/HOL/Map.thy:354-362 @ f7e02b7e`; derive from `finite_mapScript.sml:1108` `FLOOKUP_FUNION` |
| **local** `FMAP_AUTO_FUNION_NONE` | `FLOOKUP (n ⊌ m) k = NONE ⇔ FLOOKUP n k = NONE ∧ FLOOKUP m k = NONE` | `iff` | `src/HOL/Map.thy:366 @ f7e02b7e`; derive from `FLOOKUP_FUNION` |
| **local** `FMAP_AUTO_FLOOKUP_DOM` | `k ∈ FDOM f ⇔ FLOOKUP f k ≠ NONE` | `iff` | `src/HOL/Map.thy:575 @ f7e02b7e`; derive from `finite_mapTheory.FLOOKUP_DEF` |
| **local** `FMAP_AUTO_INJ_FUNION_DOM` | `INJ (FAPPLY (n ⊌ m)) (FDOM n) UNIV ⇔ INJ (FAPPLY n) (FDOM n) UNIV` | `iff` | `src/HOL/Map.thy:394-396 @ f7e02b7e`; use left bias on `FDOM n` |
| `finite_mapTheory.FDOM_EQ_EMPTY` | `⊢ ∀f. FDOM f = ∅ ⇔ f = FEMPTY` | `iff` | upstream `src/HOL/Map.thy:565 @ f7e02b7e`; HOL4 `finite_mapScript.sml:365` |
| `finite_mapTheory.FDOM_EQ_EMPTY_SYM` | `⊢ ∀f. ∅ = FDOM f ⇔ f = FEMPTY` | `iff` | same upstream declaration; HOL4 `finite_mapScript.sml:373` |
| `finite_mapTheory.SUBMAP_FEMPTY` | `⊢ ∀f. FEMPTY ⊑ f` | `sintro` (zero-subgoal) | `src/HOL/Map.thy:854 @ f7e02b7e`; HOL4 `finite_mapScript.sml:639` |
| `finite_mapTheory.FEMPTY_SUBMAP` | `⊢ ∀h. h ⊑ FEMPTY ⇔ h = FEMPTY` | `iff` | `src/HOL/Map.thy:925-931 @ f7e02b7e`; HOL4 `finite_mapScript.sml:2460` |
| `finite_mapTheory.SUBMAP_REFL` | `⊢ ∀f. f ⊑ f` | `sintro` (zero-subgoal) | `src/HOL/Map.thy:877 @ f7e02b7e`; HOL4 `finite_mapScript.sml:644` |
| `finite_mapTheory.SUBMAP_TRANS` | `⊢ ∀f g h. f ⊑ g ∧ g ⊑ h ⇒ f ⊑ h` | `forward`, priority below structural rules | HOL4 local policy; `finite_mapScript.sml:659` |
| `finite_mapTheory.SUBMAP_ANTISYM` | `⊢ ∀f g. f ⊑ g ∧ g ⊑ f ⇔ f = g` | `iff` | order-shape analogue; `finite_mapScript.sml:650` |

`FMAP_AUTO_FUNION_SOME_D` is safe only because both branches imply the
consumed lookup fact; the audit should establish this after claset
preprocessing.  If the audit cannot see through the case expression,
prove and use a full iff first, then derive the exported `sdest` rule.

### Existing simp substrate; do not redeclare

- `FLOOKUP_EMPTY`:
  `⊢ FLOOKUP FEMPTY k = NONE` (`finite_mapScript.sml:1077`).
- `FLOOKUP_UPDATE`:
  `⊢ FLOOKUP fm⟨k1 ↦ v⟩ k2 =
  if k1 = k2 then SOME v else FLOOKUP fm k2`
  (`finite_mapScript.sml:1083`).
- `FDOM_FUPDATE`:
  `⊢ ∀f a b. FDOM f⟨a ↦ b⟩ = a INSERT FDOM f`
  (`finite_mapScript.sml:289`).
- `FDOM_FUNION`:
  `⊢ FDOM (f ⊌ g) = FDOM f ∪ FDOM g`
  (`finite_mapScript.sml:867`).

These cover the large `Map.thy` `[simp]` families at lines 127-352,
414-547, 565-628, 703-835, and 854-929.  Seeding them again would
duplicate the source simpset.

### Recorded absences

- Isabelle `domI` and `ranI` are explicitly commented-out candidate
  declarations at `Map.thy:570` and `Map.thy:701`; do not invent seed
  actions for them.
- Isabelle maps are functions returning `option`; HOL4 finite maps have
  partial application plus `FLOOKUP`.  Any translation which states an
  equality of raw map functions rather than finite maps is a
  `translation-gap`, not an analogue.

## 2. `integerAutoSeed`

### Iff and arithmetic candidates

| HOL4 theorem or local theorem | Exact HOL4 statement | Class | Provenance |
|---|---|---|---|
| **local** `INT_AUTO_NEG_SUC_LT_NUM` | `-&(SUC n) < &m` | `iff` | `src/HOL/Int.thy:726 @ f7e02b7e`; derive from `INT_NEG_LT0`, `INT_OF_NUM_LE` |
| **local** `INT_AUTO_NEG_LE_NUM` | `-&n ≤ &m` | `iff` | `src/HOL/Int.thy:732 @ f7e02b7e`; derive from `INT_NEG_LE0`, `INT_OF_NUM_LE` |
| `integerTheory.INT_LT_TOTAL` | `⊢ ∀x y. x = y ∨ x < y ∨ y < x` | `arith` | `src/HOL/Fields.thy:32-62 @ f7e02b7e`; HOL4 `integerScript.sml:521` |
| `integerTheory.INT_LE_TOTAL` | `⊢ ∀x y. x ≤ y ∨ y ≤ x` | `arith` | same arithmetic setup; HOL4 `integerScript.sml:801` |
| `integerTheory.INT_LT_TRANS` | `⊢ ∀x y z. x < y ∧ y < z ⇒ x < z` | `arith` | same; HOL4 `integerScript.sml:523` |
| `integerTheory.INT_LE_TRANS` | `⊢ ∀x y z. x ≤ y ∧ y ≤ z ⇒ x ≤ z` | `arith` | same; HOL4 `integerScript.sml:875` |
| `integerTheory.INT_LT_IMP_LE` | `⊢ ∀x y. x < y ⇒ x ≤ y` | `arith` | same; HOL4 `integerScript.sml:850` |
| `integerTheory.INT_EQ_IMP_LE` | `⊢ ∀x y. x = y ⇒ x ≤ y` | `arith` | same; HOL4 `integerScript.sml:1643` |

The six `arith` entries are conservative seed facts for the named set,
not claset transitivity rules.  They should not be exported as
`intro`/`dest`, where transitivity would create unbounded search.

### No analogue / do not seed

- `of_int_eq_1_iff` (`Int.thy:301`) and
  `of_int_eq_numeral_iff` (`Int.thy:478`) quantify over Isabelle type
  classes.  HOL4 has separate injections for each carrier, not one
  polymorphic theorem.  The relevant concrete injection facts already
  live in `integerTheory`, `intrealTheory`, and `ratTheory`; record the
  generic declarations as **no analogue**.
- `Ints_sum` and `Ints_prod` (`Int.thy:994-998`) concern Isabelle's
  set of integer-valued elements of an arbitrary ring.  HOL4 has no
  corresponding type-class carrier set: **no analogue**.
- `finite_interval_int1` through `finite_interval_int4`
  (`Int.thy:2165-2190`) use Isabelle set-comprehension intervals.
  There is no canonical HOL4 integer-interval theorem in
  `integerTheory`: **no analogue recorded**, rather than adding four
  ad-hoc seed definitions.
- Isabelle `split_nat` (`Int.thy:679`) is not represented by
  `INT_NUM_CASES`.  Isabelle `nat i` is zero for negative `i`, whereas
  HOL4 `Num i` selects the magnitude (`integerScript.sml:1888-1908`).
  `INT_NUM_CASES` is also already the TypeBase nchotomy at
  `integerScript.sml:1781-1804`.  Therefore: **no `arith_split`
  analogue and no duplicate TypeBase split**.

## 3. `realAutoSeed`

`Real.thy` has no explicit `[intro]`, `[elim]`, `[dest]`, or `[iff]`
declarations in the pinned file.  Its relevant wave-2 actions are
iff-shaped simp facts, arithmetic facts, and the D69 collections.

### Seed declarations

| HOL4 theorem or local theorem | Exact HOL4 statement | Class | Provenance |
|---|---|---|---|
| **local** `REAL_AUTO_ADD_NEG_EQ_ZERO` | `x + -a = 0 ⇔ x = a` | `iff` | `src/HOL/Real.thy:1231 @ f7e02b7e`; prove from `REAL_EQ_SUB_LADD`/ring laws |
| `realTheory.REAL_SUMSQ` | `⊢ ∀x y. x * x + y * y = 0 ⇔ x = 0 ∧ y = 0` | `iff`, `arith` | `src/HOL/Real.thy:1259 @ f7e02b7e`; HOL4 `realScript.sml:1260` |
| `realTheory.REAL_LE_SQUARE` | `⊢ ∀x. 0 ≤ x * x` | `arith` | square facts near `Real.thy:1259-1265`; HOL4 `realScript.sml:226` |
| `realTheory.REAL_POSSQ` | `⊢ ∀x. 0 < x * x ⇔ x ≠ 0` | `arith` | same group; HOL4 `realScript.sml:1251` |
| `realTheory.REAL_MUL_POS_LT` | `⊢ ∀x y. 0 < x * y ⇔ (0 < x ∧ 0 < y) ∨ (x < 0 ∧ y < 0)` | `arith` | `Fields.thy` ordered-field section; HOL4 `realScript.sml:6037` |
| `realTheory.REAL_LT_TOTAL` | `⊢ ∀x y. x = y ∨ x < y ∨ y < x` | `arith` | `Fields.thy:32-62 @ f7e02b7e`; HOL4 `realScript.sml:35` |
| `realTheory.REAL_LE_TOTAL` | `⊢ ∀x y. x ≤ y ∨ y ≤ x` | `arith` | same; HOL4 `realScript.sml:151` |
| `realTheory.REAL_LT_TRANS` | `⊢ ∀x y z. x < y ∧ y < z ⇒ x < z` | `arith` | same; HOL4 `realScript.sml:37` |
| `realTheory.REAL_LE_TRANS` | `⊢ ∀x y z. x ≤ y ∧ y ≤ z ⇒ x ≤ z` | `arith` | same; HOL4 `realScript.sml:178` |
| `realTheory.REAL_LT_IMP_LE` | `⊢ ∀x y. x < y ⇒ x ≤ y` | `arith` | same; HOL4 `realScript.sml:169` |
| `realTheory.REAL_EQ_IMP_LE` | `⊢ ∀x y. x = y ⇒ x ≤ y` | `arith` | same; HOL4 `realScript.sml:1188` |

### Recorded absences and scope boundaries

- Isabelle's `vanishes`/`cauchy` construction declarations
  (`Real.thy:70-280`) expose its quotient construction.  HOL4's real
  construction is organized through `hreal`/`realax` and exports no
  source-level `vanishes` or `cauchy` constants: **no analogue**.
- The floor/ceiling block (`Real.thy:1434-1621`) has descendants in
  HOL4 `intrealTheory`, not `realTheory`.  Do not silently broaden the
  seed's parent theory.  If `realAutoSeed` intentionally gains
  `intrealTheory` as a parent, re-mine that block separately.
- The four unnamed `[smt_arith_multiplication]` declarations at
  `Real.thy:1800-1832` have no Phase-8 attribute analogue; record them,
  but do not invent a seed set.

## 4. `stringAutoSeed`

HOL4 strings are isomorphic to character lists.  Isabelle's
`String.literal` is a separate ASCII-only typedef, so only the logical
`implode`/`explode` shape transfers directly.

### Seed declarations

| HOL4 theorem | Exact HOL4 statement | Class | Provenance |
|---|---|---|---|
| `stringTheory.ORD_11` | `⊢ ∀a a'. ORD a = ORD a' ⇔ a = a'` | `iff` | `src/HOL/String.thy:87-89 @ f7e02b7e`; HOL4 `stringScript.sml:31` |
| `stringTheory.CHR_11` | `⊢ ∀r r'. r < 256 ⇒ r' < 256 ⇒ (CHR r = CHR r' ⇔ r = r')` | `iff` | `String.thy:117-145 @ f7e02b7e`; HOL4 `stringScript.sml:32` |
| `stringTheory.EXPLODE_11` | `⊢ EXPLODE s1 = EXPLODE s2 ⇔ s1 = s2` | `iff` | `String.thy:429-439 @ f7e02b7e`; HOL4 `stringScript.sml:340` |
| `stringTheory.IMPLODE_11` | `⊢ IMPLODE cs1 = IMPLODE cs2 ⇔ cs1 = cs2` | `iff` | same upstream block; HOL4 `stringScript.sml:343` |
| `stringTheory.IMPLODE_EQ_EMPTYSTRING` | `⊢ (IMPLODE l = "" ⇔ l = []) ∧ ("" = IMPLODE l ⇔ l = [])` | `iff` | empty-literal shapes at `String.thy:506-519 @ f7e02b7e`; HOL4 `stringScript.sml:475` |
| `stringTheory.EXPLODE_EQ_NIL` | `⊢ (EXPLODE s = [] ⇔ s = "") ∧ ([] = EXPLODE s ⇔ s = "")` | `iff` | same; HOL4 `stringScript.sml:482` |
| `stringTheory.STRLEN_EQ_0` | `⊢ ∀s. STRLEN s = 0 ⇔ s = ""` | `iff` | list/string simp shape; HOL4 `stringScript.sml:527` |
| `stringTheory.STRCAT_EQ_EMPTY` | `⊢ ∀s t. STRCAT s t = "" ⇔ s = "" ∧ t = ""` | `iff` | list append-empty shape; HOL4 `stringScript.sml:571` |
| `stringTheory.FINITE_UNIV_char` | `⊢ FINITE UNIV(:char)` | `sintro` (zero-subgoal) | byte finiteness implied by `String.thy:145`; HOL4 `stringScript.sml:204` |
| `stringTheory.WF_char_lt` | `⊢ WF char_lt` | `sintro` (zero-subgoal) | ordering guide shape; HOL4 `stringScript.sml:217` |

`IMPLODE_EXPLODE` (`⊢ IMPLODE (EXPLODE s) = s`, line 322) and
`EXPLODE_IMPLODE` (`⊢ EXPLODE (IMPLODE cs) = cs`, line 328) are
already `[simp]`; the iff rules above add search-facing consequences
without duplicating the simp declarations.

### No analogue

- Isabelle's eight-bit `Char` selector equations and `ascii_of`
  projection (`String.thy:34-145, 376-408`) do not have exact HOL4
  theorem analogues.  `CHR_11`/`ORD_11` are the usable representation
  facts, not statement-identical translations.
- `String.Literal`, `asciis_of_literal`, and `literal_of_asciis`
  (`String.thy:506-678`) have no HOL4 `String.literal` type.  Constructor
  equality and empty-constructor declarations are **no analogue**, not
  candidates for locally recreating Isabelle's code-generation type.

## 5. `rich_listAutoSeed`

There is no Isabelle `rich_list` theory.  Each entry therefore records
either a `List.thy` shape analogue or an explicit local classification,
as required by Phase 8 section 4.2.

| HOL4 theorem | Exact HOL4 statement | Class | Analogy / judgment |
|---|---|---|---|
| `rich_listTheory.EVERY_REVERSE` | `⊢ ∀P l. EVERY P (REVERSE l) ⇔ EVERY P l` | `iff` | Isabelle `list_all_rev`, `src/HOL/List.thy:8215 @ f7e02b7e`; HOL4 line 2548 |
| `rich_listTheory.MEM_REPLICATE` | `⊢ ∀n x y. MEM y (REPLICATE n x) ⇔ x = y ∧ 0 < n` | `iff` | Isabelle `in_set_replicate`, `List.thy:5001 @ f7e02b7e`; HOL4 line 2984 |
| `rich_listTheory.REPLICATE_NIL` | `⊢ REPLICATE n x = [] ⇔ n = 0` | `iff` | Isabelle `replicate_empty`, `List.thy:5031 @ f7e02b7e`; HOL4 line 4375 |
| `rich_listTheory.LIST_REL_REVERSE_EQ` | `⊢ LIST_REL R (REVERSE l1) (REVERSE l2) ⇔ LIST_REL R l1 l2` | `iff` | Isabelle `list_all2_rev`, `List.thy:3042 @ f7e02b7e`; HOL4 line 4323 |
| `rich_listTheory.APPEND_EQ_APPEND_EQ` | `⊢ ∀l1 l2 m1 m2. l1 ⧺ l2 = m1 ⧺ m2 ∧ LENGTH l1 = LENGTH m1 ⇔ l1 = m1 ∧ l2 = m2` | `iff` | append cancellation family, `List.thy:981-987 @ f7e02b7e`; HOL4 line 5419 |
| `rich_listTheory.IS_PREFIX_REFL` | `⊢ ∀x. x ≼ x` | `sintro` (zero-subgoal) | local structural judgment; HOL4 line 3027 |
| `rich_listTheory.IS_PREFIX_ANTISYM` | `⊢ ∀x y. x ≼ y ∧ y ≼ x ⇒ x = y` | `forward` | local order judgment; HOL4 line 3030 |
| `rich_listTheory.IS_PREFIX_TRANS` | `⊢ ∀x y z. y ≼ x ∧ z ≼ y ⇒ z ≼ x` | `forward`, low priority | local transitivity judgment; HOL4 line 3033 |
| `rich_listTheory.IS_SUFFIX_REFL` | `⊢ ∀l. IS_SUFFIX l l` | `sintro` (zero-subgoal) | local structural judgment; HOL4 line 884 |
| `rich_listTheory.IS_SUFFIX_TRANS` | `⊢ ∀l1 l2 l3. IS_SUFFIX l1 l2 ∧ IS_SUFFIX l2 l3 ⇒ IS_SUFFIX l1 l3` | `forward`, low priority | local transitivity judgment; HOL4 line 829 |
| `rich_listTheory.EVERY_TAKE` | `⊢ ∀P l m. EVERY P l ⇒ EVERY P (TAKE m l)` | `dest` | local non-invertible projection judgment; HOL4 line 2536 |
| `rich_listTheory.EVERY_DROP` | `⊢ ∀P l m. EVERY P l ⇒ EVERY P (DROP m l)` | `dest` | local non-invertible projection judgment; HOL4 line 2542 |
| `rich_listTheory.MEM_TAKE` | `⊢ ∀l m x. MEM x (TAKE m l) ⇒ MEM x l` | `dest` | local non-invertible projection judgment; HOL4 line 2492 |
| `rich_listTheory.MEM_DROP_IMP` | `⊢ ∀l m x. MEM x (DROP m l) ⇒ MEM x l` | `dest` | local non-invertible projection judgment; HOL4 line 2498 |

The four projection rules are deliberately unsafe: their conclusions do
not reconstruct their premises.  Prefix/suffix transitivity is Aesop
`forward` metadata only; adding it to the claset would invite loops and
quadratic fact generation.

## 6. `sortingAutoSeed`

Isabelle sorting lives in `List.thy:5900-6433`; HOL4 uses the general
predicate `SORTED R` and the permutation relation `PERM`.

### Sortedness

| HOL4 theorem | Exact HOL4 statement | Class | Provenance |
|---|---|---|---|
| `sortingTheory.SORTED_NIL` | `⊢ ∀R. SORTED R []` | `sintro` (zero-subgoal) | `src/HOL/List.thy:5911,6023 @ f7e02b7e`; HOL4 `sortingScript.sml:1109` |
| `sortingTheory.SORTED_SING` | `⊢ ∀R x. SORTED R [x]` | `sintro` (zero-subgoal) | `List.thy:5911,6026 @ f7e02b7e`; HOL4 line 1113 |
| `sortingTheory.SORTED_EQ` | `⊢ ∀R L x. transitive R ⇒ (SORTED R (x::L) ⇔ SORTED R L ∧ ∀y. MEM y L ⇒ R x y)` | `iff` | `List.thy:401-415 @ f7e02b7e`; HOL4 line 588 |
| `sortingTheory.SORTED_TL` | `⊢ SORTED R (x::xs) ⇒ SORTED R xs` | `dest` | sorted take/drop family, `List.thy:5938-5949 @ f7e02b7e`; HOL4 line 1117 |
| `sortingTheory.SORTED_APPEND` | `⊢ ∀R L1 L2. transitive R ⇒ (SORTED R (L1 ⧺ L2) ⇔ SORTED R L1 ∧ SORTED R L2 ∧ ∀x y. MEM x L1 ⇒ MEM y L2 ⇒ R x y)` | `iff` | sorting composition section; HOL4 line 602 |
| `sortingTheory.SORTED_FILTER` | `⊢ ∀R ls P. transitive R ∧ SORTED R ls ⇒ SORTED R (FILTER P ls)` | `intro` | `List.thy:5946-5949 @ f7e02b7e`; HOL4 line 1202 |
| `sortingTheory.SORTED_ALL_DISTINCT` | `⊢ irreflexive R ∧ transitive R ⇒ ∀ls. SORTED R ls ⇒ ALL_DISTINCT ls` | `forward` | strict-sorted shape; HOL4 line 1853 |
| `sortingTheory.QSORT_SORTED` | `⊢ ∀R L. transitive R ∧ total R ⇒ SORTED R (QSORT R L)` | `intro` | Isabelle `sorted_sort`, `List.thy:6295-6299 @ f7e02b7e`; HOL4 line 804 |

`SORTED_TL`, `SORTED_FILTER`, and `QSORT_SORTED` are unsafe: proving a
sorted tail/filter/output does not reconstruct sortedness of the input.

### Permutation

| HOL4 theorem | Exact HOL4 statement | Class | Provenance |
|---|---|---|---|
| `sortingTheory.PERM_REFL` | `⊢ ∀L. PERM L L` | `sintro` (zero-subgoal) | semantic permutation note at `List.thy:6218 @ f7e02b7e`; HOL4 `sortingScript.sml:20` |
| `sortingTheory.PERM_NIL` | `⊢ ∀L. (PERM L [] ⇔ L = []) ∧ (PERM [] L ⇔ L = [])` | `iff` | empty-list sorting shapes; HOL4 line 72 |
| `sortingTheory.PERM_SING` | `⊢ (PERM L [x] ⇔ L = [x]) ∧ (PERM [x] L ⇔ L = [x])` | `iff` | singleton sorting shapes; HOL4 line 80 |
| `sortingTheory.PERM_CONS_IFF` | `⊢ ∀x l2 l1. PERM (x::l1) (x::l2) ⇔ PERM l1 l2` | `iff` | constructor cancellation shape; HOL4 line 69 |
| `sortingTheory.PERM_APPEND_IFF` | `⊢ (∀l l1 l2. PERM (l ⧺ l1) (l ⧺ l2) ⇔ PERM l1 l2) ∧ ∀l l1 l2. PERM (l1 ⧺ l) (l2 ⧺ l) ⇔ PERM l1 l2` | `iff` | append cancellation shape; HOL4 line 838 |
| `sortingTheory.PERM_TRANS` | `⊢ ∀x y z. PERM x y ∧ PERM y z ⇒ PERM x z` | `forward`, very low priority | local relation judgment; HOL4 line 35 |
| `sortingTheory.MEM_PERM` | `⊢ ∀l1 l2. PERM l1 l2 ⇒ ∀a. MEM a l1 ⇔ MEM a l2` | `forward` | Isabelle `set_sort`, `List.thy:6276 @ f7e02b7e`; HOL4 line 1161 |
| `sortingTheory.PERM_EVERY` | `⊢ ∀ls ls'. PERM ls ls' ⇒ (EVERY P ls ⇔ EVERY P ls')` | `forward` | property invariance under sort; HOL4 line 552 |
| `sortingTheory.ALL_DISTINCT_PERM` | `⊢ ∀l1 l2. PERM l1 l2 ⇒ (ALL_DISTINCT l1 ⇔ ALL_DISTINCT l2)` | `forward` | Isabelle `distinct_sort`, `List.thy:6286 @ f7e02b7e`; HOL4 line 995 |
| `sortingTheory.QSORT_PERM` | `⊢ ∀R L. PERM L (QSORT R L)` | `intro` | Isabelle permutation note at `List.thy:6218` and `set_sort`/`length_sort` at 6273-6276; HOL4 line 779 |
| `sortingTheory.SORTED_PERM_EQ` | `⊢ ∀R. transitive R ∧ antisymmetric R ⇒ ∀l1 l2. SORTED R l1 ∧ SORTED R l2 ∧ PERM l1 l2 ⇒ l1 = l2` | `forward` | sorted uniqueness shape; HOL4 line 1168 |

Do not export `PERM_SYM` as `iff`: its exact statement is
`⊢ ∀l1 l2. PERM l1 l2 ⇔ PERM l2 l1` (`sortingScript.sml:41`),
and adding both directions to an iff/search set is a direct loop.

## 7. D69 `algebra_simps`

The pinned declarations are exactly `Groups.thy:221,234-235,252,
265-266,341,563,570,574,578,612,939,946,956,960 @ f7e02b7e`.
Because HOL4 has no algebraic type classes, install concrete theorems
per carrier.

### Direct existing members

| Carrier | HOL4 names and exact statements |
|---|---|
| `num` | `ADD_ASSOC`: `⊢ ∀m n p. m + (n + p) = m + n + p`; `ADD_COMM`: `⊢ ∀m n. m + n = n + m`; `MULT_ASSOC`: `⊢ ∀m n p. m * (n * p) = m * n * p`; `MULT_COMM`: `⊢ ∀m n. m * n = n * m` (`arithmeticScript.sml:310-312,788,817`) |
| `int` | `INT_ADD_ASSOC`: `⊢ ∀z y x. x + (y + z) = x + y + z`; `INT_ADD_COMM`: `⊢ ∀y x. x + y = y + x`; `INT_MUL_ASSOC`: `⊢ ∀z y x. x * (y * z) = x * y * z`; `INT_MUL_COMM`: `⊢ ∀y x. x * y = y * x` (`integerScript.sml:515-519`) |
| `real` | `REAL_ADD_ASSOC`: `⊢ ∀x y z. x + (y + z) = x + y + z`; `REAL_ADD_COMM`: `⊢ ∀x y. x + y = y + x`; `REAL_MUL_ASSOC`: `⊢ ∀x y z. x * (y * z) = x * y * z`; `REAL_MUL_COMM`: `⊢ ∀x y. x * y = y * x` (`realScript.sml:30-42`) |
| `rat` | `RAT_ADD_ASSOC`: `⊢ ∀a b c. a + (b + c) = a + b + c`; `RAT_ADD_COMM`: `⊢ ∀a b. a + b = b + a`; `RAT_MUL_ASSOC`: `⊢ ∀a b c. a * (b * c) = a * b * c`; `RAT_MUL_COMM`: `⊢ ∀a b. a * b = b * a` (`ratScript.sml:991-1021`) |

Direct subtraction/order members for each of `int` and `real`:

- `*_EQ_SUB_RADD`: `⊢ ∀x y z. x - y = z ⇔ x = z + y`;
- `*_EQ_SUB_LADD`: `⊢ ∀x y z. x = y - z ⇔ x + z = y`;
- `*_LT_SUB_RADD`: `⊢ ∀x y z. x - y < z ⇔ x < z + y`;
- `*_LT_SUB_LADD`: `⊢ ∀x y z. x < y - z ⇔ x + z < y`;
- `*_LE_SUB_RADD`: `⊢ ∀x y z. x - y ≤ z ⇔ x ≤ z + y`;
- `*_LE_SUB_LADD`: `⊢ ∀x y z. x ≤ y - z ⇔ x + z ≤ y`.

The prefixes are `INT` (`integerScript.sml:1426-1449,1597-1605`) and
`REAL` (`realScript.sml:843-861,983-989`).

The rat equivalents are direct too:

- `RAT_LSUB_EQ`: `⊢ r1 - r2 = r3 ⇔ r1 = r2 + r3`;
- `RAT_RSUB_EQ`: `⊢ r1 = r2 - r3 ⇔ r1 + r3 = r2`;
- `RAT_LSUB_LES`/`RAT_RSUB_LES`: the same two orientations with `<`;
- `RAT_LSUB_LEQ`/`RAT_RSUB_LEQ`: the same two orientations with `≤`.

They are at `ratScript.sml:1836-1848,2047-2069`.

### Required local variants

For each `τ` in `int`, `real`, and `rat`, prove these exact named
variants (substitute the carrier in the displayed schema):

| Proposed local name suffix | Exact statement over `τ` | Source declaration |
|---|---|---|
| `ADD_LEFT_COMM` | `x + (y + z) = y + (x + z)` | `Groups.thy:235` |
| `MUL_LEFT_COMM` | `x * (y * z) = y * (x * z)` | `Groups.thy:266` |
| `DIFF_DIFF_ADD` | `a - b - c = a - (b + c)` | `Groups.thy:341` |
| `ADD_DIFF_EQ` | `a + (b - c) = (a + b) - c` | `Groups.thy:563` |
| `DIFF_DIFF_EQ2` | `a - (b - c) = (a + c) - b` | `Groups.thy:578` |
| `DIFF_ADD_EQ` | `(a - b) + c = (a + c) - b` | `Groups.thy:612` |

Use seed-local names `ALG_INT_*`, `ALG_REAL_*`, and `ALG_RAT_*`.
The AC variants are straightforward from the four direct carrier laws;
the subtraction variants can be discharged by `INT_RING`,
`REAL_RING`, and (for rat) `RAT_SUB_ADDAINV` plus the exported AC and
inverse laws.  For `num`, only the four direct AC laws apply: truncated
subtraction is not an abelian-group instance.

Because every cited `Groups.thy` declaration is tagged both
`algebra_simps` and `field_simps`, add each applicable concrete member
above to **both** HOL4 collections.  This includes the `num` and `int`
members even though those carriers do not receive the division rules
below.

## 8. D69 `field_simps`

Pinned provenance is `src/HOL/Fields.thy:180,204-252,775-887 @
f7e02b7e`.  Install real and rat members only.  Integers and naturals
are not fields.

### Direct real members

- `REAL_INV_1OVER`:
  `⊢ ∀x. x⁻¹ = 1 / x` (`realScript.sml:588`).
- `REAL_EQ_RDIV_EQ'`:
  `⊢ ∀x y z. z ≠ 0 ⇒ (x = y / z ⇔ x * z = y)`
  (`realScript.sml:5842`).
- `REAL_EQ_LDIV_EQ`, positive specialization:
  `⊢ ∀x y z. 0 < z ⇒ (x / z = y ⇔ x = y * z)`
  (`realScript.sml:2986`).  Prove a seed-local nonzero wrapper for the
  full upstream rule.
- Positive denominator comparisons:
  `REAL_LT_RDIV_EQ`, `REAL_LT_LDIV_EQ`, `REAL_LE_RDIV_EQ`,
  `REAL_LE_LDIV_EQ`, with exact shapes respectively
  `x < y/z ⇔ x*z < y`, `x/z < y ⇔ x < y*z`,
  `x ≤ y/z ⇔ x*z ≤ y`, and `x/z ≤ y ⇔ x ≤ y*z`, each
  under `0 < z` (`realScript.sml:2945-2973`).

### Direct rat members

- `RAT_RDIV_EQ`:
  `⊢ ∀x y z. z ≠ 0 ⇒ (x = y / z ⇔ x * z = y)`;
- `RAT_LDIV_EQ`:
  `⊢ ∀x y z. y ≠ 0 ⇒ (x / y = z ⇔ x = y * z)`;
- `RAT_RDIV_LES_POS`, `RAT_LDIV_LES_POS`,
  `RAT_RDIV_LEQ_POS`, `RAT_LDIV_LEQ_POS`: the four positive
  comparison shapes listed above;
- `RAT_RDIV_LES_NEG`, `RAT_LDIV_LES_NEG`,
  `RAT_RDIV_LEQ_NEG`, `RAT_LDIV_LEQ_NEG`: the order-reversing
  negative-denominator versions.

Exact examples are
`⊢ 0 < z ⇒ (x < y/z ⇔ x*z < y)` for `RAT_RDIV_LES_POS`
and `⊢ z < 0 ⇒ (x < y/z ⇔ y < x*z)` for
`RAT_RDIV_LES_NEG`.  The exports are at
`ratScript.sml:1864-1874,2186-2272`.

### Local field wrappers

For each `τ` in `real`, `rat`, prove the following exact collection
members.  Prefix the displayed suffix with `FIELD_REAL_` or
`FIELD_RAT_`.

| Local-name suffix | Exact statement over `τ` | Pinned line |
|---|---|---|
| `INV_EQ_DIV` | real: `a⁻¹ = 1 / a`; rat: `rat_minv a = 1 / a` | `Fields.thy:180` |
| `EQ_RDIV` | `c ≠ 0 ⇒ (a = b / c ⇔ a * c = b)` | `Fields.thy:204` |
| `RDIV_EQ` | `c ≠ 0 ⇒ (b / c = a ⇔ b = a * c)` | `Fields.thy:212` |
| `NEG_RDIV_EQ` | `b ≠ 0 ⇒ (-(a / b) = c ⇔ -a = c * b)` | `Fields.thy:220` |
| `EQ_NEG_RDIV` | `b ≠ 0 ⇒ (c = -(a / b) ⇔ c * b = -a)` | `Fields.thy:223` |
| `ADD_RDIV` | `z ≠ 0 ⇒ x + y / z = (x * z + y) / z` | `Fields.thy:232` |
| `RDIV_ADD` | `z ≠ 0 ⇒ x / z + y = (x + y * z) / z` | `Fields.thy:236` |
| `DIFF_RDIV` | `z ≠ 0 ⇒ x - y / z = (x * z - y) / z` | `Fields.thy:240` |
| `NEG_RDIV_ADD` | `z ≠ 0 ⇒ -(x / z) + y = (-x + y * z) / z` | `Fields.thy:244` |
| `RDIV_DIFF` | `z ≠ 0 ⇒ x / z - y = (x - y * z) / z` | `Fields.thy:248` |
| `NEG_RDIV_DIFF` | `z ≠ 0 ⇒ -(x / z) - y = (-x - y * z) / z` | `Fields.thy:252` |

An existing direct theorem may be exported instead of its wrapper when
the statement is alpha-equivalent.  For example,
`REAL_EQ_RDIV_EQ'` and `RAT_RDIV_EQ` discharge `EQ_RDIV`, while the
commuted multiplication in `RAT_LDIV_EQ` requires the exact `RDIV_EQ`
wrapper.

The eight minus-on-top comparison wrappers are:

| Local-name suffix | Exact statement over `τ` | Pinned line |
|---|---|---|
| `POS_LE_NEG_RDIV` | `0 < c ⇒ (a ≤ -(b / c) ⇔ a * c ≤ -b)` | `Fields.thy:866` |
| `NEG_LE_NEG_RDIV` | `c < 0 ⇒ (a ≤ -(b / c) ⇔ -b ≤ a * c)` | `Fields.thy:869` |
| `POS_LT_NEG_RDIV` | `0 < c ⇒ (a < -(b / c) ⇔ a * c < -b)` | `Fields.thy:872` |
| `NEG_LT_NEG_RDIV` | `c < 0 ⇒ (a < -(b / c) ⇔ -b < a * c)` | `Fields.thy:875` |
| `POS_NEG_RDIV_LT` | `0 < c ⇒ (-(b / c) < a ⇔ -b < a * c)` | `Fields.thy:878` |
| `NEG_NEG_RDIV_LT` | `c < 0 ⇒ (-(b / c) < a ⇔ a * c < -b)` | `Fields.thy:881` |
| `POS_NEG_RDIV_LE` | `0 < c ⇒ (-(b / c) ≤ a ⇔ -b ≤ a * c)` | `Fields.thy:884` |
| `NEG_NEG_RDIV_LE` | `c < 0 ⇒ (-(b / c) ≤ a ⇔ a * c ≤ -b)` | `Fields.thy:887` |

Use `REAL_FIELD_TAC` for real wrappers.  For rat, use the direct
`RAT_{L,R}DIV_{EQ,LES_*,LEQ_*}` facts plus `RAT_ADD_COMM`,
`RAT_MUL_COMM`, and the exported cancellation laws; do not assume a
nonexistent one-call rat field tactic.  The collection is stateful and
must not be added to any default simpset.

## 9. Audit notes for the implementer

1. Every proposed `sintro` is a zero-subgoal fact.  The only nontrivial
   safe rule is `FMAP_AUTO_FUNION_SOME_D`; audit its branch equivalence.
2. The `rich_list` projection rules and sorting preservation rules are
   intentionally unsafe.
3. Do not duplicate TypeBase's `INT_NUM_CASES` or datatype constructor
   rules for lists/options/characters.
4. Test collection membership per carrier.  In particular, a theorem
   named `REAL_*` must not stand in for the rat member, and `num` must
   not receive group-subtraction rules.
5. Before committing seed scripts, query the assembled simp and iff
   sets for aconv duplicates.  Existing `[simp]` annotations cited in
   this inventory are evidence, not requests to add them again.

## 10. Implementation checklist

This is the minimal declaration order for the six scripts.  For named
sets, follow the wave-1 helper pattern: save ancestor theorems under
seed-local names, then call `ThmAttribute.store_at_attribute`; use
inline theorem attributes only for genuinely local proofs.  Claset and
forward rules should instead be attached directly by qualified ancestor
name.  No wave-2 seed theory should be an ancestor of another wave-2
seed theory.  Only `autoSeed` joins them.

Naming rule: save iff exports as `<SOURCE>_AUTO`, arithmetic exports as
`<SOURCE>_ARITH`, D69 exports as `<SOURCE>_ALGEBRA` or
`<SOURCE>_FIELD`, and use the exact local names listed below.  This
avoids collisions with source-theory bindings and makes audit
diagnostics identify the seed contribution.

Risk labels for local proofs:

- **R1**: `simp`, `metis_tac`, direct case analysis, or AC rewriting
  against already exported parent facts;
- **R2**: extensional/injectivity reasoning, ring/field normalization,
  or a proof whose safe classification still needs a nontrivial D65
  audit.

### 10.1 `finite_mapAutoSeedScript.sml`

Parents/libs: `finite_map`; `clasetLib`, `clasimpLib`.  Declaration
order:

1. Define `export_iff`, `sintro_spec`, and the low-priority forward
   spec.
2. Prove `FMAP_AUTO_FUNION_NONE[iff]` (**R1**), then
   `FMAP_AUTO_FUNION_SOME_D[sdest]` (**R1 proof, R2 audit**) from
   `FLOOKUP_FUNION`.  Keeping `NONE` first lets the `SOME` proof reuse
   the already established case characterization if useful.
3. Prove `FMAP_AUTO_FLOOKUP_DOM[iff]` (**R1**) from `FLOOKUP_DEF`.
4. Prove `FMAP_AUTO_INJ_FUNION_DOM[iff]` (**R2**) by expanding `INJ`
   and rewriting `FLOOKUP`/`FAPPLY` on `FDOM n`.
5. Export, in this order, `FDOM_EQ_EMPTY_AUTO`,
   `FDOM_EQ_EMPTY_SYM_AUTO`, `FEMPTY_SUBMAP_AUTO`, and
   `SUBMAP_ANTISYM_AUTO` as `iff`.
6. Export `finite_map.SUBMAP_FEMPTY` and
   `finite_map.SUBMAP_REFL` with `sintro_spec`.
7. Attach the low-priority forward spec directly to
   `"finite_map.SUBMAP_TRANS"`.  Do not save an alias or add a second
   claset declaration.

No other local theorem is needed.  In particular, do not save the four
existing lookup/update simps merely to rename them.

### 10.2 `integerAutoSeedScript.sml`

Parents/libs: `integer`; `clasetLib`, `clasimpLib`, `seedCollections`.
Declaration order:

1. Define `export_at`, `export_iff`, `export_arith`, and a helper which
   saves once and attaches both `algebra_simps` and `field_simps`.
2. Prove `INT_AUTO_NEG_SUC_LT_NUM[iff]` and
   `INT_AUTO_NEG_LE_NUM[iff]` (both **R1**).
3. Export the `arith` block in the stable order
   `INT_LT_TOTAL`, `INT_LE_TOTAL`, `INT_LT_TRANS`, `INT_LE_TRANS`,
   `INT_LT_IMP_LE`, `INT_EQ_IMP_LE`.
4. Add the existing algebra block:
   `INT_ADD_ASSOC`, `INT_ADD_COMM`, `INT_MUL_ASSOC`, `INT_MUL_COMM`,
   `INT_EQ_SUB_RADD`, `INT_EQ_SUB_LADD`, `INT_LT_SUB_RADD`,
   `INT_LT_SUB_LADD`, `INT_LE_SUB_RADD`, `INT_LE_SUB_LADD`.
   Attach every member to both D69 collections.
5. Prove and attach `ALG_INT_ADD_LEFT_COMM` and
   `ALG_INT_MUL_LEFT_COMM` (both **R1**, AC rewriting).
6. Prove and attach `ALG_INT_DIFF_DIFF_ADD`, `ALG_INT_ADD_DIFF_EQ`,
   `ALG_INT_DIFF_DIFF_EQ2`, and `ALG_INT_DIFF_ADD_EQ` (all **R2**;
   one `INT_RING` proof shape).  Keep these after the AC members because
   their fallback proofs use the registered carrier laws.

Do not declare `INT_NUM_CASES`, `Ints_*`, or the interval statements.

### 10.3 `realAutoSeedScript.sml`

Parents/libs: `real` **and `rat`**; `clasetLib`, `clasimpLib`,
`seedCollections`, plus the real field/ring proof library.  Rat ancestry
is required because this is the D69 home for the rat instances; merely
opening `ratTheory` as an SML structure is not enough.

Declaration order:

1. Define the same export helpers as the integer script, plus
   `export_field`.
2. Prove `REAL_AUTO_ADD_NEG_EQ_ZERO[iff]` (**R1**).
3. Save `REAL_SUMSQ_AUTO` once, attach it to both `iff` and `arith`,
   then export the remaining `arith` block:
   `REAL_LE_SQUARE`, `REAL_POSSQ`, `REAL_MUL_POS_LT`,
   `REAL_LT_TOTAL`, `REAL_LE_TOTAL`, `REAL_LT_TRANS`,
   `REAL_LE_TRANS`, `REAL_LT_IMP_LE`, `REAL_EQ_IMP_LE`.
4. Add the real direct algebra members, in this exact order:
   `REAL_ADD_ASSOC`, `REAL_ADD_COMM`, `REAL_MUL_ASSOC`,
   `REAL_MUL_COMM`, `REAL_EQ_SUB_RADD`, `REAL_EQ_SUB_LADD`,
   `REAL_LT_SUB_RADD`, `REAL_LT_SUB_LADD`, `REAL_LE_SUB_RADD`, and
   `REAL_LE_SUB_LADD`.  Follow them with
   `ALG_REAL_ADD_LEFT_COMM`, `ALG_REAL_MUL_LEFT_COMM` (**R1**) and
   `ALG_REAL_DIFF_DIFF_ADD`, `ALG_REAL_ADD_DIFF_EQ`,
   `ALG_REAL_DIFF_DIFF_EQ2`, `ALG_REAL_DIFF_ADD_EQ` (**R2**).
5. Add the rat direct algebra members, in this exact order:
   `RAT_ADD_ASSOC`, `RAT_ADD_COMM`, `RAT_MUL_ASSOC`, `RAT_MUL_COMM`,
   `RAT_LSUB_EQ`, `RAT_RSUB_EQ`, `RAT_LSUB_LES`, `RAT_RSUB_LES`,
   `RAT_LSUB_LEQ`, and `RAT_RSUB_LEQ`.  Follow them with
   `ALG_RAT_ADD_LEFT_COMM`, `ALG_RAT_MUL_LEFT_COMM` (**R1**) and the
   `ALG_RAT_DIFF_DIFF_ADD`, `ALG_RAT_ADD_DIFF_EQ`,
   `ALG_RAT_DIFF_DIFF_EQ2`, `ALG_RAT_DIFF_ADD_EQ` (**R2**).  Every
   algebra member goes into both D69 collections.
6. Register direct real field members in the order `REAL_INV_1OVER`,
   `REAL_EQ_RDIV_EQ'`, `REAL_LT_RDIV_EQ`, `REAL_LT_LDIV_EQ`,
   `REAL_LE_RDIV_EQ`, `REAL_LE_LDIV_EQ`.  Then prove the four missing
   normal negative-denominator members (**R2**):
   `FIELD_REAL_NEG_LT_RDIV`, `FIELD_REAL_NEG_LE_RDIV`,
   `FIELD_REAL_NEG_RDIV_LT`, and `FIELD_REAL_NEG_RDIV_LE`, with the
   respective conclusions `a < b/c <=> b < a*c`,
   `a <= b/c <=> b <= a*c`, `b/c < a <=> a*c < b`, and
   `b/c <= a <=> a*c <= b`, all under `c < 0`.  These correspond to
   `Fields.thy:797,808,852,841`; the similarly named facts are only in
   the later `real_sigmaTheory`, so they are local here.
7. Register the exact direct rat field members in this order:
   `RAT_RDIV_EQ`, `RAT_RDIV_LES_POS`, `RAT_RDIV_LEQ_POS`,
   `RAT_RDIV_LES_NEG`, `RAT_RDIV_LEQ_NEG`.  Use `RAT_LDIV_EQ` to
   prove `FIELD_RAT_RDIV_EQ`, but do not also register it: its
   multiplication order differs from the pinned normal form.  For
   the same reason, use the four `RAT_LDIV_{LES,LEQ}_{POS,NEG}` facts
   only to prove and register `FIELD_RAT_POS_RDIV_LT`,
   `FIELD_RAT_POS_RDIV_LE`, `FIELD_RAT_NEG_RDIV_LT`, and
   `FIELD_RAT_NEG_RDIV_LE` (**R1**, multiplication commutativity).
   Their exact conclusions are, respectively, `b/c < a <=> b < a*c`,
   `b/c <= a <=> b <= a*c`, `b/c < a <=> a*c < b`, and
   `b/c <= a <=> a*c <= b`, under the corresponding sign assumption.
8. Prove the remaining exact local field members from section 8.
   `FIELD_REAL_RDIV_EQ`, `FIELD_RAT_INV_EQ_DIV`,
   `FIELD_RAT_RDIV_EQ`, and any wrapper differing from a direct fact
   only by equality symmetry or multiplication commutativity are
   **R1**.  For each carrier, the **R2** list is exactly
   `FIELD_*_NEG_RDIV_EQ`, `FIELD_*_EQ_NEG_RDIV`,
   `FIELD_*_ADD_RDIV`, `FIELD_*_RDIV_ADD`, `FIELD_*_DIFF_RDIV`,
   `FIELD_*_NEG_RDIV_ADD`, `FIELD_*_RDIV_DIFF`,
   `FIELD_*_NEG_RDIV_DIFF`, `FIELD_*_POS_LE_NEG_RDIV`,
   `FIELD_*_NEG_LE_NEG_RDIV`, `FIELD_*_POS_LT_NEG_RDIV`,
   `FIELD_*_NEG_LT_NEG_RDIV`, `FIELD_*_POS_NEG_RDIV_LT`,
   `FIELD_*_NEG_NEG_RDIV_LT`, `FIELD_*_POS_NEG_RDIV_LE`, and
   `FIELD_*_NEG_NEG_RDIV_LE`, where `*` is `REAL` then `RAT`.

Register a direct fact instead of proving its same-carrier wrapper when
the conclusions are alpha-equivalent.  Never register both: D69's
duplicate warning should remain empty.

### 10.4 `stringAutoSeedScript.sml`

Parents/libs: `string`; `clasetLib`, `clasimpLib`.  No local proof is
required.

1. Define `export_iff` and `sintro_spec`.
2. Export `ORD_11_AUTO`, `CHR_11_AUTO`, `EXPLODE_11_AUTO`,
   `IMPLODE_11_AUTO`, `STRLEN_EQ_0_AUTO`, and
   `STRCAT_EQ_EMPTY_AUTO` as `iff`.
3. Split `IMPLODE_EQ_EMPTYSTRING` into
   `IMPLODE_EQ_EMPTYSTRING_1_AUTO` and
   `IMPLODE_EQ_EMPTYSTRING_2_AUTO`; likewise split
   `EXPLODE_EQ_NIL` into `EXPLODE_EQ_NIL_1_AUTO` and
   `EXPLODE_EQ_NIL_2_AUTO`.  Use direct `CONJUNCT1`/`CONJUNCT2`;
   neither theorem has an outer object-logic `!`.
4. Export `string.FINITE_UNIV_char` and `string.WF_char_lt` with
   `sintro_spec`.

Do not rename/redeclare `IMPLODE_EXPLODE` or `EXPLODE_IMPLODE`; they
are already source simps.

### 10.5 `rich_listAutoSeedScript.sml`

Parents/libs: `rich_list`; `clasetLib`, `clasimpLib`.  The `forward`
attribute is owned by `clasetLib`; no `aesopLib` dependency is needed.
No local proof is required.

1. Define `export_iff`, `dest_spec`, `sintro_spec`, and the two forward
   specs (default and priority 10).
2. Export the iff block in the order `EVERY_REVERSE`, `MEM_REPLICATE`,
   `REPLICATE_NIL`, `LIST_REL_REVERSE_EQ`,
   `APPEND_EQ_APPEND_EQ`.
3. Export `rich_list.IS_PREFIX_REFL` and
   `rich_list.IS_SUFFIX_REFL` with `sintro_spec`.
4. Attach `forward` to `IS_PREFIX_ANTISYM`, `IS_PREFIX_TRANS`, and
   `IS_SUFFIX_TRANS`; use default priority for antisymmetry and
   `forward=10` for the two transitivity facts.
5. Export `EVERY_TAKE`, `EVERY_DROP`, `MEM_TAKE`, and
   `MEM_DROP_IMP` with `dest_spec` (`safe = false`).

Do not put prefix/suffix transitivity into the claset.

### 10.6 `sortingAutoSeedScript.sml`

Parents/libs: `sorting`; `clasetLib`, `clasimpLib`.  The `forward`
attribute is already supplied by `clasetLib`.  No local proof is
required.

1. Define `export_iff`, `sintro_spec`, `intro_spec`, `dest_spec`, and
   the two forward specs (default and priority 10).
2. Export `sorting.SORTED_NIL` and `sorting.SORTED_SING` with
   `sintro_spec`.
3. Export `SORTED_EQ_AUTO` and `SORTED_APPEND_AUTO` as `iff`;
   export `SORTED_TL` with unsafe `dest_spec`; export `SORTED_FILTER`
   and `QSORT_SORTED` with unsafe `intro_spec`.
4. Attach `forward` to `SORTED_ALL_DISTINCT`.
5. Export `sorting.PERM_REFL` with `sintro_spec`.
6. Export `PERM_CONS_IFF_AUTO`.  Split and export
   `PERM_NIL_1_AUTO`, `PERM_NIL_2_AUTO`,
   `PERM_SING_1_AUTO`, `PERM_SING_2_AUTO`,
   `PERM_APPEND_IFF_1_AUTO`, and `PERM_APPEND_IFF_2_AUTO` as described
   below.  Then
   attach `forward=10` to `PERM_TRANS`, and default-priority `forward`
   to `MEM_PERM`, `PERM_EVERY`,
   `ALL_DISTINCT_PERM`, and `SORTED_PERM_EQ`.
7. Export `QSORT_PERM` with unsafe `intro_spec`.  Do not export
   `PERM_SYM` at all.

### 10.7 Conjunction extraction rules

Apply these transformations exactly; otherwise `CONJUNCT1` fails on an
outer universal quantifier.  Avoid no-op `SPEC_ALL` calls on the other
theorems because they obscure which theorem actually has that shape.

- `sortingTheory.PERM_NIL` is the only inventoried conjunction which
  **requires `SPEC_ALL` before extraction**:

  ```sml
  val perm_nil = SPEC_ALL sortingTheory.PERM_NIL
  val left = GEN_ALL (CONJUNCT1 perm_nil)
  val right = GEN_ALL (CONJUNCT2 perm_nil)
  ```

- `sortingTheory.PERM_SING` has a top-level conjunction with free
  variables, not an outer `!`; use `CONJUNCT1`/`CONJUNCT2` directly
  (optionally `GEN_ALL` each result).
- `sortingTheory.PERM_APPEND_IFF` has a top-level conjunction whose two
  children already begin with `!`; use direct `CONJUNCT1`/`CONJUNCT2`.
- `stringTheory.IMPLODE_EQ_EMPTYSTRING` and
  `stringTheory.EXPLODE_EQ_NIL` have top-level conjunctions with free
  variables; use direct `CONJUNCT1`/`CONJUNCT2`.
- Do **not** extract the conjunctions occurring on the right side of an
  iff in `REAL_SUMSQ`, `SORTED_EQ`, `SORTED_APPEND`,
  `APPEND_EQ_APPEND_EQ`, or `FMAP_AUTO_FUNION_NONE`; those are not
  top-level theorem conjunctions and must stay intact for `[iff]`.
