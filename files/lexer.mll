{
    open Parser

    exception Error of char
}

let num = ['0' - '9']+

rule token = parse
| eof              { Lend }
| [' ' '\t']+      { token lexbuf } (* appel récursif pour passer au token suivant *)
| '\n'             { Lexing.new_line lexbuf ; token lexbuf }
| "return"         { Lreturn }
| ';'              { Lsc }
| '+'              { Lplus }
| '-'              { Lsub }
| num as n         { Lint (int_of_string n) }
| _ as c           { raise (Error c) }