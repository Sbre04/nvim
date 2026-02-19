vim.cmd("set expandtab")
vim.cmd("set tabstop=2")
vim.cmd("set softtabstop=2")
vim.cmd("set shiftwidth=2")
vim.g.mapleader = " "

vim.keymap.set("n", "<leader>r", function()
  -- 1. Salva il file corrente
  vim.cmd("w") 
  
  -- 2. Controlla se è un file C (opzionale, ma consigliato per evitare errori)
  if vim.bo.filetype == "c" then
      -- Apre terminale verticale, compila con gcc ed esegue
    vim.cmd('vsplit | term gcc "%:p" -o "%:p:r" && "%:p:r"')
    else
      print("Questo non è un file C!")
  end
end, { desc = "Compila ed Esegui C" })
