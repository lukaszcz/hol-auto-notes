# The A1 class read out, 2026-09-22

The 15 goals whose shortfall record says the theorem that closes them is
the goal.  Measured with `focus` + HOLBENCHDIAGNOSTICS after the port to
context-passing tactics (`6099df52d`); the static reading that preceded
the run is kept only where the run confirmed it.

## Reading the diagnostics

"Excluded ambient simp analogues: []" does **not** mean nothing was
withheld.  That line covers HOL4's own simpset only.  An ambient rule
the translation declares is withheld by leaving it out of the compiled
recipe, which the line never shows: `map_L887`'s recipe lacks
`source_map_add_find_right` while `string_L728`'s carries it, and that
absence is the whole of `map_L887`'s record.

`theorem_is_goal` (benchLib.sml:572) also compares modulo the
definitional context, so a fact that becomes the goal once a translation
constant is unfolded is withheld too.  That is what happens to
`list_L6444`.

## Measured, per goal

| goal | withheld | method | outcome | search |
|---|---|---|---|---|
| list_L1921 | cited `source_set_conv_nth` | AUTO | residual `MEM x xs \|- ?i. i < LENGTH xs /\ EL i xs = x` | expansions=3 |
| list_L2740 | ambient `list$ZIP`, `rich_list$ZIP` | simp | goal unchanged | none |
| list_L8167 | cited `list$EVERY_MEM` | simp | goal unchanged | none |
| list_L8642 | cited `source_set_map` | simp | `!e. (?i. MEM i xs /\ e = f i) <=> MEM e (MAP f xs)` | none |
| list_L8660 | cited `symmetric(CARD_LIST_TO_SET_EQN)` | simp | goal unchanged | none |
| list_L9013 | citation unrepresented | BLAST | timeout 30.4s | 17078 branches, depth 18, 37657 inferences |
| list_L6444 | cited `source_sort_key_stable`, the goal modulo the other citation | simp | residual *is* `source_sort_key_stable` | none |
| list_L6761 | cited `source_strict_sorted_equal_unique` | simp | uniqueness of two strictly sorted listings | none |
| list_L8683 | `source_list_ex1_def` is the goal | simp | goal, one side unfolded | none |
| map_L887 | ambient `source_map_add_find_right` | FASTFORCE | raises `Tactical.FAIL_TAC: NO_TAC` in 0.267s | expansions=3 |
| option_L361 | ambient `option$IS_NONE_EQ_NONE` | AUTO | `IS_NONE x \|- x = NONE` | expansions=3, 2 branches |
| string_L728 | `source_Literal_prime_def` is the goal | simp | goal unchanged | none |
| set_L1844 | ambient `pred_set$CHOICE_SING` | simp | goal unchanged, 0.104s | none |
| set_L1988 | ambient `pred_set$DISJOINT_INSERT` | simp | pointwise equivalence | none |
| set_L1991 | ambient `pred_set$DISJOINT_INSERT'` | simp | pointwise equivalence | none |

## What the run refuted

- **Seeding `CHOICE_DEF` is not a candidate.**  The recipe already
  carries it: `simp[rewrite(pred_set$CHOICE_DEF), ...]`.  The name table
  answers Isabelle's cited `the_elem_def` with it.  It is a conditional
  membership, so as a rewrite it never reaches `CHOICE {x}`; the library
  proof uses it forward under `MATCH_MP`, and the assigned method is
  simp, which does no forward step and no search (expansions=0).  The
  existing record was right and my static reading was wrong.
- **Seeding the two `CARD_LIST_TO_SET` lemmas buys nothing under simp.**
  `nub_set` is stated left to right and the conditional card equation
  wants `ALL_DISTINCT xs`, which is false for the goal's `xs`.  The
  library route needs backward chaining, i.e. a search the source method
  does not use.

## What the run showed that the records do not

- `list_L6444`'s residual is exactly the statement of the fact its
  method cites.  Both citations are represented; the definitional one
  (`source_stable_sort_key_def`) is in the recipe and the content one is
  withheld because unfolding the first turns it into the goal.  The
  shortfall class is correct but the record does not say the residual is
  the citation itself.
- `list_L9013` is not a quiet failure.  BLAST searches 17078 branches to
  depth 18 and times out, where the record reads as though no search is
  attempted.
- `map_L887` raises out of the tactic rather than returning a residual.
  Whether that predates the context port cannot be told from here; the
  accounting is unaffected, the goal counts as the limitation it always
  did.

## Standing conclusion

Three of the fifteen are closed off by construction (`list_L2740`,
`list_L8683`, `string_L728`, and `list_L6444` joins them once the
unfolding is taken into account): what is withheld is a definition or a
fact that is the goal modulo one.  Four need an induction the assigned
method never takes (`list_L1921`, `list_L8167`, `list_L8642`,
`list_L9013`).  The rest fail because the source method is `simp` and
the HOL4 route is not a rewrite: forward use of a conditional fact
(`set_L1844`), first-order reasoning on a pointwise equivalence
(`set_L1988`, `set_L1991`), backward chaining (`list_L8660`,
`list_L6761`), a case analysis (`option_L361`), or a claset step
(`map_L887`).  None of them is closed by a rule this layer could declare
without declaring the goal.
