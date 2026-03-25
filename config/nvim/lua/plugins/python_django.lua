return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        "pyright",
        "ruff",
        "black",
        "isort",
        "html-lsp",
        "css-lsp",
        "json-lsp",
        "sqls",
      })
    end,
  },

  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        pyright = {},
        ruff = {},
        html = {},
        cssls = {},
        jsonls = {},
        sqls = {},
      },
      setup = {
        ruff = function()
          Snacks.util.lsp.on(function(client)
            if client.name == "ruff" then
              client.server_capabilities.hoverProvider = false
            end
          end)
        end,
      },
    },
  },

  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        python = { "isort", "black" },
      },
    },
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        "python",
        "html",
        "css",
        "javascript",
        "json",
        "sql",
        "yaml",
      })
    end,
  },
}
