local spec = dofile(vim.fn.stdpath('config') .. '/lua/plugins/telescope.lua')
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
