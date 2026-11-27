# Phase D: what the "list relation lifting" class really is

Measured 2026-08-24 with

    HOLSELFTESTLEVEL=2 HOLBENCHNOBATTERY=1 HOLBENCHFAMILY=listmap \
    HOLBENCHGOAL=<the nineteen ids> HOLBENCHPROGRESS=1 \
    HOLBENCHDIAGNOSTICS=<file> bin/hol --maxheap 40000 run focus

Every one of the nineteen ran with its own recipe; none had an ambient
analogue excluded (`Excluded ambient simp/claset analogues: []`
throughout).  The record's note -- "LIST_REL, LLEX and SHORTLEX carry no
claset rules, so the goal is never decomposed" -- is wrong twice over:
LIST_REL carries five `[iff]` seeds in `listAutoSeedScript`, and the
class is not one cause but three.

## 1.  The Isabelle fact translates onto the goal, so it is withheld (7)

`benchDerive.without_self` drops a recipe fact that is the goal
restated, and `PARITY.md`'s "Facts the measurement withheld" already
names these:

    list_L7387_lexord_same_pref_if_irrefl  source_lexord_append_prefix_iff
    list_L7508_lexord_trans                source_lexord_partial_trans
    list_L7537_lexord_irrefl               source_lexord_irreflexive
    list_L7716_lexordp_conv_lexord         source_lexordp_def
    list_L7752_lexordp_eq_conv_lexord      source_lexordp_eq_def
    list_L8259_anon_L8259                  source_listrel1p_def
    list_L8273_anon_L8273                  source_lexordp_code_def

The four `_def` rows are the sharpest: the translation *defines*
`source_lexordp` as `source_lexord`, and the corpus goal asks to prove
that equation.  Isabelle defines `lexordp` inductively and proves
`lexordp_iff`, so its goal has content; ours is its own definition, and
the measurement correctly refuses to hand it over.  Residues are the
untouched statement at `expansions=0`.  No engine can close these; the
defect is in the translation.

The three lemma rows are the same shape one level up: the translation
states the lemma exactly as the goal states it, so the lemma is
withheld and what remains needs induction.

## 2.  The fact is translated with a stronger premise than Isabelle's (3)

    list_L7394_lexord_append_left_rightI
    list_L7398_lexord_append_leftI
    list_L7401_lexord_append_leftD

`lexord_same_pref_iff` maps to `source_lexord_append_prefix_iff`, whose
premise is a global `irreflexive relation`.  These three goals assume no
irreflexivity, so the premise cannot be discharged and the fact never
applies -- `expansions=0`, residue the untouched goal.  Whether the
translated premise is faithful cannot be checked here: the Isabelle
sources are not in this environment.

## 3.  Genuine reasoning gaps (9)

    list_L7300  xs <> [] |- SHORTLEX relation' [] xs
    list_L7304  ~(LENGTH xs < LENGTH ys), SHORTLEX r xs ys |- LENGTH xs = LENGTH ys
    list_L7256  the same, plus  LENGTH xs < LENGTH ys |- SHORTLEX r xs ys
                and  LLEX r xs ys, LENGTH xs = LENGTH ys |- SHORTLEX r xs ys
    list_L7318  SHORTLEX relation' xs ys |- LENGTH xs <= LENGTH ys
    list_L7508  transitive r, LLEX r ys zs, LLEX r xs ys |- LLEX r xs zs
    list_L3089  LIST_REL append, untouched at expansions=0
    list_L9009  NULL xs, LIST_REL r xs ys |- NULL ys  (and converse)
    list_L7922  WF (source_listrel1 r) <=> WF r
    list_L7995  equiv domain r ==> equiv (lists domain) (LIST_REL r)

The four SHORTLEX residues are all the same missing link: `listTheory`
characterises SHORTLEX by constructor cases (`SHORTLEX_THM[simp]`,
`SHORTLEX_NIL2[simp]`) and separately by length (`LENGTH_LT_SHORTLEX`,
`SHORTLEX_LENGTH_LE`), and nothing ambient connects the two.  Isabelle
closes these from `lenlex_def`, which *is* the length characterisation.

## Why the obvious seed is not admissible

Declaring `LENGTH_LT_SHORTLEX` and `SHORTLEX_LENGTH_LE` as claset seeds
would close `list_L7318` -- whose statement is `SHORTLEX_LENGTH_LE`
itself, wearing the `source_lenlex` wrapper.  Nothing would flag it:

  - the per-goal ambient exclusion in `benchLib.prepare_goal` compares
    with `theorem_is_goal`, which is syntactic, and the goal says
    `source_lenlex` where the seed says `SHORTLEX`;
  - A1's semantic `recognition_route` is run over `supplied_theorems`
    -- the recipe's arguments -- not over ambient seeds.

So a seed can close a translated goal by recognition and no detector
sees it.  That is a hole in the detectors, not a licence.
