local map = vim.keymap.set

-- Should clipboard be shared with the system.
-- Default true
vim.schedule(function()
  vim.o.clipboard = 'unnamedplus'
end)

map('n', '<F2>', function()
  local current = vim.opt.clipboard:get()

  if #current == 0 then
    vim.opt.clipboard = 'unnamedplus'
    print('clipboard=unnamedplus')
  else
    vim.opt.clipboard = ''
    print('clipboard=')
  end
end)

-- Profiling helpers.
map('n', '<leader>ps', function()
  local path = '/tmp/nvim-profile-' .. os.date('%Y%m%d-%H%M%S') .. '.log'

  vim.g.nod_profile_path = path
  vim.cmd('profile start ' .. vim.fn.fnameescape(path))
  vim.cmd('profile func *')
  vim.cmd('profile file *')
  vim.notify('Profile started: ' .. path)
end, { desc = 'Start profile' })

map('n', '<leader>pe', function()
  vim.cmd('profile stop')

  local path = vim.g.nod_profile_path
  if path then
    vim.notify('Profile saved: ' .. path)
  else
    vim.notify('Profile stopped')
  end
end, { desc = 'Stop profile' })

-- folds
map('n', '<leader>zc', ':set foldlevel=1<CR>')
map('n', '<leader>zo', ':set foldlevel=99<CR>')
map('n', '<leader>zf', ':set foldlevel=', { silent = false })

-- Focus / blur a buffer.
map('n', '<C-w>z', ':tab split<CR>')
map('n', '<C-w>Z', ':tab close<CR>')

-- Indent/Unindent quickly.
map('v', '.', ':norm.<CR>')

map('v', '>', '> gv')
map('v', '<', '< gv')

map('v', 'K', ':m -2<CR> gv')
map('v', 'J', ':m +1<CR> gv')

-- remap paste that keeps the clipboard
map('x', '<leader>p', '"_dP')

-- Remap C-l (From neovim/runtime/lua/vim/_core/defaults.lua)
map('n', '<M-l>', '<Cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-l><CR>', {
  desc = ':help CTRL-L-default',
})

-- Windows
map('n', '<C-h>', '<C-w>h')
map('n', '<C-j>', '<C-w>j')
map('n', '<C-k>', '<C-w>k')
map('n', '<C-l>', '<C-w>l')

-- terminal simpler escape
map('t', '<C-]>', '<c-\\><c-n>')
--map('t', '<Esc><Esc>', '<c-\\><c-n>')

-- Quick list/ Loc list
map('n', '<leader>tq', function()
  local qf_open = vim.fn.getqflist({ winid = 0 }).winid ~= 0
  if qf_open then
    vim.cmd 'cclose'
  else
    vim.cmd 'copen'
  end
end)

-- Toggle loclist
map('n', '<leader>tl', function()
  local loc_open = vim.fn.getloclist(0, { winid = 0 }).winid ~= 0
  if loc_open then
    vim.cmd 'lclose'
  else
    vim.cmd 'lopen'
  end
end)

-- Close both
map('n', '<leader>c', function()
  vim.cmd 'cclose'
  vim.cmd 'lclose'
end)

-- utilities
map('n', '<leader>fd', function()
  vim.cmd 'e `dirname %`'
end)

-- Toggle window width / no resize on C-W =
map('n', '<leader>wf', function()
  vim.cmd 'set winfixwidth!'
end)

-- Toggle reserved line
map('n', '<leader>tc', function ()
  if vim.opt.cmdheight:get() == 0 then
    vim.opt.cmdheight = 1
  else
    vim.opt.cmdheight = 0
  end
end)
