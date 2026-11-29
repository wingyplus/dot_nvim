vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })

require("nvim-treesitter").install({
  "css",
  "elixir",
  "erlang",
  "go",
  "heex",
  "javascript",
  "jsx",
  "odin",
  "rust",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
  "zig",
  "v",
})

-- Parsers whose name differs from the filetype Neovim detects.
-- Every other parser above matches its filetype by name, so needs no registration.
vim.treesitter.language.register("javascript", "javascriptreact")
vim.treesitter.language.register("tsx", "typescriptreact")

-- True when `tag` is a <script>/<style> with :type={...Colocated*} (Phoenix LiveView).
local function colocated_tag(tag, src)
  local start = tag:child(0)
  if not start or start:type() ~= "start_tag" then
    return false
  end
  for attr in start:iter_children() do
    if attr:type() == "attribute" then
      local name, expr = attr:child(0), attr:child(attr:child_count() - 1)
      if
        name
        and vim.treesitter.get_node_text(name, src) == "type"
        and expr
        and expr:type() == "expression"
        and vim.treesitter.get_node_text(expr, src):match("Colocated%u%a*")
      then
        return true
      end
    end
  end
  return false
end

-- tree-sitter-heex mis-parses the JS/CSS inside <script>/<style> as HEEx
-- (`{ }` as expressions, `=>` as stray tags). queries/heex/{injections,highlights}.scm
-- use this to skip HEEx/elixir captures there, so the javascript/css injection
-- owns the whole body.
vim.treesitter.query.add_predicate("in-colocated-body?", function(match, _, src, pred)
  local node = match[pred[2]] and match[pred[2]][1]
  while node do
    local type = node:type()
    if type == "start_tag" or type == "end_tag" then
      return false -- keep <script :type={...}> and </script> as HEEx
    end
    local parent = node:parent()
    if parent and parent:type() == "tag" and colocated_tag(parent, src) then
      return true
    end
    node = parent
  end
  return false
end, { force = true })

-- Sets the captured colocated `tag`'s range to its body: from the end of the
-- start tag to the start of the end tag. Lets one injection cover the whole body
-- regardless of how HEEx split it into text/expression/ERROR nodes.
vim.treesitter.query.add_directive("colocated-body!", function(match, _, _, pred, metadata)
  local id = pred[2]
  local tag = match[id] and match[id][1]
  if not tag then
    return
  end
  local start, finish = tag:child(0), tag:child(tag:child_count() - 1)
  if not (start and finish and start:type() == "start_tag" and finish:type() == "end_tag") then
    return
  end
  local _, _, start_row, start_col = start:range()
  local end_row, end_col = finish:range()
  metadata[id] = metadata[id] or {}
  metadata[id].range = { start_row, start_col, end_row, end_col }
end, { force = true })

-- `help` is omitted: Neovim's own ftplugin already starts vimdoc there.
local filetypes = {
  "elixir",
  "erlang",
  "go",
  "heex",
  "javascript",
  "javascriptreact",
  "odin",
  "rust",
  "typescript",
  "typescriptreact",
  "v",
  "vim",
  "yaml",
  "zig",
}

vim.api.nvim_create_autocmd("FileType", {
  pattern = filetypes,
  callback = function(args)
    -- install() runs asynchronously, so the parser may be missing on first launch.
    -- Report instead of failing silently; notify_once keeps it to one message.
    local ok, err = pcall(vim.treesitter.start, args.buf)
    if not ok then
      vim.notify_once("treesitter: " .. err, vim.log.levels.WARN)
      return
    end

    local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
    if lang and vim.treesitter.query.get(lang, "indents") then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
