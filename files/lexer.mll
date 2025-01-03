{
    open Parser

    exception Error of char
}

rule token = parse
| eof { Lend }
| _ as c { raise (Error c) }