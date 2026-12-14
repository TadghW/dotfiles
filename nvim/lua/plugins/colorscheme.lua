return {
  "zenbones-theme/zenbones.nvim",
  dependencies = { "rktjmp/lush.nvim" },
  priority = 1000,
  config = function()
    vim.o.background = "light" -- vimbones is light-only
    vim.cmd.colorscheme("vimbones")
  end,
}
