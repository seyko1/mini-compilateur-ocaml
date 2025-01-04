open Ast
open Mips

module Env = Map.Make(String)

(* Fonctions natives du language *)
let types =
  Env.of_list [
    (* Associer _add au type Func_t qui renverra un Int_t et prendra exactement deux arguments Int_t *)
    "_add", Func_t (Int_t, [ Int_t ; Int_t ]) ;
    "_sub", Func_t (Int_t, [ Int_t ; Int_t ])
  ]

(* Fonctions natives du language pour MIPS *)
let stdlib =
  (* Fonction _add  *)
  [ Label "_add"
  ; Lw (T0, Mem (SP, 8))
  ; Lw (T1, Mem (SP, 4))
  ; Add (V0, T0, T1)
  ; Jr RA
  ]
  @
  [ Label "_sub"
  ; Lw (T0, Mem (SP, 8))
  ; Lw (T1, Mem (SP, 4))
  ; Sub (V0, T0, T1)    
  ; Jr RA               
  ]