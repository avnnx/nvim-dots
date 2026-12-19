require "nvchad.mappings"

local map = vim.keymap.set

local function term_in_file_dir(pos)
  local dir = vim.fn.expand "%:p:h"
  if dir == "" or vim.fn.isdirectory(dir) == 0 then
    dir = vim.fn.getcwd()
  end
  local prev_cwd = vim.fn.getcwd()
  vim.cmd("cd " .. vim.fn.fnameescape(dir))
  require("nvchad.term").new { pos = pos }
  vim.cmd("cd " .. vim.fn.fnameescape(prev_cwd))
end

map("n", "<leader>h", function()
  term_in_file_dir "sp"
end, { desc = "terminal horizontal in file dir" })

map("n", "<leader>v", function()
  term_in_file_dir "vsp"
end, { desc = "terminal vertical in file dir" })
local nomap = vim.keymap.del

-- 1. Wipe unused default NvChad Telescope & Format mappings
local unused_keys = {
  "<leader>fa",
  "<leader>fm",
  "<leader>ff",
  "<leader>fw",
  "<leader>fb",
  "<leader>fh",
  "<leader>fo",
  "<leader>fz",
  "<leader>cm",
  "<leader>gt",
  "<leader>pt",
  "<leader>ma",
}
for _, key in ipairs(unused_keys) do
  pcall(nomap, "n", key)
end

-- 2. Make <leader>e toggle the File Explorer open AND closed
map("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle File Explorer" })

-- 3. Register FZF-Lua & File Mappings
local home_fd_opts = table.concat({
  "--color=never --type f --follow",
  "--exclude .git",
  "--exclude .cache",
  "--exclude .local/share",
  "--exclude .local/state",
  "--exclude node_modules",
  "--exclude .cargo",
  "--exclude .rustup",
  "--exclude .npm",
  "--exclude .mozilla",
}, " ")

local home_rg_opts = table.concat({
  "--column --line-number --no-heading --color=always --smart-case --max-columns=4096",
  "-g '!.git/**'",
  "-g '!.cache/**'",
  "-g '!.local/**'",
  "-g '!node_modules/**'",
  "-g '!.cargo/**'",
  "-g '!.npm/**'",
  "-e",
}, " ")

map("n", "<leader>ff", function()
  require("fzf-lua").files({ hidden = false })
end, { desc = "Find Files (CWD)" })

map("n", "<leader>fw", function()
  require("fzf-lua").live_grep({ hidden = false })
end, { desc = "Live Grep (CWD)" })

map("n", "<leader>fF", function()
  require("fzf-lua").files({
    cwd = vim.fn.expand("~"),
    hidden = true,
    fd_opts = home_fd_opts,
    prompt = "> ",
    fzf_opts = { ["--input-label"] = " ~ Files (Home) " },
  })
end, { desc = "Find Files System-Wide (~)" })

map("n", "<leader>fW", function()
  require("fzf-lua").live_grep({
    cwd = vim.fn.expand("~"),
    hidden = true,
    rg_opts = home_rg_opts,
    prompt = "> ",
    fzf_opts = { ["--input-label"] = " ~ Live Grep (Home) " },
  })
end, { desc = "Live Grep System-Wide (~)" })

map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New File" })
map("n", "<leader>fb", "<cmd>FzfLua buffers<cr>", { desc = "Find Buffers" })
map("n", "<leader>fo", "<cmd>FzfLua oldfiles<cr>", { desc = "Find Recent Files" })
map("n", "<leader>fh", "<cmd>FzfLua helptags<cr>", { desc = "Help Pages" })
map("n", "<leader>fz", "<cmd>FzfLua lgrep_curbuf<cr>", { desc = "Find in Current Buffer" })

-- 4. LazyVim-style Buffer Navigation (Shift + H / Shift + L)
map("n", "<S-h>", function()
  require("nvchad.tabufline").prev()
end, { desc = "Buffer Previous" })

map("n", "<S-l>", function()
  require("nvchad.tabufline").next()
end, { desc = "Buffer Next" })

map("n", "<leader>bd", function()
  require("nvchad.tabufline").close_buffer()
end, { desc = "Buffer Delete" })

map("n", "<Esc>", "<cmd>noh<CR>", { desc = "Clear Highlights" })


map("n", "<leader>fn", function()
  local fzf = require "fzf-lua"
  local has_fd = vim.fn.executable "fd" == 1

  local function pick_dir(show_hidden)
    local cmd
    if has_fd then
      cmd = show_hidden
          and "printf '.\\n'; fd --type d --hidden --exclude .git"
        or "printf '.\\n'; fd --type d"
    else
      cmd = show_hidden
          and "find . -type d -not -path '*/.git/*'"
        or "find . -type d -not -path '*/.*'"
    end

    fzf.fzf_exec(cmd, {
      prompt = show_hidden and "New File Dir (hidden)> " or "New File Dir> ",
      fzf_opts = {
        ["--header"] = show_hidden and "ctrl-h: hide hidden dirs" or "ctrl-h: show hidden dirs",
      },
      actions = {
        ["ctrl-h"] = {
          function()
            pick_dir(not show_hidden)
          end,
        },
        ["default"] = function(selected)
          if not selected or not selected[1] then
            return
          end
          local dir = selected[1]:gsub("/$", "")
          vim.schedule(function()
            vim.ui.input({ prompt = "New file in " .. dir .. "/: " }, function(name)
              if not name or name == "" then
                return
              end
              local full_path = dir .. "/" .. name
              vim.fn.mkdir(vim.fn.fnamemodify(full_path, ":h"), "p")
              vim.cmd("edit " .. vim.fn.fnameescape(full_path))
            end)
          end)
        end,
      },
    })
  end

  pick_dir(false)
end, { desc = "file new in picked directory" })
