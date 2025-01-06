%token Lreturn Lassign Lsc Lend
%token <int> Lint
%token <bool> Lbool
%token <string> Lstring
%token <string> Lvar
%token <Ast.type_t> Ltype
%token Lplus Lsub

// Rendre Lplus associatif à gauche (1 + 2 + 3 devient forcément (1 + 2) + 3)
%left Lplus Lsub

%start prog
%type <Ast.Syntax.prog> prog

%%

prog:
| i = instr ; p = prog { i @ p }
| Lend { [] }
;

instr:
  // Déclaration d'une variable
  | t = Ltype ; v = Lvar ; Lsc {
    [ Decl { name = v ; type_t = t ; pos = $startpos } ]
  }
  // Assignation d'une variable déjà déclarée
  | v = Lvar ; Lassign ; e = expr ; Lsc {
    [ Assign { var = v ; expr = e ; pos = $startpos(v) } ]
  }
  (* Déclaration et assignation inline *)
  | t = Ltype ; v = Lvar ; Lassign ; e = expr ; Lsc {
      [ Decl { name = v ; type_t = t ; pos = $startpos(v) }
      ; Assign { var = v ; expr = e ; pos = $startpos($3) } ]
    }
  // Retour d'expression
  | Lreturn; e = expr; Lsc { [ Return { expr = e ; pos = $startpos(e) } ] }
;

expr:
  | n  = Lint    { Value { value = Int n ; pos = $startpos(n) } }
  | b  = Lbool   { Value { value = Bool b ; pos = $startpos } }
  | s  = Lstring { Value { value = Str s ; pos = $startpos } }
  | id = Lvar    { Var { name = id ; pos = $startpos } }
  // Créer un Call lorsque deux expressions sont séparées par un opérateur
  | a  = expr ; op = operator ; b = expr %prec Lplus {
    let ident = match op with
      | Lplus -> "_add"
      | Lsub  -> "_sub"
      | _     -> failwith "unexpected operator"
    in
    Call { func = ident ; args = [ a ; b ] ; pos = $startpos(op) }  
  }
;

operator:
| Lplus { Lplus }
| Lsub { Lsub }
;