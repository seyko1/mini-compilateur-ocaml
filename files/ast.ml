type type_t =
  | Int_t
  | Bool_t
  | Str_t
  | Func_t of type_t * type_t list

let rec string_of_type_t t =
  match t with
  | Int_t -> "int"
  | Bool_t -> "bool"
  | Str_t -> "string"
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
  | Str  of string

  type expr =
  | Value of { value: value ; pos: Lexing.position }
  | Var   of { name: ident ; pos: Lexing.position }
  | Call  of { func: string ; args: expr list ; pos: Lexing.position }

  type instr =
  | Decl   of { name: ident ; type_t: type_t ; pos: Lexing.position }
  | Assign of { var: ident ; expr: expr ; pos: Lexing.position }
  | Return of { expr: expr ; pos: Lexing.position }

  type block = instr list

  type arg = { type_t: type_t ; name: ident }

  type def =
    | Func of {
      name: ident ;
      args: arg list ;
      block: block ;
      pos: Lexing.position
    }

  type prog = def list

end

module type Parameters = sig
  type value
end

module V1 = struct
  type value =
    | Int  of int
    | Bool of bool
    | Str  of string (* chaine de caractère *)
end

module V2 = struct
  type value =
    | Int  of int
    | Bool of bool
    | Data of string (* références a des labels dans la section .data *)
end

(* Représentation intermédiaire *)
module IR (P : Parameters) = struct

  type ident = string

  type expr =
    | Value  of P.value
    | Var    of ident
    | Call   of string * expr list

  type instr =
    | Decl   of ident
    | Assign of ident * expr
    | Return of expr
  and block = instr list
  type def =
    | Func of ident * ident list * block
  type prog = def list

end

module IR1 = IR (V1)
module IR2 = IR (V2)