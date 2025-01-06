{
    open Parser

    exception Error of char
}

let num        = ['0' - '9']+
let alpha      = ['a'-'z' 'A'-'Z']
let identifier = alpha (alpha | num | '-' | '_')*

rule token = parse
| eof              { Lend }
| [' ' '\t']+      { token lexbuf } (* appel récursif pour passer au token suivant *)
| '\n'             { Lexing.new_line lexbuf ; token lexbuf }
| "return"         { Lreturn }
| "int"            { Ltype (Int_t) }
| identifier as id { Lvar id }
| '='              { Lassign }
| ';'              { Lsc }
| '+'              { Lplus }
| '-'              { Lsub }
| num as n         { Lint (int_of_string n) }
| _ as c           { raise (Error c) }