# Phase D root cause 1 — a negated goal had no assumption occurrence

Date: 2026-08-22.  Engine: `src/auto/blast`.

## Symptom

Branches carrying a complementary pair stayed open and `BLAST_TAC`
reported no proof.  The Phase C classification blamed the corpus
("blast set rule forms: BLAST_TAC has no Isabelle-style set
introduction and elimination rules"), which was wrong: 70 of the 78
registered Sets shortfalls have no excluded ambient analogue at all,
so the A1 exclusion was never what blocked them.

## Root cause

A `*Goal*` formula is the branch's conclusion, not one of its
assumptions, so it carries no assumption token — the port states the
invariant itself: "Goal formulae have no token until DeferGoal
performs ccontr."

When a rule whose premises carry a goal fires, `negGoals`/`mapNegLits`
turn the goals the branch already holds into their negations.  The
negation inherited `token = NONE`, so `tryTrackedCloseWith`'s
`reconstructible` test refused every close that needed its assumption
position.

Instrumented evidence (a debug build printing each negation site and
its token) on the minimal reproducer

    x IN A /\ (b \/ c) |- (x IN A /\ b) \/ (x IN A /\ c)

showed both offending negations at the safe-rule site, with the
acted-on formula *not* being the goal: an elimination rule whose
premise carries the goal fired while `x IN A` sat parked in `lits`.

## Fix

Contrapose lazily, at the negation point.  When a rule about to fire
has a goal-bearing premise and the branch still holds a token-less
goal, `blastSearch` now emits `DeferGoal` first, gives the negation a
fresh token and an assumption-model entry at the front of the model
(where ccontr puts it), rolls back the unification and restarts on the
contraposed branch, where the same rule re-selects.  Both the safe and
the unsafe rule paths do this.

The alternative — contraposing every goal in `fallback` — also closed
these goals but was rejected by the owner: it makes every proof that
does not close immediately by assumption open with ccontr, changes the
search space corpus-wide, re-signs four pinned script expectations,
and diverges from Isabelle's blast, which keeps `*Goal*` markers.

## Evidence

- Reproducer proves, kernel-checked through `validation []`.
- `src/auto/blast/selftest.sml` gains "a parked goal's negation can
  close a branch" on a non-benchmark goal.
- Blast selftest green with **no pinned expectation changed**.
- Ablation (§1.5): `contraposing` forced false behind an `ABLATION`
  marker fails exactly that test; restored tree is green and no marker
  remains.
- Dev gate `bin/build -t --seq=tools/sequences/upto-auto`: EXIT=0.
- Level-2 benchmarks selftest (the exact solved set and the exact
  shortfall records, both directions): EXIT=0, zero failures.

## Corpus result

Whole-corpus re-measurement (`genparity`, which regenerates
`src/auto/PARITY.md`):

| | before | after |
|---|---:|---:|
| Solved by the assigned tactic | 734 | **760** |
| Solved under Isabelle's own ambient set | 701 | **727** |
| Assigned-tactic limitations (shortfalls) | 338 | **312** |
| Sets solved | 275 | 298 |
| List/map solved | 346 | 349 |

No family regressed.  The "goals another tactic would have closed"
table falls with it (AESOP_TAC 47 -> 27, AUTO_TAC 24 -> 21): those
goals are now closed by the assigned tactic itself.

## Records updated

- `benchSetShortfalls.sml`: 23 solved records removed.  The 43-goal
  `blast set rule forms` class is split by what the measurement shows:
  `excluded characterisation` (4 -- the only Sets goals where rule A1
  is really the blocker), `set comprehension rule forms` (6 -- the
  pred_set seeds declare no analogue of Isabelle's `mem_Collect_eq
  [iff]`, verified by grep), and `blast set rule forms` (18), whose
  note now records that the earlier attribution was wrong for them.
- `benchLibraryShortfalls.sml`: 3 solved `product_type` records
  removed from `Sigma and Times rule forms`.

## Next root cause

Set comprehension: the claset has no rule taking `x IN {y | P y}` to
`P x`.  Six Sets shortfalls name it directly, and
`membership against predicate application` (4 more) is adjacent.
