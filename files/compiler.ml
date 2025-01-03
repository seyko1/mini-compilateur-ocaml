open Ast.IR
open Mips

(* Compilation du programme en instructions MIPS *)
let rec compile_prog env prog =
  match prog with
  | [] -> [] (* Cas de base : programme vide *)
  | u :: p -> Nop :: compile_prog env p

(* Point d'entrée pour la compilation du programme *)
let compile prog =
  {
    text = compile_prog () prog ; (* Section text : instructions compilées *)
    data = []  (* Section data : vide pour l'instant *)
  }