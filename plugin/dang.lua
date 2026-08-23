vim.pack.add({
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/vito/dang.nvim",
})

require("dang").setup({ lsp = true })
require("nvim-treesitter").install({ "dang" })
