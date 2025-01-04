open Ast

module Env = Map.Make(String)

let types =
  Env.of_list [
    (* Associer _add au type Func_t qui renverra un Int_t et prendra exactement deux arguments Int_t *)
    "_add", Func_t (Int_t, [ Int_t ; Int_t ])
  ]