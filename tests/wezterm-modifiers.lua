local repo_root = vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h:h')
package.path = repo_root .. '/dot_config/wezterm/?.lua;' .. package.path
package.preload.wezterm = function() return { target_triple = 'x86_64-unknown-linux-gnu' } end
local mapper = require('lib.mapper')
assert(mapper.mods.cmd == 'CTRL|SHIFT', 'Linux shortcuts must not compete with Hyprland Super bindings')
assert(mapper.mods.cmd_shift == 'CTRL|ALT|SHIFT', 'Linux extended shortcuts need a distinct modifier')
print('Linux terminal modifier test passed')
