open Ast.IR
open Mips

(* Associe de variables à un offset sur la pile *)
type env = (string * int) list

let compile_value = function
  | Int n -> [ Li (V0, n) ]

(* Compilation d'une expression en une instruction MIPS *)
let rec compile_expr env expr =
  match expr with
  | Value v -> compile_value v
  | Call (func_name, args) ->
    (* Faire une liste qui sera le résultat de chaque argument compilé et poussé sur la pile *)
    List.concat_map
      (fun arg -> compile_expr env arg @ [ Addi (SP, SP, -4) ; Sw (V0, Mem (SP, 0)) ])
      args

    (* Sauter à la fonction *)
    @ [ Jal (Lbl func_name) ]

    (* Dépiler les arguments *)
    @ [ Addi (SP, SP, 4 * List.length args) ]


(* Compilation d'une instruction en une instruction MIPS *)
let compile_instr env instr =
  match instr with
  | Decl v ->
    let new_offset = -4 * (List.length env + 1) in
    let new_env = (v, new_offset) :: env in
    [ Addi (SP, SP, -4) ], new_env
  | Assign (var, expr) ->
    let offset =
      match List.assoc_opt var env with
      | Some offset -> offset
      | None -> failwith (Printf.sprintf "Unbound Variable '%s' in env" var)
    in
      let compiled_expr = compile_expr env expr in
      compiled_expr @ [ Sw (V0, Mem (SP, offset)) ], env
  | Return expr ->
    let compiled_expr = compile_expr env expr in
    compiled_expr @ [ B "ret" ], env

(* Compilation du programme en instructions MIPS *)
let rec compile_prog env prog =
  match prog with
  | [] -> [], env (* Cas de base : programme vide *)
  | instr :: p ->
      let compiled_instr, new_env = compile_instr env instr in
      let compiled_prog, final_env = compile_prog new_env p in
      compiled_instr @ compiled_prog, final_env

(* Point d'entrée pour la compilation du programme *)
let compile prog =
  let compiled_prog, final_env = compile_prog [] prog in
  let stack_size = 4 * List.length final_env in
  {
    text = Baselib.stdlib
      @ [ Label "main" ]
      (* Sauvegarder l'adresse de retour du main *)
      @ [ Addi (SP, SP, -4) ; Sw (RA, Mem (SP, 0)) ]
      (* Contenu du main : instructions compilées *)
      @ compiled_prog
      (* Libérer l'espace alloué pour les variables *)
      @ [ Addi (SP, SP, stack_size) ]
      (* Créer une étiquette de retour du programme *)
      @ [ Label "ret"
        ; Lw (RA, Mem (SP, 0))
        ; Addi (SP, SP, 4)
        ; Jr RA
      ] ;
    data = []  (* Section data : vide pour l'instant *)
  }