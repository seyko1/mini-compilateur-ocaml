%{
  open Ast.Syntax
%}

%token Lreturn
%token Lpar Rpar Lbracket Rbracket Lassign Lsc Lend Lcomma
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
| f = func_def ; p = prog { f @ p }
| Lend { [] }
;

block:
  | i = instr ; b = block { i @ b }
  | { [] }
;

func_def:
  | name = Lvar ; Lpar ; args = func_args ; Rpar ; Lbracket ; block = block ; Rbracket {
      [
        Func {
          name  = name ;
          args  = args ;
          block = block ;
          pos   = $startpos(name)
        }
      ]
    }
;

func_args:
  | t = Ltype ; v = Lvar ; rest = args_tail {
    { type_t = t ; name = v } :: rest
  }
  | { [] }
;

args_tail:
  | Lcomma ; t = Ltype ; v = Lvar ; rest = args_tail {
    { type_t = t ; name = v } :: rest
  }
  | { [] }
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