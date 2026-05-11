local color = {
  plugin = 'nodech/github-nvim-theme',
  colorscheme = 'github_light',
  setup = function ()
    vim.o.background = 'light'
    require('github-theme').setup({
      options = {
        hide_nc_statusline = false,
      },
      palettes = {
        github_light = {
          bg1 = '#f6f8fa',
          bg0 = '#eef2f6',
          bg2 = '#eaeef2',
          bg3 = '#f0f3f6',
          fg0 = '#656d76',
          fg1 = '#1f2328',
          fg3 = '#57606a',
          sel0 = '#d8dee4',
          sel1 = '#ddf4ff',
          comment = '#656d76',
        },
      },
      groups = {
        all = {
          StatusLine = { fg = '#0550ae', bg = '#d8dee4', bold = true },
          StatusLineNC = { fg = '#656d76', bg = '#eef2f6' },
          NormalFloat = { bg = '#eef2f6' },
          FloatBorder = { fg = '#d0d7de', bg = '#eef2f6' },
          CursorLine = { bg = '#f0f3f6' },
          SignColumn = { bg = '#f6f8fa' },
          EndOfBuffer = { fg = '#f6f8fa' },
        },
      },
    })
  end
}

return color
