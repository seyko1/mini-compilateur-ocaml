open Ast.IR
open Mips

(* Compilation d'une expression en une instruction MIPS *)
let compile_expr env expr =
  match expr with
  | Int n -> Li (V0, n)

  (* Compilation du programme en instructions MIPS *)
let rec compile_prog env prog =
  match prog with
  | [] -> [] (* Cas de base : programme vide *)
  | e :: p ->
      let compiled_expr = compile_expr env e in
      compiled_expr :: compile_prog env p

(* Point d'entrée pour la compilation du programme *)
let compile prog =
  {
    text = compile_prog () prog ; (* Section text : instructions compilées *)
    data = []  (* Section data : vide pour l'instant *)
  }