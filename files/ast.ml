type type_t =
  | Int_t
  | Func_t of type_t * type_t list

module Syntax = struct

  type expr =
    | Int of { value: int ; pos: Lexing.position }
    | Call of { func: string ; args: expr list ; pos: Lexing.position }

  type instr =
    | Return of { expr: expr ; pos: Lexing.position }

  type prog = instr list

end

(* Représentation intermédiaire *)
module IR = struct

  type expr =
    | Int of int
    | Call of string * expr list

  type instr =
    | Return of expr

  type prog = instr list

end