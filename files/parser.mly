%token Lend
%token <int> Lint
%token Lplus

// Rendre Lplus associatif à gauche (1 + 2 + 3 devient forcément (1 + 2) + 3)
%left Lplus

%start prog
%type <Ast.Syntax.prog> prog

%%

prog:
| e = expr ; p = prog { e :: p}
| Lend { [] }
;

expr:
| n = Lint { Int { value = n ; pos = $startpos(n) } }
// Créer un Call lorsque deux expressions sont séparées par un +
| a = expr ; Lplus ; b = expr {
  Call { func = "_add" ; args = [ a ; b ] ; pos = $startpos($2) }  
}