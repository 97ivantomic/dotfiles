return {
  "ThePrimeagen/harpoon",
  opts = {
    default = {
      display = function(list_item)
        return vim.fn.fnamemodify(list_item.value, ":.")
      end,
    },
  },
  keys = {
    { "<leader>5", false },
    { "<leader>6", false },
    { "<leader>7", false },
    { "<leader>8", false },
    { "<leader>9", false },
    -- { "<leader>h", false },
    -- { "<leader>H", false },
    -- { "<leader>a", function() require("harpoon"):list():add() end, desc = "Harpoon Add File" },
    -- { "<C-e>", function() require("harpoon").ui:toggle_quick_menu(require("harpoon"):list()) end, desc = "Harpoon Menu" },
    -- { "<Down>", function() require("harpoon"):list():select(1) end, desc = "Harpoon File 1" },
    -- { "<Up>", function() require("harpoon"):list():select(2) end, desc = "Harpoon File 2" },
    -- { "<Right>", function() require("harpoon"):list():select(3) end, desc = "Harpoon File 3" },
    -- { "<PageUp>", function() require("harpoon"):list():select(4) end, desc = "Harpoon File 4" },
  },
}
