open Ast

(* Analyse sémantique d'une expression *)
let analyze_expr env expr =
  match expr with
  | Syntax.Int n -> IR.Int n.value

(* Analyse sémantique du programme *)
let rec analyze_prog env prog =
  match prog with
  | [] -> []
  | e :: p ->
    let analyzed_expr = analyze_expr env e in
    analyzed_expr :: analyze_prog env p

(* Point d'entrée pour l'analyse sémantique *)
let analyze prog =
  analyze_prog () prog