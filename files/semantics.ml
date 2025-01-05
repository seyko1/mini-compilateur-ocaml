open Ast
open Baselib

exception Error of string * Lexing.position

(* Analyse sémantique d'une expression *)
let rec analyze_expr env expr =
  match expr with
  | Syntax.Int n  -> IR.Int n.value
  | Syntax.Call c ->
    match Env.find_opt c.func env with
    | None ->
      raise (Error (Printf.sprintf "unknown function '%s'" c.func, c.pos))
    | Some (Func_t (_, _)) ->
      (* Commencer par une simple analyse des expressions reçues en argument *)
      let analyzed_args = List.map (fun arg -> analyze_expr env arg) c.args in
      IR.Call (c.func, analyzed_args)
    | Some _ ->
      raise (Error (Printf.sprintf "not a function '%s'" c.func, c.pos)) 

(* Analyse sémantique du programme *)
let analyze_instr env instr =
  match instr with
  | Syntax.Decl d ->
    IR.Decl d.name, Env.add d.name d.type_t env
  | Syntax.Return r ->
    let analyzed_expr = analyze_expr env r.expr in
    IR.Return analyzed_expr, env

(* Analyse sémantique du programme *)
let rec analyze_prog env prog =
  match prog with
  | [] -> []
  | instr :: p ->
    let analyzed_instr, new_env = analyze_instr env instr in
    analyzed_instr :: analyze_prog new_env p

(* Point d'entrée pour l'analyse sémantique *)
let analyze prog =
  analyze_prog Baselib.types prog