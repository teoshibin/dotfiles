local repo_root = vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h:h')
package.path = repo_root .. '/dot_config/wezterm/?.lua;' .. package.path
local events = {}
package.preload.wezterm = function()
  return {
    target_triple = 'x86_64-unknown-linux-gnu',
    font_with_fallback = function() return {} end,
    json_encode = vim.json.encode,
    on = function(name, callback) events[name] = callback end,
  }
end
local function check()
  local theme = require('lib.theme')
  local lines = { 'foreground = "#abcdef"', 'background = "#123456"', 'accent = "#987654"' }
  for index = 0, 15 do table.insert(lines, 'color' .. index .. ' = "#112233"') end
  local palette = assert(theme.parse(table.concat(lines, '\n')))
  assert(palette.background == '#123456' and palette.foreground == '#abcdef')
  assert(#palette.ansi == 8 and #palette.brights == 8)
  assert(palette.tab_bar.active_tab.bg_color == '#987654')
  assert(theme.parse('background = "#123456"') == nil, 'Incomplete palette should fall back safely')
  assert(theme.parse(table.concat(lines, '\n'):gsub('#123456', 'not-a-colour')) == nil)
  local path = vim.fn.tempname() .. '.toml'
  vim.fn.writefile(lines, path)
  assert(theme.read(path).background == '#123456')
  lines[2] = 'background = "#654321"'
  vim.fn.writefile(lines, path)
  assert(theme.read(path).background == '#654321', 'Changed palette was not detected')
  os.remove(path)
  local config = {}
  require('options').configure(config)
  assert(config.window_background_opacity == 0.985, 'Omarchy focused opacity is not the intended default')
  local overrides = {}
  local focused = true
  local window = {
    is_focused = function() return focused end,
    window_id = function() return 1 end,
    get_config_overrides = function() return overrides end,
    set_config_overrides = function(_, value) overrides = value end,
  }
  local pane = { get_foreground_process_name = function() return '/usr/bin/bash' end }
  events['update-status'](window, pane)
  assert(overrides.window_background_opacity == 0.985)
  focused = false
  events['window-focus-changed'](window, pane)
  assert(overrides.window_background_opacity == 0.96)
  focused = true
  events['window-focus-changed'](window, pane)
  assert(overrides.window_background_opacity == 0.985)
  events['toggle-opacity'](window, pane)
  assert(overrides.window_background_opacity == 1.0, 'First toggle should make the window opaque')
  events['toggle-opacity'](window, pane)
  assert(overrides.window_background_opacity == 0.985, 'Second toggle should restore mild transparency')
  focused = false
  events['window-focus-changed'](window, pane)
  assert(overrides.window_background_opacity == 0.96)
  events['toggle-opacity'](window, pane)
  assert(overrides.window_background_opacity == 1.0)
  focused = true
  events['window-focus-changed'](window, pane)
  assert(overrides.window_background_opacity == 1.0, 'Opaque mode must stay opaque on focus changes')
  events['update-status'](window, { get_foreground_process_name = function() return '/usr/bin/ssh' end })
  assert(overrides.color_scheme == 'Cobalt2' and overrides.colors == nil, 'Remote shell theme is not preserved')
  events['update-status'](window, pane)
  assert(overrides.colors and overrides.colors.background, 'Local shell does not use Omarchy palette')
  print('Palette parsing, change detection, opacity toggle, and remote theme checks passed')
end
local ok, err = pcall(check)
if not ok then print(err); vim.cmd('cquit 1') end
