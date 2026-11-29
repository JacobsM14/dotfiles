-- Autocmds are automatically loaded on the VeryLazy event
-- Add any additional autocmds here

-- Disposición por defecto al abrir Neovim:
-- explorador a la izquierda, terminal abajo y Claude Code a la derecha
local function default_layout()
  -- No montarlo en modo diff, al leer de stdin o si se desactiva con NVIM_NO_LAYOUT=1
  if vim.o.diff or vim.g.started_with_stdin or vim.env.NVIM_NO_LAYOUT then
    return
  end
  -- Tampoco al editar mensajes de commit
  local ft = vim.bo.filetype
  if ft == "gitcommit" or ft == "gitrebase" then
    return
  end

  local main = vim.api.nvim_get_current_win()

  -- Explorador (si no está ya abierto, p. ej. al hacer "nvim carpeta")
  if #Snacks.picker.get({ source = "explorer" }) == 0 then
    Snacks.explorer()
  end

  -- Terminal abajo, en la raíz del proyecto
  Snacks.terminal(nil, { cwd = LazyVim.root() })

  -- Claude Code a la derecha
  pcall(vim.cmd, "ClaudeCode")

  -- Volver a la ventana principal en modo normal
  vim.cmd("stopinsert")
  if vim.api.nvim_win_is_valid(main) then
    vim.api.nvim_set_current_win(main)
  end
end

if vim.v.vim_did_enter == 1 then
  -- "nvim" sin argumentos: este archivo se carga ya en VeryLazy
  vim.schedule(default_layout)
else
  -- "nvim archivo" o "nvim carpeta": este archivo se carga antes
  vim.api.nvim_create_autocmd("User", {
    pattern = "VeryLazy",
    once = true,
    callback = function()
      vim.schedule(default_layout)
    end,
  })
end
