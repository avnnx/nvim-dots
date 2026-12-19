return {
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      {
        "hrsh7th/cmp-cmdline",
        event = "CmdlineEnter",
        config = function()
          local cmp = require "cmp"

          cmp.setup.cmdline("/", {
            mapping = cmp.mapping.preset.cmdline(),
            sources = { { name = "buffer" } },
          })

          cmp.setup.cmdline(":", {
            mapping = cmp.mapping.preset.cmdline(),
            sources = cmp.config.sources(
              { { name = "path" } },
              { { name = "cmdline", option = { ignore_cmds = { "Man", "!" } } } }
            ),
          })
        end,
      },
    },
    opts = function(_, opts)
      local cmp = require "cmp"
      opts.window = opts.window or {}
      opts.window.completion = cmp.config.window.bordered { border = "rounded" }
      opts.window.documentation = cmp.config.window.bordered { border = "rounded" }
      return opts
    end,
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      win = { border = "rounded" },
      spec = {
        { "<leader>f", group = "Find / FZF" },
        { "<leader>o", group = "Notes (Obsidian & Leaf)" },
        { "<leader>b", group = "Buffers" },
      },
    },
  },
}
