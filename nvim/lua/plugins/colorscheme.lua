return {
  "junegunn/seoul256.vim",
  priority = 1000,
  config = function()
    vim.o.background = "light"
    -- Default light background is 253 (#e1e1e1); 252 (darker) to 256 (lighter) also work.
    vim.cmd.colorscheme("seoul256-light")
  end,
}
