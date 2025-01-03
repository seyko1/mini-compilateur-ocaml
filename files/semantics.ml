open Ast.Syntax

(* Analyse sémantique du programme *)
let rec analyze_prog env prog =
  match prog with
  | [] -> []
  | u :: p -> analyze_prog env p

(* Point d'entrée pour l'analyse sémantique *)
let analyze prog =
  analyze_prog () prog