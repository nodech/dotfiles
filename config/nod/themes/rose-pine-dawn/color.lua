local color = {
  plugin = 'nodech/rose-pine-neovim',
  colorscheme = 'rose-pine-dawn',
  setup = function ()
    vim.o.background = 'light'
    require('rose-pine').setup({
      variant = 'dawn',
      dark_variant = 'dawn',
    })
  end
}

return color
