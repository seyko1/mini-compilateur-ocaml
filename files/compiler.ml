open Ast.IR
open Mips

(* Compilation d'une expression en une instruction MIPS *)
let rec compile_expr env expr =
  match expr with
  | Int n -> [ Li (V0, n) ]
  | Call (func_name, args) ->
    (* Faire une liste qui sera le résultat de chaque argument compilé et poussé sur la pile *)
    List.concat_map
      (fun arg -> compile_expr env arg @ [ Addi (SP, SP, -4) ; Sw (V0, Mem (SP, 0)) ])
      args
    
    (* Sauvegarder l'adresse de retour sur la pile *)
    @ [ Addi (SP, SP, -4) ; Sw (RA, Mem (SP, 0)) ]

    (* Sauter à la fonction *)
    @ [ Jal (Lbl func_name) ]

    (* Restaurer l'adresse de retour *)
    @ [ Lw (RA, Mem (SP, 0)) ; Addi (SP, SP, 4) ]

    (* Dépiler les arguments *)
    @ [ Addi (SP, SP, 4 * List.length args) ]


(* Compilation d'une instruction en une instruction MIPS *)
let compile_instr env instr =
  match instr with
  | Return expr ->
    let compiled_expr = compile_expr env expr in
    compiled_expr @ [ B "ret" ]

(* Compilation du programme en instructions MIPS *)
let rec compile_prog env prog =
  match prog with
  | [] -> [] (* Cas de base : programme vide *)
  | instr :: p ->
      let compiled_instr = compile_instr env instr in
      compiled_instr @ compile_prog env p

(* Point d'entrée pour la compilation du programme *)
let compile prog =
  {
    text = Baselib.stdlib
      @ [ Label "main" ]
      (* Sauvegarder l'adresse de retour du main *)
      @ [ Addi (SP, SP, -4) ; Sw (RA, Mem (SP, 0)) ]
      @ compile_prog () prog (* Contenu du main : instructions compilées *)
      (* Créer une étiquette de retour du programme *)
      @ [ Label "ret"
        ; Lw (RA, Mem (SP, 0))
        ; Addi (SP, SP, 4)
        ; Jr RA
      ] ;
    data = []  (* Section data : vide pour l'instant *)
  }