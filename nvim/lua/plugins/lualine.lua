return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    opts.sections.lualine_b = {}
    opts.sections.lualine_c = vim.tbl_filter(function(component)
      return component[1] ~= "filetype"
    end, opts.sections.lualine_c)
    -- LazyVim's lualine_x ends with the git diff component
    table.insert(opts.sections.lualine_x, #opts.sections.lualine_x, {
      "lsp_status",
      icon = "",
      symbols = { done = "" },
    })
    table.insert(opts.sections.lualine_x, {
      "encoding",
      cond = function()
        return vim.bo.fileencoding ~= "" and vim.bo.fileencoding ~= "utf-8"
      end,
    })
    table.insert(opts.sections.lualine_x, {
      "fileformat",
      cond = function()
        return vim.bo.fileformat ~= "unix"
      end,
    })
    opts.sections.lualine_y = { "location" }
    opts.sections.lualine_z = {}
  end,
}
