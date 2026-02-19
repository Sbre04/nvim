 return{
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end
  },
  {
    "williamboman/mason-lspconfig.nvim",
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = {"lua_ls", "ts_ls", "jdtls", "clangd"}
      })
      opts = {
        automatic_enable = {
          exclude = { 'jdtls'}
        }
      } 
    end    
  },
  {
    "neovim/nvim-lspconfig",
    config = function()
      --LUA
      vim.lsp.config("lua_ls", {})
      vim.lsp.enable("lua_ls")

      --TS
      vim.lsp.config("ts_ls", {})
      vim.lsp.enable("ts_ls")
      
      --C
      vim.lsp.config("clangd", {})
      vim.lsp.enable("clangd")

      vim.diagnostic.config({
        virtual_text = {
            source = "if_many", -- Mostra la fonte (es. clangd) solo se serve
            prefix = "●", -- Pallino carino
        },
        -- Qui sta la modifica per fissare l'errore:
        signs = {
            text = {
                [vim.diagnostic.severity.ERROR] = "✘",
                [vim.diagnostic.severity.WARN] = "⚠️",
                [vim.diagnostic.severity.HINT] = "💡",
                [vim.diagnostic.severity.INFO] = "ℹ️",
            },
        },
        underline = true,
        update_in_insert = false,
        severity_sort = true,
      })

      vim.keymap.set("n", "K", vim.lsp.buf.hover, {})
      vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition, {})
      vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, {})
      vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, {})
    end
  }

} 
