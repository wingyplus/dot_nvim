; directives are standalone tags like '<%= @x %>'
;
; partial_expression_values are elixir code that is part of an expression that
; spans multiple directive nodes, so they must be combined. For example:
;     <%= if true do %>
;       <p>hello, tree-sitter!</p>
;     <% end %>
(directive
  [
    (partial_expression_value)
    (ending_expression_value)
  ] @injection.content
  (#set! injection.language "elixir")
  (#set! injection.include-children)
  (#set! injection.combined))

; Regular expression_values do not need to be combined
((directive
  (expression_value) @injection.content)
  (#set! injection.language "elixir"))

; expressions live within HTML tags, and do not need to be combined
;     <link href={ Routes.static_path(..) } />
(expression
  (expression_value) @injection.content
  (#not-in-colocated-body? @injection.content)
  (#set! injection.language "elixir"))

; HEEx comments
((comment) @injection.content
  (#set! injection.language "comment"))

; Phoenix LiveView colocated hooks/JS: <script :type={ColocatedHook|ColocatedJS}>
; The whole body between the tags is injected: tree-sitter-heex mis-parses JS/CSS
; (e.g. `=>`, `{ }`) into text/expression/ERROR nodes, so capturing children is unreliable.
((tag
  (start_tag
    (tag_name) @_tag
    (attribute
      (attribute_name) @_attr
      (expression (expression_value) @_type)))) @injection.content
  (#eq? @_tag "script")
  (#eq? @_attr "type")
  (#lua-match? @_type "Colocated%u%a*$")
  (#colocated-body! @injection.content)
  (#set! injection.language "javascript")
  (#set! injection.include-children))

; Phoenix LiveView colocated CSS: <style :type={ColocatedCSS}>
; The whole body between the tags is injected: tree-sitter-heex mis-parses JS/CSS
; (e.g. `=>`, `{ }`) into text/expression/ERROR nodes, so capturing children is unreliable.
((tag
  (start_tag
    (tag_name) @_tag
    (attribute
      (attribute_name) @_attr
      (expression (expression_value) @_type)))) @injection.content
  (#eq? @_tag "style")
  (#eq? @_attr "type")
  (#lua-match? @_type "ColocatedCSS$")
  (#colocated-body! @injection.content)
  (#set! injection.language "css")
  (#set! injection.include-children))
