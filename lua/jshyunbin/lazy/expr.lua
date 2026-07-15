return {
  {
    dir = vim.fn.expand("~/dev/expr-lang.nvim"),
    name = "expr-lang.nvim",
    ft = "expr",
    config = function()
      require("expr-lang").setup({
        -- indent_size = 2,
        -- max_line_length = 120,
        -- format_on_save = true,
      })
    end,
  },
}
