return {
  {
    "mfussenegger/nvim-lint",
    dependencies = {
      "mason-org/mason.nvim",
      "rshkarin/mason-nvim-lint",
    },
    event = { "BufReadPost", "BufNewFile", "BufWritePost" },
    config = function()
      require("mason-nvim-lint").setup({
        ensure_installed = {
          "eslint_d",
          "ruff",
          "golangcilint",
        },
        -- Linters that must NOT be handled by mason-nvim-lint:
        --  * luacheck: mason builds 1.1.0 via luarocks against Homebrew Lua 5.5,
        --    where it crashes (const loop variables). Installed via
        --    `brew install luacheck` (1.2.0+); nvim-lint finds it on PATH.
        --  * protolint: missing from mason-nvim-lint's name mapping, so putting
        --    it in ensure_installed crashes Package.Parse with nil. Installed
        --    directly through mason below instead.
        ignore_install = { "luacheck", "protolint" },
      })

      -- Install protolint via mason directly, bypassing mason-nvim-lint's
      -- (incomplete) linter-name mapping.
      local mason_registry = require("mason-registry")
      mason_registry.refresh(vim.schedule_wrap(function()
        local ok, pkg = pcall(mason_registry.get_package, "protolint")
        if ok and not pkg:is_installed() then
          pkg:install()
        end
      end))

      local lint = require("lint")
      lint.linters_by_ft = {
        lua = { "luacheck" },
        javascript = { "eslint_d" },
        typescript = { "eslint_d" },
        javascriptreact = { "eslint_d" },
        typescriptreact = { "eslint_d" },
        python = { "ruff" },
        go = { "golangcilint" },
        proto = { "protolint" },
      }

      vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
        group = vim.api.nvim_create_augroup("jshyunbin-lint", { clear = true }),
        callback = function()
          lint.try_lint()
        end,
      })

      vim.keymap.set("n", "<leader>ll", function()
        lint.try_lint()
      end, { desc = "Trigger linting for current file" })
    end,
  },
}
