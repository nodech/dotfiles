if vim.b.current_syntax then
  return
end

-- pcall(vim.treesitter.start)
--
-- if vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] then
--   vim.b.current_syntax = 'rust'
-- end
