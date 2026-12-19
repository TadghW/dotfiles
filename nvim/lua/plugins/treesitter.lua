-- nvim-treesitter (`main` branch) -- installs parsers and ships the queries.
-- Highlighting itself is Neovim's own (`vim.treesitter.start()`); this plugin
-- no longer enables it for you.
--
-- Switched from the frozen `master` branch because master's query directives
-- crash on Neovim 0.13 (`match[id]` is a node list there, master assumes one
-- node). `main` needs the `tree-sitter` CLI (>= 0.26.1, package manager, not
-- npm) and a C compiler, and does not support lazy-loading.
return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,

  -- Parsers and queries must move together with the plugin.
  build = ":TSUpdate",

  config = function()
    local ts = require("nvim-treesitter")
    ts.setup({})

    -- No-op for parsers that are already installed. Asynchronous.
    ts.install({
      -- Day job: build systems, CI, containers, IaC.
      "bash",
      "cmake",
      "dockerfile",
      "hcl", -- also covers .tf when terraform is absent
      "make",
      "python",
      "yaml",
      -- Config / data formats. (No separate jsonc parser on main; json covers it.)
      "ini",
      "json",
      "toml",
      "xml",
      -- Game repos are CMake + C++.
      "c",
      "cpp",
      -- Other languages with a server already installed.
      "go",
      "lua",
      "rust",
      "css",
      "html",
      "javascript",
      "typescript",
      -- Editor + git plumbing. `query` is for treesitter's own .scm files.
      "diff",
      "gitattributes",
      "gitcommit",
      "git_rebase",
      "gitignore",
      "markdown",
      "markdown_inline",
      "query",
      "regex",
      "vim",
      "vimdoc",
    })

    -- Start highlighting for every filetype that has a parser. Replaces
    -- master's `highlight.enable`. Indent stays off (experimental upstream).
    vim.api.nvim_create_autocmd("FileType", {
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if lang and vim.treesitter.language.add(lang) then
          pcall(vim.treesitter.start, args.buf, lang)
        end
      end,
    })
  end,
}
