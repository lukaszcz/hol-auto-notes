# Cleanups plan: context reads and engine plumbing after `/simplify`

Date: 2026-11-19.  Branch: `isabelle-tactics`.  Base: `6148ba849e`
(the `/simplify` pass over `eaea1f1bc3`, "src/auto tactics read their own
context, not the ambient one").

This plan fixes three verified gaps, where tactics read the global
(ambient) context instead of their own (G0, G1, G2), and four
architectural cleanups deferred by `/simplify` (C1–C4).  **Every decision
below was taken by the owner on 2026-11-19.**  Each fallback has an
objective trigger, so nothing is left open.  Record them in `PLAN.md` §2
as D77–D83.

All `src/…:line` references were checked against `6148ba849e`.

---

## 0. Decisions (owner, 2026-11-19)

| # | Item | Decision | Rejected |
|---|---|---|---|
| D77 | G0 bottom-up rewriter | **Declarations become part of the simpset** (fragment rebuilt per declaration).  Fallback A, triggered as in §1.4: the simplifier hands reducers their context.  Choosing that fallback approved its edits outside src/auto. | Stop-gap only (stale views fixed, ambient read during a proof left); B with fallback to the stop-gap. |
| D78 | G1 `[arith]` in clasimp/aesop simpsets | **`[arith]` facts become part of the simpset**: `clasimp_ss_of ctxt` and `aesop_ss_of ctxt` are derived from `(srw_ss, [arith] table)` of the context. | Binding per invocation (direct `SIMP_TAC (clasimp_ss ())` users lose arithmetic: a strength regression); fixing it only via D77's fallback. |
| D79 | G2 `[split]` in aesop | **Add `SplitData.named_rules_of` / `splitLib.named_split_thms_of`** in `src/simp`.  Approved edit outside src/auto. | Deferring to D77's fallback; leaving it documented. |
| D80 | C2 claset deltas | **Look the theorem up at decode/record time**: one delta type. | One conversion site with two types; leaving it. |
| D81 | C4 blastSearch API | **Context-only entry points under the plain names.** | Context-only with `_in` names kept; leaving it. |
| D82 | C1 trace levels | **Shared `rules/traceUtil` with an abstract tracer and level.** | Aligning aesop only; a per-engine settings record. |
| D83 | C3 skip trace | **Refusal reported as data**; fallback, triggered as in §7.4: `rule_step` takes a context. | Accepting aesop's lost trace. |

Constraints for every item:

- Edits stay inside `src/auto`, except those approved in D77 (fallback
  only) and D79.  A change outside src/auto needs `bin/build -F -t`
  before handoff.
- `help/Docfiles` entries that document src/auto APIs may be edited
  (owner, 2026-11-19).  Every item updates the Docfiles of the src/auto
  APIs it changes, and documents any new public src/auto function.
  Docfiles of libraries outside src/auto are not edited.
- Every Docfile an item adds or edits meets these rules (owner,
  2026-11-19):
  - **Template.**  It follows `help/template`: the `##` name heading,
    the signature block, the rule line, a one-line summary, the
    description, `### Failure`, then `### Example` and `### Comments`
    only where they add something, then `### See also`.  It opens with
    the `>>__` grammar line its neighbours use
    (`help/src-sml/README.md`, "Adding documentation").  One
    identifier per file.  The signature is copied from the `.sig`.
  - **Concise.**  Say what the function does, when it fails, and how
    it differs from its See-also neighbours.  No history, no design
    rationale, no implementation detail a caller cannot observe.
  - **No duplication.**  Each fact has one home entry, and the other
    entries link to it.  A variant entry (`_with`, `_of`) gives only
    its extra parameter and what that changes, and links to its base
    entry for the rest.  When an item edits an entry, it also replaces
    any passage there that repeats another entry with a link.
- Observable claset behaviour is preserved (`src/auto/CLAUDE.md`).
- Bug fixes (G0–G2, and C3's aesop trace) get **failing-first**
  regression tests.
- No measured slowdown (§9).  New commits, never amends.  Gate:
  `bin/build -j 2 -t --seq=tools/sequences/upto-auto` under `limit.sh`
  (at default parallelism the gate was OOM-killed in
  `clasimp/theory_tests`).

---

## 1. G0: the `[iff_bottom_up]` / `[simp_bottom_up]` rewriter (D77)

### 1.1 The gap (verified)

The reducer behind `bottom_up_fragment` (`clasimpLib.sml:2654-2661`,
introduced in `5e62275803`) reads `Context.snapshot ()` every time it
runs.  Evidence: `evidence/bottom_up_ambient_2026-11-19/` (probe
script and output).  `SRW_TAC [] []` was applied to `~bu_wrap x` under
explicit contexts:

| Tactic's context | Global context | Result |
|---|---|---|
| has the rule | rule retracted | `¬bu_wrap x` (rule ignored) |
| lacks the rule | rule redeclared | `bu_view x` (rule applied) |

`srw_ss_of` returned the **same simpset object** in both contexts: the
fragment is installed once (`ensure_bottom_up_fragment`, :2678) and
stays.  So everything keyed on simpset identity cannot see a change in
the declarations: the clasimp derived value (:1720), the working-simpset
cache, and the LHS view cache (`make_lhs_view_cache`, :1095).
`view_derivation_simpset` (:781) strips only linarith, so views are
derived with this reducer reading whatever global table is current at
the first derivation, and they are reused after later declarations.
The comment there ("a function of the simpset alone") is false.

### 1.2 Fix: the declarations live in the simpset

The fragment is built with its rewrites fixed (`K rewrites`, as
`normalised_subject_fragment`, :2668, already does).  Every
declaration or retraction in `apply_bottom_up_to_global` /
`apply_simp_bottom_up_to_global` replaces the fragment in `srw_ss` with
one carrying the current table.  A context's `srw_ss` then reflects that
context's declarations; every identity-keyed cache invalidates on its
own; and the reducer reads nothing ambient.

### 1.3 Steps

1. **Failing-first tests** in `clasimp/selftest.sml`, from the probe:
   - SRW_TAC and AUTO_TAC under a context that differs from the global
     one in its bottom-up declarations, in both directions: the
     context's declarations win.
   - Two contexts with different declarations get different
     `srw_ss_of` objects.
   - LHS views derived under one declaration set are not reused after
     the set changes.  Build a rewrite whose LHS the bottom-up rule
     normalises.
2. **Spike, at most half a day.**  Replace the fragment from
   `apply_*_to_global` with `BasicProvers.augment_srw_ss` of a
   same-named fragment, then check:
   - (a) the old fragment is replaced, not duplicated;
   - (b) the load-time replay of an ancestor's deltas does not force
     the `srw_ss` state: `clasimp/theory_tests` `iffBottomUp` /
     `iffBottomUpChild`, plus `seeds/` loading;
   - (c) `remove_*_bottom_up` retracts.
3. If the spike passes: implement it, drop `bottom_up_installed` and the
   `bottom_up_rewrites` / `simp_bottom_up_rewrites` slots if nothing
   else reads them, and rewrite the comment block at :2611-2617 and the
   `view_derivation_simpset` comment.
4. Gate, plus a timing check (§9).

### 1.4 Fallback trigger (decided)

Switch to **fallback A** if any spike check fails *and* the fix would
need an edit outside src/auto, e.g. a `BasicProvers` "replace fragment"
update.  Do not patch `BasicProvers` for B.  Fallback A:
- `Traverse`/`TraverseExt` hand the traversal's context to reducers and
  solvers;
- the bottom-up reducer reads its slots from that context;
- every reducer and solver signature in `src/simp` and `src/auto` is
  updated;
- `bin/build -F -t` must pass.

G1 does not depend on which branch is taken (§2.4).

---

## 2. G1: `[arith]` facts read from the global context (D78)

### 2.1 The gap (verified by code)

`clasimp_ss` carries `linarithLib.LINARITH_ext_ss`
(`clasimpLib.sml:599`) and the `lin_arith` solver (:612).  Aesop's
simpset carries the same solver (`aesopData.sml:34`).  Both reach
`linarithLib.cached_with_arith` (:1436), which reads
`linarithData.arith_facts ()`, the global table.  Only the budgeted
path (`budgeted_decisions_of`, `clasimpLib.sml:1798`) swaps in
context-bound versions.  Two name-based strip sites exist only to work
around this: `view_derivation_simpset` (:781) and `strip_decisions`.
Direct users include `SIMP_TAC (clasimp_ss ())` in
`benchmarks/parityTranslationScript.sml:7764` and `benchLib.sml:716,744`.

### 2.2 Fix: the facts live in the simpset

- `linarithLib` gains `LINARITH_ext_ss_with : thm list -> ssfrag` and
  `linarith_solver_with_facts : thm list -> ssolver`.  Their reducer and
  solver use the given facts and read no table.
  `cached_with_arith`'s ambient read is removed.
  `memo_budgeted_with_arith` already takes the facts from its context;
  route it through the same constructor.
- `clasimp_ss_of ctxt` and `aesop_ss_of ctxt` derive from
  `(srw_ss_of ctxt, arith_facts_of ctxt)`.  Use a
  `memoUtil.keyed_memo`-style cache keyed on the simpset (pointer) and
  the facts (list of pointers), because `make_simpset_derived_value`
  keys on `srw_ss` only.
- The view-derivation strip stays (views still must not depend on
  arithmetic, which is per-goal).  It and `strip_decisions` (which must
  still swap in the budgeted solver) identify the linarith fragment and
  solver by the names `linarithLib` exports for them, not by string
  literals.
- The public, documented context-free values (`LINARITH_ss`,
  `LINARITH_ext_ss`, `linarith_solver`, `CACHED_LINARITH`; Docfiles in
  `help/Docfiles/linarithLib.*`) stay unchanged.  They are what a user
  installs in a simpset of their own, which, like every HOL simpset,
  follows the global tables.  They become thin wrappers: `_with`
  applied to the global facts.  Only the internal users switch to the
  `_with` constructors or the `_of ctxt` simpsets: clasimp, aesop, and
  `benchLib.sml:747`.
- Docfiles (all src/auto; the §0 Docfile rules apply):
  - Home of "which `[arith]` set is read": `linarithData.arith.smd`.
    It now says the set is "read dynamically by ... `LINARITH_ss`, and
    `linarith_solver`".  Replace that with one sentence: the tactics,
    clasimp and Aesop read the set of the context they run in;
    `LINARITH_ss`, `LINARITH_ext_ss` and `linarith_solver` read the
    global set.
  - `linarithLib.LINARITH_ss.smd`, `LINARITH_ext_ss.smd` and
    `linarith_solver.smd`: "persistent `[arith]` facts" becomes
    "global `[arith]` facts", linked to `linarithData.arith`.  No new
    sentence.
  - `linarithLib.LINARITH_ext_ss.smd`: its `LINARITH_ext_ss_budgeted`
    signature is stale and lacks the leading `Context.t` that
    `linarithLib.sig:58` has (this predates `eaea1f1bc3`).  Copy it
    from the sig.
  - `linarithLib.linarith_solver.smd` repeats `LINARITH_ss` ("direct
    forward arithmetic, without the operator splitting and Boolean
    preprocessing") and spends a paragraph on why an arithmetic-free
    context is declined.  Replace the first with a link to
    `LINARITH_ss` and cut the second to its observable rule.
  - New `linarithLib.LINARITH_ext_ss_with.smd` and
    `linarithLib.linarith_solver_with_facts.smd`: summary, the facts
    parameter (used verbatim, no table read), Failure, See also to the
    base entry.  No Example: the base entries have one.  The three
    entries above link to them.
  - `aesopData.aesop_ss_of` is public since `eaea1f1bc3` and has no
    Docfile.  Add `aesopData.aesop_ss_of.smd` as a variant of
    `aesop_ss`: the context parameter and that the simpset follows
    that context's `srw_ss` and `[arith]` set.  `aesop_ss.smd` changes
    only if its description of the derivation stops being true, and
    links to `aesop_ss_of`.

### 2.3 Steps

1. **Failing-first tests** in `clasimp/selftest.sml` and
   `aesop/selftest.sml`: an `[arith]` fact present in the tactic's
   context and absent from the global one, and the reverse.  AUTO_TAC
   (unbudgeted and budgeted) and AESOP_TAC must follow the context.
2. Implement, linarith → clasimp → aesop, one commit each.
3. Benchmarks: the exact assigned-tactic solved sets must not move
   (`upto-auto` runs them).

### 2.4 Interaction with G0

The two are independent: G1 binds facts at simpset derivation, G0 binds
declarations in `srw_ss`.  If G0 takes fallback A, G1 stays as decided
here.  Binding facts in the simpset is still what makes the
identity-keyed caches correct.

---

## 3. G2: `[split]` rules read from the global context (D79)

### 3.1 The gap (verified by code)

`aesopRule.split_rules` (`aesopRule.sml:302`, used at :508) reads
`splitLib.named_split_thms ()`.  `SplitData.named_rules`
(`src/simp/src/SplitData.sml:195`) itself calls `Context.snapshot ()`,
and no form takes a context.

### 3.2 Fix (approved edit to src/simp)

1. `SplitData.sig`/`.sml`: add
   `named_rules_of : Context.t -> (string * thm) list`, which is the
   current body with `ctxt` as a parameter.  `named_rules ()` becomes
   `named_rules_of (Context.snapshot ())`.
2. `splitLib.sig`/`.sml`: add `named_split_thms_of`.
3. `aesopRule.split_rules ctxt` reads `named_split_thms_of ctxt`.  Its
   cache already keys on the theorems by pointer.  Thread `ctxt` from
   the rule-set assembly at :508.
4. **Failing-first test** in `aesop/selftest.sml`: a `[split]` rule
   present only in the tactic's context is used, and one present only
   globally is not.
5. `src/simp` selftest, then `bin/build -F -t`.
6. No Docfile change.  `splitLib`'s Docfiles document src/simp, which is
   outside the help/ permission.  `named_split_thms_of` is documented by
   a comment in `splitLib.sig`.

---

## 4. C2: one claset delta type (D80)

`clasetRules.cdelta = ADD of {name, spec} | RM of string` is
persisted.  `clasetLib.rdelta = RADD of looked_up | RRM of string`
(`clasetLib.sml:727`) mirrors it, and is converted by `look_up_delta` in
`apply_delta` (:747), `apply_to_global` (:967) and `batch_finaliser`
(:973).  `uptodate_delta` (`clasetRules.sml:838`) fetches the theorem
a second time.

Steps:
1. `cdelta`'s `ADD` carries `looked_up`.  `decode_delta` performs the
   lookup.  `encode_delta` writes only the name and spec.  Recording
   sites (`export_rule`, the attribute) look up once.
2. Delete `rdelta`, `look_up_delta` and the conversion sites.
   `update_decls`, `is_removal`, `apply_add_batch` and `batch_apply` work
   on `cdelta`.
3. `uptodate_delta` checks the `Found` theorem it holds.  `Missing`
   keeps today's warning and `false`.
4. The missing-theorem warning (tag `"load_delta"`, text unchanged) must
   still fire **when the addition is applied**, not at decode.  Add a
   failing-first test of the timing if `rules/theory_tests` has none.
5. Run `rules/theory_tests` (diamond merge, reload idempotence, batched
   replay) and `seeds/theory_tests`.

---

## 5. C4: blastSearch takes contexts only (D81)

There are six `_in` + global pairs (`blastSearch.sig:102-219`).  The
global forms are used only by `blast/selftest.sml` and by
`blastReconstruct`'s global wrappers (`blastReconstruct.sml:139,148`).

Steps:
1. One form per entry point, under the plain name, taking the context
   first: `searchGoal`, `searchGoalWithStats`, `searchGoalMeasured`,
   `searchGoalBudgeted`, `searchGoalResumable`, `debugGoal`, plus
   `tryGoal` and `deepenGoal`.
2. `blastReconstruct`'s global wrappers likewise take a context.
   `tableauLib.tryIt` keeps its interactive `Context.snapshot ()` at the
   top level.
3. Selftests pass `Context.snapshot ()` explicitly.
4. `git grep` over `examples/`, `benchmarks/` and `help/` before
   starting.  There are no references today.

---

## 6. C1: shared tracer (D82)

Today there are four copies of
`trace_flag`/`trace_level_of`/`trace` (`blastRule.sml:141-144`,
`clasimpLib.sml:23-33`, `clasetReplay.sml:7-15`,
`linarithData.sml:401-413`).  Aesop's variant (`aesopData.sml:67`,
`aesopSearch.sml:61-65`) re-reads the flag on every call.  Positional
`int` levels run through `blastRule.newCache`,
`prepare_bound_simplification`, the classical drivers (`DEPTH_SOLVE`,
`BEST_FIRST`, `ASTAR`, `DEEPEN`, `BOUNDED_BEST_FIRST`),
`linarithSolve.prove*` and `linarithReplay.mkthm`/`refute*`.

Steps:
1. Add `rules/traceUtil.{sig,sml}`:
   ```sml
   type tracer
   type level
   val create   : {group : string, prefix : string, doc : string} -> tracer
   val flag     : tracer -> HOLFlags.flag
   val level_of : tracer -> Context.t -> level
   val silent   : level
   val trace    : level -> int -> (unit -> string) -> unit
   ```
   Selftest in `rules/selftest.sml`: the level is read from the given
   context, not the global one, and `silent` prints nothing.
2. Port one engine per commit: linarith (`work` carries `level`;
   `linarithData.trace` takes a thunk), classical, clasimp, blast
   (`cache` carries `level`), aesop (level read once in
   `search_core_with` (:846) / `resume_budget_session` (:1004); the flag
   is renamed into the shared convention).
3. Drop the `trace_flag` exports nothing reads (`clasetReplay.sig:51`,
   `linarithData.sig:236`).  Selftests that set flags use
   `traceUtil.flag`.
4. The trace-text tests (`messages_at` in `blast/selftest.sml`,
   `auto_trace_messages` in `clasimp/selftest.sml`) pass unchanged:
   the output is byte-identical.
5. The registered trace names (`"blast.trace"`, `"aesop.trace"`, …)
   do not change: only the SML bindings do.  So
   `tableauLib.BLAST_TAC.smd`, `BLAST_DEPTH_TAC.smd` and
   `linarithLib.smd`, which document the trace names, stay valid.  No
   Docfile changes.

C1 runs after C4, so there are fewer entry points to port.  C3 uses its
`level`.

---

## 7. C3: a refused Match step is reported as data (D83)

Today a `note_skip` callback runs through `try_rule`
(`clasetStep.sml:645`), `rule_results(_with)` (:1047, :1099),
`supplied_rule_results_with` (:1133) and `bimatch2_results` (:1593),
only so that `settle_rule` (:515) can print one trace line.
Context-free steps pass `no_note`.  As a result, aesop's supplied rules
(`aesopRule.sml:58,72,151,446`) lost the skip trace they printed before
`eaea1f1bc3`.

### 7.1 Steps

1. **Failing-first test** in `aesop/selftest.sml`: a supplied Match rule
   with an unfixed premise variable traces "skipping safe rule with
   unfixed premise variables" at `aesop.trace ≥ 1` and nothing at 0.
2. `settle_rule` and `try_rule` report the refusal in their result.
   For example, the result sequence carries a refusal count, or a
   `Refused` element filtered out by `rule_results`.
3. The cascades that own a context (`safe_cascade_in`,
   `clarify_cascade_in`) trace refusals at their `level` (C1).  Aesop's
   search traces them for its supplied rules.
4. Delete `note_skip`, `skip_note` and `no_note` from all signatures.

### 7.2 Classical checks

The classical trace tests stay byte-identical.

### 7.3 Aesop checks

The new test passes.

### 7.4 Fallback trigger (decided)

Switch to **fallback B** if reporting the refusal requires changing
aesop's `EngineStep`/`MultiStep` rule representation or the
`aesopSearch` step interface, i.e. if it reaches beyond
`clasetStep` and `aesopRule`.  Fallback B:
- `rule_step`/`rule_step_budgeted` take a context;
- aesop passes its own;
- `note_skip` stays internal to `clasetStep`.

---

## 8. Order

1. **G0** (correctness).  The spike decides the branch.
2. **G1** (correctness).  It shares the "context-derived simpset" idea
   with G0.
3. **G2** (correctness; edits outside src/auto).
4. **C2**
5. **C4**
6. **C1**
7. **C3**

## 9. Verification and cost

For every item:
- the changed directory's `selftest.exe`;
- then the `upto-auto` gate (`-j 2`, `limit.sh`);
- G2, and G0 if it falls back to A: `bin/build -F -t`;
- G0, G1 and C2 also need their `theory_tests`;
- an item that edits Docfiles (only G1): the `upto-auto` gate skips
  the help build, as every partial sequence does.  `bin/build -F -t`
  runs it, evaluating each entry's `>>` examples, so G1 also needs the
  full build.  The run after G2 covers both if G1 and G2 are handed
  off together.  Then read the new entries' generated `.txt` against
  the §0 Docfile rules.

Performance (a measured slowdown blocks the change, which is then
redesigned):
- **G0:** one fragment rebuild per declaration.  Compare theory load
  time of `seeds/` and `clasimp/theory_tests` against `6148ba849e`.
- **G1:** one simpset derivation per distinct `(srw_ss, [arith])` pair,
  instead of one per `srw_ss`.  Compare the clasimp and aesop selftest
  time budgets and the benchmark timings.
- **G2:** neutral.  The aesop split cache already keys on the theorems.
- **C1, C3, C4:** values move, no new work.  Selftest budgets must
  not move.
- **C2:** removes one database read per `uptodate_delta`.
