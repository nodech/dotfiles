local augroup = vim.api.nvim_create_augroup

local blink = require 'blink.cmp'

local languages = {
  {
    name = 'rust_analyzer',
    config = require 'nod.lsp.rust_analyzer',
    merge_blink = true,
  },
  {
    name = 'harper_ls',
    config = require 'nod.lsp.harper_ls',
  },
  {
    name = 'lua_ls',
    config = require 'nod.lsp.lua_ls',
    merge_blink = true,
  },
  {
    name = 'stylua',
    config = require 'nod.lsp.stylua',
  },
  {
    name = 'ts_ls',
    config = require 'nod.lsp.ts_ls',
  },
  {
    name = 'bash_ls',
    config = require 'nod.lsp.bash_ls',
  },
  {
    name = 'pyright',
    config = require 'nod.lsp.pyright',
  },
  {
    name = 'docker',
    config = require 'nod.lsp.docker',
  },
  {
    name = 'c_ls',
    config = require 'nod.lsp.c_ls',
  },
  {
    name = 'zls',
    config = require 'nod.lsp.zls',
  }
}

for _, lang in pairs(languages) do
  local config = lang.config

  if lang.merge_blink then
    config.capabilities = blink.get_lsp_capabilities(config.capabilities)
  end

  vim.lsp.config(lang.name, config)
end

vim.lsp.enable(vim
  .iter(languages)
  :map(function(x)
    return x.name
  end)
  :totable())

-- Couple custom lsp things.
local lsp_group = augroup('nod_lsp', {})
local lsp_detach_group = augroup('lsp-detach', { clear = true })

local lsp_callback = function(ev)
  local client = vim.lsp.get_client_by_id(ev.data.client_id)
  local function map(mode, l, r, opts)
    opts = opts or {}
    opts.buffer = ev.buf
    vim.keymap.set(mode, l, r, opts)
  end

  if client and client:supports_method('textDocument/inlayHint', ev.buf) then
    -- Toggle inlay hints.
    map('n', '<leader>th', function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = ev.buf })
    end)
  end

  if client and client:supports_method('textDocument/documentHighlight', ev.buf) then
    map('n', 'gh', vim.lsp.buf.document_highlight)
    map('n', 'gH', vim.lsp.buf.clear_references)

    vim.api.nvim_create_autocmd('LspDetach', {
      group = lsp_detach_group,
      callback = vim.lsp.buf.clear_references,
      buffer = ev.buf,
    })
  end

  -- Formatters
  if client and client:supports_method('textDocument/formatting', ev.buf) then
    -- NOTE: If multiple LSPs with formatting attach, may need to FIX this.
    map('n', '<leader>ff', function()
      vim.lsp.buf.format({ bufnr = ev.buf })
    end)
  end
end

vim.api.nvim_create_autocmd('LspAttach', {
  group = lsp_group,
  callback = lsp_callback,
})

-- LSP copy type
local function yank_lsp_hover()
  local bufnr = vim.api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients({ bufnr = bufnr, method = 'textDocument/hover' })

  if vim.tbl_isempty(clients) then
    vim.notify('No LSP client with hover support', vim.log.levels.WARN)
    return
  end

  local params = vim.lsp.util.make_position_params(0, clients[1].offset_encoding)

  vim.lsp.buf_request(bufnr, 'textDocument/hover', params, function(err, result)
    if err then
      vim.notify(err.message or tostring(err), vim.log.levels.WARN)
      return
    end

    if not (result and result.contents) then
      vim.notify('No hover info', vim.log.levels.WARN)
      return
    end

    local lines = vim.lsp.util.convert_input_to_markdown_lines(result.contents)
    local text = vim.trim(table.concat(lines, '\n'))

    if text == '' then
      vim.notify('Hover info was empty', vim.log.levels.WARN)
      return
    end

    text = text .. '\n'

    vim.fn.setreg('"', text, 'V')
    vim.fn.setreg('0', text, 'V')

    local clipboard = vim.o.clipboard
    if clipboard:find('unnamedplus') then
      vim.fn.setreg('+', text, 'V')
    elseif clipboard:find('unnamed') then
      vim.fn.setreg('*', text, 'V')
    end
  end)
end

vim.keymap.set('n', '<leader>yt', yank_lsp_hover, { desc = 'Yank LSP hover text' })

-- Diagnostics Keymaps
local map = vim.keymap.set

vim.diagnostic.config({
  virtual_text = {
    severity = vim.diagnostic.severity.ERROR,
  },
  -- virtual_lines = {
  --   severity = vim.diagnostic.severity.ERROR
  -- },
  float = {
    border = 'rounded',
    source = true,
  },
})

-- Toggle active diagnostics texts.
map('n', '<leader>tdd', function()
  vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end)

map('n', '<leader>tdl', function()
  vim.diagnostic.config({
    virtual_lines = not vim.diagnostic.config().virtual_lines,
  })
end)

map('n', '<leader>tdt', function()
  vim.diagnostic.config({
    virtual_text = not vim.diagnostic.config().virtual_text,
  })
end)

-- Errors only (rust-analyzer in practice)
map('n', '[e', function()
  vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR })
end)

map('n', ']e', function()
  vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR })
end)

--- Warnings only
map('n', '[w', function()
  vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.WARN })
end)

map('n', ']w', function()
  vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.WARN })
end)

map('n', 'gl', vim.diagnostic.open_float)

local function diagnostics_without_harper()
  local namespaces = {}

  for namespace, metadata in pairs(vim.diagnostic.get_namespaces()) do
    if not (metadata.name and metadata.name:match('^nvim%.lsp%.harper_ls%.')) then
      namespaces[#namespaces + 1] = namespace
    end
  end

  return namespaces
end

local function diagnostic_list(loclist, title, severity)
  return function()
    local opts = {
      namespace = diagnostics_without_harper(),
      title = title,
    }

    if severity then
      opts.severity = severity
    end

    if loclist then
      vim.diagnostic.setloclist(opts)
    else
      vim.diagnostic.setqflist(opts)
    end
  end
end

local ERROR = vim.diagnostic.severity.ERROR
local WARN_AND_UP = { min = vim.diagnostic.severity.WARN }

-- Quickfix: project-wide diagnostics, navigate with ]q / [q
map('n', '<leader>de', diagnostic_list(false, 'Project errors', ERROR), {
  desc = 'Diagnostics quickfix errors',
})

map('n', '<leader>dw', diagnostic_list(false, 'Project warnings and errors', WARN_AND_UP), {
  desc = 'Diagnostics quickfix warnings and errors',
})

map('n', '<leader>da', diagnostic_list(false, 'Project diagnostics'), {
  desc = 'Diagnostics quickfix all',
})

-- Loclist: current window diagnostics, navigate with ]l / [l
map('n', '<leader>dle', diagnostic_list(true, 'Errors', ERROR), {
  desc = 'Diagnostics loclist errors',
})

map('n', '<leader>dlw', diagnostic_list(true, 'Warnings and errors', WARN_AND_UP), {
  desc = 'Diagnostics loclist warnings and errors',
})

map('n', '<leader>dla', diagnostic_list(true, 'Diagnostics'), {
  desc = 'Diagnostics loclist all',
})
