open HolKernel testutils
val _ = new_theory "auto_engine_review"
fun check (name, predicate) =
  (tprint name; if predicate () then OK () else die "failed")
fun closes tactic goal =
  ((case Tactical.VALID tactic goal (Context.snapshot ()) of
      ([], validation) => (ignore (validation []); true)
    | _ => false) handle HOL_ERR _ => false)
val x = ``x:'a``
val z = ``z:'a``
val fact_x = GEN x (REFL ``FST ((x,x):'a#'a)``)
val fact_z = GEN z (REFL ``FST ((z,z):'a#'a)``)
val insertion_goal : Abbrev.goal =
  ([], ``(FST ((u,u):'b#'b) = u) /\ ((x:'a) = x)``)
fun inserted fact =
  case #1 (Tactical.VALID (clasetLib.INSERT_FACTS_TAC [fact])
    insertion_goal (Context.snapshot ())) of
      [(assumptions, _)] => assumptions
    | _ => raise Fail "one residual goal expected"
val _ = check
  ("the input facts differ only in their bound variable names",
   fn () => aconv (concl fact_x) (concl fact_z))
val _ = check
  ("bound-variable renaming changes supplied fact type instances",
   fn () =>
     let val a = inserted fact_x and b = inserted fact_z
     in
       print ("\n  x instances=" ^ Int.toString (length a) ^
              "; z instances=" ^ Int.toString (length b) ^ "\n");
       not (ListPair.allEq (fn (left,right) => aconv left right) (a,b))
     end)
val _ = new_definition ("review_P_def", ``review_P (x:'a) <=> T``)
val q_def = new_definition ("review_Q_def", ``review_Q (x:'a) <=> T``)
val implication = Tactical.prove
  (``!x:'a. review_P x ==> review_Q x``, Rewrite.REWRITE_TAC [q_def])
val use_goal = ([``review_P (a:'a)``], ``review_Q (a:'a)``)
val _ = check
  ("clarsimp uses an explicitly inserted conditional fact",
   fn () => closes
     (Tactical.THEN (Tactic.ASSUME_TAC implication,
                     clasimpLib.CLARSIMP_TAC [])) use_goal)
val _ = check
  ("clarsimp loses that fact when passed as a plain tactic argument",
   fn () => not (closes (clasimpLib.CLARSIMP_TAC [implication]) use_goal))
val _ = check
  ("auto can use the same argument through unsafe rule search",
   fn () => closes (clasimpLib.AUTO_TAC [implication]) use_goal)
val forward_cs = clasetLib.add_rule
  {kind = clasetRules.Forward, safe = true, prio = NONE}
  ("review_forward", implication) clasetLib.empty_cs
val forwards = aesopLib.CS_AESOP_TAC
  {max_rapps = 1000, max_depth = 50} forward_cs simpLib.empty_ss
fun atom head i = mk_comb
  (head, mk_var ("item" ^ Int.toString i, Type.alpha))
val p_head = ``review_P:'a->bool``
val q_head = ``review_Q:'a->bool``
val ps = List.tabulate (201, atom p_head)
val qs = List.tabulate (200, atom q_head)
val target = atom q_head 200
val _ = check
  ("forward search misses the only new consequence after 200 duplicates",
   fn () => not (closes forwards (ps @ qs, target)))
val _ = check
  ("the same forward proof succeeds when that assumption is first",
   fn () => closes forwards (List.rev ps @ qs, target))
