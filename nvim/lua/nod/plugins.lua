local gh = function(x)
  return 'https://github.com/' .. x
end

local builtins = {
  {
    'nvim.undotree',
    config_fn = function()
      vim.keymap.set('n', '<leader>u', require('undotree').open)
    end,
  },
}

local plugins = {
  -- General
  { gh('nodech/nvim-web-devicons') }, -- { gh('nvim-tree/nvim-web-devicons') },

  -- fzf fuzzy finder.
  {
    gh('nodech/fzf.vim'), -- gh('junegunn/fzf.vim'),
    config = 'nod.plugins.fzf',
  },

  -- Treesitter
  {
    gh('nvim-treesitter/nvim-treesitter'),
    hook = function()
      vim.cmd('TSUpdate')
    end,
    config = 'nod.plugins.treesitter',
  },
  {
    gh('nvim-treesitter/nvim-treesitter-context'),
    config_fn = function()
      require('treesitter-context').setup {
        enable = true,
        line_numbers = true,
        trim_scope = 'outer',
      }
    end,
  },
  {
    {
      src = gh('nvim-treesitter/nvim-treesitter-textobjects'),
      version = 'main',
    },
    config = 'nod.plugins.treesitter-textobjects',
  },

  -- Diff Plus view
  {
    {
      src = gh('nodech/diffview-plus.nvim'),
      version = 'worktrees',
    },
    config = 'nod.plugins.diffview-plus',
  },

  -- Completion and related
  {
    gh('nodech/blink.cmp'), -- gh('saghen/blink.cmp'),
    config = 'nod.plugins.blink',
  },
  {
    gh('nodech/vista.vim'),
    config_fn = function()
      vim.keymap.set('n', '<leader>lv', ':Vista finder vim_lsp<CR>')
      vim.keymap.set('n', '<F3>', ':Vista!!<CR>')
    end,
  },

  -- Git related
  { gh('nodech/vim-fugitive') }, -- { gh('tpope/fugitive') },

  {
    gh('nodech/gitsigns.nvim'), -- { gh('lewis6991/gitsigns') }
    config = 'nod.plugins.gitsigns',
  },

  -- File utilities
  {
    gh('nodech/oil.nvim'),
    config_fn = function()
      require('oil').setup {
        delete_to_trash = true,

        columns = {
          'icon',
          -- "permissions",
          -- "size",
          -- "mtime",
        },

        view_options = {
          show_hidden = true,
        },
      }
    end,
  }, -- { gh('stevearc/oil.nvim') },
  {
    gh('nodech/ppd.nvim'),
    config_fn = function()
      local ppd = require('ppd')
      ppd.setup({
        -- Automatically push paths from DirChanged events onto the stack
        auto_cd = true,
        dedup = {
          -- Do not push a path that is the same as the newest path on the stack
          top = true,
          -- Do not push any duplicates onto the stack
          all = false,
        },
        notify = {
          -- Display the stack on all pushd invocations
          on_pushd = true,
          -- Display the stack on all popd invocations
          on_popd = true,
        },
      })
    end,
  }, -- { gh('PriceHiller/ppd.nvim')}

  -- Edit utilities
  { gh('nodech/vim-surround') }, -- tpope
  {
    gh('nodech/vim-visual-multi'),
    config_fn = function()
      vim.cmd [[
      let g:VM_leader = '\'
      ]]
    end,
  }, -- mg979
  {
    gh('nodech/quick-scope'),
    config_fn = function()
      vim.cmd [[
        let g:qs_highlight_on_keys = ['f', 'F', 't', 'T']
      ]]
    end,
  }, -- unblevable

  -- Window
  {
    gh('nodech/winresizer'),
    config_fn = function()
      vim.cmd [[
        let g:winresizer_start_key = '<leader>e'
        let g:winresizer_vert_size = 5
      ]]
    end,
  }, -- simeji

  -- Debugger
  { gh('nodech/nvim-nio') },
  {
    gh('nodech/nvim-dap'),
    config = 'nod.plugins.dap',
    config_fn = function()
      vim.keymap.set('n', '<leader>db', function()
        require('dap').toggle_breakpoint()
      end)
      vim.keymap.set('n', '<leader>dR', function()
        require('dap').run_last()
      end)
      vim.keymap.set('n', '<leader>dr', ':DapContinue<CR>')
      vim.keymap.set('n', '<leader>dt', ':DapTerminate<CR>')
      vim.keymap.set('n', '<F9>', ':DapContinue<CR>')
      vim.keymap.set('n', '<F10>', ':DapStepOver<CR>')
      vim.keymap.set('n', '<F11>', ':DapStepInto<CR>')
      vim.keymap.set('n', '<S-F11>', ':DapStepOut<CR>')
    end,
  },
  {
    gh('nodech/nvim-dap-ui'),
    config_fn = function()
      local dapui = require('dapui')
      vim.keymap.set('n', '<leader>dc', function()
        dapui.close()
      end)
      vim.keymap.set('n', '<leader>do', function()
        dapui.open()
      end)
      vim.keymap.set('n', '<leader>K', function()
        require('dap.ui.widgets').hover()
      end)
      vim.keymap.set('n', '<leader>ww', function()
        dapui.float_element('watches', { enter = true })
      end)
      vim.keymap.set('n', '<leader>wc', function()
        dapui.float_element('scopes', { enter = true })
      end)
      vim.keymap.set('n', '<leader>ws', function()
        dapui.float_element('stacks', { enter = true })
      end)
      vim.keymap.set('n', '<leader>wb', function()
        dapui.float_element('breakpoints', { enter = true })
      end)
      vim.keymap.set('n', '<leader>wr', function()
        dapui.float_element('repl', { enter = true })
      end)
    end,
  },
  {
    gh('nodech/nvim-dap-virtual-text'),
    config_fn = function()
      require('nvim-dap-virtual-text').setup {
        comment = true,
      }
    end,
  },
  {
    gh('nodech/render-markdown.nvim'),
    config_fn = function()
      require('render-markdown').setup {
        completions = { lsp = { enabled = true } },
      }
    end,
  },
}

local run_config = function(mod)
  if mod.config then
    local success, err = pcall(require, mod.config)

    if not success then
      vim.notify('Failed to load ' .. mod.config .. ': ' .. err, vim.log.levels.WARN)
    end
  end

  if mod.config_fn then
    mod.config_fn()
  end
end

local plug2hook = {}

local load_list = vim
  .iter(plugins)
  :map(function(x)
    -- index post install/update hooks
    if x.hook then
      plug2hook[x[1]] = x.hook
    end

    return x.src or x[1]
  end)
  :totable()

local hook = function(ev)
  if plug2hook[ev.data.spec.src] then
    vim.cmd.packadd(ev.data.spec.name)
    plug2hook[ev.data.spec.src]()
  end
end

local update_group = vim.api.nvim_create_augroup('nod_packs', { clear = true })
vim.api.nvim_create_autocmd('PackChanged', {
  group = update_group,
  callback = hook,
})

vim.pack.add(load_list)

for _, mod in ipairs(builtins) do
  vim.cmd.packadd(mod[1])
  run_config(mod)
end

for _, mod in ipairs(plugins) do
  run_config(mod)
end
