return {
  "ellisonleao/gruvbox.nvim",
  priority = 1000,
  config = function()
    vim.o.background = "light"
    require("gruvbox").setup({}) -- default (medium) contrast
    vim.cmd.colorscheme("gruvbox")
  end,
}
