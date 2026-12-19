local notes_dir = vim.fn.expand("~/.notes")

local function open_in_leaf(filepath)
  if not filepath or filepath == "" then
    vim.notify("No file path provided for Leaf", vim.log.levels.WARN)
    return
  end
  vim.cmd("silent! write")
  vim.cmd("tabnew")
  vim.fn.termopen("leaf " .. vim.fn.shellescape(filepath), {
    on_exit = function()
      vim.cmd("silent! bdelete!")
    end,
  })
  vim.cmd("startinsert")
end

local function fzf_leaf_note()
  require("fzf-lua").files({
    cwd = notes_dir,
    prompt = "Leaf Note ❯ ",
    actions = {
      ["default"] = function(selected)
        if not selected or #selected == 0 then
          return
        end
        local file = require("fzf-lua.path").entry_to_file(selected[1], { cwd = notes_dir })
        local fullpath = file.path or (notes_dir .. "/" .. selected[1])
        vim.cmd("edit " .. vim.fn.fnameescape(fullpath))
        open_in_leaf(fullpath)
      end,
    },
  })
end
local function save_scratchpad_to_dir()
  local notes_dir = vim.fn.expand("~/.notes")
  
  -- 1. Grab directories
  local dirs = vim.fn.systemlist("find " .. vim.fn.shellescape(notes_dir) .. " -type d -not -path '*/.*'")
  
  -- Fallback if the find command fails or returns empty
  if not dirs or #dirs == 0 then
    dirs = { notes_dir }
  end

  -- 2. vim.ui.select automatically uses FZF-Lua because we registered it!
  vim.ui.select(dirs, { prompt = "Select Target Folder ❯ " }, function(target_dir)
    -- If the user presses Escape, target_dir is nil
    if not target_dir then return end 
    
    -- 3. Safely schedule the text prompt
    vim.schedule(function()
      vim.ui.input({ prompt = "File name: " }, function(input)
        if not input or input == "" then
          vim.notify("Save cancelled.", vim.log.levels.WARN)
          return
        end
        
        -- Clean up the name (strips .md if accidentally typed, spaces to dashes)
        local safe_name = input:gsub("%.md$", ""):gsub(" ", "-"):lower()
        local filepath = target_dir .. "/" .. safe_name .. ".md"
        
        -- Save the buffer
        vim.cmd("write " .. vim.fn.fnameescape(filepath))
        vim.notify("Saved note to " .. filepath, vim.log.levels.INFO)
      end)
    end)
  end)
end
_G.notes_menu = function()
  local items = {
    "1. Search Notes Content (<leader>os)",
    "2. Find Note & View in Leaf (<leader>oo)",
    "3. View Current Buffer in Leaf (<leader>ol)",
    "4. Open Daily Note (<leader>od)",
    "5. New Blank Scratchpad Note (<leader>on)",
    "6. Save Scratchpad to Folder (<leader>ow)",
  }
  require("fzf-lua").fzf_exec(items, {
    prompt = "Notes Hub ❯ ",
    winopts = { height = 0.40, width = 0.50 },
    actions = {
      ["default"] = function(selected)
        if not selected or #selected == 0 then
          return
        end
        local choice = selected[1]
        if choice:match("^1%.") then
          vim.cmd("ObsidianSearch")
        elseif choice:match("^2%.") then
          fzf_leaf_note()
        elseif choice:match("^3%.") then
          open_in_leaf(vim.fn.expand("%:p"))
        elseif choice:match("^4%.") then
          vim.cmd("ObsidianToday")
        elseif choice:match("^5%.") then
          vim.cmd("enew | set filetype=markdown")
          vim.notify("Scratchpad ready. Press <leader>ow to save.", vim.log.levels.INFO)
        elseif choice:match("^6%.") then
          save_scratchpad_to_dir()
        end
      end,
    },
  })
end

return {
  {
    "epwalsh/obsidian.nvim",
    version = "*",
    ft = "markdown",
    cmd = { "ObsidianSearch", "ObsidianToday", "ObsidianNew", "ObsidianQuickSwitch" },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "ibhagwan/fzf-lua",
    },
    keys = {
      { "<leader>oh", function() _G.notes_menu() end, desc = "Notes Hub Menu" },
      { "<leader>oo", fzf_leaf_note, desc = "Search Notes & View in Leaf" },
      { "<leader>os", "<cmd>ObsidianSearch<cr>", desc = "Search Notes Content" },
      { "<leader>od", "<cmd>ObsidianToday<cr>", desc = "Daily Note" },
      {
        "<leader>ol",
        function()
          open_in_leaf(vim.fn.expand("%:p"))
        end,
        desc = "View Current Note in Leaf",
      },
      {
        "<leader>on",
        function()
          vim.cmd("enew | set filetype=markdown")
          vim.notify("Scratchpad ready. Press <leader>ow to save.", vim.log.levels.INFO)
        end,
        desc = "New Blank Note (Scratchpad)",
      },
      { "<leader>ow", save_scratchpad_to_dir, desc = "Save Note to Directory" },
    },
    opts = {
      workspaces = {
        {
          name = "personal",
          path = "~/.notes",
        },
      },
      picker = {
        name = "fzf-lua",
      },
      mappings = {},
      daily_notes = {
        folder = "daily",
        date_format = "%Y-%m-%d",
      },
      note_id_func = function(title)
        if title ~= nil then
          return title:gsub(" ", "-"):gsub("[^A-Za-z0-9-]", ""):lower()
        else
          return tostring(os.time())
        end
      end,
    },
  },
}
