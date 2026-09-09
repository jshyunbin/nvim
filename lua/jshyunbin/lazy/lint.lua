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

      -- Run only the linters whose executable is actually on PATH. Without this
      -- a missing binary makes try_lint() throw "Error running <linter>: ENOENT"
      -- out of the autocmd on every buffer read.
      local function try_lint_available()
        local names = lint.linters_by_ft[vim.bo.filetype]
        if not names then
          return
        end

        local available = {}
        for _, name in ipairs(names) do
          local linter = lint.linters[name]
          local cmd = type(linter) == "table" and linter.cmd or nil
          if type(cmd) == "function" then
            cmd = cmd()
          end
          if cmd == nil or vim.fn.executable(cmd) == 1 then
            table.insert(available, name)
          end
        end

        if #available > 0 then
          lint.try_lint(available)
        end
      end

      vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
        group = vim.api.nvim_create_augroup("jshyunbin-lint", { clear = true }),
        callback = try_lint_available,
      })

      vim.keymap.set("n", "<leader>ll", try_lint_available,
        { desc = "Trigger linting for current file" })
    end,
  },
}
