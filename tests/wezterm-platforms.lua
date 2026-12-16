local repo_root = vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h:h')
local source = repo_root .. '/dot_config/wezterm/'
package.path = source .. '?.lua;' .. package.path
local original_open, original_getenv = io.open, os.getenv
local function scenario(triple, release, wayland, omarchy)
  for _, name in ipairs({ 'lib.platform', 'lib.environment', 'lib.theme', 'options', 'wezterm' }) do package.loaded[name] = nil end
  local events, palette_reads = {}, 0
  package.preload.wezterm = function()
    return { target_triple = triple, json_encode = vim.json.encode,
      font_with_fallback = function() return {} end,
      on = function(name, callback) events[name] = callback end,
      mux = { spawn_window = function() error('Startup should not run in this test') end },
    }
  end
  io.open = function(path, mode)
    if path == '/etc/os-release' then
      if not release then return nil end
      return { read = function() return release end, close = function() end }
    end
    if path:match('/omarchy/current/theme/colors.toml$') then palette_reads = palette_reads + 1 end
    return original_open(path, mode)
  end
  os.getenv = function(key)
    if key == 'WAYLAND_DISPLAY' then return wayland and 'wayland-test' or nil end
    if key == 'XDG_SESSION_TYPE' then return wayland and 'wayland' or 'x11' end
    return original_getenv(key)
  end
  local environment = require('lib.environment')
  assert(environment.is_omarchy() == omarchy, 'Incorrect Omarchy detection for ' .. triple)
  local config = {}
  require('options').configure(config)
  assert(config.window_background_opacity == (omarchy and 0.985 or 0.7), 'Opacity changed outside Omarchy')
  local theme = require('lib.theme')
  local palette = theme.current()
  if not omarchy then
    assert(palette == nil and palette_reads == 0, 'Non-Omarchy machine read the Omarchy palette')
  else assert(palette and palette.background) end
  if triple:match('linux') then
    assert((config.enable_wayland == true) == wayland, 'Wayland forced on the wrong session')
  else assert(config.enable_wayland == nil) end
  local overrides = {}
  local window = { is_focused = function() return true end, window_id = function() return 1 end,
    get_config_overrides = function() return overrides end,
    set_config_overrides = function(_, value) overrides = value end }
  events['toggle-opacity'](window, { get_foreground_process_name = function() return '' end })
  assert(overrides.window_background_opacity == (omarchy and 1.0 or 0.6), 'First toggle changed outside Omarchy')
  if triple:match('apple') then assert(config.default_prog[1] == '/opt/homebrew/bin/fish') end
  if triple:match('windows') then assert(config.default_prog[1]:match('pwsh.exe$')) end
  print('Platform scenario passed: ' .. triple .. ', ' .. tostring(release) .. ', Wayland ' .. tostring(wayland))
end
local ok, err = pcall(function()
  scenario('x86_64-unknown-linux-gnu', 'ID=omarchy\n', true, true)
  scenario('x86_64-unknown-linux-gnu', 'ID=arch\n', true, false)
  scenario('x86_64-unknown-linux-gnu', 'ID=ubuntu\n', false, false)
  scenario('aarch64-unknown-linux-gnu', 'ID="omarchy"\n', true, true)
  scenario('aarch64-apple-darwin', nil, false, false)
  scenario('x86_64-pc-windows-msvc', nil, false, false)
  scenario('aarch64-pc-windows-msvc', nil, false, false)
end)
io.open, os.getenv = original_open, original_getenv
if not ok then print(err); vim.cmd('cquit 1') end
