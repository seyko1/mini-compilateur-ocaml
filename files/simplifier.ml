open Ast
open Baselib

let collect_constant_strings code env =
  let counter = ref 0 in
  let ccs_value env = function
    | V1.Bool b -> V2.Bool b, env
    | V1.Int n -> V2.Int n, env
    | V1.Str s ->
      let result = Env.fold (fun _ v acc -> if v = s then Some v else acc) env None in
       match result with
       (* Si une chaine correspond à s dans l'environnement *)
       | Some label ->
          V2.Data label, env
       (* Si aucune chaine ne correspond, ajouter s dans l'environnement *)
       | None -> 
          let label = "str" ^ (string_of_int !counter) in
          counter := !counter + 1
          ; let new_env = Env.add label s env in
          V2.Data label, new_env
  in
  let rec ccs_expr env = function
    | IR1.Value v ->
      let v, new_env = ccs_value env v in
      IR2.Value v, new_env
    | IR1.Var v -> IR2.Var v, env
    | IR1.Call (f, args) ->
      let args2, new_env = List.fold_left (fun (args2_acc, env) arg ->
        let arg2, new_env = ccs_expr env arg in
        (arg2 :: args2_acc, new_env)
      ) ([], env) args in
      IR2.Call (f, List.rev args2), new_env
  in
  let ccs_instr env = function
    | IR1.Decl v -> IR2.Decl v, env
    | IR1.Assign (var, expr) ->
      let expr2, new_env = ccs_expr env expr in
      IR2.Assign (var, expr2), new_env
    | IR1.Return expr ->
      let expr2, new_env = ccs_expr env expr in
      IR2.Return expr2, new_env
  in
  let rec ccs_prog env = function
    | [] -> [], env
    (* i: premiere instruction, r: reste de la liste *)
    | i :: r ->
       let i2, new_env = ccs_instr env i in
       let prog2, final_env = ccs_prog new_env r in
       i2 :: prog2, final_env
  in
  let code2, env_final = ccs_prog env code in
  let const_strings = Env.bindings env_final in
  code2, const_strings

let simplify code = collect_constant_strings code Env.empty