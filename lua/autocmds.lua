require "nvchad.autocmds"

-- Press 'q' on the startup dashboard (nvdash) to quit Neovim immediately
vim.api.nvim_create_autocmd("FileType", {
  pattern = "nvdash",
  callback = function(event)
    vim.keymap.set("n", "q", "<cmd>qa<cr>", { buffer = event.buf, silent = true, nowait = true, desc = "Quit Neovim" })
  end,
})
