val parse :
  dialect:Cuda_syntax.dialect -> Fpath.t -> (Ast_cpp.program, unit) Tree_sitter_run.Parsing_result.t

val parse_pattern :
  dialect:Cuda_syntax.dialect -> string -> (Ast_cpp.any, unit) Tree_sitter_run.Parsing_result.t
