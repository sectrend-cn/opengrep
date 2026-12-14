(* may raise AST_generic.Error *)
val program : dialect:Ast_cpp.Dialect.t -> Ast_cpp.program -> AST_generic.program

(* refer to `Rule_options.atd` for more details. *)
type cpp_parsing_option = [ `AsFunDef | `AsVarDefWithCtor ]

val any : dialect:Ast_cpp.Dialect.t -> ?parsing_opt:cpp_parsing_option -> Ast_cpp.any -> AST_generic.any
