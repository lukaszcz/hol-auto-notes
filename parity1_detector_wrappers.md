# Reading a rule and a goal under the translation's wrappers

Working record for steps 1--4 of `PLAN_parity_1.md`.  Measured
2026-08-25, level 2, one process per family, `HOLBENCHNOBATTERY=1`.

## The hole

A1 asked whether a candidate rule states the goal by comparing the two
terms **as written**.  A corpus goal wears the translation's constants
(`source_lenlex`, `source_stable_sort_key`, ...) and a library rule
wears HOL4's, so a rule that stated a goal through its wrapper was
invisible to the comparison.  `source_lenlex` *is* `SHORTLEX` by
definition; the detector could not see it.

The sweep was also narrower than the question it exists to ask: it ran
over a recipe's own arguments and never over the ambient context ---
which every goal is handed, and which a seed declaration enters.  That
is the channel a step-5 seed would travel down.

## What replaced it

`benchLib.theorem_is_goal` compares under the translation's definitions
as well.  Only the **one-constant** definitions count --- every clause
heading on the same constant, which is what a wrapper and an Isabelle
`fun` definition look like.  A `define_new_type_bijections` theorem is
equational and registered as a definition, but its clauses relate two
constants; reading it as an unfolding would make every fact one rewrite
away from a goal count as stating it.

Two guards on the unfolding itself:

- bounded at five passes, so a pathological definition cannot diverge;
- a reading that collapses to `t = t` is discarded --- a vacuous
  statement matches every other one, so it would report everything.

`benchGuards` runs the same detector over the claset and the simpset,
judging each candidate against a control that **already has** the
definitions the goal's wrapper needs.  What is reported is therefore
the rule that makes the goal trivial, not the unfolding that lets the
rule apply.

## Coverage hole found in the process

`benchGuards.ambient_findings` could be deleted from
`recognition_findings` and no test went red: collecting the candidates
was tested, consulting them was not.  The new selftest takes its
witness from the **live claset** --- the set the sweep actually reads
--- rather than from a rule the seeds happen to declare, so it does not
rot when the seeds change.  It works because `recognition_route_with`
short-circuits on `theorem_is_goal`, and the goal it is handed is the
rule's own conclusion.

## What the strengthened detector cost and gained

Six List citations stated their own goals under the new reading.  Each
is **repaired against the pinned commit `f7e02b7e`**, not dropped:

| Goal | Repair |
|---|---|
| `lexord_def` | resolves to the comprehension at `List.thy:7361`, which HOL4 has as a theorem about `LLEX`, not as its definition |
| `lexord_same_pref_iff` | to the statement Isabelle proves at 7385, not a weakened variant |
| `lexord_irrefl` | to the statement at 7474 |
| `lexordp`, `lexordp_eq` | defined **inductively** as at 7612 / 7627, with `lexordp_iff`, `lexordp_eq_refl`, `lexordp_eq_antisym`, `lexordp_conv_lexordp_eq` derived |
| 7716, 7752 | gain the `StrongLinearOrder` premise their `linorder` context carries --- which is what makes the two orders agree at all |

The `code_unfold` lemmas at 8259 and 8273 say a set-encoded relation and
its predicate encoding agree.  HOL4 has only the predicate encoding, so
both sides translate to **one** term and nothing of the source result
survives.  They leave the executable corpus as `TranslationGap`s; the
selftest pins that set by identifier, so a *new* gap is still a failure.

## Ordering fix

A recipe's ambient context now goes last.  Where two arguments rewrite
the same constant the earlier one wins, and the translation's own
wrapper for a constant would otherwise fire before the fact the source
method named about that constant.  A method that names a fact has said
which one applies; the ambient set is what it did **not** name.

## Result

Five of six families were unchanged.  Only List/map moved: **+8, -1**, so 349 of 604 becomes 356 of 602.

The eight gains are the six repaired lexord/lexordp citations
(7387, 7394, 7398, 7537, 7716, 7752) plus
`list_L4322_distinct_adj_conv_nth` and
`list_L441_strict_sorted_imp_sorted`, each of which had a fact
withheld that only stated the goal as written.

The loss is `list_L6444_stable_sort_key_sort_key`, and it is the
designed behaviour, not a regression.  Its method is
`by (simp add: stable_sort_key_def sort_key_stable)`; the residual
shows `source_stable_sort_key` already unfolded, leaving exactly
Isabelle's `sort_key_stable`.  The cited fact *is* the goal under the
wrapper, so A1 correctly withholds it.

| Family | Solved | Goals |
|---|---:|---:|
| Classical | 25 | 25 |
| Sets | 311 | 353 |
| List/map | 356 | 602 |
| Linarith | 46 | 46 |
| Presburger | 34 | 34 |
| Algebra | 8 | 10 |
| **Total** | **780** | **1,070** |

Previously 773 of 1,072.  The executable total falls by two because
8259 and 8273 became `TranslationGap` records.

## Ablations (§1.5)

Run **separately**, because ablating the definitional context also
perturbs `ambient_candidates` and running both at once would confound
the evidence.  Each went red on exactly its own test; both restored;
`grep ABLATION` clean; final level-0 run **124 OK / 0 FAILED**.
