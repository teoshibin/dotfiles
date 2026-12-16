local tests_dir = vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h')
local repo_root = vim.fn.fnamemodify(tests_dir, ':h')
local nvim_config = repo_root .. '/home/dot_config/nvim'

local function check_telescope_preview()
  local spec = dofile(nvim_config .. '/lua/plugins/telescope.lua')
  local opts = spec.opts()
  local action_state = require('telescope.actions.state')
  local state = require('telescope.state')
  local scrolled = false
  action_state.get_current_picker = function()
    return { previewer = { scroll_fn = function(_, speed) scrolled = speed ~= 0 end } }
  end
  state.get_status = function() return { preview_win = vim.api.nvim_get_current_win() } end
  local ok, err = pcall(opts.defaults.mappings.i['<C-b>'], 0)
  assert(ok, err)
  assert(scrolled, 'Preview scrolling did not run')
  print('Telescope preview scrolling passed')
end

local function check_kotlin_optional()
  assert(vim.lsp._enabled_configs.kotlin_lsp == nil, 'Missing Kotlin server should not be enabled')
  print('Unavailable Kotlin server check passed')
end

local function check_editor_smoke()
  assert(vim.g.mapleader == ' ', 'Leader key changed')
  assert(vim.fn.maparg('jj', 'i') == '<Esc>', 'Quick escape mapping is missing')
  assert(vim.fn.maparg('<C-h>', 'n') ~= '', 'Pane navigation mapping is missing')
  assert(vim.o.expandtab and vim.o.shiftwidth == 4, 'Indentation preferences changed')
  assert(vim.fn.exists(':ClearShada') == 2, 'Personal command is missing')
  assert(require('lazy.core.config').plugins['LazyVim'] == nil, 'Personal editor includes LazyVim')
  require('lazy').load({ plugins = { 'telescope.nvim', 'blink.cmp', 'nvim-autopairs' } })
  check_telescope_preview()
  check_kotlin_optional()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'first line', 'second line' })
  vim.cmd('normal! ggyy')
  vim.cmd('setfiletype markdown')
  require('oil').open_float(repo_root)
  vim.wait(300)
  require('oil').close()
  assert(vim.v.errmsg == '', vim.v.errmsg)
  print('Editor mappings, options, plugin loading, yank, and file browser passed')
end

local ok, err = pcall(check_editor_smoke)
if not ok then
  io.stderr:write(tostring(err) .. '\n')
  vim.cmd('cquit 1')
end
