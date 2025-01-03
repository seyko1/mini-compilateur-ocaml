
%token Lend
%token <int> Lint

%start prog
%type <Ast.Syntax.prog> prog

%%

prog:
| e = expr ; p = prog { e :: p}
| Lend { [] }
;

expr:
| n = Lint { Int { value = n ; pos = $startpos(n) } }