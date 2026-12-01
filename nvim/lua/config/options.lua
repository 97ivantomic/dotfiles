-- Windows
if vim.fn.has("win32") == 1 then
  vim.o.shell = '"C:/Program Files/Git/bin/bash.exe"'
  vim.o.shellcmdflag = "-c"
  -- Nvim's Windows defaults quote the command for cmd.exe; bash would take the quotes as part of it
  vim.o.shellquote = ""
  vim.o.shellxquote = ""
end

-- LazyVim
vim.g.root_spec = { ".git", "cwd" }
vim.g.snacks_animate = false
vim.g.trouble_lualine = false

-- Editing
vim.opt.timeoutlen = 100
vim.opt.spelllang = { "en", "hr" }

-- Display
vim.opt.cursorline = false
vim.opt.list = false
vim.opt.colorcolumn = "121"

-- Filetypes
vim.filetype.add({
  extension = {
    njk = "htmldjango",
    webc = "html",
  },
  pattern = {
    ["%.env[%.%w_.-]*"] = { "config", { priority = 10 } },
  },
})
