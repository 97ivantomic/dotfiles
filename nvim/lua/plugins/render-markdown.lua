return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      heading = {
        enabled = false,
      },
      code = {
        language = false,
        left_pad = 2,
        right_pad = 2,
        inline = false,
      },
      bullet = {
        -- icons = { "•", "◦" },
      },
      quote = {
        icon = "│",
      },
      pipe_table = {
        head = "RenderMarkdownTableRow",
        alignment_indicator = "",
        border_enabled = false,
      },
      link = {
        enabled = false,
      },
      dash = {
        width = 120,
      },
      html = {
        comment = {
          conceal = false,
        },
      },
    },
  },
}
