return {
  {
    "folke/snacks.nvim",
    opts = {
      indent = {
        enabled = false,
      },

      terminal = {
        win = {
          position = "float",
          height = 0.98,
          width = 0,
        },
      },

      zen = {
        toggles = {
          dim = false,
        },
        win = {
          backdrop = false,
        },
      },

      picker = {
        layout = {
          fullscreen = true,
          preset = function()
            return vim.o.columns >= 200 and "default" or "vertical"
          end,
        },

        sources = {
          files = {
            hidden = true,
            ignored = false,
          },

          grep = {
            hidden = true,
            ignored = false,
          },

          explorer = {
            hidden = true,
            ignored = true,
            exclude = {
              "node_modules",
              ".git",
              ".DS_Store",
              ".ansible",
              ".idea",
              ".mypy_cache",
              ".ruff_cache",
              ".venv",
              "__pycache__",
            },
            auto_close = false,
            follow_file = true,
            jump = { close = false },
            layout = {
              preset = "sidebar",
              fullscreen = false,
              width = 32,
            },
            icons = {
              tree = {
                vertical = "  ",
                middle = "  ",
                last = "  ",
              },
            },
            -- Hide the root folder (cwd) and flatten top-level items
            ---@diagnostic disable: undefined-field
            transform = function(item)
              if item.parent == nil then
                return false
              end
              if item.parent.parent == nil then
                item.parent = false
              end
            end,
            ---@diagnostic enable: undefined-field
          },
        },
      },
    },
  },
}
