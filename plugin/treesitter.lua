vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })

require("nvim-treesitter").install({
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
