-- Autosave on buffer leave or focus lost
vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost" }, {
  pattern = "*",
  callback = function()
    if vim.bo.modified and vim.bo.buftype == "" then
      vim.cmd("silent! write")
    end
  end,
})

-- Replaces LazyVim's lazyvim_wrap_spell, keeping wrap but not spell
vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "text", "plaintex", "typst", "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.wrap = true
  end,
})

-- Treat hyphen as word separator (for Tailwind class navigation)
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "astro", "css" },
  callback = function()
    vim.opt_local.iskeyword:remove("-")
  end,
})
