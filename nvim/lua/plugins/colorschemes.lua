-- Nvim sets 'background' from the terminal's colors and updates it when the terminal's theme changes
local function apply_colorscheme()
  local name = vim.o.background == "light" and "flexoki-light" or "flexoki-dark"
  if vim.g.colors_name == name then
    return
  end
  vim.cmd.colorscheme(name)
end

return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        apply_colorscheme()
        vim.api.nvim_create_autocmd("OptionSet", {
          group = vim.api.nvim_create_augroup("background_colorscheme", { clear = true }),
          pattern = "background",
          -- Lazy-loaded colorschemes load from an autocmd, which only runs from a nested one
          nested = true,
          callback = apply_colorscheme,
        })
      end,
    },
  },
  {
    "folke/tokyonight.nvim",
    opts = {
      styles = {
        comments = { italic = false },
        keywords = { italic = false },
      },
    },
  },
  { "catppuccin/nvim", opts = { no_italic = true } },
  {
    "rose-pine/neovim",
    name = "rose-pine",
    lazy = true,
    opts = {
      styles = { italic = false },
    },
  },
  {
    "rebelot/kanagawa.nvim",
    lazy = true,
    opts = {
      commentStyle = { italic = false },
      keywordStyle = { italic = false },
      colors = {
        theme = {
          wave = {
            syn = { constant = "#DCD7BA" }, -- fujiWhite
          },
          all = {
            ui = { bg_gutter = "none" },
          },
        },
      },
      overrides = function(colors)
        local theme = require("kanagawa")._CURRENT_THEME
        local overrides = {
          Boolean = { bold = false },
          Function = { bold = false },
          ["@lsp.typemod.function.readonly"] = { bold = false },
          ["@variable.builtin"] = { italic = false },
        }
        if theme == "wave" then
          overrides.Boolean = { fg = colors.palette.surimiOrange, bold = false }
        end
        return overrides
      end,
    },
  },
  {
    "EdenEast/nightfox.nvim",
    lazy = true,
    opts = {
      groups = {
        all = {
          ["@markup.raw"] = { style = "NONE" },
          ["@markup.link.url"] = { style = "underline" },
          ["@string.special.url"] = { style = "underline" },
          ["@tag.attribute"] = { style = "NONE" },
          MiniStarterFooter = { style = "NONE" },
        },
      },
    },
  },
  { "kepano/flexoki-neovim", name = "flexoki", lazy = true },
}
