return{
 {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    -- TRUCCO 1: Carica il plugin solo quando apri un file nuovo o esistente
    -- Questo evita il crash all'avvio perché dà tempo a Neovim di prepararsi.
    event = { "BufReadPost", "BufNewFile" },
    
    config = function()
      -- TRUCCO 2: 'pcall' (Protected Call).
      -- Se per miracolo il modulo non si trova, Neovim NON esplode, ma continua zitto.
      local status, configs = pcall(require, "nvim-treesitter.configs")
      
      if not status then
        return -- Se fallisce, esce dalla funzione senza rompere Neovim
      end

      configs.setup({
        ensure_installed = { "c", "lua", "vim", "vimdoc", "javascript", "html" },
        auto_install = true,
        highlight = { enable = true },
        indent = { enable = true },  
      })
    end
  } 
}
