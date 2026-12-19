return {
  -- 1. Eliminate Telescope completely
  { "nvim-telescope/telescope.nvim", enabled = false },

  -- 2. FZF-Lua with Split Results & Search Bar UI
  {
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = function()
      local actions = require("fzf-lua.actions")
      return {
        winopts = {
          height = 0.85,
          width = 0.85,
          row = 0.50,
          col = 0.50,
          -- Hide outer wrapper border so fzf draws the separate Results & Search boxes
          border = "none",
          backdrop = 60,
          preview = {
            border = "rounded",
            layout = "flex",
            flip_columns = 120,
            scrollbar = "float",
            title = true,
            title_pos = "center",
          },
        },
        fzf_opts = {
          ["--layout"] = "default",
          ["--border"] = "none",
          ["--list-border"] = "rounded",
          ["--list-label"] = " Results ",
          ["--input-border"] = "rounded",
          ["--input-label"] = " Search ",
          ["--info"] = "inline-right",
          ["--no-separator"] = "",
          ["--prompt"] = "> ",
          ["--pointer"] = "> ",
          ["--marker"] = "✓ ",
        },
        -- Automatically pulls colors from your active NvChad theme
        fzf_colors = {
          true,
          ["fg"] = { "fg", "Normal" },
          ["bg"] = { "bg", "NormalFloat" },
          ["hl"] = { "fg", "Directory" },
          ["fg+"] = { "fg", "CursorLine" },
          ["bg+"] = { "bg", "CursorLine" },
          ["hl+"] = { "fg", "Statement" },
          ["info"] = { "fg", "Comment" },
          ["prompt"] = { "fg", "Special" },
          ["pointer"] = { "fg", "DiagnosticInfo" },
          ["marker"] = { "fg", "DiagnosticOk" },
          ["list-border"] = { "fg", "FloatBorder" },
          ["list-label"] = { "fg", "FloatBorder" },
          ["input-border"] = { "fg", "Constant" },
          ["input-label"] = { "fg", "Constant" },
          ["header"] = { "fg", "Comment" },
        },
        files = {
          prompt = "> ",
          hidden = false,
          follow = true,
          fd_opts = "--color=never --type f --follow --exclude .git --exclude node_modules",
          fzf_opts = {
            ["--input-label"] = " Files (C-h: dotfiles) ",
          },
          actions = {
            ["ctrl-h"] = { actions.toggle_hidden },
            ["ctrl-i"] = { actions.toggle_ignore },
          },
        },
        grep = {
          prompt = "> ",
          hidden = false,
          rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 -e",
          fzf_opts = {
            ["--input-label"] = " Live Grep (C-h: dotfiles) ",
          },
          actions = {
            ["ctrl-h"] = { actions.toggle_hidden },
            ["ctrl-i"] = { actions.toggle_ignore },
          },
        },
        buffers = {
          prompt = "> ",
          fzf_opts = { ["--input-label"] = " Buffers " },
        },
        oldfiles = {
          prompt = "> ",
          fzf_opts = { ["--input-label"] = " Recent Files " },
        },
        helptags = {
          prompt = "> ",
          fzf_opts = { ["--input-label"] = " Help Tags " },
        },
        keymaps = {
          prompt = "> ",
          fzf_opts = { ["--input-label"] = " Key Maps " },
        },
      }
    end,
    config = function(_, opts)
      local fzf = require("fzf-lua")
      fzf.setup(opts)
      fzf.register_ui_select()
    end,
  },
}
