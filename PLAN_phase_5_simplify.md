# Phase 5 simplify plan — `/simplify` findings deferred from the linarith pass

Date: 2026-07-31.  Branch: `isabelle-tactics`.  Parent plan:
`PLAN_phase_5.md` (amends D56 §instance record, D59–D62).

The `/simplify` pass over `origin/isabelle-tactics...HEAD` (18 commits,
the linarith layer, ~7 200 added lines) applied the mechanical cleanups
directly (§6) and deferred eight items as owner decisions.  Those
decisions were taken one-by-one on 2026-07-31 (D63–D70, §0.1) and this
plan implements them, together with four minor items settled here
(§0.2).

All `src/…:line` references were verified on 2026-07-31 against the
tree *after* the `/simplify` fixes of §6 landed, so they do not match
line numbers quoted in `PLAN_phase_5.md`.

---

## 0. Owner decisions

### 0.1 Taken 2026-07-31 (record in `PLAN.md` §2 as D63–D70)

| # | Decision |
|---|---|
| **D63** | **The `lin_arith` simp solver caches its arithmetic path and keeps a direct path only for non-arithmetic terms.**  `linarithLib.linarith_solver` (`linarithLib.sml:622`) is registered as an unsafe `ssolver` on both `clasimp_ss` (`clasimpLib.sml:22`) and `aesop_ss` (`aesopData.sml:63`), so it fires on every conditional-rewrite side condition earlier solvers fail to discharge.  It currently calls `context_forward` directly: no applicability guard, no failure cache, no `RCACHE` connected-component splitting.  It gains a `cache_check`-style guard and routes guarded calls through `cached_with_arith`; terms that fail the guard keep the present direct call, because that is exactly the "contradictory context proves anything" case the guard would otherwise cost.  Rejected: routing everything through the cache and recovering contradictory-context by an explicit `F` query plus `CCONTR` (the `EQT_INTRO`/hypothesis handling around a cached `F` is indirect for a rare path); guard-without-cache (leaves repeated identical refutations uncached).  **Consequence, accepted**: the rare non-arithmetic path stays uncached and unbounded. |
| **D64** | **Built-in split rules travel with the instance; the `[arith_split]` attribute is user-only.**  Every theorem an instance lists in `pre_split` is today *also* tagged `[arith_split]` in `linarithSeedScript.sml:35,43,51` and `linarithInstScript.sml:28,37,46,62,71,80`.  `split_rules` (`linarithLib.sml:313`) unions and dedups both sources, so `pre_split` contributes nothing and `remove_arith_split` on a seed name is a no-op — contradicting `help/Docfiles/linarithData.remove_arith.smd`.  The `[arith_split]` attributes are dropped from both scripts.  Built-in splits then arrive with the instance (session-global, ancestry-independent) and the `[arith_split]` table holds only user-added rules, for which removal is truthful.  Rejected: attribute-only, dropping `pre_split` (makes built-in splits ancestry-dependent — a theory without `linarithInstTheory` as an ancestor would lose `INT_MIN_SPLIT` even with `intLinarith` loaded); removal-aware union via a persistent removed-name set (real machinery for a capability nobody has asked for); docs-only fix (leaves a field that does nothing).  **Consequence, accepted**: built-in splits cannot be disabled.  If that is later wanted, the removal-aware union is the extension point. |
| **D65** | **`divmod_facts` is deleted; its content moves into `atom_facts`.**  Both are `term -> thm list` consumed at the same site (`linarithLib.sml:333-341`), but `atom_facts` is applied by every instance to every atom while `divmod_facts` is applied only by the instance owning the atom's type — a difference stated in neither the `.sig` nor the Docfile, and one that silently decides whether cross-carrier atoms (`Num i : num`, `real_of_int`) are ever seen.  `intLinarith.atom_facts` already type-tests its own argument, so the fan-out form subsumes the dispatched one.  Rejected: keeping both and documenting the split (the author still has to guess right); keeping both but dropping the `option` wrapper (fixes the two spellings of empty, not the ambiguity).  **Consequence, accepted**: every instance's `atom_facts` is called on every atom, so each must remain defensive — which all four already are. |
| **D66** | **`discrete : bool` + `lessD : thm list` become `discrete : {lessD : thm list} option`.**  `lessD` is consumed only for `LessD`/`NotLeDD` justifications, which `mklineq` emits only when `discrete = true`, so `realLinarith` and `ratLinarith` both pass `lessD = []`.  Nothing checks the pairing: a discrete instance registered with `lessD = []` compiles and fails deep in replay.  The option form makes the wrong state unstateable and removes both dummies.  Rejected: validating `discrete andalso null lessD` at `register_instance` (contradicts the Docfile's "registration performs no theorem-kit validation", and the bad state stays representable); leaving it (a second discreteness-only theorem would repeat the dummy).  **Consequence, accepted**: three read sites (`linarithDecomp.sml:363`, `linarithReplay.sml:539`, and the selftest synthetics) become `Option.isSome`, and `#lessD kit` moves out of the kit record. |
| **D67** | **`Nonneg of int` becomes `Nonneg of Term.term`.**  The index resolves against an atom list that `refutes` builds per split-system and discards; `linarithReplay.mk_instance_env` rebuilds it.  §6 already made both sides call one `linarithSolve.atoms_of_decomps`, so they cannot drift — but replay still re-runs `linarithDecomp.decomp` over every assumption at every split tip, and correctness still depends on `elim_neq`'s rotation matching `split_pass`'s rotation by hand across two files.  Carrying the atom makes the certificate self-contained and deletes `instance_env`, `mk_instance_env` and `atoms_of` outright.  Rejected: having `refutes` return `(atoms, injust)` pairs (smaller, but keeps an index protocol — plumbed instead of reconstructed).  **Consequence, accepted**: `mkthm` loses its env parameter, so `linarithReplay.sig`, `fwd_prove`, `justification_tac` and the golden replay tests change. |
| **D68** | **The propositional NNF stage becomes `normalForms.NNF_CONV`; carrier rules stay a separate registry-driven pass.**  `linarithLib.sml:223` is a six-theorem `Rewrite.REWRITE_RULE` list; `EQ_IMP_THM`-rewriting is the classic blow-up on nested iffs, which is a latent strength gap against the parity target.  `normalForms.NNF_CONV` (`src/metis/normalForms.sig:82`) is a proper NNF and `src/metis` sits at `tools/sequences/base-hol:15`, after `src/simp/src` and before `src/auto/linarith`, so it is in band.  The instances' `nnf_rules` (added in §6, currently `arithmeticTheory.SUB_EQ_0`) are carrier normalisations rather than NNF and keep their own rewrite pass.  Rejected: folding `nnf_rules` into a single `NNF_CONV`-based set (`SUB_EQ_0` is not an NNF rule); keeping the approximation with a comment (leaves the blow-up path). |
| **D69** | **`clasimpLib` exports its unsafe solver list; `aesopData` splices it.**  Both files call `simpLib.add_unsafe_solver linarithLib.linarith_solver`, while the comment above `aesopData.sml:63` — rewritten in this same branch — claims clasimp's solver stack "is shared rather than restated here".  `clasimpLib.unsafe_solvers : Traverse.ssolver list` mirrors the existing `clasimpLib.safe_solver` export (`clasimpLib.sig:10`).  Rejected: a DP-solver registry in the `linarithData` style (real machinery for one current entry — revisit if a second decision procedure lands); leaving both registrations and fixing only the comment (the two sets drift silently and each new DP touches both files). |
| **D70** | **`linarithReplay` exports `refute`; the certificate protocol leaves the public layer.**  `linarithLib.core` (`linarithLib.sml:122`) repeats the exact `linarithSolve.prove linarithDecomp.decomp linarithDecomp.is_nonnegative` bundle that `linarithReplay.fwd_prove` (`linarithReplay.sml:599`) already performs internally, and threads `split_neq` into `refute_tac` by hand — so the `bool * injust list option` pair and the decomp/nonneg pairing are public-layer concerns.  `refute : config -> term list -> term -> tactic` joins `fwd_prove`; `linarithLib` keeps only preprocessing and tactic packaging.  Sequenced **before** D67 so that change is confined to one layer. |

### 0.2 Decided in this plan (not owner-level)

- **`extract_first` becomes `Lib.pluck` and `distinct_coeffs`/`min_abs`
  become one fold — gated on the corpus, reverted if it moves.**
  `Lib.pluck` (`Lib.sig:131`) uses `List.revAppend`, so it preserves
  prefix order where `extract_first` (`linarithSolve.sml:115`) reverses
  it; and a forward min-scan breaks `distinct_coeffs`+`min_abs`'s
  tie-break, which today favours the *latest* distinct coefficient of
  minimal magnitude.  Both change pivot choice and hence proof shape.
  With the §6 row dedup in place neither is hot any more, so the
  motivation is clarity, not speed: do it, run both 54-goal corpora,
  and keep the current code if either the solved count or a time
  budget moves.
- **Only the strength-corpus *driver* is extracted, not the goals.**
  `selftest.sml:1559-1727` and `instances/selftest.sml:575-771` share
  the `Strength{Success,ExpectedFailure,KnownGap}` datatype,
  `strength_attempt`, `run_strength_goal` and the budget/counter
  scaffolding (~100 lines).  The goal *terms* cannot be shared:
  `src/auto/linarith/` is pre-boss and cannot parse `int`/`real`/`rat`
  syntax.  So the driver moves to a `linarithCorpus.sml` in
  `src/auto/linarith/` and both selftests supply their own goal lists.
  Goal numbering stays maintained in two places; §9 adds an assertion
  that the two number sets are disjoint and cover 1–54.
- **`linarith_instance` gets a per-field contract comment in
  `linarithData.sig`.**  D65 and D66 both exist only because the rules
  lived in the implementation.  The sig is what an instance author
  reads; `register_instance.smd` keeps the prose overview and gains a
  pointer to the sig rather than duplicating it.
- **`validate_split` is exported from `linarithData`.**  It is written
  twice — `linarithData.sml:116` and `linarithLib.sml:70` — differing
  only in the error label.  `linarithData` gains
  `check_asm_split : string -> thm -> unit` taking the caller's
  function name; both sites call it.  Folded into the D64 task, which
  already touches split handling.

### 0.3 Correction carried out during the `/simplify` pass

`src/auto/CLAUDE.md` described the subtree as
`linarith/  generic linear arith, LINARITH_TAC (D55: no registry)`.
That cites a decision id resolvable only from this (gitignored)
directory, and read as denying the instance registry that
`linarithData` plainly is.  D55 (`PLAN.md:467`) is narrower: no
extensible **`ARITH_TAC` dispatch** registry.  The parenthetical was
removed rather than reworded.  **§10 restates the substance inline** so
the distinction survives without the plan reference.

---

## 1. Task order

D70 → D67 is a hard dependency: moving the solve+replay bundle down a
layer first means the certificate change touches `linarithReplay` only.
D66 and D65 both rewrite the instance record and all four instances, so
they land together to avoid rewriting the same four files twice.
Everything else is independent.

| § | Task | Decisions | Depends on |
|---|---|---|---|
| 2 | Export `linarithReplay.refute` | D70 | — |
| 3 | `Nonneg of term` | D67 | §2 |
| 4 | Instance-record reshape | D65, D66 | — |
| 5 | Split-rule channel | D64, `check_asm_split` | — |
| 6 | Solver guard + cache | D63 | — |
| 7 | Shared unsafe-solver list | D69 | §6 |
| 8 | NNF via `NNF_CONV` | D68 | — |
| 9 | Corpus driver + pivot cleanups | §0.2 | §3, §4 |
| 10 | Docs and sig contracts | §0.2, §0.3 | §3–§8 |

---

## 2. Export `linarithReplay.refute` (D70)

**Files**: `linarithReplay.sml`, `linarithReplay.sig`, `linarithLib.sml`.

- Add, beside `fwd_prove` (`linarithReplay.sml:599`):

  ```sml
  val refute : config -> Term.term list -> Term.term -> Abbrev.tactic
  ```

  It runs `linarithSolve.prove linarithDecomp.decomp
  linarithDecomp.is_nonnegative`, raises `ERR "refute"` with the
  existing "linear arithmetic found no proof" message on `NONE`, and
  otherwise applies `refute_tac split_neq justifications`.
- `linarithLib.core` (`:122`) collapses to a call to `refute` plus its
  two `linarithData.trace_*` diagnostics, which stay in `linarithLib`
  because they report *preprocessed* assumptions — a preprocessing
  concern.  Keep `function` in the error message: `SIMPLE_LINARITH_TAC`
  and `CFG_LINARITH_TAC` report their own names, and
  `selftest.sml`'s "all public entries report the stable
  unregistered-carrier message" pins that.
- `refute_tac` stops being part of the exported surface once `core` is
  its only external caller — drop it from `linarithReplay.sig`, keeping
  it internal.
- Fold in the smaller duplicate: `context_forward` (`linarithLib.sml:478`)
  re-does the `CONJUNCTS` + `PROVE_HYP` fold that `forward_prove`
  (`:419`) already performs.  Express `context_forward` in terms of
  `forward_prove` over `map Thm.concl` of the atomised context.

**Acceptance**: `linarithLib.sig` unchanged; the tactic path and the
forward path produce identical theorems on the existing golden tests.

---

## 3. `Nonneg of term` (D67)

**Files**: `linarithSolve.sml/.sig`, `linarithReplay.sml/.sig`,
`selftest.sml`.

- `injust`'s `Nonneg of int` (`linarithSolve.sml:11`) becomes
  `Nonneg of Term.term`.  `mknonneg` (`:347`) already receives the atom;
  it stops needing the index for the justification, though it still
  needs `indices` to build the coefficient row.
- `refutes` (`:432`) no longer has to keep `atoms` alive past
  `mklineq`.  `atoms_of_decomps` (`:422`) stays — `refutes` still needs
  the ordering to build coefficient rows — but it is no longer part of
  a cross-module contract, so its `.sig` comment ("the atom ordering
  that Nonneg justifications index into") is rewritten.
- Delete from `linarithReplay`: `atoms_of` (`:17`), `instance_env`
  (`:20`), `mk_instance_env` (`:22`), and the `nth "atom"` branch of
  `mkthm` (`:442`).  `mkthm`'s signature becomes
  `thm list -> injust -> thm`; `fwd_prove` (`:599`) and
  `justification_tac` (`:671`) drop the env argument.  This removes the
  re-decomposition of every assumption at every split tip.
- `generalize` (`linarithReplay.sml:30`) still needs an atom list and is
  the only remaining caller of the deleted `atoms_of`; give it a local
  `atoms_of_decomps o List.mapPartial linarithDecomp.decomp`.
- `selftest.sml`: the "replay golden: Nonneg" and "replay atom indices
  agree with search lhs-before-rhs order" tests are rewritten.  The
  second one loses its reason to exist as an *index* test — replace it
  with one asserting that a `Nonneg` justification naming an atom the
  instance declines fails with the existing "instance declined
  nonnegative atom" message.

**Acceptance**: both selftests green at `HOLSELFTESTLEVEL=2`; no
`instance_env` remains in `linarithReplay.sig`.

---

## 4. Instance-record reshape (D65, D66)

**Files**: `linarithData.sml/.sig`, `linarithNum.sml`,
`instances/{int,real,rat}Linarith.sml`, `linarithDecomp.sml`,
`linarithReplay.sml`, `linarithLib.sml`, both selftests,
`help/Docfiles/linarithData.register_instance.smd`.

- **D66**: `discrete : bool` (`linarithData.sig:7`) becomes
  `discrete : {lessD : thm list} option`; `lessD` leaves the `kit`
  record (`:23`).  Read sites: `linarithDecomp.sml:363`
  (`discrete = Option.isSome (#discrete instance)` for the `Decomp`
  field, which stays a plain `bool`), `linarithReplay.sml:539`, and
  `mkthm`'s `LessD`/`NotLeDD` arms, which now select
  `#lessD` off the option and raise the existing "failed to apply
  LessD" error when it is `NONE`.
- **D65**: delete `divmod_facts` (`linarithData.sig:33`).
  `linarithNum.divmod_facts` and `intLinarith.divmod_facts` are folded
  into those instances' `atom_facts`; `intLinarith`'s already
  type-tests, `linarithNum`'s `dest_divmod` already returns `NONE` off
  its carrier.  `facts_for` (`linarithLib.sml:333`) collapses to the
  `generic` fan-out.
- Both selftests build synthetic instances (`selftest.sml:127`, `:222`,
  `:840`); update the three record literals.

**Acceptance**: `selftest.sml`'s "num divmod facts specialize DIVISION
for a positive literal" and "LINARITH_TAC augments literal DIV/MOD
atoms with DIVISION facts" still pass, now through `atom_facts`.

---

## 5. Split-rule channel (D64) and `check_asm_split`

**Files**: `linarithSeedScript.sml`, `instances/linarithInstScript.sml`,
`linarithData.sml/.sig`, `linarithLib.sml`, `selftest.sml`,
`help/Docfiles/linarithData.arith_split.smd`,
`help/Docfiles/linarithData.remove_arith.smd`.

- Drop `[arith_split]` from the nine seed theorems
  (`linarithSeedScript.sml:35,43,51`;
  `linarithInstScript.sml:28,37,46,62,71,80`).  They remain ordinary
  theorems consumed through each instance's `pre_split`.
- `selftest.sml:18-21` ("linarith ships no arith facts and three num
  split seeds") asserts `arith_split_thms () = 3`; it becomes `0`, and
  the name changes to say the table ships empty.  Add an assertion that
  `split_rules []` still yields the three num seed forms, so the
  instance channel is pinned where the attribute channel used to be.
- `theory_tests/linarithRoundTripBaseScript.sml:71-86` tests
  `remove_arith_split` against its *own* `[arith_split]` theorem, not a
  seed, so it is unaffected — and after D64 it is testing a removal
  that genuinely sticks.
- `remove_arith.smd` gains a sentence: the `[arith_split]` table holds
  user declarations, instance `pre_split` rules are built in and not
  removable.
- Export `linarithData.check_asm_split : string -> thm -> unit`
  (§0.2); `linarithLib.validate_split` (`:70`) and
  `linarithData.validate_split` (`:116`) both become calls to it.

**Acceptance**: `LINARITH_TAC eliminates num MIN and MAX`,
`LINARITH_TAC splits natural subtraction`, and the int/real
`_SPLIT`-driven corpus goals stay green — they are the real test that
the instance channel carries the seeds.

---

## 6. Solver guard and cache (D63)

**Files**: `linarithLib.sml`.

```sml
val linarith_solver : Traverse.ssolver =
  {name = "lin_arith",
   solve = fn {context_thms, ...} => fn tm =>
     if cache_check tm then cached_with_arith context_thms tm
     else context_forward (context_thms @ linarithData.arith_facts ()) tm}
```

- `cache_check` (`:546`) is already exactly the right guard: `bool`-typed
  and either `linarithDecomp.is_relevant` or `F`.
- `cached_with_arith` (`:581`) rebuilds `arith_facts () |> CONJUNCTS |>
  ASSUME` on every call.  Leave that alone here — it is correct, and
  memoising it needs a generation counter on the `arith_data` Symtab
  that no other caller wants yet.  Record it as the next efficiency
  item if the simp path shows up in a profile.
- `selftest.sml`'s "lin_arith solver uses its supplied arithmetic
  context" and "cached failure is retried after dynamic [arith] growth"
  both exercise this; add one asserting a non-arithmetic side condition
  is still discharged from a contradictory context, pinning the branch
  the guard does *not* take.

---

## 7. Shared unsafe-solver list (D69)

**Files**: `clasimpLib.sml/.sig`, `aesopData.sml`, `aesop/Holmakefile`.

- `val unsafe_solvers : Traverse.ssolver list` in `clasimpLib`, beside
  `safe_solver` (`clasimpLib.sig:10`); `clasimpLib.sml:22` folds over it.
- `aesopData.sml:63` becomes a fold over `clasimpLib.unsafe_solvers`,
  and the comment above it — which already claims the stack is shared —
  becomes true.
- `src/auto/aesop/Holmakefile` already gained its `linarith` include in
  §6; after this change `aesopData` no longer names `linarithLib`
  directly, so **verify whether the include is still needed** before
  removing it (`aesopLib`/`aesopNorm` may reach it independently).

**Acceptance**: `AESOP_TAC discharges a linear-arithmetic rewrite
condition` and `AESOP_TAC reads [arith] facts dynamically` stay green.

---

## 8. NNF via `NNF_CONV` (D68)

**Files**: `linarith/Holmakefile`, `linarithLib.sml`, both selftests.

- Add `$(HOLDIR)/src/metis` to `INCLUDES`.  Confirm it resolves under
  `HOLHEAP = $(HOLDIR)/bin/hol.state0` — `src/auto/aesop` reaches metis
  from the same heap, so this is expected to work, but it is the one
  build-band risk in this plan and is checked first.
- `nnf_flatten` (`:258`) applies `normalForms.NNF_CONV` (as a
  `CONV_RULE`, tolerating `UNCHANGED`) followed by a
  `Rewrite.REWRITE_RULE` over `nnf_rewrites ()`, which loses the six
  propositional theorems (`:223`) and keeps only the instances'
  `nnf_rules`.  Both are built once per `nnf_flatten` call, as now.
- `NNF_CONV` will not push through the carrier rewrites and vice versa,
  so order matters: NNF first, carrier rules second, because
  `SUB_EQ_0` produces a relation that needs no further NNF.
- **Gate**: both 54-goal corpora, solved counts *and* time budgets.
  `Arith_Examples goal 47` is currently a documented known gap whose
  stated cause is "NNF expansion of the original goal"; if `NNF_CONV`
  closes it, the expected-failure assertion turns red and must be
  promoted to a success — that is the outcome to hope for, not a
  regression.  If any goal *regresses*, keep the rewrite list and
  record the measurement in this file rather than forcing the change.

---

## 9. Corpus driver and pivot cleanups (§0.2)

**Files**: new `linarith/linarithCorpus.sml/.sig`, `linarith/Holmakefile`,
`instances/Holmakefile`, both selftests, `linarithSolve.sml`.

- `linarithCorpus` holds the `strength_outcome` datatype,
  `run_goal`, the counters and the budget check; both selftests supply
  `(number, goal, tactic, outcome)` lists.  It ships in the library
  directory because `instances/` already has `INCLUDES = ..`; it is
  test-support code and is *not* added to `linarithLib`'s surface or
  any Docfile.
- Add the disjoint-and-complete assertion over the two number sets
  (34 + 20 = 54, no overlap) — this is what the removed
  `34 + 20 = 54 andalso` tautology was gesturing at.
- `extract_first` (`linarithSolve.sml:115`) → `Lib.pluck`;
  `distinct_coeffs` (`:125`) + `min_abs` (`:135`) → one fold computing
  the minimum-magnitude nonzero coefficient directly.  Run both corpora;
  revert either change that moves a solved count or a budget.

---

## 10. Docs and sig contracts (§0.2, §0.3)

**Files**: `linarithData.sig`, `linarithSolve.sig`,
`linarithReplay.sig`, `help/Docfiles/linarithData.register_instance.smd`,
`src/auto/CLAUDE.md`.

- Per-field contract comments on `linarith_instance`: for each `dest`
  destructor, whether `NONE` means "this carrier has no such operator"
  or "decline this term"; that `atom_facts` is called by **every**
  instance on **every** atom (D65); that `discrete` carries the
  discreteness-only theorems (D66); that `pre_split` rules are built in
  and not removable (D64); that `nnf_rules` run after propositional NNF
  (D68).
- `register_instance.smd`: replace the field enumeration with the prose
  overview plus a pointer to `linarithData.sig` for the per-field
  contract, so the two cannot drift.
- `src/auto/CLAUDE.md`: restate D55's substance inline, without the
  plan id — the subtree line becomes

  ```
      linarith/    generic linear arith, `LINARITH_TAC`; carrier
                   instances, no dispatching `ARITH_TAC`
  ```

  which is the distinction the removed `(D55: no registry)` was
  reaching for.

---

## 11. Verification

Per task, in the changed directory:

    Holmake selftest.exe && ./selftest.exe
    HOLSELFTESTLEVEL=2 ./selftest.exe          # corpora

**Note**: in `src/auto/linarith`, `src/auto/linarith/instances`,
`src/auto/clasimp` and `src/auto/aesop`, `Holmake` builds `selftest.exe`
as a *loader* — type errors in the library sources surface when
`./selftest.exe` runs, not when `Holmake` succeeds.  A silent `Holmake`
is not a typecheck.  (Same trap as script-less directories generally;
`linarith/` has `linarithSeedScript.sml` but that does not cover the
`.sml` library files.)

Gates:

- After each of §2–§9: the two linarith selftests plus `clasimp` and
  `aesop` selftests.
- After §5 and §7: `Holmake` in `linarith/theory_tests` and
  `aesop/theory_tests`.
- Before the phase is done: `bin/build -t --seq=tools/sequences/upto-auto`.
- At the phase boundary / before PR: `bin/build -F -t`.

Style: no tabs, no trailing whitespace, < 80 columns; `tools/h4pedant`
runs in the regression suite.

---

## 12. Not in scope

Deliberately left from the `/simplify` review, with reasons, so they are
not rediscovered:

- **`cached_with_arith` rebuilds its `[arith]` assumption set per call**
  (`linarithLib.sml:581`).  Correct as written; memoising needs a
  generation counter on the `arith_data` Symtab.  Revisit only with a
  profile (§6).
- **`elim`'s `history` keeps every round's full row list**
  (`linarithSolve.sml:20`).  Production discards it entirely; only
  `selftest.sml` reads it, and only `#1 (last hist)` — the pivot index.
  The §6 row dedup removed the memory pressure that made this matter.
- **`split_rules` re-derives its rule set per `CFG_LINARITH_TAC`
  construction** (`linarithLib.sml:313`, ~0.08 ms).  Caching it needs a
  generation counter on both the `arith_split` table and the instance
  registry; not worth it until the registry is stable.
- **`linarithData`'s registries are linear-scan assoc lists.**  N ≈ 4
  for both instances and injections; a `Redblackmap` is not an
  improvement at that size.

---

## 13. Implementation outcome (2026-08-01)

All of §2–§10 landed.  Gates: both linarith selftests at
`HOLSELFTESTLEVEL=2`, plus `clasimp`, `aesop` and both `theory_tests`,
green after every section; `bin/build -t --seq=tools/sequences/upto-auto`
green; `tools/h4pedant src/auto help/Docfiles` clean.

Corpus totals unchanged throughout: core 34 goals / 32 solved / 2
expected failures (17.4s against a 90s budget); instances 54 / 52 / 2
(50.3s against 120s).

### 13.1 Three plan statements that were wrong, and what was done

- **§0.2 `check_asm_split : string -> thm -> unit`.**  The two
  `validate_split` bodies do *not* "differ only in the error label":
  `linarithData`'s embeds the rejected theorem's name
  (`"Malformed [arith_split] theorem bool$TRUTH"`, pinned by substring at
  `selftest.sml:474`) while `linarithLib`'s reports the public entry the
  user called.  Implemented as
  `check_asm_split : string -> string -> thm -> unit` (reporting function,
  rejected subject), which shares the one real check — the P-form test —
  and leaves both messages and both `ERR` origins byte-identical.

- **§0.2 / §9 "the two number sets are disjoint and cover 1–54".**  They
  are not disjoint: the core corpus is a strict *subset* of the instances
  corpus.  Instances is exactly 1–54; core is 34 of those; the complement
  has 20 members, which is where "34 + 20 = 54" came from.  Implemented as
  the subset invariant instead, in `linarithCorpus`: `full_numbering` and
  `core_numbering` are stated once, each suite asserts its own list is
  exactly its numbering, and both suites additionally assert
  `|full| = 54 ∧ |core| = 34 ∧ core ⊆ full ∧ |full \ core| = 20`.  Verified
  to bite: removing `51` from `core_numbering` turns *both* suites red,
  in their separate processes.

- **§6's code sketch does not typecheck.**  `Traverse.ssolver`'s `solve`
  must return `|- tm` (`Traverse.sml:315` uses it as
  `EQ_MP (SYM eq) (first_solver …)`), but `cached_with_arith` is a
  conversion returning `|- tm = T` / `|- tm = F`.  The cached branch needs
  `Conv.EQT_ELIM`; on the `= F` result it raises `HOL_ERR`, which
  `first_solver` catches — the correct "side condition refuted, so
  undischarged" behaviour.  Note also `Conv.CONV_RULE`, not `Drule`'s: §8
  needs the `handle UNCHANGED => th` that only `Conv`'s has, and
  `linarithLib` has `open Drule`.

### 13.2 D68's stated rationale is falsified; the decision still stands

D68 justifies `NNF_CONV` by "`EQ_IMP_THM`-rewriting is the classic blow-up
on nested iffs".  Measured on polarity-mixed XNOR chains, that blow-up does
not exist — both forms prove everything with the same ~5×-per-atom shape,
and the *old* six-theorem list is the faster of the two:

| atoms | old rewrite list | `NNF_CONV` |
|---|---|---|
| 5 | 0.70s | 0.77s |
| 6 | 1.30s | 1.55s |
| 7 | 5.91s | 8.39s |
| 8 | 25.70s | 42.86s |

The real gain is **coverage**: `NNF_CONV` reaches propositional forms the
six-theorem list cannot touch at all (`COND_EXPAND'`/`NCOND_EXPAND`,
`NNF_EXISTS_UNIQUE`, `RES_FORALL`/`RES_EXISTS`).  Two probes that the old
list fails and the new one proves:

    (if b then x <= y else x < y) ==> x <= y
    x < y ==> if b then x <= y else x <= SUC y

Two goals gained, none lost, at a 1.3–1.7× constant factor on deeply
nested iffs.  Kept, and pinned by the new selftest "full preprocessing
splits conditionals in premise and goal".  D68's *conclusion* is right;
its stated reason should be reworded to conditional/`?!`/`RES_` coverage.

`Arith_Examples goal 47` did **not** close, in either corpus — its
known-gap assertion is unchanged.

### 13.3 §9 pivot cleanups: both kept, gate shown non-vacuous

`extract_first` → `Lib.pluck` and `distinct_coeffs`+`min_abs` →
`min_abs_coeff` were gated separately (A alone, B alone, A+B).  Every
level-2 log was byte-identical to baseline and wall-clock moved only
downward, within noise.  The fused fold adopts the **forward** tie-break
(first minimal), not the old "last distinct minimal": ties are only ever
`c` against `~c`, and reproducing the old rule needs an extra `settled`
flag threaded through the fold, which would defeat the stated motivation
(clarity, not speed).

Instrumentation confirmed the green gate is not vacuous: the pivot
coefficient differs 55 times (core) and 9579 times (instances), and the
`pluck` residue order differs 32 times (instances).  Both changes fire
heavily and change proof shape; the proofs found cost the same.

### 13.4 Deviations worth knowing

- **`run_suite` takes `tactic : unit -> tactic`, a thunk.**
  `CFG_LINARITH_TAC` snapshots `linarithData.arith_facts ()` at application
  time, so hoisting `LINARITH_TAC []` out of the goal loop would have
  changed which `[arith]` table each goal runs against.  The thunk keeps
  today's per-goal semantics.
- **`split_rules []` could not be asserted directly** (§5): `split_rules`
  is private to `linarithLib` and exporting it to satisfy a test would
  widen the public surface for an internal.  Pinned instead via its only
  remaining input — the `#pre_split` union over `all_instances ()` — plus
  the P-form property that decides how `forms` expands it.  The real
  end-to-end pins are the pre-existing `LINARITH_TAC eliminates num MIN
  and MAX` and `LINARITH_TAC splits natural subtraction`, both green.
- **`aesop/Holmakefile` lost its `linarith` include** (§7), verified by
  `.uo` inspection: no aesop module names linarith any more, and
  `clasimpLib.uo` records the absolute path, so the transitive dependency
  resolves through clasimp's own Holmakefile.
- **`help/Docfiles/linarithLib.smd` and four `linarithLib.*_TAC.smd`
  files** were corrected beyond the plan's file list: D64 removed the
  "shipped split set" they described, and D65 made "division and modulus
  augmentation" wrong (it is now whatever each instance's `atom_facts`
  supplies, including the int instance's `Num` facts).

### 13.5 Follow-up left open

`Libs linarithData` in `linarithSeedScript.sml:4` and
`instances/linarithInstScript.sml:4` is now dead: it existed only so the
`[arith_split]` attribute was known while those scripts were processed,
and D64 removed every such attribute.  The matching Holmakefile edges
(`linarithSeedTheory.uo: linarithData.uo`,
`linarithInstTheory.uo: ../linarithData.uo`) would go with it.  Left in
place — it is a build-graph change nobody asked for, and the plan's remit
ended at §10.

### 13.6 Dead-code sweep (2026-08-01, follow-up to §13.5)

Owner asked for all dead code removed, not just the `Libs` leftover.
Removed:

- `Libs linarithData` from `linarithSeedScript.sml` and
  `instances/linarithInstScript.sml`, plus the two now-dead Holmakefile
  edges (`linarithSeedTheory.uo: linarithData.uo`,
  `linarithInstTheory.uo: ../linarithData.uo`).  Confirmed by `Holdep`:
  neither script's `.d` file lists `linarithData.uo` any more, while
  `linarithNum.uo` and `intLinarith.uo` still depend on it directly.
- `linarithLib.CTXT_LINARITH` from the signature (definition kept — the
  `Cache.RCACHE` call needs it).  `CACHED_LINARITH` and
  `clear_linarith_caches` were checked and kept: both have real consumers.
- `linarithData.trace_level` from the signature (the `ref` and its
  `Feedback.register_trace` kept).  The documented interface is the
  `"linarith"` trace via `Feedback.set_trace`.
- Unused `open Abbrev` in `linarithNum`, `linarithDecomp`, and the three
  instances; unused `open Rewrite`/`open Drule` in the instances.
- `include Abbrev` from `aesopData.sig` and the `open Abbrev` it forced in
  `aesopData.sml` — nothing consumes the re-exported names.
- `augment_divmod` renamed `augment_atom_facts` (stale name: the field it
  was named for is gone and the body is the generic all-instances round).

Checked and found clean: unused top-level definitions in every non-selftest
`.sml`; all 21 datatype constructors across `relation`, `lineq_type`,
`injust`, `decomp`, `lineq`, `result`, `strength_outcome`; every record
field of `linarith_instance`/`dest`/`kit`/`linarith_config` (`lessD` and
`neq_limit` are read by pattern, not `#field`); `theory_tests/`, which
legitimately still needs its own `Libs linarithData` for the *user*
attributes.

Kept deliberately: `linarithSolve.{elim, mklineq, elim_neq, split_items}`
(selftest consumers are real consumers); the `REL_EQ ∧ negated` arm of
`is_disequality` (unreachable there, but a deliberate mirror of
`is_neq`, which is reachable through the public `split_items`/`elim_neq`);
`linarithNum.nonneg`'s `else NONE` and `linarithCancel`'s `[]` arm
(contract shapes other carriers use).

### 13.7 The §10 `norm_conv` contract comment was wrong

§10 asserted that `norm_conv` "must leave the terms it does not change
alone by reflexivity rather than by raising UNCHANGED".  Three of the four
shipped instances end in `Conv.ALL_CONV`, which *is* `raise UNCHANGED`
(`src/1/Conv.sml:200`), so the sentence was false as written.

Investigated across all six `#norm_conv` call sites in `linarithReplay`.
The escape is not reachable: `Drule` does not export `CONV_RULE` (the
`fun CONV_RULE` at `Drule.sml:2573` is private under the opaque
ascription), so the bare `CONV_RULE` under `open ... Conv Drule` is
`Conv.CONV_RULE`, which ends `handle UNCHANGED => th`.  The remaining
sites sit under `Lib.total`/`Lib.tryfind`, which catch everything but
`Interrupt`.  The one load-bearing site is `equality_as_le`
(`linarithReplay.sml:207`): it hands `left <= left` straight to
`EQT_ELIM`, unguarded.  All four instances decide reflexivity (verified
over 11–13 term shapes each).  The comment now states that requirement
instead.

### 13.8 Open defect found while stress-testing, NOT fixed

`#norm_conv real_instance` **does not terminate** on
`` (x:real) / 3 <= y `` (>350s CPU, two runs).  The expression alone,
`` (x:real) / 3 ``, returns `UNCHANGED` in 0.04s, so the divergence is in
`relation_conv` — presumably the `REAL_POLY_CONV`/`REALADDCANON`/
`REAL_RAT_REDUCE_CONV` chain at `instances/realLinarith.sml:44-49`.
`int`, `rat` and `num` handle their division fine.

Consequence: a real-valued goal containing division can hang
`LINARITH_TAC`, and `equality_as_le` can hand `norm_conv` exactly such a
term.  Pre-existing, unrelated to this plan, and a behaviour fix rather
than a cleanup — left for the owner to schedule.

---

## 14. Decisions taken 2026-08-02 (record in `PLAN.md` §2 as D71–D72)

Prompted by the owner's challenge to §13's treatment of goal 47: "Why are we
asserting that true theorems fail?  It's not desired behavior, just currently
too difficult."

| # | Decision |
|---|---|
| **D71** | **The strength corpus separates method boundaries from performance gaps, and asserts termination.**  `StrengthExpectedFailure` keeps its checked-to-fail semantics but is reserved for goals genuinely outside linear arithmetic (goal 48, `2 * x <> 1`, needs divisibility) — those assert a *fast, clean* failure with its error, which is real specified behaviour.  A true theorem inside the method's power that is merely too slow gets a distinct status asserting that the tactic **terminates** within budget and reports no proof.  Rejected: the status quo, in which `StrengthKnownGap` accepts `SOME false` and `NONE` interchangeably, so it cannot tell "correctly reports no proof" from "hangs" — and goal 47 was in fact a hang being certified as expected behaviour.  The convention in `src/auto/CLAUDE.md` ("checked to fail, so passing turns the suite red") also fails its own purpose here: the improvement detector is budget-limited, so a prover that got 10x faster and proved goal 47 in 60s would still time out at the 5s gap budget and be recorded silently as "still a gap". |
| **D72** | **Preprocessing splits on demand rather than eagerly; clause choice is theory-aware.**  `nnf_flatten`'s `STRIP_ASSUME_TAC` DNF-expands before the solver runs, so negating a *d*-way disjunction yields exactly 2^d independent goals — 65 536 for goal 47, built in 6.9s, with `elim_neq` multiplying each by a further ~22x.  Of goal 47's 1 467 648 Fourier–Motzkin systems only 2 144 are distinct, and on the largest goal that finishes, 96% of the wall-clock is kernel replay, not search.  `CFG_LINARITH_TAC` instead tries `core`, and only on failure `DISJ_CASES` the most-constrained disjunctive assumption and recurses — generic DPLL(T) split-on-demand with unit propagation modulo the theory.  Prototype, validated through `Tactical.VALID` with real kernel proofs: 6-disjunct 0.048s → 0.006s; 13-disjunct 63.8s → 0.150s; **goal 47 >600s → 0.485s**, 125 search nodes instead of 65 536 goals.  This is exactly what upstream's unimplemented `FIXME` at `fast_lin_arith.ML:568-572` describes ("splitting and refutation search should be intertwined"), generalised from disequalities to all propositional splitting, so it puts this layer ahead of its ancestor on the parity target rather than merely level with it.  Rejected: scheduling it as its own phase (owner chose to land it now, fully gated); memoising `mkthm` alone (a real ~75x on replay and worth taking on its own merits, but it removes a constant, not the 2^d — goal 47 would still be minutes).  **Consequences, accepted**: `split_fixpoint`'s MIN/MAX/SUB splitting must be deferred the same way; `augment_atom_facts` must not lose atoms hidden under undeferred disjunctions; `split_limit`/`neq_limit` change documented meaning; 14 of the 34 core goals already produce more than one preprocessed goal and so change path; goal 47 promotes to `StrengthSuccess` in both corpora (core 33/1, instances 53/1). |

Isabelle's own `Arith_Examples.thy:193-205` `oops`-es goal 47 with the same
diagnosis this investigation reached independently: "extremely slow because
preprocessing negates the goal and tries to compute its negation normal form,
which creates lots of separate cases for this disjunction of conjunctions."

### 14.1 D71 as implemented (2026-08-02) — one category, not two

D72 landed first and closes goal 47 in 0.44s, which removes D71's only
subject: after promotion, no corpus goal is a performance gap.  The two-
category split was therefore implemented as *one* category with the
boundary semantics D71 specifies, and the gap category deleted rather
than added:

  - `StrengthKnownGap` is gone.  It was the constructor the owner
    objected to, it had zero users once goal 47 was promoted, and
    shipping unexercised vocabulary is what §13.6's sweep exists to
    prevent.  If a too-slow goal reappears the status goes back in with
    a user; the design is recorded above.
  - `StrengthExpectedFailure` now carries `{error, remedy}` and is
    checked on both.  `error` is the exact `origin_function ^ ": " ^
    message` the tactic must fail with, so a goal recorded as beyond
    the method cannot be satisfied by an unrelated crash.  Its budget
    dropped from the 30s goal budget to a 5s boundary budget: a
    boundary is one the tactics *report*, not one they run into.
  - `attempt` no longer collapses every outcome to `bool option`.  Four
    outcomes — `Closed`, `Refused msg`, `Residual`, `Exceeded` — are
    distinguished, each with its own message.  `Residual` (the tactic
    returned unclosed goals rather than failing) and `Exceeded` used to
    be indistinguishable from a clean refusal; that conflation is what
    let a hang be recorded as expected behaviour.
  - `run_suite`'s `expected_failures` is renamed `expected_boundaries`,
    so the count says which category it counts.

Termination is thus asserted for the one goal that is checked to fail,
which is where D71 wanted it; what is not present is a status for
asserting it about a goal that may also legitimately close.

Falsified to show the new assertion bites: changing goal 48's expected
error to `"CFG_LINARITH_TAC: no linear arithmetic proof"` turns the core
suite red with `goal 48 failed with "CFG_LINARITH_TAC: linear arithmetic
found no proof" rather than the expected ...`.

`src/auto/CLAUDE.md`'s testing guideline was rewritten to match: it
previously said "unsolved problems are asserted expected failures ...
checked to fail", which is the convention the owner's challenge
overturned.
