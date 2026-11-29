; Upstream nvim-treesitter heex highlights, plus `#not-in-colocated-body?` on
; every pattern: tree-sitter-heex mis-parses the JS/CSS inside colocated
; <script>/<style> tags as HEEx, and those captures would paint over the injection.

; HEEx delimiters
([
  "%>"
  "--%>"
  "-->"
  "/>"
  "<!"
  "<!--"
  "<"
  "<%!--"
  "<%"
  "<%#"
  "<%%="
  "<%="
  "</"
  "</:"
  "<:"
  ">"
  "{"
  "}"
] @tag.delimiter
  (#not-in-colocated-body? @tag.delimiter))

; HEEx operators are highlighted as such
("=" @operator
  (#not-in-colocated-body? @operator))

; HEEx inherits the DOCTYPE tag from HTML
((doctype) @constant
  (#not-in-colocated-body? @constant))

; HEEx comments are highlighted as such
((comment) @comment @spell
  (#not-in-colocated-body? @comment))

; HEEx text content is treated as markup
; (text) @none
; HEEx tags and slots are highlighted as HTML
([
  (tag_name)
  (slot_name)
] @tag
  (#not-in-colocated-body? @tag))

; HEEx attributes are highlighted as HTML attributes
((attribute_name) @tag.attribute
  (#not-in-colocated-body? @tag.attribute))

([
  (attribute_value)
  (quoted_attribute_value)
] @string
  (#not-in-colocated-body? @string))

; HEEx components are highlighted as modules and function calls
((component_name
  [
    (module) @type
    (function) @function
    "." @punctuation.delimiter
  ])
  (#not-in-colocated-body? @type))
