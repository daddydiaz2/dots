return {
  -- 1. Configuración del LSP para C# (OmniSharp)
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        omnisharp = {
          -- Configuración del comando
          cmd = { "omnisharp", "--languageserver", "--hostPID", tostring(vim.fn.getpid()) },
          -- Root directory
          root_dir = require("lspconfig.util").root_pattern("*.csproj", "*.sln", ".git"),
          -- Settings
          settings = {
            omnisharp = {
              useModernNet = true,
              enableRoslynAnalyzers = true,
              organizeImportsOnFormat = true,
              enableImportCompletion = true,
            },
            msbuild = {
              enabled = true,
              sdkPath = "/usr/share/dotnet/sdk/8.0.125",
            },
            dotnet = {
              enabled = true,
              sdkPath = "/usr/share/dotnet/sdk/8.0.125",
            },
          },
        },
      },
      -- Setup function para configurar el entorno
      setup = {
        omnisharp = function(_, opts)
          -- Configurar variables de entorno CRÍTICAS para OmniSharp
          vim.env.DOTNET_ROOT = "/usr/share/dotnet"
          vim.env.DOTNET_SDK_PATH = "/usr/share/dotnet/sdk/8.0.125"
          vim.env.MSBuildSDKsPath = "/usr/share/dotnet/sdk/8.0.125/Sdks"
          vim.env.PATH = "/usr/share/dotnet:" .. vim.env.PATH
          
          require("lspconfig").omnisharp.setup(opts)
        end,
      },
    },
  },

  -- 2. Debugging con netcoredbg
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "theHamsta/nvim-dap-virtual-text",
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      dap.adapters.coreclr = {
        type = "executable",
        command = "netcoredbg",
        args = { "--interpreter=vscode" },
      }

      dap.configurations.cs = {
        {
          type = "coreclr",
          name = "Launch .NET",
          request = "launch",
          program = function()
            return vim.fn.input("Path to DLL: ", vim.fn.getcwd() .. "/bin/Debug/net8.0/", "file")
          end,
        },
        {
          type = "coreclr",
          name = "Attach to Process",
          request = "attach",
          processId = require("dap.utils").pick_process,
        },
      }

      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end

      dapui.setup()
    end,
    keys = {
      { "<F5>", function() require("dap").continue() end, desc = "Debug: Continue/Start" },
      { "<F9>", function() require("dap").toggle_breakpoint() end, desc = "Debug: Toggle Breakpoint" },
      { "<F10>", function() require("dap").step_over() end, desc = "Debug: Step Over" },
      { "<F11>", function() require("dap").step_into() end, desc = "Debug: Step Into" },
      { "<F12>", function() require("dap").step_out() end, desc = "Debug: Step Out" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Debug: Toggle UI" },
    },
  },

  -- 3. Formateo con CSharpier
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        cs = { "csharpier" },
      },
    },
  },

  -- 4. Keymaps para C# / .NET
  {
    "neovim/nvim-lspconfig",
    opts = function()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "cs",
        callback = function()
          local opts = { buffer = true, silent = true }
          
          vim.keymap.set("n", "<leader>cb", "<cmd>!dotnet build<cr>", vim.tbl_extend("force", opts, { desc = "Build" }))
          vim.keymap.set("n", "<leader>cr", "<cmd>!dotnet run<cr>", vim.tbl_extend("force", opts, { desc = "Run" }))
          vim.keymap.set("n", "<leader>ct", "<cmd>!dotnet test<cr>", vim.tbl_extend("force", opts, { desc = "Test" }))
          
          vim.keymap.set("n", "<leader>cem", function()
            vim.cmd("!dotnet ef migrations add " .. vim.fn.input("Migration: "))
          end, vim.tbl_extend("force", opts, { desc = "EF Migration" }))
          
          vim.keymap.set("n", "<leader>ceu", "<cmd>!dotnet ef database update<cr>", vim.tbl_extend("force", opts, { desc = "EF Update" }))
          
          vim.keymap.set("n", "<leader>cu", function()
            vim.lsp.buf.code_action({
              apply = true,
              context = { only = { "source.organizeImports" }, diagnostics = {} },
            })
          end, vim.tbl_extend("force", opts, { desc = "Organize Usings" }))
        end,
      })
    end,
  },

  -- 5. Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "c_sharp" })
    end,
  },
}
