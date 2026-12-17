local msg = {
  targets = {
    default = 'cmd',
    progress = 'msg',
  },
  dialog = { height = 0.5 },
  msg = { height = 0.5 },
  pager = { height = 1 },
}

if vim.fn.has('nvim-0.13') == 1 then
  vim.opt.messagesopt:append({ maxheight = '50', timeout = '4000' })
else
  msg.cmd = { height = 0.5 }
  msg.msg.timeout = 4000
end

require('vim._core.ui2').enable({
  enable = true,
  msg = msg,
})
