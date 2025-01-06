type type_t =
  | Int_t
  | Bool_t
  | Func_t of type_t * type_t list

let rec string_of_type_t t =
  match t with
  | Int_t -> "int"
  | Bool_t -> "bool"
  | Func_t (ret, args) ->
      (if List.length args > 1 then "(" else "")
      ^ String.concat ", " (List.map string_of_type_t args)
      ^ (if List.length args > 1 then ")" else "")
      ^ " -> " ^ string_of_type_t ret

module Syntax = struct

  type ident = string

  type value =
    | Int  of int
    | Bool of bool

  type expr =
    | Value of { value: value ; pos: Lexing.position }
    | Var   of { name : ident ; pos : Lexing.position }
    | Call  of { func: string ; args: expr list ; pos: Lexing.position }

  type instr =
    | Decl   of { name : ident ; type_t : type_t ; pos : Lexing.position }
    | Assign of { var: ident ; expr: expr ; pos: Lexing.position }
    | Return of { expr: expr ; pos: Lexing.position }

  type prog = instr list

end

(* Représentation intermédiaire *)
module IR = struct

  type ident = string

  type value =
    | Int  of int
    | Bool of bool

  type expr =
    | Value  of value
    | Var    of ident
    | Call   of string * expr list

  type instr =
    | Decl   of ident
    | Assign of ident * expr
    | Return of expr

  type prog = instr list

end