return {
 

  {
    "echasnovski/mini.surround",
    keys = {
      { "sa", mode = { "n", "v" }, desc = "Add Surrounding" },
      { "sd", desc = "Delete Surrounding" },
      { "sr", desc = "Replace Surrounding" },
    },
    opts = {
      mappings = {
        add = "sa",
        delete = "sd",
        replace = "sr",
        find = "",
        find_left = "",
        highlight = "",
        update_n_lines = "",
      },
    },
  },

  {
    "mikavilpas/yazi.nvim",
    keys = {
      {
        "<leader>-",
        function()
          require("yazi").yazi()
        end,
        desc = "Open Yazi",
      },
    },
    opts = {
      open_for_directories = false,
      floating_window_scaling_factor = 0.85,
      yazi_floating_window_border = "rounded",
    },
  },

  {
    "CRAG666/code_runner.nvim",
    cmd = { "RunCode", "RunFile", "RunProject" },
    keys = {
      { "<leader>r", "<cmd>RunCode<CR>", desc = "Run Code" },
    },
    opts = {
      mode = "float",
      float = {
        border = "rounded",
      },
      filetype = {
        python = "python3 -u",
        javascript = "node",
        typescript = "deno run",
        rust = "cd $dir && rustc $fileName && $dir/$fileNameWithoutExt",
        cpp = "cd $dir && g++ $fileName -o $fileNameWithoutExt && $dir/$fileNameWithoutExt",
      },
    },
  },

{
  "blazkowolf/gruber-darker.nvim",
  priority = 1000,
  config = function()
    vim.cmd.colorscheme("gruber-darker")
  end,
 },
}

