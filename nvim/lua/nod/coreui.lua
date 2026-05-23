require('vim._core.ui2').enable({
  enable = true,
  msg = { -- Options related to the message module.
    targets = {
      default = 'cmd',
      progress = 'msg',
    },
    cmd = { height = 0.5 },
    dialog = { height = 0.5, },
    msg = { height = 0.5, timeout = 4000, },
    pager = { height = 1, },
  },
})
