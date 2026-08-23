vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })

require("nvim-treesitter").install({
  "elixir",
  "erlang",
  "go",
  "heex",
  "javascript",
  "jsx",
  "rust",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
  "zig",
})

local filetypes = {
  elixir = { "elixir" },
  tsx = { "tsx" },
  typescript = { "typescript" },
  heex = { "heex" },
  yaml = { "yaml" },
  -- markdown = { "markdown" },
  -- dang = { "dang" },
}

-- Register all grammars, defined in grammars.json
for grammar, grammar_filetypes in pairs(filetypes) do
  vim.treesitter.language.register(grammar, grammar_filetypes)
  vim.api.nvim_create_autocmd("FileType", {
    pattern = grammar_filetypes,
    callback = function()
      vim.treesitter.start()
    end,
  })
end

vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
