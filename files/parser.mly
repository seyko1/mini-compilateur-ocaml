
%token Lend

%start prog
%type <Ast.Syntax.prog> prog

%%

prog:
| Lend { [] }
;