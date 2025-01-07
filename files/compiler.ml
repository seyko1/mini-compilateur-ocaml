open Ast.IR2
open Ast.V2
open Mips

(* Gère l'association entre les noms des variables et leurs emplacements en mémoire. *)
module Env = Map.Make(String)

(* Regroupe le code généré, l'environnement des variables, et le décalage de pile. *)
type info = {
  code        : Mips.instr list ;
  env         : Mips.loc Env.t ;
  fp_offset   : int ;
  return_label: string
}

let compile_value = function
  | Int n  -> [ Li (V0, n) ]
  | Bool b -> [ Li (V0, if b then 1 else 0) ]
  | Data l -> [ La (V0, Lbl l) ]

(* Compilation d'une expression en une instruction MIPS *)
let rec compile_expr expr env =
  match expr with
  | Value v -> compile_value v
  | Var v   -> [ Lw (V0, Env.find v env) ]
  | Call (func_name, args) ->
    let compiled_args = List.rev_map
      ( fun arg ->
        compile_expr arg env
        (* Empiler l'argument *)
        @ [ Addi (SP, SP, -4)
          ; Sw (V0, Mem (SP, 0)) ]
      ) args
    in
    List.flatten compiled_args
    (*  Sauter à la fonction puis dépiler les arguments *)
    @ [ Jal (Lbl func_name)
      ; Addi (SP, SP, 4 * (List.length args)) ]

(* Compilation d'une instruction en une instruction MIPS *)
let rec compile_instr instr info =
  match instr with
  | Decl v ->
    { info with
      env       = Env.add v (Mem (FP, -info.fp_offset)) info.env ;
      fp_offset = info.fp_offset + 4
    }
  | Assign (var, expr) ->
    { info with
      code = info.code
             @ compile_expr expr info.env
             @ [ Sw (V0, Env.find var info.env) ]
    }
  | Return expr ->
    { info with
      code = info.code
             @ compile_expr expr info.env
             @ [ B info.return_label ]
    }
and compile_block block info =
  match block with
  | [] -> info
  | instr :: block ->
    compile_block block (compile_instr instr info)

let compile_def (Func (name, args, block)) =
  let compiled_block = compile_block
    block
    {
      code = [] ; 
      (* Mini environnent pour stocker les arguments de la fonction et leur offset dans le frame pointer *)
      env = List.fold_left
            (fun env (index, arg) ->
              Env.add arg (Mem (FP, 4 * index)) env
            )
            (*  accumulateur *)
            Env.empty
            (* liste de départ : paires d'index / argument *)
            (List.mapi (fun index arg -> index + 1, arg) args) ;
      fp_offset = 8 ;
      return_label = "ret_" ^ name
    }
  in
  (* code *)
  []
  @ [ Label name
      ; Addi (SP, SP, -compiled_block.fp_offset)
      ; Sw (RA, Mem (SP, compiled_block.fp_offset - 4))
      ; Sw (FP, Mem (SP, compiled_block.fp_offset - 8))
      ; Addi (FP, SP, compiled_block.fp_offset - 4)
    ]
  @ compiled_block.code
  @ [ Label compiled_block.return_label
      ; Addi (SP, SP, compiled_block.fp_offset)
      ; Lw (RA, Mem (FP, 0))
      ; Lw (FP, Mem (FP, -4))
      ; Jr RA
    ]

(* Compilation du programme en instructions MIPS *)
let rec compile_prog prog =
  match prog with
  | [] -> [] (* Cas de base : programme vide *)
  | def :: prog ->
    let compiled_def = compile_def def in
    compiled_def @ (compile_prog prog)

(* Point d'entrée pour la compilation du programme *)
let compile (prog, data) =
  {
    text = Baselib.stdlib @ compile_prog prog;
    data = List.map (fun (l, s) -> (l, Asciiz s)) data
  }