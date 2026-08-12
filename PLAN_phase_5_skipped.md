# Plan (phase 5): linarith cleanups deferred by the `/simplify` pass

Date: 2026-08-03. Branch: `isabelle-tactics` (off `origin/develop`).
Scope: `src/auto/linarith/**`, `src/auto/clasimp/selftest.sml`,
`src/auto/aesop/selftest.sml`, and one guard in `src/real/RealField.sml`.

A `/simplify` review of the linarith branch produced findings across four
angles (reuse, simplification, efficiency, altitude).  The mechanical ones
landed in the working tree on top of `1ebcc7401`.  This plan covers what was
deferred: items that needed an owner decision, a new mechanism, or a
behaviour change with a corpus re-baseline.

Line references are against the working tree at `1ebcc7401` **plus** the
applied `/simplify` edits (the tree in which `mk_norm_conv`,
`refute : ... -> tactic option` and `fwd_prove`-via-`refute_tac` already
exist).

---

## Ground rules

- **Strength never regresses.**  This layer is judged by resulting tactic
  strength.  Any change that could narrow what a public entry closes is
  gated on the full `linarithCorpus` run (54 goals across `linarith/` and
  `linarith/instances/`), not just the unit assertions.
- **No new global mutable state without a stated invalidation rule.**  A
  memo is acceptable only where the thing memoised is a pure function of a
  registration (recompute never needed) or of a table with an explicit
  change signal.
- **Behaviour changes get a failing-first regression test**, written and
  observed failing before the fix, per the layer's testing guidelines.
- **Do not use wall-clock thresholds as CI assertions.**  An efficiency fix
  is established by a functional-equivalence test plus, where the claim is
  about work avoided, a development-only counter — not a timing gate.
- Land each item below as its own commit so it can be measured and reverted
  independently.
- Test gate per commit: `Holmake` + `./selftest.exe` in every touched
  directory, then `bin/build -t --seq=tools/sequences/upto-auto`.
  `linarith/instances/` is post-boss and **not** in `upto-auto`; it must be
  built and run separately.  `bin/build -F -t` at the end of the phase.

---

## Owner decisions settled for this plan

| # | Question | Decision |
|---|----------|----------|
| D1 | Cancellation layer: reuse `GenRelNorm`, or one-pass `cancel_common`? | **One-pass `cancel_common`** (F1) |
| D2 | How to stop re-deriving static data? | **Precompute at registration; generation counter only for the mutable tables** (F2) |
| D3 | `injection_arg` supportedness: derive from `hom`, or fix the complement? | **Exhaustive-by-construction complement** (F6) |
| D4 | `check_registered`: gate, warn, or move to the failure site? | **Move the check to the failure site** (F4) |

D1 rejects instantiating `GenRelNorm` for now.  It is the better algorithm
(coefficient-wise, so it cancels `2*x` against `3*x`, which `aconv` matching
cannot), but `opr` and `rwt` are baked into `RelNorm_Input`, so a relation
cannot be a parameter: it would need 12 instantiations (4 carriers × 3
relations) and a corpus re-baseline for the stronger normal form.  That is a
strength-parity task, recorded in "Not in scope" below, not a cleanup.

D3 likewise rejects the semantically better fix for now, for the same
reason: deriving supportedness from the `hom` data is *narrower* than
today's behaviour and would change which injections survive decomposition.

---

## F1 — One-pass cancellation (HIGH)

### Where

`linarithCancel.sml:33` (`common_summand`), `:56` (`ac_equality`),
`:73` (`cancel_common`), and `:107` (`mk_norm_conv`, which applies it under
`REPEATC`).

### Problem

`cancel_common` removes exactly **one** `aconv`-identical summand per call
and is driven by `REPEATC`.  Each iteration calls `ac_equality` on *both*
full sides — an `AC_CONV` search, or the instance's additive canonicaliser
via `ac_fallback`.  For k common summands over sides of n summands that is
2k full AC normalisations where 2 would do.  This sits inside
`mk_norm_conv`, which runs once per `Added` node of every certificate, i.e.
the replay inner loop.

### Fix

Replace the one-at-a-time contract with a whole-multiset one:

1. Generalise `common_summand` to `common_summands : term list -> term list
   -> (term list * term list * term list) option`, returning
   `(common, left_rest, right_rest)` in one pass.  Keep the existing
   multiset semantics (`Term.aconv`, one removal per occurrence) so a
   summand repeated on both sides cancels the right number of times.
2. `cancel_common` proves the two rearrangements
   `left = common_sum + rest_l` and `right = common_sum + rest_r` with one
   `ac_equality` each, builds the same
   `MK_COMB (AP_TERM operator left_thm, right_thm)`, then peels the k
   cancellations with `REWR_CONV cancel` alone — no further AC search.
3. `mk_norm_conv` drops the `REPEATC`.

`ac_ops` is unchanged; the four instances are unchanged.

### Risk and gate

The normal form must be identical, not merely equivalent — replay compares
`Thm.concl` against `boolSyntax.F`/`T` by `aconv`.  Gate: the whole
`linarith` and `linarith/instances` selftests, with particular attention to
the golden `Added`/`Multiplied` replay assertions and the
`a doubly scaled row replays to falsity` case.

Add a development-only counter of `ac_equality` calls per `norm_conv`
invocation and assert it is 2 for a relation with three common summands,
where it is currently 6.

---

## F2 — Stop re-deriving static data (HIGH)

### Where

- `linarithReplay.sml:61` (`implications`), reached from `:76`
  (`first_match`) for every rule on every match attempt.
- `linarithReplay.sml:113` (`injection_rewrites`) and `:122`
  (`rewrite_injections`), rebuilt per `Added` node and per
  `normalize_final`.
- `linarithLib.sml:298` (`split_rules`), which derives a theorem per rule
  and then feeds `splitLib.SPLIT_TAC`'s net builder, once per
  `CFG_LINARITH_TAC` invocation.

### Problem

`implications` runs `SPEC_ALL` + `EQ_IMP_RULE` + two `GEN_ALL`s, producing
two throwaway theorems, and is called afresh for each of the four
`add_mono` rules on each `Added` node; `apply_mult_rule` calls it twice per
rule.  `normalize_injections` recomputes every registered injection's
oriented rewrites *and* rebuilds
`TOP_DEPTH_CONV (FIRST_CONV (map REWR_CONV rewrites))`, redoing all of
`REWR_CONV`'s pattern precomputation, once per `Added` node.

Every input is fixed at `register_instance` / `register_injection` time.

### Fix (per D2)

**Part A — derived-from-registration data moves into the registry.**

`linarithData` keeps a private derived record alongside each public entry.
The public `linarith_instance` and `linarith_injection` types do **not**
change; `register_instance`/`register_injection` compute the derived forms
and store them, and new accessors expose them:

```sml
(* Derived once at registration.  These are pure functions of the entry,
   so there is no staleness question and no invalidation rule. *)
val instance_add_mono_imps : linarith_instance -> thm list
val instance_mult_mono_imps : linarith_instance -> thm list
val injection_rewrite_conv : linarith_injection -> conv
val all_injection_rewrite_conv : unit -> conv
```

`linarithReplay` then calls these instead of `implications` /
`injection_rewrites`.  `implications` stays as the private derivation used
by `register_instance`.

`all_injection_rewrite_conv` is the concatenation over all registered
injections; it *is* registry-dependent, so it belongs in Part B.  Keep it
there and have Part A expose only the per-injection conversion.

**Part B — a generation counter for the mutable tables only.**

```sml
(* Bumped by register_instance, register_injection, and every [arith] /
   [arith_split] table update.  The only things memoised against it are
   derived from those mutable tables; data derived from a single
   registration is precomputed in Part A instead. *)
val generation : unit -> int
val memo : (unit -> 'a) -> unit -> 'a
```

`memo f` recomputes when `generation ()` differs from the value recorded at
the last call.  Apply to:

- `all_injection_rewrite_conv`;
- `linarithLib.carrier_nnf_rewrites` and the `Rewrite.REWRITE_RULE` built
  from it (the `/simplify` pass already hoisted this to once per tactic
  invocation; the memo makes it once per registry state);
- `linarithLib.split_rules` **only for the `extra = []` case**.  With a
  non-empty `extra` the result depends on the caller's arguments, which are
  not part of the generation key; those calls stay uncached.  Cache the
  `[]` case and append the caller's derived `extra` forms to it.

### Risk and gate

The failure mode is a stale memo, which shows up as a rule silently not
firing.  Add a regression test that registers a fresh instance mid-session
and asserts the newly registered `nnf_rules` and `pre_split` take effect on
the very next tactic call — the existing
`load-time registration warns and does not duplicate entries` test is the
natural place to extend.

---

## F3 — Quadratic row construction (MEDIUM)

### Where

`linarithSolve.sml:309` (`coeff`), `:314` (`mklineq`), `:426`
(`atoms_of_decomps`).

### Problem

`mklineq` computes `List.map (coeff lhs) atoms` per side, and `coeff` is a
`List.find` with `Term.aconv` over the polynomial: O(A · |poly|) per side
per row, so O(R · A²) `aconv` calls to build one system.
`atoms_of_decomps` collects atoms with `Lib.op_mem Term.aconv`, another
O(A²).

### Fix

Build a `Termtab` atom → index once per system and scatter each
polynomial's coefficients into it:

- `atoms_of_decomps` accumulates into a `Termtab` for membership while
  keeping the existing list for order.  **The atom order is load-bearing** —
  the signature comment says every row of one split system must come from
  this one function — so the returned list must be unchanged, element for
  element.
- `mklineq` takes the prebuilt index instead of the atom list, and builds
  each row by scattering `(atom, coeff)` pairs into an array of width A,
  then converting once to the `Arbint.int list` the `Lineq` constructor
  still holds.

`Lineq` keeps `Arbint.int list`.  Converting it to a vector would be
faster in `elim`'s per-pivot `List.nth`, but the list is in
`linarithSolve.sig` and is pattern-matched throughout `selftest.sml`
(`Lineq (zero, Le, [one], Asm 0)`); that churn is not worth the remaining
O(V) scans, which are per row per round rather than A times per row.

### Risk and gate

Row order and coefficient order must be bit-identical, since certificates
index into them.  Gate: the golden certificate assertions
(`FM derives the expected unit-coefficient certificate`,
`FM records integer scaling in the certificate`) plus the two `first_pivot`
tests, which are sensitive to column order.

---

## F4 — Move the registry check to the failure site (MEDIUM, behaviour change)

### Where

`linarithLib.sml:8` (`load_hint`), `:13` (`relation_carrier`), `:39`
(`check_registered`), applied at `:150`, `:483`, `:520`, `:537`;
`linarithLib.sml:130` (`core`).
Test: `selftest.sml:1467-1501`.

### Problem

`check_registered` runs on the goal's conclusion *before* `CCONTR_TAC`,
`filter_relevant` and the search.  `relation_carrier` guesses a carrier from
pure syntax — any equality at a non-bool type, or any binary application
with same-typed non-bool arguments and a bool result — and if that type has
no registered instance the tactic raises.

Two defects:

1. The hint `" (load intLinarith / realLinarith / ratLinarith?)"` hardcodes
   a roster of three instance structures.  A fourth carrier makes it wrong
   and nothing catches that.
2. **The gate refuses goals the search would close.**  For

   ```
   [ x < 0 ]  |-  l1 = l2          (* x : num *)
   ```

   the assumptions are contradictory, so `CCONTR_TAC THEN filter_relevant
   THEN search` closes the goal; `check_registered` rejects it first,
   pointing the user at instance structures that cannot help.  This
   contradicts the sibling path: `linarith_solver` (`linarithLib.sml:703`)
   documents exactly this case as supported — *"Terms the guard rejects keep
   the direct forward call: they are the 'contradictory context proves
   anything' case"*.  The simpset path handles it; the tactic path refuses
   it.

### Fix (per D4)

1. **Failing-first test.**  Add to `selftest.sml`: `LINARITH_TAC []` closes
   `([`x < 0`], `l1 = l2`)` through `Tactical.VALID`, with `x : num` and
   `l1 l2 : 'a list`.  Observe it failing with the current message before
   touching the source.
2. Delete `check_registered` and its four call sites.  `relation_carrier`
   survives only as the input to the hint below; if nothing else uses it,
   fold it in.
3. In `core` — already the single place that reports "found no proof" and
   already the place that emits the level-2 diagnostics — append an
   unregistered-carrier hint when the conclusion's guessed carrier has no
   instance:

   ```sml
   fun unregistered_hint conclusion =
     case Option.mapPartial no_instance_for (relation_carrier conclusion) of
         NONE => ""
       | SOME ty =>
           " (no linarith instance for " ^ Parse.type_to_string ty ^
           "; registered: " ^ registered_carriers () ^ ")"
   ```

   with `registered_carriers` built from `linarithData.all_instances ()`,
   so the roster can no longer go stale.
4. Rewrite `selftest.sml:1467-1501`.  Keep the property it was actually
   protecting — *all five public entries report the same, stable message
   for an unregistered carrier* — but the expected message becomes
   "linear arithmetic found no proof" plus the registry-built hint.  Build
   the expected string from `all_instances ()` in the test too, so the test
   does not re-introduce a hardcoded roster.

### Risk and gate

Every public entry's failure message changes.  Nothing outside
`src/auto/linarith` matches on it (checked: the only other occurrences of
`no linarith instance` are `linarithReplay.sml:55` and `:460`, which are
replay-internal and untouched).  The five entries now run the search before
failing on a misapplied goal; that is the intended cost.

Gate: the new regression test, the rewritten message test, and the full
corpus — a goal that previously errored and now merely fails must not be
one the corpus counts as closed.

---

## F5 — One-pass equation pivot (MEDIUM)

### Where

`linarithSolve.sml:130` (`min_abs_coeff`) and `:215` (`elim`, the equation
branch).

### Problem

Three passes to find one pivot: `min_abs_coeff` folds every row for a
coefficient *value*; `Lib.pluck` re-scans the rows for one containing that
value; a local `index` re-scans that row's coefficients for the column.
Two of the three need handlers for states that cannot arise
(`"no coefficients"`, `"pivot coefficient vanished"`).

The comment documents the tie-break as "the one met first in row-then-column
order", but the code implements "the row-then-column-first *value* of least
magnitude, then the first row containing that value" — not the same rule
when two rows hold `c` and `~c`.

### Fix

One fold over `(row_index, col_index, |c|)` keeping the first on ties, then
split the row out by index.  This makes the code match the documented
tie-break by construction and removes both impossible-error paths.

Note this is **not** `Portable.plucki`: `plucki` returns the index of the
element in the list, i.e. the row, while the column index needed here is
into that row's own coefficient list.  The reuse suggestion naming it was a
false positive.

### Risk and gate

The tie-break is pinned by two tests —
`equations take priority and use the smallest coefficient`
(`first_pivot [p, eq, n] = SOME 1`) and
`inequality pivot minimizes Fourier-Motzkin blowup`.  If the corrected
tie-break changes either, the *comment* is what was wrong and the test
expectation is re-derived; record which in the commit message.

---

## F6 — Exhaustive-by-construction destructor complement (MEDIUM)

### Where

`linarithDecomp.sml:28` (`injection_arg`, the `supported` predicate at
`:36-69`).

### Problem

`supported` accepts a term unless it matches any of `dest_minus`,
`dest_neg`, `dest_div`, `dest_suc` — a hand-maintained complement of the
optional fields of the `dest` record, spelled as four nested
`case ... of NONE => NONE | SOME f => Lib.total f tm` blocks, five levels
deep.  Adding a destructor to `linarith_instance` and forgetting this site
silently changes which injections get dropped, with no type or test to
catch it.  That is the exact class of bug `b14cdc9ac` was fixing here.

### Fix (per D3)

Semantics stay as they are.  Move the enumeration next to the record it
enumerates:

```sml
(* Every optional operator of the carrier, as recognisers.  Defined here,
   beside the record, so that adding a destructor to linarith_instance is a
   compile error at one site rather than a silent change of meaning at the
   places that reason about the complement. *)
val compound_ops : linarith_instance -> (term -> bool) list
```

built by pattern-matching the whole `dest` record (not by `#field`
projection), so a new field forces the match to be updated.

`supported` becomes:

```sml
fun supported source tm =
  case Lib.total (#dest_plus (#dest source)) tm of
      SOME (l, r) => supported source l andalso supported source r
    | NONE =>
  case Lib.total (#dest_mult (#dest source)) tm of
      SOME (l, r) => supported source l andalso supported source r
    | NONE =>
      Option.isSome (Lib.total (#dest_lit (#dest source)) tm) orelse
      not (List.exists (fn recog => recog tm) (compound_ops source))
```

While here, collapse the five near-identical instance-lookup wrappers
(`linarithDecomp.sml:81-113`: `dest_mult`, `dest_div`, `dest_neg`,
`dest_lit`, `dest_suc`) into two combinators — one for the mandatory
destructors, one for the optional ones — taking the selector as a
parameter.  33 lines become about 8.

### Risk and gate

No behaviour change intended.  Gate: the injection tests in
`instances/selftest.sml` (`mixed num-to-int replay uses the registered
injection` and the nine siblings), plus
`num-to-int add homomorphism normalizes compound source terms` and its
three siblings, which are the ones that exercise `supported` directly.

---

## F7 — Decompose disjunction literals once (MEDIUM)

### Where

`linarithLib.sml:362` (`consistent`), `:377` (`disj_elim_tac`);
`linarithSolve.sml:461` (`prove`).

### Problem

`disj_elim_tac`'s `score` calls `consistent config literals disjunct` for
every disjunct of every disjunctive assumption, and `consistent` calls
`linarithSolve.prove`, whose first act is
`List.map (fn tm => (tm, decompose tm)) terms` over **all** literals.  With
D disjunctions of k disjuncts over L literals that is D·k·L decompositions
where D·k would do, and decomposition (`poly_acc`/`demult`) is the
term-traversal-heavy half of the solver.

### Fix

Split `prove` at the seam it already has:

```sml
(* prove decomposes its terms and calls this.  A caller that asks the same
   question repeatedly about one fixed literal set decomposes once and
   calls this directly. *)
val prove_decomposed :
  linarith_config -> (Term.term -> bool) ->
  (Term.term * decomp option) list -> Term.term ->
  bool * injust list option
```

`disj_elim_tac` decomposes `literals` once per call and passes the
decomposed list with the candidate disjunct consed on.

### Risk and gate

`prove` must remain literally `prove_decomposed` applied to the mapped
list, so the split is provably behaviour-preserving.  Gate: the disjunction
tests, especially
`full preprocessing filters relevance and flattens connectives` and the
split-limit assertions, which depend on `score`'s choice.

---

## F8 — Share the replay normalisation core (LOW)

### Where

`linarithReplay.sml:137` (`normalize_relation_sides`), `:378`
(`normalize_sides`), `:419` (`normalize_added`), `:435`
(`normalize_final`).

### Problem

All four are "find the instance, apply `norm_conv`", differing only in
whether they descend through a negation, whether injections are expanded
first, and how `UNCHANGED`/`HOL_ERR` are absorbed.  The last two
normalisation fixes on this branch each had to pick which of the four to
touch, and the choice is not visible from the names.

### Fix

Extract the mechanics, keep the names:

```sml
(* Apply an instance's norm_conv at the depth the conclusion needs: the
   sides of a relation sit one level deeper when it is negated. *)
fun normalize_at depth instance theorem = ...
```

with a `depth` of `Sides | Whole`, and one `absorb` wrapper for the
`UNCHANGED`/`HOL_ERR` handling.  The four public functions become
two-line compositions.

Deliberately **not** one function with three boolean flags: that is an
eight-way matrix with four live combinations, and the four call sites
genuinely mean different things.  The duplication is mechanical, not
conceptual.

### Risk and gate

Pure refactor.  Gate: the full replay golden suite.

---

## F9 — `mult_by_add` is linear in the multiplier (LOW)

### Where

`linarithReplay.sml:263`.

### Problem

`mult_by_add n` performs n−1 `add_thms` steps.  n is a Fourier–Motzkin
coefficient — a product of `lcm`s from `elim_var` and `integ` — so it is
unbounded.

This path is reached only when no `mult_mono` rule matches, which no
shipped instance triggers; but it **is** covered, by
`replay golden: Multiplied falls back to iterated addition`, which
registers a `mult_mono`-less num instance.

### Fix

Repeated doubling: `add_thms half half`, plus one `add_thms _ theorem` on
an odd bit.  O(log n) instead of O(n).

### Risk and gate

The intermediate theorem *shapes* change (a balanced sum rather than a
right-nested one), though the final normal form after `normalize_sides`
should not.  Gate: the golden fallback test, extended with a multiplier
large enough (say 12) that the doubling path is exercised at more than one
bit.

---

## F10 — Test-support duplication (LOW)

### Where

`src/auto/linarith/selftest.sml:11-15, 70-80, 1058-1065`;
`src/auto/linarith/instances/selftest.sml:3-27`;
`src/auto/clasimp/selftest.sml` and `src/auto/aesop/selftest.sml`
(the `with_*_arith_fact` helper, verbatim in both).

### Problem

`check`, `valid_closes`, `tactic_fails`, `normalized_rhs` and
`canonical_form` are redefined across the two linarith selftests, and
`linarithCorpus.sml:78` already contains a private `valid_closes`.  The
~25-line `with_*_arith_fact` helper is duplicated between clasimp's and
aesop's selftests.

### Fix

Promote them to `linarithCorpus`, which exists as the shared test-support
module and is already on the include path of all four directories.  Export
the helpers; delete the copies.

### Explicitly not doing

`same_type` is defined identically in `linarithData.sml:8`,
`linarithDecomp.sml:11` and `linarithLib.sml:11`.  `hol_type` is an
`eqtype` (`src/prekernel/FinalType-sig.sml:4`), so `Type.compare (a,b) =
EQUAL` and `a = b` are equivalent, and the instances already use `=`.
Three one-line private helpers is normal SML; neither exporting one nor
inlining `=` is an improvement worth the churn.

---

## F11 — `QCHANGED_CONV` in the `computeLib` guard (LOW)

### Where

`src/real/RealField.sml:457` (`add_reduce_conv`).

### Problem

The branch added `CHANGED_CONV` to every `computeLib.add_conv` entry, so a
registered conversion cannot report success without changing its term and
send `CBV_CONV` round the same term forever.  `CHANGED_CONV` catches a conv
that *returns* an unchanged term but lets one that *raises* `UNCHANGED`
escape into `CBV_CONV`.  The established idiom for this guard,
`patternMatchesLib.sml:990`, uses `QCHANGED_CONV`, which catches the raise
but not the return.

### Fix

`QCHANGED_CONV (CHANGED_CONV conv)` — both modes, keeping the property the
commit was defending.  One word plus a note in the existing comment.

### Risk and gate

`src/real` is outside `src/auto`, so this one needs `bin/build -F -t`, not
just `upto-auto`.  `src/real/selftest.sml` already carries the regression
this branch added for the diverging `REAL_RAT_REDUCE_CONV`.

---

## F12 — Small residue (LOW, one commit)

Findings that need no design decision.  Bundle them.

- `linarithLib.sml:91-102` vs `:103-118` — `simple_argument` and
  `full_arguments` restate the same six-line
  `is_Split` / `destSplit` / `check_asm_split` block.  Extract one
  `classify_split_argument`.
- `linarithLib.sml:533` (`LINARITH_CONV`) and `:560` (`CTXT_LINARITH`)
  restate the same prove-or-disprove ladder.  Extract
  `decide function prove tm`; `CTXT_LINARITH` keeps its applicability guard
  and its `F` short-circuit around it.
- `linarithSolve.sml:360` (`is_neq`), `:522`
  (`linarithReplay.is_disequality`) and `mklineq`'s four disequality arms
  test **both** encodings of a disequality, but `linarithDecomp.decomp`
  canonicalises `~(x = y)` to `REL_NEQ` with `negated = false`, so
  `REL_EQ ∧ negated` never arrives.  State the invariant in
  `linarithSolve.sig` and collapse the dead arms.
- `linarithReplay.sml:11` (`nth`) is `List.nth` on the assumption list,
  O(|asms|) per `Asm` leaf, and certificates repeat assumptions.  Convert
  once to a `Vector` in `mkthm`.
- `linarithReplay.sml:160` (`conversion_closure`) uses `found @ [current]`
  and `pending @ lifts current`.  Accumulate reversed and reverse once.
- `linarithReplay.sml:255` — `add_failure` is joined to `add_thms` with
  `and` but is not mutually recursive.  Make it a preceding `fun`.
- `linarithReplay.generalize` is a public CPS export with one caller
  (`linarithLib.sml:511`) that has to re-split its result by `List.take`
  and `List.last`.  Change it to return `(terms, restore)` and drop the
  positional dance.
- `linarithLib.sml:716` registers `linarithNum.instance` from the *generic*
  library, while int/real/rat self-register at the foot of their own
  structures.  Either move the registration into `linarithNum` or state in
  a comment why the generic layer performs it (linking).
- `linarithCorpus.sml:46,48` — `null (duplicates full_numbering)` and
  `List.length full_numbering = 54` are tautologies given
  `full_numbering = List.tabulate (54, ...)`.  Keep the assertions that
  relate the two suites; drop the two that cannot fail, or make
  `full_numbering` an explicit list so they can.

---

## Ordering

F4 and F6 first: they are the two behaviour-adjacent items, and doing them
while the corpus baseline is fresh keeps attribution clean.  Then F1, F2,
F3, F7 (the efficiency block, each with its own counter assertion), then
F5, F8, F9 (refactors), then F10, F11, F12.

F11 is independent of everything else and can go at any point; it is last
only because it forces a full `bin/build -F -t`.

---

## Not in scope

- **Instantiating `GenRelNorm`** (D1).  Revisit as a strength task, not a
  cleanup: it cancels coefficient-wise, so it subsumes the
  `MUL_CANON_CONV`-style obligation that `linarithNum.sml:38` documents,
  but it needs 12 instantiations and a corpus re-baseline.  If it is taken
  up, F1 is superseded, not built on.
- **Deriving `injection_arg` supportedness from the `hom` data** (D3).  The
  structurally right answer, but strictly narrower than today's behaviour,
  so it is a strength change with its own corpus pass.
- **A memo on `linarithDecomp.decomp`.**  It would fix redundant work at
  five call sites at once (`filter_relevant`, `consistent`, `prove`,
  `decomp_atoms`, `is_disequality`), but it needs a bounded cache keyed on
  term *and* registry generation, and F7 removes the largest single
  offender without any of that.  Reconsider after F7 is measured.
- **Vectorising `Lineq`'s coefficients.**  See F3.
