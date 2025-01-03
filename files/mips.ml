type label = string

(* Types pour les registres MIPS *)
type reg =
| V0
| A0

(* Types pour les instructions MIPS *)
type instr =
| Nop
| Li of reg * int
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

(* Conversion des instructions en chaîne de caractères *)
let format_instr = function
| Nop         -> "  nop"
| Li (reg, i) -> Printf.sprintf "  li %s, %d" (format_reg reg) i
| Syscall     -> "  syscall"

(* Conversion des directives en chaîne de caractères *)
let format_directive = function
| Asciiz s -> Printf.sprintf ".asciiz \"%s\"" s

(* Génération et écriture du programme MIPS dans un fichier de sortie *)
let emit output_channel mips =
  (* Section .text *)
  Printf.fprintf output_channel ".text\n.globl main\nmain:\n" ;
  List.iter
    (fun i ->
      Printf.fprintf output_channel "%s\n" (format_instr i)
    )
    mips.text ;

  Printf.fprintf output_channel "  jr $ra\n" ;

  (* Section .data *)
  Printf.fprintf output_channel ".data\n" ;
  List.iter
    (fun (label, directive) ->
      Printf.fprintf output_channel "%s: %s\n" label (format_directive directive)
    )
    mips.data