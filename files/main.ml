open Lexing

let print_err msg pos =
  Printf.eprintf "Error on line %d col %d: %s.\n"
    pos.pos_lnum (pos.pos_cnum - pos.pos_bol) msg ;
  exit 1

let () =
  if Array.length Sys.argv <> 2 then begin
    Printf.eprintf "Usage: %s <FILE>\n" Sys.argv.(0) ;
    exit 1
  end ;

  (* Ouverture du fichier source *)
  let file = open_in Sys.argv.(1) in
  let buffer = Lexing.from_channel file in

  try
    (* Analyse lexicale et syntaxique *)
    let syntax = Parser.prog Lexer.token buffer in
    close_in file ;

    (* Analyse sémantique *)
    let ir1 = Semantics.analyze syntax in

    let ir2 = Simplifier.simplify ir1 in

    (* Compilation *)
    let mips = Compiler.compile ir2 in

    (* Génération de l'assembleur MIPS *)
    Mips.emit stdout mips
  with
  | Lexer.Error c ->
    print_err (Printf.sprintf "unrecognized char: '%c'" c)
              (Lexing.lexeme_start_p buffer)
  | Parser.Error ->
    print_err "syntax error" (Lexing.lexeme_start_p buffer)