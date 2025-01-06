type label = string

(* Types pour les registres MIPS *)
type reg =
  | V0
  | A0
  | T0
  | T1
  | RA
  | SP
  | FP

(* Type représentant une localisation en mémoire *)
type loc =
  | Lbl of label
  | Mem of reg * int (* calculé à partir d'un registre et d'un décalage *)

(* Types pour les instructions MIPS *)
type instr =
  | Nop
  | Label   of label
  | Li      of reg * int
  | La      of reg * loc
  | Addi    of reg * reg * int
  | Add     of reg * reg * reg
  | Sub     of reg * reg * reg
  | Sw      of reg * loc
  | Lw      of reg * loc
  | Jal     of loc
  | Jr      of reg
  | B       of label
  | Syscall

(* Types pour les directives MIPS *)
type directive = 
  | Asciiz of string

(* Déclaration de directives MIPS *)
type decl = label * directive

(* Structure du programme MIPS *)
type mips = {
  text: instr list ;
  data: decl list ;
}

(* Conversion des registres en chaîne de caractères *)
let format_reg = function
  | V0 -> "$v0"
  | A0 -> "$a0"
  | T0 -> "$t0"
  | T1 -> "$t1"
  | RA -> "$ra"
  | SP -> "$sp"
  | FP -> "$fp"

let format_loc = function
  | Lbl label -> label
  | Mem (reg, offset) -> Printf.sprintf "%d(%s)" offset (format_reg reg)

(* Conversion des instructions en chaîne de caractères *)
let format_instr = function
  | Nop                         -> "  nop"
  | Label label                 -> Printf.sprintf "%s:" label
  | Li (reg, value)             -> Printf.sprintf "  li %s, %d" (format_reg reg) value
  | La (reg, loc)               -> Printf.sprintf "  la %s, %s" (format_reg reg) (format_loc loc)
  | Addi (reg_dest, reg, value) -> Printf.sprintf "  addi %s, %s, %d" (format_reg reg_dest) (format_reg reg) value
  | Add (reg_dest, reg1, reg2)  -> Printf.sprintf "  add %s, %s, %s" (format_reg reg_dest) (format_reg reg1) (format_reg reg2)
  | Sub (reg_dest, reg1, reg2)  -> Printf.sprintf "  sub %s, %s, %s" (format_reg reg_dest) (format_reg reg1) (format_reg reg2)
  | Sw (reg, loc)               -> Printf.sprintf "  sw %s, %s" (format_reg reg) (format_loc loc)
  | Lw (reg, loc)               -> Printf.sprintf "  lw %s, %s" (format_reg reg) (format_loc loc)
  | Jal loc                     -> Printf.sprintf "  jal %s" (format_loc loc)
  | Jr reg                      -> Printf.sprintf "  jr %s" (format_reg reg)
  | B label                     -> Printf.sprintf "  b %s" label
  | Syscall                     -> Printf.sprintf "  syscall"

(* Conversion des directives en chaîne de caractères *)
let format_directive = function
  | Asciiz s -> Printf.sprintf ".asciiz \"%s\"" s

(* Génération et écriture du programme MIPS dans un fichier de sortie *)
let emit output_channel mips =
  (* Section .text *)
  Printf.fprintf output_channel ".text\n" ;

  Printf.fprintf output_channel ".globl main\n" ;
  List.iter
    (fun i ->
      Printf.fprintf output_channel "%s\n" (format_instr i)
    )
    mips.text ;

  (* Section .data *)
  Printf.fprintf output_channel ".data\n" ;
  List.iter
    (fun (label, directive) ->
      Printf.fprintf output_channel "%s: %s\n" label (format_directive directive)
    )
    mips.data