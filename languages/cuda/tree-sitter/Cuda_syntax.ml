(* CUDA extends the C++ CST. The lexer and the grammar remain separate so
   the additional keywords never change the tokenization of C or C++. *)
open Ast_cpp
module CST = Tree_sitter_cuda.CST
module H = Parse_tree_sitter_helpers

type dialect = Ast_cpp.Dialect.t = Cpp | Cuda

module Node = Tree_sitter_bindings.Tree_sitter_output_t
module Error = Tree_sitter_run.Tree_sitter_error

module Positions = Set.Make (struct
  type t = Tree_sitter_run.Loc.pos

  let compare (a : t) (b : t) =
    match Int.compare a.row b.row with
    | 0 -> Int.compare a.column b.column
    | n -> n
end)

type mode = Source of dialect * Positions.t | Pattern of dialect
type env = mode H.env

(* The inherited pattern grammar also accepts ellipses as expressions.
   Reject these in CUDA targets, including nested arguments, while retaining
   native C++ parameter packs and fold expressions. *)
let check_pattern_token (env : env) (tok : Tree_sitter_run.Token.t) =
  match env.extra with
  | Source (Cuda, _) -> raise (Parsing_error.Syntax_error (H.token env tok))
  | Source (Cpp, _)
  | Pattern _ ->
      ()

(* The typed decoder discards ERROR children and inserts missing tokens.
   In files with diagnostics, record which launch subtrees it repaired so a
   missing grid or discarded fifth argument cannot become a valid match. *)
let repaired_launches (root : Node.node) =
  let launches = ref Positions.empty and missing = ref Positions.empty in
  let rec visit (inside : bool) (node : Node.node) : bool =
    let children = Option.value ~default:[] node.children in
    let config =
      match node.kind with
      | Node.Name "call_expression" ->
          List.find_opt
            (fun (n : Node.node) ->
              match n.kind with
              | Node.Name "cuda_launch_configuration" -> true
              | _ -> false)
            children
      | _ -> None
    in
    let inside = inside || Option.is_some config in
    if inside && node.is_missing then
      missing := Positions.add node.start_pos !missing;
    let bad =
      match node.kind with
      | Node.Error -> true
      | _ -> node.is_missing
    in
    let bad =
      List.fold_left
        (fun (bad : bool) (child : Node.node) -> visit inside child || bad)
        bad children
    in
    (match config with
    | Some c when bad -> launches := Positions.add c.start_pos !launches
    | _ -> ());
    bad
  in
  ignore (visit false root);
  (!launches, !missing)

let repaired (env : env) (((loc, _), _, _) : CST.cuda_launch_configuration) =
  match env.extra with
  | Source (Cuda, launches) -> Positions.mem loc.start launches
  | Source (Cpp, _)
  | Pattern _ ->
      false

let file (dialect : dialect) (path : string) =
  let raw =
    match dialect with
    | Cpp -> Tree_sitter_cpp.Parse.parse_source_file path
    | Cuda -> Tree_sitter_cuda.Parse.parse_source_file path
  in
  let res = Tree_sitter_cuda.Parse.parse_input_tree raw in
  match (dialect, res.errors) with
  | Cuda, _ :: _ ->
      let launches, missing = repaired_launches raw.root in
      let errors =
        List.map
          (fun (err : Error.t) ->
            if Positions.mem err.start_pos missing then
              { err with kind = Error_node }
            else err)
          res.errors
      in
      ({ res with errors }, Source (Cuda, launches))
  | _ -> (res, Source (dialect, Positions.empty))

let string (dialect : dialect) (text : string) =
  match dialect with
  | Cpp ->
      Tree_sitter_cpp.Parse.parse_source_string text
      |> Tree_sitter_cuda.Parse.parse_input_tree
  | Cuda -> Tree_sitter_cuda.Parse.string text

let execution_space (env : env) (space : CST.cuda_execution_space) : specifier =
  match space with
  | `X___device__ tok -> CUDA (CudaDevice, H.token env tok)
  | `X___host__ tok -> CUDA (CudaHost, H.token env tok)

let specifier (env : env) (x : CST.cuda_specifier) : specifier =
  let attr (kind : cuda_specifier) (tok : Tree_sitter_run.Token.t) =
    CUDA (kind, H.token env tok)
  in
  match x with
  | `Cuda_exec_sp x -> execution_space env x
  | `X___global__ tok -> attr CudaGlobal tok
  | `X___shared__ tok -> attr CudaShared tok
  | `X___cst__ tok -> attr CudaConstant tok
  | `X___mana__ tok -> attr CudaManaged tok
  | `X___local__ tok -> attr CudaLocal tok
  | `X___grid_cst__ tok -> attr CudaGridConstant tok
  | `X___forc__ tok -> attr CudaForceInline tok
  | `X___noin__ tok -> attr CudaNoInline tok
  | `X___inline_hint__ tok -> attr CudaInlineHint tok

type expr_mapper = env -> CST.expression -> expr

let alignment (env : env) (map_expr : expr_mapper)
    ((kw, l, value, r) : CST.cuda_alignment_specifier) : type_qualifier wrap =
  ( CudaAlign (H.token env l, [ Arg (map_expr env value) ], H.token env r),
    H.token env kw )

let dimensions (env : env) (map_expr : expr_mapper)
    ((first, rest) :
      CST.expression * CST.anon_COMMA_exp_opt_COMMA_exp_f577ba6 option) :
    argument list =
  let arg (x : CST.expression) = Arg (map_expr env x) in
  match rest with
  | None -> [ arg first ]
  | Some (_, second, None) -> [ arg first; arg second ]
  | Some (_, second, Some (_, third)) -> [ arg first; arg second; arg third ]

let configuration (env : env)
    (map_init : env -> CST.anon_choice_exp_3078596 -> initialiser)
    ((left, items, right) : CST.cuda_launch_configuration) :
    cuda_launch_configuration bracket =
  let wildcard (tok : Tree_sitter_run.Token.t) (e : expr) =
    check_pattern_token env tok;
    CudaConfigPattern e
  in
  let item = map_init env in
  let config =
    match items with
    | `Semg_ellips tok -> wildcard tok (Ellipsis (H.token env tok))
    | `Semg_named_ellips tok -> wildcard tok (expr_of_id (H.str env tok))
    | `Cuda_launch_dimens (grid, _, block, rest) ->
        let shared_memory, stream =
          match rest with
          | None -> (None, None)
          | Some (_, bytes, stream) ->
              (Some (item bytes), Option.map (fun (_, s) -> item s) stream)
        in
        CudaConfig
          { grid = item grid; block = item block; shared_memory; stream }
  in
  (H.token env left, config, H.token env right)
