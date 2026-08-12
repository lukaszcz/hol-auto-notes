# Phase 8 corpus source-mining inventory

Date: 2026-08-10
Pinned Isabelle mirror: f7e02b7e1f311d9c41ee075d22ff788b3e0de6db

This is a read-only mining artifact for PLAN_phase_8.md §§5.3–5.5.
It records outer lemma/theorem/corollary/proposition commands, not
nested have-by proof steps. A decl/method provenance such as 34/36
means declaration line 34 and closing method line 36 in the pinned
upstream path.

## Mechanical interpretation

The scan accepts an outer proof only when its first proof command is
by and the base method is one of the fixed §5.3 methods. using,
unfolding, theorem instantiation, and the marker-shaped simp, intro,
elim, dest, split, cong, and deletion modifiers stay attached to the
call. Calls using simp only: and sequential or composed methods are
listed but excluded under §5.4(1): the delivered marker surface cannot
reproduce a private base simpset or a second method call. proof, apply,
oops, and by with a method outside §5.3 never enter the corpus and do
not need shortfall entries.

analogue?= is a source-name and home-theory candidate, not a theorem
statement claim. Before constructing a corpus term, compare its HOL4
conclusion with the intended translation. If it is the analogue, use
that HOL4 statement verbatim. Every listed analogue is a conservative
excl candidate; retain it only when the mapped tactic actually obtains
the theorem from a seed or simplifier context. direct means a likely
type-for-type HOL4 quotation remains to be written. A listed
translation-gap is a §5.4(2) exclusion and must receive the dated
register entry shown here.

Duplicate detection below is deliberately one-sided: exact formal text
duplicates and known cross-logic collapses are conclusive exclusions.
After parsing the HOL4 terms, run aconv across the whole family and
exclude any additional collisions under §5.4(3).

## Scan accounting

| Upstream file | outer declarations | mapped single calls | modifier exclusions | other by | structured/apply/oops/unknown |
|---|---:|---:|---:|---:|---:|
| src/HOL/ex/Classical.thy | 145 | 130 | 0 | 13 | 2 |
| src/HOL/ex/Set_Theory.thy | 22 | 16 | 0 | 4 | 2 |
| src/HOL/ex/Arith_Examples.thy | 54 | 48 | 0 | 4 | 2 |
| src/HOL/ex/PresburgerEx.thy | 27 | 25 | 0 | 0 | 2 |
| src/HOL/Examples/Groebner_Examples.thy | 14 | 10 | 0 | 0 | 4 |
| src/HOL/Set.thy | 412 | 312 | 4 | 87 | 9 |
| src/HOL/List.thy | 1267 | 367 | 5 | 649 | 246 |
| src/HOL/Map.thy | 152 | 75 | 1 | 42 | 34 |
| src/HOL/Option.thy | 69 | 27 | 0 | 39 | 3 |
| src/HOL/Product_Type.thy | 183 | 107 | 2 | 61 | 13 |
| src/HOL/String.thy | 37 | 12 | 1 | 14 | 10 |

The 1,129 mapped single calls are the pre-translation candidates.
This inventory does not silently turn translation gaps, known
duplicates, or Classical/Pelletier overlaps into benchmark goals.
The present dispositions yield 1,010 provisional included commands:
946 direct/no-known-exclusion commands, 58 analogue-exclusion commands,
and six included D58 accepted-gap commands. Expanding the multi-result
commands listed below adds 42 goals, for 1,052 provisional corpus goals
before HOL4 aconv. The remaining catalog rows are 13 method-form
exclusions, 94 Pelletier overlaps, six exact-source
duplicates, one meta/object translated duplicate, and 18 translation
gaps. The 1,052 figure can only decrease after the required HOL4-term
aconv pass or if a tentative direct translation proves ill-formed.

## High-confidence family decisions

- Classical.thy: translate propositions and predicates directly to
  HOL4 bool terms and gate BLAST_TAC. Problems 1–46, 52, and 62 are
  already the 48-goal pelletier_corpus in
  src/auto/blast/selftest.sml; every occurrence is an overlap
  exclusion, including the repeated Model Elimination section.
- Set_Theory.thy: use pred_set operations, HOL4 int/num, and
  fixedPointTheory.lfp_fixedpoint for decomposition. Lines 172 and
  176 are the same source proposition; only the first survives.
- Arith_Examples.thy: all 48 calls have direct num/int translations
  and gate LINARITH_TAC. The line-145 object equality translates to
  the same HOL4 proposition as line 136's meta equality, so line 145
  is excluded. The named arithmetic candidates in the catalog
  require self-analogue exclusion if present in the active context.
- PresburgerEx.thy: use intLib.COOPER_TAC for the listed
  quantifier-alternating calls and intLib.ARITH_TAC otherwise.
  Lines 12/14 and 61/64 are exact duplicates; keep the first of each.
  There is intentionally no automatic Omega-to-Cooper fallback (D57).
- Groebner_Examples.thy: the numeric nat equality maps to
  Grobner.NUM_RING; concrete int goals map to intLib.INT_RING_TAC.
  Generic Isabelle idom goals are translation-gaps because HOL4's
  abstract rings use an explicit carrier record rather than a type
  class. Assumption/ideal goals remain dated D58 accepted-gap entries
  rather than being weakened into normalization identities.
- Library guides: use the existing analogue verbatim when the
  candidate's conclusion matches; otherwise construct the indicated
  direct translation. Map.thy is naturally representable type-for-type
  as functions returning option; finite-map theorem families are
  analogue leads, not permission to change the type. String.thy's
  selected calls other than card_UNIV_char use Isabelle's eight-bit
  Char, of_char/char_of, literal, integer/code, or Code.abort APIs and
  therefore remain explicit translation gaps unless a statement-equal
  HOL4 analogue is found. card_UNIV_char translates directly to HOL4's
  char type (with stringTheory.UNIV_IMAGE_CHR_count_256 as a proof lead).

## Required register entries known before execution

| ID | cause | date | note |
|---|---|---|---|
| groebner_L61 | translation-gap | 2026-08-10 | generic Isabelle idom type class |
| groebner_L72 | translation-gap | 2026-08-10 | generic Isabelle idom type class |
| groebner_L82 | translation-gap | 2026-08-10 | generic Isabelle idom type class |
| groebner_L39 | accepted-gap | 2026-08-10 | D58 assumption/ideal integration |
| groebner_L49 | accepted-gap | 2026-08-10 | D58 assumption/ideal integration |
| groebner_L55 | accepted-gap | 2026-08-10 | D58 nonlinear ideal reasoning |
| groebner_L58 | accepted-gap | 2026-08-10 | D58 nonlinear ideal reasoning |
| groebner_L106 | accepted-gap | 2026-08-10 | D58 assumption integration |
| groebner_L113 | accepted-gap | 2026-08-10 | D58 ideal-membership witness |
| string_L34,L60,L68,L83,L87,L131,L135,L344,L357,L728,L919 | translation-gap | 2026-08-10 | Isabelle-specific char/literal/code API |
| set_L461,L471,L972 | translation-gap | 2026-08-10 | Isabelle =simp=> has no object-term counterpart |
| product_L140 | translation-gap | 2026-08-10 | Isabelle unit-order instance has no HOL4 operation |

Do not pre-register execution failures. Apply §5.5 triage in order:
seed gap, rule misclassification, backend preprocessing task, documented
engine defect, then under-iteration (or a new owner ruling).

## Exhaustive mapped-call catalog

Legend: D/M name :: call => tactic ; translation ; disposition.
D/M is declaration/method provenance. Anonymous source commands
use anon_LD.

Multi-result commands are one catalog row because they share one outer
method call, but the harness must emit one corpus goal per result. The
following included commands therefore expand as shown; every result
inherits the row's method, tactic, translation, and exclusion:

| Upstream command | result goals |
|---|---:|
| Set.thy:1251 insert_disjoint | 2 |
| Set.thy:1256 disjoint_insert | 2 |
| Set.thy:1419 Un_Int_eq | 4 |
| Set.thy:1422 Int_Un_eq | 4 |
| Set.thy:1646 ball_simps | 10 |
| Set.thy:1659 bex_simps | 8 |
| Set.thy:1670 ex_image_cong_iff | 2 |
| Set.thy:1985 disjnt_empty1/disjnt_empty2 | 2 |
| Set.thy:2006 disjnt_Diff1/disjnt_Diff2 | 2 |
| List.thy:412 sorted_simps | 2 |
| List.thy:415 strict_sorted_simps | 2 |
| List.thy:4406 distinct_adj_* | 3 |
| List.thy:4439 distinct_adj_appendD1/D2 | 2 |
| List.thy:7300 Nil_lenlex_iff1/2 | 2 |
| List.thy:7775 in_measures | 2 |
| List.thy:8646 subset_code | 3 |
| Map.thy:325 map_comp_empty | 2 |
| Map.thy:330 map_comp_simps | 2 |
| Map.thy:622 map_add_dom_app_simps | 3 |
| Option.thy:361 equal_None_code_unfold | 2 |
| Product_Type.thy:1000 split_pairs/split_pairs2 | 2 |

Set.thy:1223 also has two results, but by blast+ is a composed/repeated
method form and the entire command is excluded under §5.4(1).

### src/HOL/ex/Classical.thy

~~~text
L17/18 anon_L17 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L22/23 anon_L22 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L25/26 anon_L25 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L42/43 anon_L42 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 1
L46/47 anon_L46 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 2
L50/51 anon_L50 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 3
L54/55 anon_L54 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 4
L58/59 anon_L58 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 5
L62/63 anon_L62 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 6
L66/67 anon_L66 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 7
L70/71 anon_L70 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 8
L74/75 anon_L74 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 9
L78/79 anon_L78 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 10
L82/83 anon_L82 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 11
L86/87 anon_L86 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 12
L90/91 anon_L90 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 13
L94/95 anon_L94 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 14
L98/99 anon_L98 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 15
L102/103 anon_L102 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 16
L106/107 anon_L106 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 17
L111/112 anon_L111 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L114/115 anon_L114 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L117/118 anon_L117 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L120/121 anon_L120 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L124/126 anon_L124 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L133/134 anon_L133 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L137/138 anon_L137 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L141/142 anon_L141 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L144/145 anon_L144 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L147/148 anon_L147 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L153/154 anon_L153 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 18
L157/158 anon_L157 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 19
L161/163 anon_L161 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 20
L166/167 anon_L166 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 21
L170/171 anon_L170 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 22
L174/175 anon_L174 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 23
L178/181 anon_L178 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 24
L184/189 anon_L184 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 25
L192/195 anon_L192 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 26
L198/203 anon_L198 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 27
L206/210 anon_L206 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 28
L213/216 anon_L213 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 29
L219/222 anon_L219 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 30
L225/229 anon_L225 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 31
L232/236 anon_L232 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 32
L239/241 anon_L239 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 33
L245/249 anon_L245 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 34
L252/253 anon_L252 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 35
L256/261 anon_L256 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 36
L264/269 anon_L264 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 37
L272/277 anon_L272 :: by blast (*beats fast!*) => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 38
L280/281 anon_L280 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 39
L284/286 anon_L284 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 40
L289/291 anon_L289 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 41
L294/295 anon_L294 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 42
L298/300 anon_L298 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 43
L303/307 anon_L303 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 44
L310/316 anon_L310 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 45
L322/323 anon_L322 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L333/334 anon_L333 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L337/339 anon_L337 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L342/344 anon_L342 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 52
L362/363 anon_L362 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L366/368 anon_L366 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L375/376 anon_L375 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L379/380 anon_L379 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L383/386 anon_L383 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 62
L404/410 anon_L404 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L412/415 anon_L412 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L437/438 anon_L437 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 1
L441/442 anon_L441 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 2
L445/446 anon_L445 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 3
L449/450 anon_L449 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 4
L453/454 anon_L453 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 5
L457/458 anon_L457 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 6
L461/462 anon_L461 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 7
L465/466 anon_L465 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 8
L469/470 anon_L469 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 9
L473/474 anon_L473 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 10
L477/478 anon_L477 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 11
L481/482 anon_L481 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 12
L485/486 anon_L485 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 13
L489/490 anon_L489 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 14
L493/494 anon_L493 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 15
L497/498 anon_L497 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 16
L501/502 anon_L501 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 17
L506/507 anon_L506 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L509/510 anon_L509 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L512/513 anon_L512 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L515/516 anon_L515 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L518/519 anon_L518 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L522/523 anon_L522 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L525/526 anon_L525 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L535/536 anon_L535 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 18
L539/540 anon_L539 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 19
L543/545 anon_L543 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 20
L548/549 anon_L548 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 21
L552/553 anon_L552 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 22
L556/557 anon_L556 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 23
L560/563 anon_L560 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 24
L566/571 anon_L566 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 25
L574/577 anon_L574 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 26
L580/585 anon_L580 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 27
L588/592 anon_L588 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 28
L596/599 anon_L596 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 29
L603/605 anon_L603 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 30
L608/612 anon_L608 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 31
L615/619 anon_L615 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 32
L622/624 anon_L622 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 33
L627/629 anon_L627 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 34
L632/633 anon_L632 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 35
L636/639 anon_L636 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 36
L642/647 anon_L642 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 37
L651/656 anon_L651 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 38
L659/660 anon_L659 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 39
L663/665 anon_L663 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 40
L668/670 anon_L668 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 41
L673/674 anon_L673 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 42
L677/679 anon_L677 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 43
L682/685 anon_L682 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 44
L688/694 anon_L688 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 45
L697/702 anon_L697 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 46
L746/747 anon_L746 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE exact source duplicate of L333
L771/773 anon_L771 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE exact source duplicate of L366
L776/777 anon_L776 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L780/781 anon_L780 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L784/785 anon_L784 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE exact source duplicate of L379
L788/791 anon_L788 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; EXCLUDE overlap: blast Pelletier 62
L803/804 anon_L803 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
L818/819 anon_L818 :: by blast => BLAST_TAC ; direct HOL4 bool/FOL quotation ; include; excl=none known
~~~

### src/HOL/ex/Set_Theory.thy

~~~text
L18/20 anon_L18 :: by blast => BLAST_TAC ; direct pred_set/int/num translation ; include; excl=none known
L22/24 anon_L22 :: by blast => BLAST_TAC ; direct pred_set/int/num translation ; include; excl=none known
L36/38 anon_L36 :: by blast => BLAST_TAC ; analogue?=pred_set.BIGUNION_IMAGE ; excl=pred_set.BIGUNION_IMAGE if seeded/in layer ss
L40/42 anon_L40 :: by blast => BLAST_TAC ; analogue?=pred_set.BIGINTER_IMAGE ; excl=pred_set.BIGINTER_IMAGE if seeded/in layer ss
L44/46 singleton_example_1 :: by blast => BLAST_TAC ; direct pred_set/int/num translation ; include; excl=none known
L48/51 singleton_example_2 :: by blast => BLAST_TAC ; direct pred_set/int/num translation ; include; excl=none known
L79/82 decomposition :: by blast => BLAST_TAC ; analogue?=fixedPoint.lfp_fixedpoint ; excl=fixedPoint.lfp_fixedpoint if seeded/in layer ss
L156/158 anon_L156 :: by force => FORCE_TAC ; direct pred_set/int/num translation ; include; excl=none known
L160/162 anon_L160 :: by force => FORCE_TAC ; direct pred_set/int/num translation ; include; excl=none known
L164/166 anon_L164 :: by force => FORCE_TAC ; direct pred_set/int/num translation ; include; excl=none known
L168/170 anon_L168 :: by auto => AUTO_TAC ; direct pred_set/int/num translation ; include; excl=none known
L172/174 anon_L172 :: by force => FORCE_TAC ; direct pred_set/int/num translation ; include; excl=none known
L176/178 anon_L176 :: by force => FORCE_TAC ; direct pred_set/int/num translation ; EXCLUDE exact source duplicate of L172
L180/182 anon_L180 :: by force => FORCE_TAC ; direct pred_set/int/num translation ; include; excl=none known
L184/187 anon_L184 :: by force => FORCE_TAC ; direct pred_set/int/num translation ; include; excl=none known
L199/203 anon_L199 :: by auto => AUTO_TAC ; direct pred_set/int/num translation ; include; excl=none known
~~~

### src/HOL/ex/Arith_Examples.thy

~~~text
L35/36 anon_L35 :: by linarith => LINARITH_TAC ; analogue?=arithmetic.MAX_LE ; excl=arithmetic.MAX_LE if seeded/in layer ss
L38/39 anon_L38 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L41/42 anon_L41 :: by linarith => LINARITH_TAC ; analogue?=arithmetic.MIN_LE ; excl=arithmetic.MIN_LE if seeded/in layer ss
L44/45 anon_L44 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L47/48 anon_L47 :: by linarith => LINARITH_TAC ; analogue?=arithmetic.MIN_MAX_LE ; excl=arithmetic.MIN_MAX_LE if seeded/in layer ss
L50/51 anon_L50 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L53/54 anon_L53 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L56/57 anon_L56 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L59/60 anon_L59 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L62/63 anon_L62 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L65/66 anon_L65 :: by linarith => LINARITH_TAC ; analogue?=integer.INT_ABS_POS ; excl=integer.INT_ABS_POS if seeded/in layer ss
L68/69 anon_L68 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L71/72 anon_L71 :: by linarith => LINARITH_TAC ; analogue?=integer.INT_ABS_ABS ; excl=integer.INT_ABS_ABS if seeded/in layer ss
L76/77 anon_L76 :: by linarith => LINARITH_TAC ; analogue?=arithmetic.SUB_EQ_0 ; excl=arithmetic.SUB_EQ_0 if seeded/in layer ss
L79/80 anon_L79 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L82/83 anon_L82 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L85/86 anon_L85 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L88/89 anon_L88 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L91/92 anon_L91 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L94/95 anon_L94 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L97/98 anon_L97 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L111/112 anon_L111 :: by linarith => LINARITH_TAC ; analogue?=arithmetic.DIVISION/MOD bounds ; excl=arithmetic.DIVISION/MOD bounds if seeded/in layer ss
L124/125 anon_L124 :: by linarith => LINARITH_TAC ; analogue?=integer.INT_LESS_MOD ; excl=integer.INT_LESS_MOD if seeded/in layer ss
L127/128 anon_L127 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L130/131 anon_L130 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L136/137 anon_L136 :: by linarith => LINARITH_TAC ; analogue?=arithmetic.LT_SUC_LE ; excl=arithmetic.LT_SUC_LE if seeded/in layer ss
L139/140 anon_L139 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L145/146 anon_L145 :: by linarith => LINARITH_TAC ; analogue?=arithmetic.LT_SUC_LE ; EXCLUDE translated duplicate of L136 (meta/object equality)
L148/149 anon_L148 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L151/152 anon_L151 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L157/158 anon_L157 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L160/161 anon_L160 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L163/164 anon_L163 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L166/167 anon_L166 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L169/170 anon_L169 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L172/173 anon_L172 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L175/176 anon_L175 :: by linarith => LINARITH_TAC ; analogue?=arithmetic.NOT_ZERO_LT_ZERO ; excl=arithmetic.NOT_ZERO_LT_ZERO if seeded/in layer ss
L178/179 anon_L178 :: by linarith => LINARITH_TAC ; analogue?=arithmetic.LESS_OR_EQ ; excl=arithmetic.LESS_OR_EQ if seeded/in layer ss
L181/182 anon_L181 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L184/185 anon_L184 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L187/188 anon_L187 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L190/191 anon_L190 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L215/216 anon_L215 :: by linarith => LINARITH_TAC ; analogue?=arithmetic.LESS_0 ; excl=arithmetic.LESS_0 if seeded/in layer ss
L218/219 anon_L218 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L221/222 anon_L221 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L224/225 anon_L224 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L229/231 anon_L229 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
L235/237 anon_L235 :: by linarith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
~~~

### src/HOL/ex/PresburgerEx.thy

~~~text
L11/11 anon_L11 :: by presburger => intLib.COOPER_TAC ; direct num/int translation ; include; excl=none known
L12/13 anon_L12 :: by presburger => intLib.ARITH_TAC ; direct num/int translation ; include; excl=none known
L14/15 anon_L14 :: by presburger => intLib.ARITH_TAC ; direct num/int translation ; EXCLUDE exact source duplicate of L12
L17/18 anon_L17 :: by presburger => intLib.ARITH_TAC ; direct num/int translation ; include; excl=none known
L20/22 anon_L20 :: by presburger => intLib.COOPER_TAC ; direct num/int translation ; include; excl=none known
L24/26 anon_L24 :: by presburger => intLib.COOPER_TAC ; direct num/int translation ; include; excl=none known
L28/29 anon_L28 :: by presburger => intLib.COOPER_TAC ; direct num/int translation ; include; excl=none known
L32/33 anon_L32 :: by presburger => intLib.COOPER_TAC ; direct num/int translation ; include; excl=none known
L35/36 anon_L35 :: by presburger => intLib.ARITH_TAC ; direct num/int translation ; include; excl=none known
L38/39 anon_L38 :: by presburger => intLib.ARITH_TAC ; direct num/int translation ; include; excl=none known
L41/42 anon_L41 :: by presburger => intLib.ARITH_TAC ; direct num/int translation ; include; excl=none known
L44/45 anon_L44 :: by presburger => intLib.ARITH_TAC ; direct num/int translation ; include; excl=none known
L47/48 anon_L47 :: by presburger => intLib.ARITH_TAC ; direct num/int translation ; include; excl=none known
L54/55 anon_L54 :: by presburger => intLib.ARITH_TAC ; direct num/int translation ; include; excl=none known
L61/62 anon_L61 :: by presburger => intLib.COOPER_TAC ; direct num/int translation ; include; excl=none known
L64/65 anon_L64 :: by presburger => intLib.COOPER_TAC ; direct num/int translation ; EXCLUDE exact source duplicate of L61
L67/68 anon_L67 :: by presburger => intLib.COOPER_TAC ; direct num/int translation ; include; excl=none known
L70/71 anon_L70 :: by presburger => intLib.ARITH_TAC ; direct num/int translation ; include; excl=none known
L73/77 anon_L73 :: by presburger => intLib.COOPER_TAC ; direct num/int translation ; include; excl=none known
L79/80 anon_L79 :: by presburger => intLib.COOPER_TAC ; direct num/int translation ; include; excl=none known
L82/83 anon_L82 :: by presburger => intLib.COOPER_TAC ; direct num/int translation ; include; excl=none known
L85/86 anon_L85 :: by presburger => intLib.COOPER_TAC ; direct num/int translation ; include; excl=none known
L88/89 anon_L88 :: by presburger => intLib.COOPER_TAC ; direct num/int translation ; include; excl=none known
L91/92 anon_L91 :: by presburger => intLib.ARITH_TAC ; direct num/int translation ; include; excl=none known
L102/106 anon_L102 :: by arith => LINARITH_TAC ; direct num/int translation ; include; excl=none known
~~~

### src/HOL/Examples/Groebner_Examples.thy

~~~text
L39/40 anon_L39 :: by algebra => intLib.INT_RING_TAC ; direct int translation ; REGISTER accepted-gap D58: assumption-list integration/ideal consequence
L42/43 anon_L42 :: by algebra => Grobner.NUM_RING ; direct num translation ; include; excl=none known
L49/53 anon_L49 :: by algebra => intLib.INT_RING_TAC ; direct int translation ; REGISTER accepted-gap D58: assumption-list integration/ideal consequence
L55/56 anon_L55 :: by algebra => intLib.INT_RING_TAC ; direct int translation ; REGISTER accepted-gap D58: nonlinear factor/ideal reasoning, not ring normalization
L58/59 anon_L58 :: by algebra => intLib.INT_RING_TAC ; direct int translation ; REGISTER accepted-gap D58: nonlinear factor/ideal reasoning, not ring normalization
L61/64 anon_L61 :: by algebra => intLib.INT_RING_TAC ; translation-gap: Isabelle idom type class has no type-for-type HOL4 carrier ; REGISTER translation-gap (2026-08-10)
L72/80 anon_L72 :: by (algebra add: sq_def) => intLib.INT_RING_TAC ; translation-gap: Isabelle idom type class has no type-for-type HOL4 carrier ; REGISTER translation-gap (2026-08-10)
L82/95 anon_L82 :: by (algebra add: sq_def) => intLib.INT_RING_TAC ; translation-gap: Isabelle idom type class has no type-for-type HOL4 carrier ; REGISTER translation-gap (2026-08-10)
L106/111 collinear_inv_rotation :: by (algebra add: collinear_def split_def fst_conv snd_conv) => intLib.INT_RING_TAC ; direct int translation ; REGISTER accepted-gap D58: assumption-list integration
L113/114 anon_L113 :: by algebra => intLib.INT_RING_TAC ; direct int translation ; REGISTER accepted-gap D58: ideal-membership witness
~~~

### src/HOL/Set.thy

~~~text
L70/71 CollectI :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L73/74 CollectD :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L76/77 Collect_cong :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L105/106 set_eq_iff :: by (auto intro:set_eqI) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L108/111 Collect_eqI :: by (auto intro: set_eqI) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L378/379 ballI :: by (simp add: Ball_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L383/384 bspec :: by (simp add: Ball_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L404/405 ballE :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L407/409 bexI :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L411/413 rev_bexI :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L415/416 bexCI :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L418/419 bexE :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L421/423 ball_triv :: by (simp add: Ball_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L425/427 bex_triv :: by (simp add: Bex_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L429/430 bex_triv_one_point1 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L432/433 bex_triv_one_point2 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L435/436 bex_one_point1 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L438/439 bex_one_point2 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L441/442 ball_one_point1 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L444/445 ball_one_point2 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L447/448 ball_conj_distrib :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L450/451 bex_disj_distrib :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L456/459 ball_cong :: by (simp add: Ball_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L461/464 ball_cong_simp :: by (simp add: simp_implies_def Ball_def) => layer-simp ; translation-gap: Isabelle simplifier/meta-logic connective has no HOL4 object-term translation ; REGISTER translation-gap (2026-08-10)
L466/469 bex_cong :: by (simp add: Bex_def cong: conj_cong) => layer-simp ; direct pred_set translation ; include; excl=none known
L471/474 bex_cong_simp :: by (simp add: simp_implies_def Bex_def cong: conj_cong) => layer-simp ; translation-gap: Isabelle simplifier/meta-logic connective has no HOL4 object-term translation ; REGISTER translation-gap (2026-08-10)
L476/477 bex1_def :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L484/485 subsetI :: by (simp add: less_eq_set_def le_fun_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L493/494 subsetD :: by (simp add: less_eq_set_def le_fun_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L501/503 subsetCE :: by (auto simp add: less_eq_set_def le_fun_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L505/506 subset_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L508/509 contra_subsetD :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L520/521 eq_mem_trans :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L535/536 equalityD1 :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L538/539 equalityD2 :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L548/549 equalityE :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L551/552 equalityCE :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L554/555 eqset_imp_iff :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L557/558 eqelem_imp_iff :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L563/564 empty_def :: by (simp add: bot_set_def bot_fun_def) => layer-simp ; analogue?=fixedPoint.empty_def,pred_set.EMPTY_DEF ; excl=fixedPoint.empty_def,pred_set.EMPTY_DEF if seeded/in layer ss
L566/567 empty_iff :: by (simp add: empty_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L569/570 emptyE :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L572/574 empty_subsetI :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L576/577 equals0I :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L579/581 equals0D :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L583/584 ball_empty :: by (simp add: Ball_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L586/587 bex_empty :: by (simp add: Bex_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L595/596 UNIV_def :: by (simp add: top_set_def top_fun_def) => layer-simp ; analogue?=pred_set.UNIV_DEF ; excl=pred_set.UNIV_DEF if seeded/in layer ss
L598/599 UNIV_I :: by (simp add: UNIV_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L603/604 UNIV_witness :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L615/616 ball_UNIV :: by (simp add: Ball_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L618/619 bex_UNIV :: by (simp add: Bex_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L621/622 UNIV_eq_I :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L624/625 UNIV_not_empty :: by (blast elim: equalityE) => BLAST_TAC ; analogue?=pred_set.UNIV_NOT_EMPTY ; excl=pred_set.UNIV_NOT_EMPTY if seeded/in layer ss
L627/628 empty_not_UNIV :: by blast => BLAST_TAC ; analogue?=pred_set.EMPTY_NOT_UNIV ; excl=pred_set.EMPTY_NOT_UNIV if seeded/in layer ss
L636/637 Pow_iff :: by (simp add: Pow_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L639/640 PowI :: by (simp add: Pow_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L642/643 PowD :: by (simp add: Pow_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L645/646 Pow_bottom :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L648/649 Pow_top :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L651/652 Pow_not_empty :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L657/658 Compl_iff :: by (simp add: fun_Compl_def uminus_set_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L660/661 ComplI :: by (simp add: fun_Compl_def uminus_set_def) blast => layer-simp ; direct pred_set translation ; EXCLUDE §5.4(1): sequential/composed method
L670/671 ComplD :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L675/676 Compl_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L687/688 Int_def :: by (simp add: inf_set_def inf_fun_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L690/691 Int_iff :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L693/694 IntI :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L696/697 IntD1 :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L699/700 IntD2 :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L702/703 IntE :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L714/715 Un_def :: by (simp add: sup_set_def sup_fun_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L717/718 Un_iff :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L720/721 UnI1 :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L723/724 UnI2 :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L727/728 UnCI :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L730/731 UnE :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L733/734 insert_def :: by (simp add: insert_compr Un_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L743/744 Diff_iff :: by (simp add: minus_set_def fun_diff_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L746/747 DiffI :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L749/750 DiffD1 :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L752/753 DiffD2 :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L755/756 DiffE :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L758/759 set_diff_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L761/762 Compl_eq_Diff_UNIV :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L769/770 insert_iff :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L772/773 insertI1 :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L775/776 insertI2 :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L778/779 insertE :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L781/783 insertCI :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L785/786 subset_insert_iff :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L796/797 insert_ident :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L821/822 insert_UNIV :: by auto => AUTO_TAC ; analogue?=pred_set.INSERT_UNIV ; excl=pred_set.INSERT_UNIV if seeded/in layer ss
L831/832 singletonD :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L836/837 singleton_iff :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L839/840 singleton_inject :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L842/843 singleton_insert_inj_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L845/846 singleton_insert_inj_eq' :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L851/852 subset_singleton_iff :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L854/855 subset_singleton_iff_Uniq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L857/858 singleton_conv :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L860/861 singleton_conv2 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L863/864 Diff_single_insert :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L866/867 subset_Diff_insert :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L869/870 doubleton_eq_iff :: by (blast elim: equalityE) => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L872/873 Un_singleton_iff :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L875/876 singleton_Un_iff :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L886/887 image_eqI :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L896/899 imageE :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L901/902 Compr_image_eq :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L904/905 image_Un :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L907/908 image_iff :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L910/913 image_subsetI :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L915/917 image_subset_iff :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L928/929 subset_image_iff :: by (blast elim: subset_imageE) => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L931/932 image_ident :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L934/935 image_empty :: by blast => BLAST_TAC ; analogue?=pred_set.IMAGE_EMPTY ; excl=pred_set.IMAGE_EMPTY if seeded/in layer ss
L937/938 image_insert :: by blast => BLAST_TAC ; analogue?=pred_set.IMAGE_INSERT ; excl=pred_set.IMAGE_INSERT if seeded/in layer ss
L940/941 image_constant :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L943/944 image_constant_conv :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L946/947 image_image :: by blast => BLAST_TAC ; analogue?=pred_set.IMAGE_IMAGE ; excl=pred_set.IMAGE_IMAGE if seeded/in layer ss
L949/950 insert_image :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L952/953 image_is_empty :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L955/956 empty_is_image :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L958/962 image_Collect :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L964/966 if_image_distrib :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L968/970 image_cong :: by (simp add: image_def) => layer-simp ; analogue?=pred_set.IMAGE_CONG ; excl=pred_set.IMAGE_CONG if seeded/in layer ss
L972/974 image_cong_simp :: by (simp add: simp_implies_def) => layer-simp ; translation-gap: Isabelle simplifier/meta-logic connective has no HOL4 object-term translation ; REGISTER translation-gap (2026-08-10)
L976/977 image_Int_subset :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L979/980 image_diff_subset :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L982/983 Setcompr_eq_image :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L985/986 setcompr_eq_image :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L988/989 ball_imageD :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L991/992 bex_imageD :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L994/995 image_add_0 :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1013/1014 range_eqI :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L1016/1017 rangeI :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L1022/1023 range_subsetD :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1025/1026 full_SetCompr_eq :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1028/1029 range_composition :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1031/1032 range_constant :: by (simp add: image_constant) => layer-simp ; direct pred_set translation ; include; excl=none known
L1034/1035 range_eq_singletonD :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1042/1043 Collect_conv_if :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1045/1046 Collect_conv_if2 :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1085/1086 psubsetI :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1088/1089 psubsetE :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1091/1093 psubset_insert_iff :: by (auto simp add: less_le subset_insert_iff) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1095/1096 psubset_eq :: by (simp only: less_le) => layer-simp ; direct pred_set translation ; EXCLUDE §5.4(1): only/no base-simpset marker
L1098/1099 psubset_imp_subset :: by (simp add: psubset_eq) => layer-simp ; direct pred_set translation ; include; excl=none known
L1101/1102 psubset_trans :: by (auto dest: subset_antisym) => AUTO_TAC ; analogue?=pred_set.PSUBSET_TRANS ; excl=pred_set.PSUBSET_TRANS if seeded/in layer ss
L1104/1105 psubsetD :: by (auto dest: subsetD) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1107/1108 psubset_subset_trans :: by (auto simp add: psubset_eq) => AUTO_TAC ; analogue?=pred_set.PSUBSET_SUBSET_TRANS ; excl=pred_set.PSUBSET_SUBSET_TRANS if seeded/in layer ss
L1110/1111 subset_psubset_trans :: by (auto simp add: psubset_eq) => AUTO_TAC ; analogue?=pred_set.SUBSET_PSUBSET_TRANS ; excl=pred_set.SUBSET_PSUBSET_TRANS if seeded/in layer ss
L1113/1114 psubset_imp_ex_mem :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1116/1117 atomize_ball :: by (simp only: Ball_def atomize_all atomize_imp) => layer-simp ; translation-gap: Isabelle simplifier/meta-logic connective has no HOL4 object-term translation ; EXCLUDE §5.4(1): only/no base-simpset marker
L1122/1123 image_Pow_mono :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1125/1126 image_Pow_surj :: by (blast elim: subset_imageE) => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1136/1137 subset_insertI2 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1139/1140 subset_insert :: by blast => BLAST_TAC ; analogue?=pred_set.SUBSET_INSERT ; excl=pred_set.SUBSET_INSERT if seeded/in layer ss
L1169/1170 Diff_subset :: by blast => BLAST_TAC ; analogue?=pred_set.DIFF_SUBSET ; excl=pred_set.DIFF_SUBSET if seeded/in layer ss
L1172/1173 Diff_subset_conv :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1180/1182 Collect_const :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1190/1190 Collect_subset :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1192/1193 Collect_empty_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1195/1196 empty_Collect_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1198/1199 Collect_neg_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1201/1202 Collect_disj_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1204/1205 Collect_imp_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1207/1208 Collect_conj_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1210/1211 Collect_conj_eq2 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1213/1214 Collect_mono_iff :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1219/1221 insert_is_Un :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1223/1225 insert_not_empty+empty_not_insert :: by blast+ => BLAST_TAC ; direct pred_set translation ; EXCLUDE §5.4(1): repeated/composed method
L1227/1230 insert_absorb :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1232/1233 insert_absorb2 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1235/1236 insert_commute :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1238/1239 insert_subset :: by blast => BLAST_TAC ; analogue?=pred_set.INSERT_SUBSET ; excl=pred_set.INSERT_SUBSET if seeded/in layer ss
L1245/1246 insert_Collect :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1248/1249 insert_inter_insert :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1251/1254 insert_disjoint :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1256/1259 disjoint_insert :: by auto => AUTO_TAC ; analogue?=pred_set.DISJOINT_INSERT,pred_set.disjoint_insert ; excl=pred_set.DISJOINT_INSERT,pred_set.disjoint_insert if seeded/in layer ss
L1294/1295 disjoint_eq_subset_Compl :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1297/1298 disjoint_iff :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1300/1301 disjoint_iff_not_equal :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1321/1322 Int_Collect :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1363/1364 Un_insert_left :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1366/1367 Un_insert_right :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1369/1370 Int_insert_left :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1372/1373 Int_insert_left_if0 :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1375/1376 Int_insert_left_if1 :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1378/1379 Int_insert_right :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1381/1382 Int_insert_right_if0 :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1384/1385 Int_insert_right_if1 :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1393/1394 Un_Int_crazy :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1405/1406 Un_Diff_Int :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1408/1409 Diff_Int2 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1419/1420 Un_Int_eq :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1422/1423 Int_Un_eq :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1448/1449 subset_Compl_self_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1451/1453 Un_Int_assoc_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1468/1469 Compl_insert :: by blast => BLAST_TAC ; analogue?=pred_set.compl_insert ; excl=pred_set.compl_insert if seeded/in layer ss
L1477/1478 ball_Un :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1480/1481 bex_Un :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1492/1493 Diff_cancel :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1495/1497 Diff_idemp :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1499/1500 Diff_triv :: by (blast elim: equalityE) => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1502/1503 empty_Diff :: by blast => BLAST_TAC ; analogue?=pred_set.EMPTY_DIFF ; excl=pred_set.EMPTY_DIFF if seeded/in layer ss
L1505/1506 Diff_empty :: by blast => BLAST_TAC ; analogue?=pred_set.DIFF_EMPTY ; excl=pred_set.DIFF_EMPTY if seeded/in layer ss
L1508/1509 Diff_UNIV :: by blast => BLAST_TAC ; analogue?=pred_set.DIFF_UNIV ; excl=pred_set.DIFF_UNIV if seeded/in layer ss
L1511/1512 Diff_insert0 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1514/1516 Diff_insert :: by blast => BLAST_TAC ; analogue?=pred_set.DIFF_INSERT ; excl=pred_set.DIFF_INSERT if seeded/in layer ss
L1518/1520 Diff_insert2 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1522/1523 insert_Diff_if :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1525/1526 insert_Diff1 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1528/1529 insert_Diff_single :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1531/1532 insert_Diff :: by blast => BLAST_TAC ; analogue?=pred_set.INSERT_DIFF ; excl=pred_set.INSERT_DIFF if seeded/in layer ss
L1534/1535 Diff_insert_absorb :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1537/1538 Diff_disjoint :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1540/1541 Diff_partition :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1543/1544 double_diff :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1546/1547 Un_Diff_cancel :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1549/1550 Un_Diff_cancel2 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1552/1553 Diff_Un :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1555/1556 Diff_Int :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1558/1559 Diff_Diff_Int :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1561/1562 Un_Diff :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1564/1565 Int_Diff :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1567/1568 Diff_Int_distrib :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1570/1571 Diff_Int_distrib2 :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1573/1574 Diff_Compl :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1576/1577 Compl_Diff_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1579/1580 subset_Compl_singleton :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1587/1588 all_bool_eq :: by (auto intro: bool_induct) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1593/1594 ex_bool_eq :: by (auto intro: bool_contrapos) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1596/1597 UNIV_bool :: by (auto intro: bool_induct) => AUTO_TAC ; analogue?=pred_set.UNIV_BOOL ; excl=pred_set.UNIV_BOOL if seeded/in layer ss
L1601/1602 Pow_empty :: by (auto simp add: Pow_def) => AUTO_TAC ; analogue?=pred_set.POW_EMPTY ; excl=pred_set.POW_EMPTY if seeded/in layer ss
L1604/1605 Pow_singleton_iff :: by blast (* somewhat slow *) => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1607/1608 Pow_insert :: by (blast intro: image_eqI [where ?x = "u - {a}" for u]) => BLAST_TAC ; analogue?=pred_set.POW_INSERT ; excl=pred_set.POW_INSERT if seeded/in layer ss
L1610/1611 Pow_Compl :: by (blast intro: exI [where ?x = "- u" for u]) => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1613/1614 Pow_UNIV :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1616/1617 Un_Pow_subset :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1619/1620 Pow_Int_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1625/1626 Int_Diff_disjoint :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1628/1629 Int_Diff_Un :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1631/1632 set_eq_subset :: by blast => BLAST_TAC ; analogue?=pred_set.SET_EQ_SUBSET ; excl=pred_set.SET_EQ_SUBSET if seeded/in layer ss
L1634/1635 subset_iff :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1637/1638 subset_iff_psubset_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1640/1641 all_not_in_conv :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1643/1644 ex_in_conv :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1646/1657 ball_simps :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1659/1668 bex_simps :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1670/1672 ex_image_cong_iff :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1676/1677 image_mono :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1679/1680 Pow_mono :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1682/1683 insert_mono :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1691/1692 Diff_mono :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1722/1723 Collect_mono :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1725/1726 Int_Collect_mono :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1740/1741 vimage_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1743/1744 vimage_singleton_eq :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L1746/1747 vimageI :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1752/1753 vimageE :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1758/1759 vimage_empty :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1761/1762 vimage_Compl :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1764/1765 vimage_Un :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1770/1771 vimage_Collect_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1773/1774 vimage_Collect :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1776/1778 vimage_insert :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1780/1781 vimage_Diff :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1783/1784 vimage_UNIV :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1786/1788 vimage_mono :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1790/1791 vimage_image_eq :: by (blast intro: sym) => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1793/1794 image_vimage_subset :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1796/1797 image_vimage_eq :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1799/1800 image_subset_iff_subset_vimage :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1802/1803 subset_vimage_iff :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1805/1806 vimage_const :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1808/1811 vimage_if :: by (auto simp add: vimage_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1813/1814 vimage_inter_cong :: by auto => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1816/1817 vimage_ident :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1825/1826 is_singletonI :: by simp => layer-simp ; direct pred_set translation ; include; excl=none known
L1828/1829 is_singletonI' :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1831/1832 is_singletonE :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1834/1836 is_singleton_iff_ex1 :: by (auto simp add: is_singleton_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1844/1845 the_elem_eq :: by (simp add: the_elem_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L1847/1848 is_singleton_the_elem :: by (auto simp: is_singleton_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1870/1872 bind_bind :: by (auto simp: bind_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1874/1875 empty_bind :: by (simp add: bind_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L1877/1878 nonempty_bind_const :: by (auto simp: bind_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1880/1881 bind_const :: by (auto simp: bind_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1883/1884 bind_singleton_conv_image :: by (auto simp: bind_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1931/1932 pairwise_alt :: by (auto simp add: pairwise_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1934/1935 pairwise_trivial :: by (auto simp: pairwise_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1937/1939 pairwiseI :: by (simp add: pairwise_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L1946/1947 pairwise_empty :: by (simp add: pairwise_def) => layer-simp ; analogue?=pred_set.pairwise_EMPTY ; excl=pred_set.pairwise_EMPTY if seeded/in layer ss
L1949/1950 pairwise_singleton :: by (simp add: pairwise_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L1952/1954 pairwise_insert :: by (force simp: pairwise_def) => FORCE_TAC ; direct pred_set translation ; include; excl=none known
L1956/1957 pairwise_subset :: by (force simp: pairwise_def) => FORCE_TAC ; analogue?=pred_set.pairwise_SUBSET ; excl=pred_set.pairwise_SUBSET if seeded/in layer ss
L1959/1960 pairwise_mono :: by (fastforce simp: pairwise_def) => FASTFORCE_TAC ; direct pred_set translation ; include; excl=none known
L1962/1965 pairwise_imageI :: by (auto intro: pairwiseI) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1967/1968 pairwise_image :: by (force simp: pairwise_def) => FORCE_TAC ; direct pred_set translation ; include; excl=none known
L1973/1974 disjnt_self_iff_empty :: by (auto simp: disjnt_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1976/1977 disjnt_commute :: by (auto simp: disjnt_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1979/1980 disjnt_iff :: by (force simp: disjnt_def) => FORCE_TAC ; direct pred_set translation ; include; excl=none known
L1982/1983 disjnt_sym :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
L1985/1986 disjnt_empty1+disjnt_empty2 :: by (auto simp: disjnt_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1988/1989 disjnt_insert1 :: by (simp add: disjnt_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L1991/1992 disjnt_insert2 :: by (simp add: disjnt_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L1994/1995 disjnt_subset1 :: by (auto simp: disjnt_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L1997/1998 disjnt_subset2 :: by (auto simp: disjnt_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L2000/2001 disjnt_Un1 :: by (auto simp: disjnt_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L2003/2004 disjnt_Un2 :: by (auto simp: disjnt_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L2006/2007 disjnt_Diff1+disjnt_Diff2 :: by (auto simp: disjnt_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L2012/2013 pairwise_disjnt_iff :: by (auto simp: Uniq_def disjnt_iff pairwise_def) => AUTO_TAC ; direct pred_set translation ; include; excl=none known
L2015/2017 disjnt_insert :: by (simp add: disjnt_def) => layer-simp ; direct pred_set translation ; include; excl=none known
L2019/2020 Int_emptyI :: by blast => BLAST_TAC ; direct pred_set translation ; include; excl=none known
~~~

### src/HOL/List.thy

~~~text
L412/413 sorted_simps :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L415/416 strict_sorted_simps :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L441/442 strict_sorted_imp_sorted :: by (auto simp: strict_sorted_iff) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L849/850 inj_split_Cons :: by (auto intro!: inj_onI) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L852/853 inj_on_Cons1 :: by(simp add: inj_on_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L880/881 length_pos_if_in_set :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L981/982 same_append_eq :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L984/985 append1_eq_conv :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L987/988 append_same_eq :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L990/991 append_self_conv2 :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1001/1002 hd_append2 :: by (simp add: hd_append split: list.split) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L1004/1005 tl_append :: by (simp split: list.split) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L1007/1008 tl_append2 :: by (simp add: tl_append split: list.split) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L1010/1011 tl_append_if :: by (simp) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L1030/1031 eq_Nil_appendI :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L1033/1034 Cons_eq_appendI :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1036/1037 append_eq_appendI :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1119/1121 map_cong :: by simp => layer-simp ; analogue?=list.MAP_CONG ; excl=list.MAP_CONG if seeded/in layer ss
L1193/1195 inj_on_map_eq_map :: by(blast dest:map_inj_on) => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1201/1202 inj_map_eq_map :: by(blast dest:map_injective) => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1210/1211 inj_map :: by (blast dest: inj_mapD intro: inj_mapI) => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1213/1214 inj_on_mapI :: by (blast intro:inj_onI dest:inj_onD map_inj_on) => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1255/1256 rev_involution :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1258/1259 rev_swap :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1287/1288 rev_eq_Cons_iff :: by (simp add: rev_swap) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L1292/1293 inj_on_rev :: by(simp add:inj_on_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L1356/1357 set_subset_Cons :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1359/1360 set_ConsD :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1367/1370 append_eq_append_conv_if_disj :: by (auto simp: all_conj_distrib disjoint_iff append_eq_append_conv2) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1384/1386 atMost_upto :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1388/1390 atLeast_upt :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1392/1394 greaterThanLessThan_upt :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1396/1398 atLeastLessThan_upt :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1400/1402 greaterThanAtMost_upt :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1404/1406 atLeastAtMost_upt :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1415/1416 in_set_conv_decomp :: by (auto elim: split_list) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1431/1433 in_set_conv_decomp_first :: by (auto dest!: split_list_first) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1448/1450 in_set_conv_decomp_last :: by (auto dest!: split_list_last) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1460/1463 split_list_propE :: by blast => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1484/1487 split_list_first_propE :: by blast => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1511/1514 split_list_last_propE :: by blast => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1532/1535 append_Cons_eq_iff :: by(auto simp: append_eq_Cons_conv Cons_eq_append_conv append_eq_append_conv2) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1569/1570 concat_injective :: by (simp add: concat_eq_concat_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L1590/1594 concat_eq_append_conv :: by(auto dest: concat_eq_appendD) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1706/1708 length_filter_map :: by (simp add:filter_map) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L1710/1711 filter_is_subset :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1789/1792 filter_eq_Cons_iff :: by(auto dest:filter_eq_ConsD) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1838/1841 partition_filter_conv :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L1848/1849 nth_Cons_0 :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1851/1852 nth_Cons_Suc :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1856/1857 nth_Cons_pos :: by(auto simp: Nat.gr0_conv_Suc) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1867/1868 nth_append_left :: by (auto simp: nth_append) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1870/1871 nth_append_right :: by (auto simp: nth_append) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1903/1905 map_equality_iff :: by (fastforce simp: list_eq_iff_nth_eq) => FASTFORCE_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1921/1922 in_set_conv_nth :: by(auto simp:set_conv_nth) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1953/1954 list_ball_nth :: by (auto simp add: set_conv_nth) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1956/1957 nth_mem :: by (auto simp add: set_conv_nth) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1959/1961 all_nth_imp_all_set :: by (auto simp add: set_conv_nth) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L1963/1965 all_set_conv_all_nth :: by (auto simp add: set_conv_nth) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L2015/2016 nth_list_update_eq :: by (simp add: nth_list_update) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2065/2066 set_update_subsetI :: by (blast dest!: set_update_subset_insert [THEN subsetD]) => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L2088/2089 hd_Nil_eq_last :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2097/2098 last_ConsL :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2100/2101 last_ConsR :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2106/2107 last_appendL :: by(simp add:last_append) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2109/2110 last_appendR :: by(simp add:last_append) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2141/2143 in_set_butlast_appendI :: by (auto dest: in_set_butlastD simp add: butlast_append) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L2163/2165 last_list_update :: by (auto simp: last_conv_nth) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L2178/2180 snoc_eq_iff_butlast :: by fastforce => FASTFORCE_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L2206/2207 take_Suc_Cons :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2209/2210 drop_Suc_Cons :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2214/2215 take_Suc :: by(clarsimp simp add:neq_Nil_conv) => CLARSIMP_TAC ; analogue?=rich_list.TAKE_SUC ; excl=rich_list.TAKE_SUC if seeded/in layer ss
L2232/2233 tl_drop :: by (simp only: drop_tl) => layer-simp ; analogue?=rich_list.TL_DROP ; EXCLUDE §5.4(1): only/no base-simpset marker
L2396/2398 butlast_take :: by (simp add: butlast_conv_take) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2400/2401 butlast_drop :: by (simp add: butlast_conv_take drop_take ac_simps) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2403/2404 take_butlast :: by (simp add: butlast_conv_take) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2406/2407 drop_butlast :: by (simp add: butlast_conv_take drop_take ac_simps) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2412/2413 hd_drop_conv_nth :: by(simp add: hd_conv_nth) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2480/2481 take_update_cancel :: by(simp add: list_eq_iff_nth_eq) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2483/2484 drop_update_cancel :: by(simp add: list_eq_iff_nth_eq) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2512/2513 nth_image :: by (simp add: set_conv_nth) force => layer-simp ; direct list/rich_list/sorting translation ; EXCLUDE §5.4(1): sequential/composed method
L2545/2547 takeWhile_append :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L2576/2579 dropWhile_id :: by fastforce => FASTFORCE_TAC ; analogue?=list.dropWhile_id ; excl=list.dropWhile_id if seeded/in layer ss
L2585/2587 dropWhile_append :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L2589/2591 dropWhile_last :: by (auto simp add: dropWhile_append3 in_set_conv_decomp) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L2740/2741 zip_Cons_Cons :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2751/2753 zip_Cons1 :: by(auto split:list.split) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L2786/2789 zip_append :: by (simp add: zip_append1) => layer-simp ; analogue?=rich_list.ZIP_APPEND ; excl=rich_list.ZIP_APPEND if seeded/in layer ss
L2806/2808 zip_map1 :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2810/2812 zip_map2 :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2814/2816 map_zip_map :: by (auto simp: zip_map1) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L2818/2820 map_zip_map2 :: by (auto simp: zip_map2) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L2834/2836 set_zip :: by(simp add: set_conv_nth cong: rev_conj_cong) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2841/2842 zip_update :: by (simp add: update_zip) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L2897/2899 in_set_zipE :: by(blast dest: set_zip_leftD set_zip_rightD) => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L2904/2906 zip_eq_conv :: by (auto simp add: zip_map_fst_snd) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3010/3012 list_all2_lengthD :: by (simp add: list_all2_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3014/3015 list_all2_Nil :: by (simp add: list_all2_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3017/3018 list_all2_Nil2 :: by (simp add: list_all2_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3020/3022 list_all2_Cons :: by (auto simp add: list_all2_iff) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3042/3044 list_all2_rev :: by (simp add: list_all2_iff zip_rev cong: conj_cong) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3089/3091 list_all2_appendI :: by (simp add: list_all2_append list_all2_lengthD) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3093/3096 list_all2_conv_all_nth :: by (force simp add: list_all2_iff set_zip) => FORCE_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3112/3114 list_all2_all_nthI :: by (simp add: list_all2_conv_all_nth) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3116/3118 list_all2I :: by (simp add: list_all2_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3120/3122 list_all2_nthD :: by (simp add: list_all2_conv_all_nth) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3128/3130 list_all2_map1 :: by (simp add: list_all2_conv_all_nth) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3132/3134 list_all2_map2 :: by (auto simp add: list_all2_conv_all_nth) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3136/3138 list_all2_refl :: by (simp add: list_all2_conv_all_nth) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3168/3170 list_eq_iff_zip_eq :: by(auto simp add: set_zip list_all2_eq list_all2_conv_all_nth cong: conj_cong) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3172/3173 list_all2_same :: by(auto simp add: list_all2_conv_all_nth set_conv_nth) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3286/3287 rev_conv_fold :: by (simp add: fold_Cons_rev) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3320/3322 union_coset_filter :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3332/3334 minus_coset_filter :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3336/3338 inter_set_filter :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3340/3342 inter_coset_fold :: by (simp add: Diff_eq [symmetric] minus_set_fold) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3349/3351 anon_L3349 :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3381/3383 anon_L3381 :: by (simp add: fold_map) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3385/3387 anon_L3385 :: by (simp add: fold_map) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3400/3402 foldr_conv_foldl :: by (simp add: foldr_conv_fold foldl_conv_fold) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3404/3406 foldl_conv_foldr :: by (simp add: foldr_conv_fold foldl_conv_fold) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3413/3415 foldr_cong :: by (auto simp add: foldr_conv_fold intro!: fold_cong) => AUTO_TAC ; analogue?=list.FOLDR_CONG ; excl=list.FOLDR_CONG if seeded/in layer ss
L3417/3419 foldl_cong :: by (auto simp add: foldl_conv_fold intro!: fold_cong) => AUTO_TAC ; analogue?=list.FOLDL_CONG ; excl=list.FOLDL_CONG if seeded/in layer ss
L3421/3422 foldr_append :: by (simp add: foldr_conv_fold) => layer-simp ; analogue?=rich_list.FOLDR_APPEND ; excl=rich_list.FOLDR_APPEND if seeded/in layer ss
L3424/3425 foldl_append :: by (simp add: foldl_conv_fold) => layer-simp ; analogue?=rich_list.FOLDL_APPEND ; excl=rich_list.FOLDL_APPEND if seeded/in layer ss
L3427/3428 foldr_map :: by (simp add: foldr_conv_fold fold_map rev_map) => layer-simp ; analogue?=rich_list.FOLDR_MAP ; excl=rich_list.FOLDR_MAP if seeded/in layer ss
L3430/3432 foldr_filter :: by (simp add: foldr_conv_fold rev_filter fold_filter) => layer-simp ; analogue?=rich_list.FOLDR_FILTER ; excl=rich_list.FOLDR_FILTER if seeded/in layer ss
L3434/3436 foldl_map :: by (simp add: foldl_conv_fold fold_map comp_def) => layer-simp ; analogue?=rich_list.FOLDL_MAP ; excl=rich_list.FOLDL_MAP if seeded/in layer ss
L3438/3440 concat_conv_foldr :: by (simp add: fold_append_concat_rev foldr_conv_fold) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3481/3483 upt_Suc_append :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3485/3486 upt_conv_Cons :: by (simp add: upt_rec) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3506/3507 hd_upt :: by(simp add:upt_conv_Cons) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3509/3510 tl_upt :: by (simp add: upt_rec) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3566/3567 map_nth_upt0 :: by(simp add: map_nth_upt) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3569/3572 list_all2_antisym :: by (simp add: list_all2_conv_all_nth nth_equalityI) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3589/3591 take_Cons_numeral :: by (simp add: take_Cons') => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3593/3595 drop_Cons_numeral :: by (simp add: drop_Cons') => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3597/3599 nth_Cons_numeral :: by (simp add: nth_Cons') => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3635/3636 upto_empty :: by(simp add: upto.simps) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3638/3639 upto_single :: by(simp add: upto.simps) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3641/3642 upto_Nil :: by (simp add: upto.simps) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3646/3647 upto_rec1 :: by(simp add: upto.simps) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3683/3685 upto_split2 :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3687/3688 upto_split3 :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3695/3697 upto_aux_rec :: by (simp add: upto_aux_def upto_rec2) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3699/3700 upto_code :: by(simp add: upto_aux_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L3908/3910 nth_eq_iff_index_eq :: by(auto simp: distinct_conv_nth) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3912/3914 distinct_Ex1 :: by (auto simp: in_set_conv_nth nth_eq_iff_index_eq) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3919/3923 bij_betw_nth :: by (auto intro!: inj_on_nth simp: set_conv_nth) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3925/3927 set_update_distinct :: by(auto simp: set_eq_iff in_set_conv_nth nth_list_update nth_eq_iff_index_eq) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L3933/3935 set_swap :: by(simp add: set_conv_nth nth_list_update) metis => layer-simp ; direct list/rich_list/sorting translation ; EXCLUDE §5.4(1): sequential/composed method
L4011/4013 length_remdups_concat :: by (simp add: distinct_card [symmetric]) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4065/4067 set_take_disj_set_drop_if_distinct :: by (auto simp: in_set_conv_nth distinct_conv_nth) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4071/4071 distinct_singleton :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4073/4075 distinct_length_2_or_more :: by force => FORCE_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4319/4320 successively_nth :: by blast => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4322/4324 distinct_adj_conv_nth :: by (simp add: distinct_adj_def successively_conv_nth) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4326/4327 distinct_adj_nth :: by blast => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4406/4409 distinct_adj_Nil+distinct_adj_singleton+distinct_adj_Cons_Cons :: by (auto simp: distinct_adj_def) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4431/4432 distinct_adj_rev :: by (simp add: distinct_adj_def eq_commute) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4434/4437 distinct_adj_append_iff :: by (auto simp: distinct_adj_def successively_append_iff) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4439/4441 distinct_adj_appendD1+distinct_adj_appendD2 :: by (auto simp: distinct_adj_append_iff) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4450/4451 distinct_adj_map_iff :: by blast => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4464/4466 in_set_insert :: by (simp add: List.insert_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4468/4470 not_in_set_insert :: by (simp add: List.insert_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4472/4473 insert_Nil :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4475/4476 set_insert :: by (auto simp add: List.insert_def) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4478/4479 distinct_insert :: by (simp add: List.insert_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4481/4483 insert_remdups :: by (simp add: List.insert_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4553/4554 count_notin :: by(simp add: count_list_0_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4628/4629 extract_None_iff :: by(auto simp: extract_def dropWhile_eq_Cons_conv split: list.splits) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4632/4635 extract_SomeE :: by(auto simp: extract_def dropWhile_eq_Cons_conv split: list.splits) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4637/4640 extract_Some_iff :: by(auto simp: extract_def dropWhile_eq_Cons_conv dest: set_takeWhileD split: list.splits) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4642/4643 extract_Nil_code :: by(simp add: extract_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4645/4650 extract_Cons_code :: by(auto simp add: extract_def comp_def split: list.splits) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4707/4708 foldr_fold_remove1 :: by fastforce => FASTFORCE_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4742/4744 distinct_removeAll :: by (simp add: removeAll_filter_not_eq) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4758/4760 length_removeAll_less_eq :: by (simp add: removeAll_filter_not_eq) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4762/4764 length_removeAll_less :: by (auto dest: length_filter_less simp add: removeAll_filter_not_eq) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4781/4782 foldr_fold_removeAll :: by fastforce => FASTFORCE_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4793/4794 minus_list_mset_Nil2 :: by (simp add: minus_list_mset_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4796/4797 minus_list_mset_Cons2 :: by (simp add: minus_list_mset_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4854/4855 minus_list_set_Nil2 :: by(simp add: minus_list_set_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4857/4858 minus_list_set_Cons2 :: by(simp add: minus_list_set_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4867/4868 minus_list_set_Nil1 :: by (simp add: minus_list_set_eq_filter) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4870/4872 minus_list_set_Cons1 :: by(simp add:minus_list_set_eq_filter) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4878/4879 length_minus_list_set :: by (simp add: minus_list_set_eq_filter) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4881/4882 distinct_minus_list_set :: by (simp add: minus_list_set_eq_filter) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4890/4891 set_inter_list_set :: by(auto simp add: inter_list_set_def) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L4893/4894 inter_list_set_Nil :: by (simp add: inter_list_set_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4896/4898 inter_list_set_Cons :: by(simp add:inter_list_set_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4900/4901 inter_list_set_Nil2 :: by(simp add: inter_list_set_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4903/4904 distinct_inter_list_set :: by (simp add: inter_list_set_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4906/4908 inter_list_set_append :: by (simp add: inter_list_set_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4910/4911 length_inter_list_set :: by (simp add: inter_list_set_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L4998/4999 set_replicate_conv_if :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L5001/5002 in_set_replicate :: by (simp add: set_replicate_conv_if) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5008/5010 Ball_set_replicate :: by(simp add: set_replicate_conv_if) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5012/5014 Bex_set_replicate :: by(simp add: set_replicate_conv_if) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5044/5046 takeWhile_replicate :: by fastforce => FASTFORCE_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L5048/5050 dropWhile_replicate :: by fastforce => FASTFORCE_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L5136/5138 length_indexed_from :: by (simp add: indexed_from_eq_zip) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5140/5142 map_fst_indexed_from :: by (simp add: indexed_from_eq_zip) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5144/5146 map_snd_indexed_from :: by (simp add: indexed_from_eq_zip) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5163/5164 nth_indexed_from_eq :: by (simp add: indexed_from_eq_zip) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5176/5178 distinct_indexed_from :: by (simp add: indexed_from_eq_zip distinct_zipI1) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5180/5182 indexed_from_append_eq :: by (simp add: indexed_from_eq_zip add.assoc zip_append2) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5191/5192 rotate0 :: by(simp add:rotate_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5194/5195 rotate_Suc :: by(simp add:rotate_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5197/5199 rotate_add :: by(simp add:rotate_def funpow_add) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5201/5202 rotate_rotate :: by(simp add:rotate_add) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5207/5208 rotate1_rotate_swap :: by(simp add:rotate_def funpow_swap1) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5241/5242 rotate_conv_mod :: by(simp add:rotate_drop_take) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5244/5245 rotate_id :: by(simp add:rotate_drop_take) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5259/5260 rotate_map :: by(simp add:rotate_drop_take take_map drop_map) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5301/5303 nth_rotate1 :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5325/5326 bij_rotate1 :: by blast => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L5334/5335 nths_empty :: by (auto simp add: nths_def) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L5337/5338 nths_nil :: by (auto simp add: nths_def) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L5344/5346 length_nths :: by(simp add: nths_def length_filter_conv_card cong:conj_cong) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5385/5386 set_nths_subset :: by(auto simp add:set_nths) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L5388/5389 notin_set_nthsI :: by(auto simp add:set_nths) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L5391/5392 in_set_nthsD :: by(auto simp add:set_nths) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L5394/5395 nths_singleton :: by (simp add: nths_Cons) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5409/5410 nths_drop :: by(force simp: drop_eq_nths nths_nths simp flip: atLeastLessThan_iff intro: arg_cong2[where f=nths, OF refl]) => FORCE_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L5441/5444 distinct_set_subseqs :: by (simp add: assms card_Pow card_distinct distinct_card length_subseqs subseqs_powset) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5470/5471 subset_subseqs :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5527/5528 Nil_in_shufflesI :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5788/5791 lists_length_Suc_eq :: by (auto simp: length_Suc_conv) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L5911/5912 sorted_wrt1 :: by(simp) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L5946/5947 sorted_wrt_dropWhile :: by (auto dest: sorted_wrt_drop simp: dropWhile_eq_drop) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L5964/5965 sorted_wrt01 :: by(auto simp: le_Suc_eq length_Suc_conv) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L5971/5973 sorted_wrt_nth_less :: by(auto simp: sorted_wrt_iff_nth_less) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6023/6024 sorted0 :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6026/6027 sorted1 :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6029/6030 sorted2 :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6034/6036 sorted_append :: by (simp add: sorted_wrt_append) => layer-simp ; analogue?=sorting.SORTED_APPEND ; excl=sorting.SORTED_APPEND if seeded/in layer ss
L6038/6040 sorted_map :: by (simp add: sorted_wrt_map) => layer-simp ; analogue?=sorting.sorted_map ; excl=sorting.sorted_map if seeded/in layer ss
L6042/6043 sorted01 :: by (simp add: sorted_wrt01) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6049/6051 sorted_iff_nth_mono_less :: by (simp add: sorted_wrt_iff_nth_less) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6053/6055 sorted_iff_nth_mono :: by (auto simp: sorted_iff_nth_mono_less nat_less_le) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6057/6059 sorted_nth_mono :: by (auto simp: sorted_iff_nth_mono) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6061/6063 sorted_iff_nth_Suc :: by(simp add: sorted_wrt_iff_nth_Suc_transp) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6101/6102 sorted_remove1 :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6104/6107 sorted_butlast :: by (simp add: assms butlast_conv_take) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6138/6144 map_sorted_distinct_set_unique :: by fastforce => FASTFORCE_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6146/6147 sorted_dropWhile :: by (auto dest: sorted_wrt_drop simp add: dropWhile_eq_drop) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6202/6204 sorted_same :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6208/6209 sorted_upt :: by(simp add: sorted_wrt_mono_rel[OF _ sorted_wrt_upt]) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6211/6212 sorted_upto :: by(simp add: sorted_wrt_mono_rel[OF _ sorted_wrt_upto]) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6292/6293 sorted_insort :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6298/6299 sorted_sort :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6312/6313 sorted_sort_id :: by (simp add: sort_key_id_if_sorted) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6315/6317 sort_replicate :: by presburger => intLib.ARITH_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6359/6361 insort_insert_key_triv :: by (simp add: insort_insert_key_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6363/6365 insort_insert_triv :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6367/6369 insort_insert_insort_key :: by (simp add: insort_insert_key_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6371/6373 insort_insert_insort :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6375/6377 set_insort_insert :: by (auto simp add: insort_insert_key_def set_insort_key) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6384/6387 sorted_insort_insert_key :: by (simp add: insort_insert_key_def sorted_insort_key) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6389/6392 sorted_insort_insert :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6433/6434 sorted_indexed_from :: by (simp add: indexed_from_eq_zip) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6444/6445 stable_sort_key_sort_key :: by(simp add: stable_sort_key_def sort_key_stable) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6453/6454 sorted_transpose :: by (auto simp: sorted_iff_nth_mono rev_nth nth_transpose length_filter_conv_card intro: card_mono) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6487/6495 nth_nth_transpose_sorted :: by (simp add: takeWhile_nth) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6669/6672 sorted_key_list_of_set_eq_Nil_iff :: by (auto simp: fold_insort_key.remove) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6690/6691 distinct_if_distinct_map :: by (simp add: distinct_map) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6761/6762 anon_L6761 :: by (simp add: Uniq_def strict_sorted_equal) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6770/6775 sorted_key_list_of_set_unique :: by (auto simp: strict_sorted_iff card_distinct idem_if_sorted_distinct) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6835/6837 sorted_list_of_set_lessThan_Suc :: by presburger => intLib.ARITH_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6839/6841 sorted_list_of_set_atMost_Suc :: by fastforce => FASTFORCE_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6847/6851 sorted_list_of_set_nonempty :: by (auto simp: less_le simp flip: sorted_list_of_set.sorted_key_list_of_set_unique intro: Min_in) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6873/6876 nth_sorted_list_of_set_greaterThanAtMost :: by (simp add: greaterThanAtMost_def greaterThanLessThan_eq lessThan_Suc_atMost) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L6948/6949 Cons_in_lists_iff :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6972/6973 mono_lists :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6975/6976 lists_eq_set :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6978/6979 lists_empty :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L6981/6982 lists_UNIV :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7035/7036 set_Cons_sing_Nil :: by (auto simp add: set_Cons_def) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7054/7055 set_trans_list_step_subset_trancl :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7242/7245 lex_transI :: by (clarsimp simp add: lex_def trans_def) (metis lexn_length) => CLARSIMP_TAC ; direct list/rich_list/sorting translation ; EXCLUDE §5.4(1): sequential/composed method
L7247/7251 lex_conv :: by (force simp add: lex_def lexn_conv) => FORCE_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7256/7259 lenlex_conv :: by (auto simp add: lenlex_def Id_on_def lex_prod_def inv_image_def) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7283/7284 Nil_notin_lex :: by (simp add: lex_conv) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L7286/7287 Nil2_notin_lex :: by (simp add:lex_conv) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L7300/7302 Nil_lenlex_iff1+Nil_lenlex_iff2 :: by (auto simp: lenlex_def) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7304/7309 Cons_lenlex_iff :: by (auto simp: lenlex_def) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7318/7319 lenlex_length :: by (auto simp: lenlex_def) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7321/7323 lex_append_rightI :: by (fastforce simp: lex_def lexn_conv) => FASTFORCE_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7387/7389 lexord_same_pref_if_irrefl :: by (simp add: irrefl_def lexord_same_pref_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L7394/7396 lexord_append_left_rightI :: by (simp add: lexord_same_pref_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L7398/7399 lexord_append_leftI :: by (simp add: lexord_same_pref_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L7401/7403 lexord_append_leftD :: by (simp add: lexord_same_pref_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L7508/7510 lexord_trans :: by(auto simp: trans_def intro:lexord_partial_trans) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7537/7539 lexord_irrefl :: by (simp add: irrefl_def lexord_irreflexive) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L7570/7571 asym_lenlex :: by (simp add: lenlex_def asym_inv_image asym_less_than asym_lex) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L7716/7718 lexordp_conv_lexord :: by(simp add: lexordp_iff lexord_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L7752/7753 lexordp_eq_conv_lexord :: by(auto simp add: lexordp_conv_lexordp_eq lexordp_eq_refl dest: lexordp_eq_antisym) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7771/7773 wf_measures :: by blast => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7775/7780 in_measures :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7782/7783 measures_less :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L7785/7786 measures_lesseq :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7795/7798 listrel1I :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7800/7804 listrel1E :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7806/7807 not_Nil_listrel1 :: by blast => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7809/7810 not_listrel1_Nil :: by blast => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7812/7815 Cons_listrel1_Cons :: by (simp add: listrel1_def Cons_eq_append_conv) (blast) => layer-simp ; direct list/rich_list/sorting translation ; EXCLUDE §5.4(1): sequential/composed method
L7823/7827 append_listrel1I :: by auto (blast intro: append_eq_appendI)+ => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7853/7854 listrel1_eq_len :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7856/7858 listrel1_mono :: by blast => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7861/7862 listrel1_converse :: by blast => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7864/7866 in_listrel1_converse :: by blast => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7922/7923 wf_listrel1_iff :: by (auto simp: wf_iff_acc intro: lists_accD lists_accI[THEN Cons_in_lists_iff[THEN iffD1, THEN conjunct1]]) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7954/7956 listrel_iff_nth :: by (auto simp add: all_set_conv_all_nth listrel_iff_zip) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L7978/7979 listrel_sym :: by (simp add: listrel_iff_nth sym_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L7995/7996 equiv_listrel :: by (simp add: equiv_def listrel_subset listrel_refl_on listrel_sym listrel_trans) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L7998/8000 listrel_rtrancl_refl :: by(auto simp: refl_on_def) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8006/8007 listrel_Nil :: by (blast intro: listrel.intros) => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8009/8011 listrel_Cons :: by (auto simp add: set_Cons_def intro: listrel.intros) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8044/8046 listrel1_subset_listrel :: by(auto elim!: listrel1E simp add: listrel_iff_zip set_zip refl_on_def) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8167/8169 list_all_iff :: by (simp add: list.pred_set) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8183/8185 list_all_Nil_iff :: by (simp add: list_all_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8187/8189 list_all_Cons_iff :: by (simp add: list_all_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8191/8193 list_ex_Nil_iff :: by (simp add: list_ex_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8195/8197 list_ex_Cons_iff :: by (simp add: list_ex_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8199/8201 list_ex1_Nil_iff :: by (auto simp add: list_ex1_iff) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8203/8205 list_ex1_Cons_iff :: by (auto simp add: list_ex1_iff list_all_iff) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8207/8209 list_all_append :: by (auto simp add: list_all_iff) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8211/8213 list_ex_append :: by (auto simp add: list_ex_iff) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8215/8217 list_all_rev :: by (simp add: list_all_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8219/8221 list_ex_rev :: by (simp add: list_ex_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8223/8225 list_all_length :: by (auto simp add: list_all_iff set_conv_nth) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8227/8229 list_ex_length :: by (auto simp add: list_ex_iff set_conv_nth) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8236/8239 list_ex_cong :: by (simp add: list_ex_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8247/8249 anon_L8247 :: by (auto simp: fun_eq_iff list_all_iff) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8259/8261 anon_L8259 :: by (simp add: listrel1p_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8273/8275 anon_L8273 :: by (simp add: lexordp_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8290/8292 forall_less_eq_iff :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8294/8296 exists_less_eq_iff :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8298/8300 forall_less_iff :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8302/8304 exists_less_iff :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8306/8308 forall_greater_eq_iff :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8310/8312 exists_greater_eq_iff :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8314/8316 forall_greater_iff :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8318/8320 exists_greater_iff :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8454/8456 atLeast_eq_atLeastAtMost_top :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8458/8460 greaterThan_eq_greaterThanAtMost_top :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8467/8469 atMost_eq_atLeastAtMost_bot :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8471/8473 lessThan_eq_atLeastLessThan_bot :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8543/8545 map_filter_map_filter :: by (simp add: map_filter_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8603/8605 is_empty_set :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8607/8609 empty_set :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8611/8613 UNIV_coset :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8615/8617 compl_set :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8619/8621 compl_coset :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8638/8640 filter_set :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8642/8644 image_set :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8646/8650 subset_code :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8652/8654 Ball_set :: by (simp add: list_all_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8656/8658 Bex_set :: by (simp add: list_ex_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8660/8662 card_set :: by (simp add: length_remdups_card_conv) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8664/8666 the_elem_set :: by simp => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8673/8675 these_set_code :: by (simp add: Option.these_eq Option.is_none_def set_eq_iff map_filter_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8683/8685 can_select_set_list_ex1 :: by (simp add: list_ex1_iff) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8687/8689 product_code :: by (auto simp add: Product_Type.product_def) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8691/8693 Id_on_set :: by (auto simp add: Id_on_def) => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L8701/8703 trancl_set_ntrancl :: by (simp add: finite_trancl_ntranl) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8705/8707 set_relcomp :: by simp (auto simp add: Bex_def image_def) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8709/8711 wf_set :: by (simp add: wf_iff_acyclic_if_finite) => layer-simp ; direct list/rich_list/sorting translation ; include; excl=none known
L8999/9003 set_Cons_transfer :: by (fastforce simp add: list_all2_Cons1 list_all2_Cons2) => FASTFORCE_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L9009/9011 null_transfer :: by auto => AUTO_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
L9013/9015 list_all_transfer :: by blast => BLAST_TAC ; direct list/rich_list/sorting translation ; include; excl=none known
~~~

### src/HOL/Map.thy

~~~text
L151/153 map_upd_Some_unfold :: by auto => AUTO_TAC ; direct function->option translation; family?=finite_map.FUPDATE ; include; excl=none known
L155/156 image_map_upd :: by auto => AUTO_TAC ; direct function->option translation; family?=finite_map.FUPDATE ; include; excl=none known
L193/195 Some_eq_map_of_iff :: by (auto simp del: map_of_eq_Some_iff simp: map_of_eq_Some_iff [symmetric]) => AUTO_TAC ; direct function->option translation; family?=finite_map.FUPDATE_LIST ; include; excl=none known
L197/199 map_of_is_SomeI :: by simp => layer-simp ; direct function->option translation; family?=finite_map.FUPDATE_LIST ; include; excl=none known
L304/306 dom_map_option :: by (simp add: dom_def) => layer-simp ; direct function->option translation; family?=finite_map.FDOM ; include; excl=none known
L308/310 dom_map_option_comp :: by (simp add: comp_def) => layer-simp ; direct function->option translation; family?=finite_map.FDOM ; include; excl=none known
L325/328 map_comp_empty :: by (auto simp: map_comp_def split: option.splits) => AUTO_TAC ; direct function->option translation; family?=finite-map composition ; include; excl=none known
L330/333 map_comp_simps :: by (auto simp: map_comp_def) => AUTO_TAC ; direct function->option translation; family?=finite-map composition ; include; excl=none known
L335/337 map_comp_Some_iff :: by (auto simp: map_comp_def split: option.splits) => AUTO_TAC ; direct function->option translation; family?=finite-map composition ; include; excl=none known
L339/341 map_comp_None_iff :: by (auto simp: map_comp_def split: option.splits) => AUTO_TAC ; direct function->option translation; family?=finite-map composition ; include; excl=none known
L346/347 map_add_empty :: by(simp add: map_add_def) => layer-simp ; direct function->option translation; family?=finite_map.FUNION ; include; excl=none known
L355/357 map_add_Some_iff :: by (simp add: map_add_def split: option.split) => layer-simp ; direct function->option translation; family?=finite_map.FUNION ; include; excl=none known
L366/367 map_add_None :: by (simp add: map_add_def split: option.split) => layer-simp ; direct function->option translation; family?=finite_map.FUNION ; include; excl=none known
L372/373 map_add_upds :: by (simp add: map_upds_def) => layer-simp ; direct function->option translation; family?=finite_map.FUPDATE,finite_map.FUNION ; include; excl=none known
L394/396 inj_on_map_add_dom :: by (fastforce simp: map_add_def dom_def inj_on_def split: option.splits) => FASTFORCE_TAC ; direct function->option translation; family?=finite_map.FDOM,finite_map.FUNION ; include; excl=none known
L414/415 restrict_map_to_empty :: by (simp add: restrict_map_def) => layer-simp ; direct function->option translation; family?=finite_map.DRESTRICT ; include; excl=none known
L417/418 restrict_map_insert :: by (auto simp: restrict_map_def) => AUTO_TAC ; direct function->option translation; family?=finite_map.DRESTRICT ; include; excl=none known
L420/421 restrict_map_empty :: by (simp add: restrict_map_def) => layer-simp ; direct function->option translation; family?=finite_map.DRESTRICT ; include; excl=none known
L423/424 restrict_in :: by (simp add: restrict_map_def) => layer-simp ; direct function->option translation; family?=finite_map.DRESTRICT ; include; excl=none known
L426/427 restrict_out :: by (simp add: restrict_map_def) => layer-simp ; direct function->option translation; family?=finite_map.DRESTRICT ; include; excl=none known
L429/430 ran_restrictD :: by (auto simp: restrict_map_def ran_def split: if_split_asm) => AUTO_TAC ; direct function->option translation; family?=finite_map.FRANGE,finite_map.DRESTRICT ; include; excl=none known
L432/433 dom_restrict :: by (auto simp: restrict_map_def dom_def split: if_split_asm) => AUTO_TAC ; direct function->option translation; family?=finite_map.FDOM,finite_map.DRESTRICT ; include; excl=none known
L441/443 restrict_fun_upd :: by (simp add: restrict_map_def fun_eq_iff) => layer-simp ; direct function->option translation; family?=finite_map.FUPDATE,finite_map.DRESTRICT ; include; excl=none known
L445/447 fun_upd_None_restrict :: by (simp add: restrict_map_def fun_eq_iff) => layer-simp ; direct function->option translation; family?=finite_map.FUPDATE,finite_map.DRESTRICT ; include; excl=none known
L449/450 fun_upd_restrict :: by (simp add: restrict_map_def fun_eq_iff) => layer-simp ; direct function->option translation; family?=finite_map.FUPDATE,finite_map.DRESTRICT ; include; excl=none known
L460/462 restrict_complement_singleton_eq :: by auto => AUTO_TAC ; direct function->option translation; family?=finite_map.DRESTRICT ; include; excl=none known
L467/468 map_upds_Nil1 :: by (simp add: map_upds_def) => layer-simp ; direct function->option translation; family?=finite_map.FUPDATE ; include; excl=none known
L470/471 map_upds_Nil2 :: by (simp add:map_upds_def) => layer-simp ; direct function->option translation; family?=finite_map.FUPDATE ; include; excl=none known
L473/474 map_upds_Cons :: by (simp add:map_upds_def) => layer-simp ; direct function->option translation; family?=finite_map.FUPDATE ; include; excl=none known
L519/521 map_upds_twist :: by (fastforce simp add: map_upd_upds_conv_if) => FASTFORCE_TAC ; direct function->option translation; family?=finite_map.FUPDATE ; include; excl=none known
L565/566 dom_eq_empty_conv :: by (auto simp: dom_def) => AUTO_TAC ; direct function->option translation; family?=finite_map.FDOM ; include; excl=none known
L568/569 domI :: by (simp add: dom_def) => layer-simp ; direct function->option translation; family?=finite_map.FDOM ; include; excl=none known
L575/576 domIff :: by (simp add: dom_def) => layer-simp ; direct function->option translation; family?=finite_map.FDOM ; include; excl=none known
L578/579 dom_empty :: by (simp add: dom_def) => layer-simp ; direct function->option translation; family?=finite_map.FDOM ; include; excl=none known
L581/583 dom_fun_upd :: by (auto simp: dom_def) => AUTO_TAC ; direct function->option translation; family?=finite_map.FDOM,finite_map.FUPDATE ; include; excl=none known
L588/590 dom_if :: by (auto split: if_splits) => AUTO_TAC ; direct function->option translation; family?=finite_map.FDOM ; include; excl=none known
L611/612 dom_map_add :: by (auto simp: dom_def) => AUTO_TAC ; direct function->option translation; family?=finite_map.FDOM,finite_map.FUNION ; include; excl=none known
L614/617 dom_override_on :: by (auto simp: dom_def override_on_def) => AUTO_TAC ; direct function->option translation; family?=finite_map.FDOM ; include; excl=none known
L622/626 map_add_dom_app_simps :: by (auto simp add: map_add_def split: option.split_asm) => AUTO_TAC ; direct function->option translation; family?=finite_map.FDOM,finite_map.FUNION ; include; excl=none known
L628/630 dom_const :: by auto => AUTO_TAC ; direct function->option translation; family?=finite_map.FDOM ; include; excl=none known
L638/640 dom_minus :: by simp => layer-simp ; direct function->option translation; family?=finite_map.FDOM ; include; excl=none known
L642/644 insert_dom :: by auto => AUTO_TAC ; direct function->option translation; family?=finite_map.FDOM ; include; excl=none known
L699/700 ranI :: by (auto simp: ran_def) => AUTO_TAC ; direct function->option translation; family?=finite_map.FRANGE ; include; excl=none known
L703/704 ran_empty :: by (auto simp: ran_def) => AUTO_TAC ; direct function->option translation; family?=finite_map.FRANGE ; include; excl=none known
L723/725 ran_map_upd :: by force => FORCE_TAC ; direct function->option translation; family?=finite_map.FRANGE,finite_map.FUPDATE ; include; excl=none known
L727/728 fun_upd_None_if_notin_dom :: by auto => AUTO_TAC ; direct function->option translation; family?=finite_map.FDOM,finite_map.FUPDATE ; include; excl=none known
L730/732 ran_map_upd_Some :: by(force simp add: ran_def domI inj_onD) => FORCE_TAC ; direct function->option translation; family?=finite_map.FRANGE,finite_map.FUPDATE ; include; excl=none known
L776/779 ran_map_of_zip :: by (simp add: ran_distinct set_map[symmetric]) => layer-simp ; direct function->option translation; family?=finite_map.FRANGE,finite_map.FUPDATE_LIST ; include; excl=none known
L781/782 ran_map_option :: by (auto simp add: ran_def) => AUTO_TAC ; direct function->option translation; family?=finite_map.FRANGE ; include; excl=none known
L786/787 graph_empty :: by simp => layer-simp ; direct function->option translation ; include; excl=none known
L789/790 in_graphI :: by blast => BLAST_TAC ; direct function->option translation ; include; excl=none known
L792/793 in_graphD :: by blast => BLAST_TAC ; direct function->option translation ; include; excl=none known
L795/796 graph_map_upd :: by (auto split: if_splits) => AUTO_TAC ; direct function->option translation; family?=finite_map.FUPDATE ; include; excl=none known
L798/799 graph_fun_upd_None :: by (auto split: if_splits) => AUTO_TAC ; direct function->option translation; family?=finite_map.FUPDATE ; include; excl=none known
L801/805 graph_restrictD :: by (auto simp: restrict_map_def split: if_splits) => AUTO_TAC ; direct function->option translation; family?=finite_map.DRESTRICT ; include; excl=none known
L807/808 graph_map_comp :: by (auto simp: map_comp_Some_iff relcomp_unfold) => AUTO_TAC ; direct function->option translation; family?=finite-map composition ; include; excl=none known
L810/811 graph_map_add :: by force => FORCE_TAC ; direct function->option translation; family?=finite_map.FUNION ; include; excl=none known
L813/814 graph_eq_to_snd_dom :: by force => FORCE_TAC ; direct function->option translation; family?=finite_map.FDOM ; include; excl=none known
L816/817 fst_graph_eq_dom :: by force => FORCE_TAC ; direct function->option translation; family?=finite_map.FDOM ; include; excl=none known
L822/823 snd_graph_ran :: by force => FORCE_TAC ; direct function->option translation; family?=finite_map.FRANGE ; include; excl=none known
L828/830 finite_graph_map_of :: by blast => BLAST_TAC ; direct function->option translation; family?=finite_map.FUPDATE_LIST ; include; excl=none known
L832/833 graph_map_of_if_distinct_dom :: by auto => AUTO_TAC ; direct function->option translation; family?=finite_map.FDOM,finite_map.FUPDATE_LIST ; include; excl=none known
L849/850 inj_on_fst_graph :: by force => FORCE_TAC ; direct function->option translation ; include; excl=none known
L854/855 map_le_empty :: by (simp add: map_le_def) => layer-simp ; direct function->option translation; family?=finite_map.SUBMAP ; include; excl=none known
L857/858 upd_None_map_le :: by (force simp add: map_le_def) => FORCE_TAC ; direct function->option translation; family?=finite_map.FUPDATE,finite_map.SUBMAP ; include; excl=none known
L860/861 map_le_upd :: by (fastforce simp add: map_le_def) => FASTFORCE_TAC ; direct function->option translation; family?=finite_map.FUPDATE,finite_map.SUBMAP ; include; excl=none known
L863/864 map_le_imp_upd_le :: by (force simp add: map_le_def) => FORCE_TAC ; direct function->option translation; family?=finite_map.FUPDATE,finite_map.SUBMAP ; include; excl=none known
L874/875 map_le_implies_dom_le :: by (fastforce simp add: map_le_def dom_def) => FASTFORCE_TAC ; direct function->option translation; family?=finite_map.FDOM,finite_map.SUBMAP ; include; excl=none known
L877/878 map_le_refl :: by (simp add: map_le_def) => layer-simp ; direct function->option translation; family?=finite_map.SUBMAP ; include; excl=none known
L880/881 map_le_trans :: by (auto simp add: map_le_def dom_def) => AUTO_TAC ; direct function->option translation; family?=finite_map.FRANGE,finite_map.SUBMAP ; include; excl=none known
L887/888 map_le_map_add :: by (fastforce simp: map_le_def) => FASTFORCE_TAC ; direct function->option translation; family?=finite_map.FUNION,finite_map.SUBMAP ; include; excl=none known
L890/891 map_le_iff_map_add_commute :: by (fastforce simp: map_add_def map_le_def fun_eq_iff split: option.splits) => FASTFORCE_TAC ; direct function->option translation; family?=finite_map.FUNION,finite_map.SUBMAP ; include; excl=none known
L893/894 map_add_le_mapE :: by (fastforce simp: map_le_def map_add_def dom_def) => FASTFORCE_TAC ; direct function->option translation; family?=finite_map.FUNION ; include; excl=none known
L896/897 map_add_le_mapI :: by (auto simp: map_le_def map_add_def dom_def split: option.splits) => AUTO_TAC ; direct function->option translation; family?=finite_map.FUNION ; include; excl=none known
L899/900 map_add_subsumed1 :: by (simp add: map_add_le_mapI map_le_antisym) => layer-simp ; direct function->option translation; family?=finite_map.FUNION ; include; excl=none known
L936/937 card_dom_eq_card_range :: by (simp only: ran_conv_dom card_image inj_on_the_image_dom) => layer-simp ; direct function->option translation; family?=finite_map.FDOM,finite_map.FRANGE ; EXCLUDE §5.4(1): only/no base-simpset marker
~~~

### src/HOL/Option.thy

~~~text
L39/40 comp_the_Some :: by auto => AUTO_TAC ; direct option translation ; include; excl=none known
L56/57 split_option_all :: by (auto intro: option.induct) => AUTO_TAC ; direct option translation; family?=option option_CASE/option_nchotomy ; include; excl=none known
L59/60 split_option_ex :: by blast => BLAST_TAC ; direct option translation; family?=option option_CASE/option_nchotomy ; include; excl=none known
L62/63 UNIV_option_conv :: by (auto intro: classical) => AUTO_TAC ; direct option translation ; include; excl=none known
L91/92 ospec :: by simp => layer-simp ; direct option translation ; include; excl=none known
L102/103 map_option_case :: by (auto split: option.split) => AUTO_TAC ; direct option translation; family?=option.OPTION_MAP ; include; excl=none known
L105/106 map_option_is_None :: by (simp add: map_option_case split: option.split) => layer-simp ; direct option translation; family?=option.OPTION_MAP ; include; excl=none known
L111/112 map_option_eq_Some :: by (simp add: map_option_case split: option.split) => layer-simp ; direct option translation; family?=option.OPTION_MAP ; include; excl=none known
L130/131 None_notin_image_Some :: by auto => AUTO_TAC ; direct option translation ; include; excl=none known
L136/140 rel_option_iff :: by (auto split: prod.split option.split) => AUTO_TAC ; direct option translation; family?=option.OPTREL ; include; excl=none known
L163/167 combine_options_assoc :: by (auto simp: combine_options_def split: option.splits) => AUTO_TAC ; direct option translation ; include; excl=none known
L169/173 combine_options_left_commute :: by (auto simp: combine_options_def split: option.splits) => AUTO_TAC ; direct option translation ; include; excl=none known
L195/198 rel_option_unfold :: by (simp add: rel_option_iff split: option.split) => layer-simp ; direct option translation; family?=option.OPTREL ; include; excl=none known
L200/203 rel_optionI :: by (simp add: rel_option_unfold) => layer-simp ; direct option translation; family?=option.OPTREL ; include; excl=none known
L205/206 is_none_map_option :: by (simp add: is_none_def) => layer-simp ; direct option translation; family?=option.OPTION_MAP ; include; excl=none known
L208/209 the_map_option :: by (auto simp add: is_none_def) => AUTO_TAC ; direct option translation; family?=option.OPTION_MAP ; include; excl=none known
L257/258 bind_option_cong_code :: by simp => layer-simp ; direct option translation; family?=option.OPTION_BIND ; include; excl=none known
L288/289 these_empty :: by (simp add: these_def) => layer-simp ; direct option translation ; include; excl=none known
L291/292 these_insert_None :: by (auto simp add: these_def) => AUTO_TAC ; direct option translation ; include; excl=none known
L311/312 these_image_Some_eq :: by (auto simp add: these_def intro!: image_eqI) => AUTO_TAC ; direct option translation ; include; excl=none known
L314/315 Some_image_these_eq :: by (auto simp add: these_def image_image intro!: image_eqI) => AUTO_TAC ; direct option translation ; include; excl=none known
L317/318 these_empty_eq :: by (auto simp add: these_def) => AUTO_TAC ; direct option translation ; include; excl=none known
L320/321 these_not_empty_eq :: by (auto simp add: these_empty_eq) => AUTO_TAC ; direct option translation ; include; excl=none known
L328/329 finite_range_Some :: by (auto dest: finite_imageD intro: inj_Some) => AUTO_TAC ; direct option translation ; include; excl=none known
L337/340 option_bind_transfer :: by simp => layer-simp ; direct option translation; family?=option.OPTION_BIND ; include; excl=none known
L351/353 finite_option_UNIV :: by (auto simp add: UNIV_option_conv elim: finite_imageD intro: inj_Some) => AUTO_TAC ; direct option translation ; include; excl=none known
L361/364 equal_None_code_unfold :: by (auto simp add: equal Option.is_none_def) => AUTO_TAC ; direct option translation ; include; excl=none known
~~~

### src/HOL/Product_Type.thy

~~~text
L107/108 unit_all_eq1 :: by simp => layer-simp ; direct pair translation ; include; excl=none known
L122/123 UNIV_unit :: by auto => AUTO_TAC ; direct pair translation ; include; excl=none known
L140/141 less_eq_unit :: by (simp add: less_eq_unit_def) => layer-simp ; translation-gap: Isabelle unit order instance has no type-for-type HOL4 operation ; REGISTER translation-gap (2026-08-10)
L419/420 Pair_inject :: by simp => layer-simp ; direct pair translation ; include; excl=none known
L425/426 fst_eqD :: by simp => layer-simp ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L428/429 snd_eqD :: by simp => layer-simp ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L431/432 case_prod_unfold :: by (simp add: fun_eq_iff split: prod.split) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L442/443 prod_eqI :: by (simp add: prod_eq_iff) => layer-simp ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L451/452 case_prod_Pair :: by (simp add: fun_eq_iff split: prod.split) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L454/456 case_prod_eta :: by (simp add: fun_eq_iff split: prod.split) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L466/467 The_case_prod :: by (simp add: case_prod_unfold) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L469/470 cond_case_prod_eta :: by (simp add: case_prod_eta) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L527/529 split_paired_The :: by (simp add: case_prod_eta) => layer-simp ; direct pair translation ; include; excl=none known
L587/588 case_prod_beta' :: by (auto simp: fun_eq_iff) => AUTO_TAC ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L596/598 case_prodI2 :: by (simp add: split_tupled_all) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L600/602 case_prodI2' :: by (simp add: split_tupled_all) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L622/623 case_prodD' :: by simp => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L625/626 mem_case_prodI :: by simp => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L628/630 mem_case_prodI2 :: by (simp only: split_tupled_all) simp => layer-simp ; direct pair translation; family?=pair.UNCURRY ; EXCLUDE §5.4(1): only/no base-simpset marker
L685/686 Collect_const_case_prod :: by auto => AUTO_TAC ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L688/689 The_split_eq :: by blast => BLAST_TAC ; direct pair translation ; include; excl=none known
L772/773 internal_case_prod_conv :: by (simp only: internal_case_prod_def case_prod_conv) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; EXCLUDE §5.4(1): only/no base-simpset marker
L785/786 curry_conv :: by (simp add: curry_def) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L788/789 curryI :: by (simp add: curry_def) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L791/792 curryD :: by (simp add: curry_def) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L794/795 curryE :: by (simp add: curry_def) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L797/798 curry_case_prod :: by (simp add: curry_def case_prod_unfold) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L800/801 case_prod_curry :: by (simp add: curry_def case_prod_unfold) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L803/804 curry_K :: by (simp add: fun_eq_iff) => layer-simp ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L823/824 scomp_unfold :: by (simp add: fun_eq_iff scomp_def case_prod_unfold) => layer-simp ; direct pair translation ; include; excl=none known
L826/827 scomp_apply :: by (simp add: scomp_unfold case_prod_unfold) => layer-simp ; direct pair translation ; include; excl=none known
L829/830 Pair_scomp :: by (simp add: fun_eq_iff) => layer-simp ; direct pair translation ; include; excl=none known
L832/833 scomp_Pair :: by (simp add: fun_eq_iff) => layer-simp ; direct pair translation ; include; excl=none known
L835/836 scomp_scomp :: by (simp add: fun_eq_iff scomp_unfold) => layer-simp ; direct pair translation ; include; excl=none known
L838/839 scomp_fcomp :: by (simp add: fun_eq_iff scomp_unfold fcomp_def) => layer-simp ; direct pair translation ; include; excl=none known
L841/842 fcomp_scomp :: by (simp add: fun_eq_iff scomp_unfold) => layer-simp ; direct pair translation ; include; excl=none known
L856/857 map_prod_simp :: by (simp add: map_prod_def) => layer-simp ; direct pair translation ; include; excl=none known
L900/901 apfst_conv :: by (simp add: apfst_def) => layer-simp ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L903/904 apsnd_conv :: by (simp add: apsnd_def) => layer-simp ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L909/910 fst_comp_apfst :: by (simp add: fun_eq_iff) => layer-simp ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L915/916 fst_comp_apsnd :: by (simp add: fun_eq_iff) => layer-simp ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L921/922 snd_comp_apfst :: by (simp add: fun_eq_iff) => layer-simp ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L927/928 snd_comp_apsnd :: by (simp add: fun_eq_iff) => layer-simp ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L942/943 apfst_id :: by (simp add: fun_eq_iff) => layer-simp ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L945/946 apsnd_id :: by (simp add: fun_eq_iff) => layer-simp ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L954/955 apsnd_apfst_commute :: by simp => layer-simp ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L967/968 swap_simp :: by (simp add: prod.swap_def) => layer-simp ; direct pair translation ; include; excl=none known
L973/974 swap_comp_swap :: by (simp add: fun_eq_iff) => layer-simp ; direct pair translation ; include; excl=none known
L976/977 pair_in_swap_image :: by (auto intro!: image_eqI) => AUTO_TAC ; direct pair translation ; include; excl=none known
L988/989 bij_swap :: by (simp add: bij_def) => layer-simp ; analogue?=pred_set.BIJ_SWAP ; excl=pred_set.BIJ_SWAP if seeded/in layer ss
L1000/1002 split_pairs+split_pairs2 :: by auto => AUTO_TAC ; direct pair translation ; include; excl=none known
L1028/1029 SigmaI :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1031/1033 SigmaE :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1040/1041 SigmaD1 :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1043/1044 SigmaD2 :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1046/1047 SigmaE2 :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1049/1050 Sigma_cong :: by auto => AUTO_TAC ; analogue?=pred_set.SIGMA_CONG ; excl=pred_set.SIGMA_CONG if seeded/in layer ss
L1052/1053 Sigma_mono :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1055/1056 Sigma_empty1 :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1058/1059 Sigma_empty2 :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1061/1062 Sigma_insert :: by auto => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1064/1065 UNIV_Times_UNIV :: by auto => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1067/1068 Compl_Times_UNIV1 :: by auto => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1070/1071 Compl_Times_UNIV2 :: by auto => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1073/1074 mem_Sigma_iff :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1079/1080 Sigma_empty_iff :: by auto => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1082/1083 Times_subset_cancel2 :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1085/1086 Times_eq_cancel2 :: by (blast elim: equalityE) => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1088/1089 Collect_case_prod_Sigma :: by blast => BLAST_TAC ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L1094/1095 Collect_case_prodD :: by auto => AUTO_TAC ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L1097/1098 Collect_case_prod_mono :: by auto (auto elim!: le_funE) => AUTO_TAC ; direct pair translation; family?=pair.UNCURRY ; include; excl=none known
L1100/1103 Collect_split_mono_strong :: by fastforce => FASTFORCE_TAC ; direct pair translation ; include; excl=none known
L1109/1110 split_paired_Ball_Sigma :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1112/1113 split_paired_Bex_Sigma :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1115/1116 Sigma_Un_distrib1 :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1118/1119 Sigma_Un_distrib2 :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1121/1122 Sigma_Int_distrib1 :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1124/1125 Sigma_Int_distrib2 :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1127/1128 Sigma_Diff_distrib1 :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1130/1131 Sigma_Diff_distrib2 :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1133/1134 Sigma_Union :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1136/1137 Pair_vimage_Sigma :: by auto => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1153/1154 Times_empty :: by auto => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1156/1157 times_subset_iff :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1159/1160 times_eq_iff :: by auto => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1162/1163 fst_image_times :: by force => FORCE_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1165/1166 snd_image_times :: by force => FORCE_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1168/1169 fst_image_Sigma :: by force => FORCE_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1171/1172 snd_image_Sigma :: by force => FORCE_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1174/1175 vimage_fst :: by auto => AUTO_TAC ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L1177/1178 vimage_snd :: by auto => AUTO_TAC ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L1180/1182 insert_Times_insert :: by blast => BLAST_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1184/1185 sing_Times_sing :: by simp => layer-simp ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1193/1194 Times_Int_Times :: by auto => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1196/1198 image_paired_Times :: by auto => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1200/1201 Times_insert_right :: by auto => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1203/1204 Times_insert_left :: by auto => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1206/1207 product_swap :: by (auto simp add: set_eq_iff) => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1209/1210 swap_product :: by (auto simp add: set_eq_iff) => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1220/1221 subset_fst_snd :: by force => FORCE_TAC ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L1223/1224 inj_on_apfst :: by (auto simp add: inj_on_def) => AUTO_TAC ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L1226/1227 inj_apfst :: by simp => layer-simp ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L1229/1230 inj_on_apsnd :: by (auto simp add: inj_on_def) => AUTO_TAC ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L1232/1233 inj_apsnd :: by simp => layer-simp ; direct pair translation; family?=pair.FST/SND/PAIR_EQ ; include; excl=none known
L1241/1242 member_product :: by (simp add: product_def) => layer-simp ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1329/1332 bij_betw_map_prod :: by auto => AUTO_TAC ; direct pair translation ; include; excl=none known
L1364/1365 disjnt_Times1_iff :: by (auto simp: disjnt_def) => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1367/1368 disjnt_Times2_iff :: by (auto simp: disjnt_def) => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
L1370/1371 disjnt_Sigma_iff :: by (auto simp: disjnt_def) => AUTO_TAC ; direct pair translation; family?=pred_set.CROSS ; include; excl=none known
~~~

### src/HOL/String.thy

~~~text
L34/37 of_char_Char :: by (simp add: of_char_def) => layer-simp ; translation-gap: Isabelle Char/of_char/literal/code API has no type-for-type HOL4 constant family ; REGISTER translation-gap (2026-08-10)
L60/62 char_of_take_bit_eq :: by (simp add: char_of_def bit_take_bit_iff) => layer-simp ; translation-gap: Isabelle Char/of_char/literal/code API has no type-for-type HOL4 constant family ; REGISTER translation-gap (2026-08-10)
L64/66 char_of_char :: by (simp only: of_char_def char_of_def bit_horner_sum_bit_iff) simp => layer-simp ; translation-gap: Isabelle Char/of_char/literal/code API has no type-for-type HOL4 constant family ; EXCLUDE §5.4(1): only/no base-simpset marker
L68/70 char_of_comp_of_char :: by (simp add: fun_eq_iff) => layer-simp ; translation-gap: Isabelle Char/of_char/literal/code API has no type-for-type HOL4 constant family ; REGISTER translation-gap (2026-08-10)
L83/85 of_char_eqI :: by (simp add: inj_eq) => layer-simp ; translation-gap: Isabelle Char/of_char/literal/code API has no type-for-type HOL4 constant family ; REGISTER translation-gap (2026-08-10)
L87/89 of_char_eq_iff :: by (auto intro: of_char_eqI) => AUTO_TAC ; translation-gap: Isabelle Char/of_char/literal/code API has no type-for-type HOL4 constant family ; REGISTER translation-gap (2026-08-10)
L131/133 char_of_eq_iff :: by (auto intro: of_char_eqI simp add: take_bit_eq_mod) => AUTO_TAC ; translation-gap: Isabelle Char/of_char/literal/code API has no type-for-type HOL4 constant family ; REGISTER translation-gap (2026-08-10)
L135/137 char_of_nat :: by (simp add: char_of_def String.char_of_def drop_bit_of_nat bit_simps possible_bit_def) => layer-simp ; translation-gap: Isabelle Char/of_char/literal/code API has no type-for-type HOL4 constant family ; REGISTER translation-gap (2026-08-10)
L178/180 card_UNIV_char :: by (auto simp add: UNIV_char_of_nat card_image) => AUTO_TAC ; direct char/cardinality translation; proof lead=string.UNIV_IMAGE_CHR_count_256 ; include; excl=none known
L344/355 char_of_integer_code :: by (simp add: bit_cut_integer_def char_of_integer_def char_of_def div_mult2_numeral_eq bit_iff_odd_drop_bit drop_bit_eq_div) => layer-simp ; translation-gap: Isabelle Char/of_char/literal/code API has no type-for-type HOL4 constant family ; REGISTER translation-gap (2026-08-10)
L357/363 integer_of_char_code :: by (simp add: integer_of_char_def of_char_def) => layer-simp ; translation-gap: Isabelle Char/of_char/literal/code API has no type-for-type HOL4 constant family ; REGISTER translation-gap (2026-08-10)
L728/730 anon_L728 :: by simp => layer-simp ; translation-gap: Isabelle Char/of_char/literal/code API has no type-for-type HOL4 constant family ; REGISTER translation-gap (2026-08-10)
L919/921 abort_cong :: by simp => layer-simp ; translation-gap: Isabelle Char/of_char/literal/code API has no type-for-type HOL4 constant family ; REGISTER translation-gap (2026-08-10)
~~~

## Source-side exclusions outside the catalog

The scan-accounting columns are authoritative for commands omitted
from the catalog:

- by-other covers methods outside §5.3, including rule, metis, meson,
  induction, transfer automation, and simplifier variants such as
  simp_all.
- structured/apply/oops/unknown covers proof blocks, apply scripts,
  abandoned examples, and the few declarations whose proof terminator
  is not recoverable as a single outer command.
- The catalog's thirteen modifier exclusions are:
  Set.thy:660,1095,1116,1223;
  List.thy:2232,2512,3933,7242,7812;
  Map.thy:936; Product_Type.thy:628,772; and String.thy:64.
  These fail §5.4(1), so they do not get shortfall-register entries.
- Classical Pelletier overlap exclusions and exact duplicates fail
  §5.4(3), so they likewise do not get shortfall-register entries.
- Only rows explicitly marked REGISTER translation-gap fail §5.4(2).
  Each must be copied to the relevant family's register if the
  implementation retains the present translation assessment.

## Completion checks for corpus construction

For every include row, the corpus implementation still has to
construct and typecheck the HOL4 term, run family-wide aconv
deduplication, decide whether each analogue? really is
statement-equal, and compute effective exclusions against the actual
seeded/simplifier context. A failed analogue guess falls back to the
listed direct translation; it is not a license to strengthen or weaken
the source statement. A failed direct translation becomes a dated
translation-gap entry rather than disappearing.
