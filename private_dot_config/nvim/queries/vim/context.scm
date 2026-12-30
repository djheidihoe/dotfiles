; Replaces nvim-treesitter-context's query, which uses node names (such as
; elseif_clause) that the installed vim parser doesn't have.
(if_statement
  condition: (_)? @context.final) @context

(elseif_statement
  condition: (_)? @context.final) @context

(else_statement) @context

(function_definition
  (function_declaration) @context.final) @context

(while_loop
  condition: (_)? @context.final) @context

(for_loop
  iter: (_)? @context.final) @context

(try_statement) @context

(catch_statement) @context

(finally_statement) @context

(augroup_statement) @context
