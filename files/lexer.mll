{
    open Parser

    exception Error of char
}

let num        = ['0' - '9']+
let bool       = "true" | "false"
let alpha      = ['a'-'z' 'A'-'Z']
let identifier = alpha (alpha | num | '-' | '_')*

(* Définit une chaîne pouvant contenir tout sauf des doubles quotes, prend en compte les caractères échappés *)
let string_literal = '"' ([^ '"'] | '\\' '.' )* '"'

rule token = parse
| eof                 { Lend }
| [' ' '\t']+         { token lexbuf } (* appel récursif pour passer au token suivant *)
| '\n'                { Lexing.new_line lexbuf ; token lexbuf }
| "return"            { Lreturn }
| "int"               { Ltype (Int_t) }
| "bool"              { Ltype (Bool_t) }
| "string"            { Ltype (Str_t) }
| bool as b           { Lbool (bool_of_string b) }
| identifier as id    { Lvar id }
| '='                 { Lassign }
| ';'                 { Lsc }
| '+'                 { Lplus }
| '-'                 { Lsub }
| "{"                 { Lbracket }
| "}"                 { Rbracket }
| "("                 { Lpar }
| ")"                 { Rpar }
| ","                 { Lcomma }
| string_literal as s { Lstring (String.sub s 1 (String.length s - 2)) }  (* retirer les guillemets *)
| num as n            { Lint (int_of_string n) }
| _ as c              { raise (Error c) }