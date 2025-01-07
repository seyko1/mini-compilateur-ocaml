open Ast
open Baselib

exception Error of string * Lexing.position

let err_type expected given pos =
  raise (
    Error (
      Printf.sprintf
        "expected %s but given %s"
        (string_of_type_t expected)
        (string_of_type_t given),
      pos
    )
  )

(* Compare deux listes de types élément par élément *)
let rec compare_types expected given pos =
  match (expected, given) with
  | [], [] -> ()
  | t1 :: rest1, t2 :: rest2 ->
     if t1 <> t2 then
      err_type t1 t2 pos
     else
      compare_types rest1 rest2 pos  (* vérifier les args restants *)
  | _ ->  (* Longueurs différentes ? *)
      raise (Error (Printf.sprintf "Mismatch length of lists", pos))

let analyze_value value =
  match value with
  (* Renvoyer la valeur et le type *)
  | Syntax.Int n  -> (V1.Int n, Int_t)
  | Syntax.Bool b -> (V1.Bool b, Bool_t)
  | Syntax.Str s  -> (V1.Str s, Str_t)

(* Analyse sémantique d'une expression *)
let rec analyze_expr env expr =
  match expr with
  | Syntax.Value v  ->
    let (value, type_t) = analyze_value v.value in
    (IR1.Value value, type_t)
  | Syntax.Var v ->
    if Env.mem v.name env then
      let found_type = Env.find v.name env in
      IR1.Var v.name, found_type
    else
      raise (Error (Printf.sprintf "unbound variable '%s'" v.name, v.pos))
  | Syntax.Call c ->
    match Env.find_opt c.func env with
    | None ->
      raise (Error (Printf.sprintf "unknown function '%s'" c.func, c.pos))
    | Some (Func_t (return_type, arg_types)) ->
      (* Commencer par une simple analyse des expressions reçues en argument *)
      let analyzed_args = List.map (fun arg -> analyze_expr env arg) c.args in
      let arg_types_given = List.map snd analyzed_args in
      compare_types arg_types arg_types_given c.pos ;
      IR1.Call (c.func, List.map fst analyzed_args), return_type
    | Some _ ->
      raise (Error (Printf.sprintf "not a function '%s'" c.func, c.pos)) 

(* Analyse sémantique d'une instruction *)
let analyze_instr env instr =
  match instr with
  | Syntax.Decl d ->
    IR1.Decl d.name, Env.add d.name d.type_t env
  | Syntax.Assign a ->
    (* Vérifier si l'on écrit dans une variable qui existe *)
    if not (Env.mem a.var env) then
      raise (Error (Printf.sprintf "unbound variable: '%s'" a.var, a.pos));
    let var_type = Env.find a.var env in
    let analyzed_expr, analyzed_type = analyze_expr env a.expr in
    if var_type <> analyzed_type then
      err_type var_type analyzed_type a.pos;
    IR1.Assign (a.var, analyzed_expr), env
  | Syntax.Return r ->
    let analyzed_expr, _ = analyze_expr env r.expr in
    IR1.Return analyzed_expr, env

(* Analyse sémantique d'un bloc d'instructions *)
let rec analyze_block env block =
  match block with
  | [] -> [], env
  | instr :: block ->
    let analyzed_instr, new_env = analyze_instr env instr in
    let analyzed_block, final_env = analyze_block new_env block in
    (analyzed_instr :: analyzed_block), final_env

(* Analyse sémantique de définition d'une fonction *)
let analyze_def env def =
  match def with
  | Syntax.Func f ->
    if Env.mem f.name env then
      raise (Error (Printf.sprintf "function '%s' already defined" f.name, f.pos))
    else
      let analyzed_block, _ = analyze_block env f.block in
      (* Renvoyer la définition IR1 avec le block analysé et l'environnement mis à jour *)
      IR1.Func (f.name, List.map (fun (a: Syntax.arg) -> a.name) f.args, analyzed_block),
      Env.add f.name (Func_t (Int_t, List.map (fun (a: Syntax.arg) -> a.type_t) f.args)) env

(* Analyse sémantique du programme *)
let rec analyze_prog env prog =
  match prog with
  | [] -> []
  | def :: p ->
    let analyzed_def, new_env = analyze_def env def in
    analyzed_def :: analyze_prog new_env p

(* Point d'entrée pour l'analyse sémantique *)
let analyze prog =
  analyze_prog Baselib.types prog