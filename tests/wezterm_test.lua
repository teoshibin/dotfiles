local repo_root = vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h:h')
local source = repo_root .. '/home/dot_config/wezterm/'
package.path = source .. '?.lua;' .. package.path

local function reset_modules()
  for _, name in ipairs({
    'lib.mapper',
    'lib.platform',
    'lib.environment',
    'lib.theme',
    'options',
    'wezterm',
  }) do
    package.loaded[name] = nil
  end
end

local function check_modifiers()
  reset_modules()
  package.preload.wezterm = function() return { target_triple = 'x86_64-unknown-linux-gnu' } end
  local mapper = require('lib.mapper')
  assert(mapper.mods.cmd == 'CTRL|SHIFT', 'Linux shortcuts must not compete with Hyprland Super bindings')
  assert(mapper.mods.cmd_shift == 'CTRL|ALT|SHIFT', 'Linux extended shortcuts need a distinct modifier')
  print('Linux terminal modifier test passed')
end

local function check_platforms()
  local original_open, original_getenv = io.open, os.getenv
  local function scenario(triple, release, wayland, omarchy)
    reset_modules()
    local events, palette_reads = {}, 0
    package.preload.wezterm = function()
      return {
        target_triple = triple,
        json_encode = vim.json.encode,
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
    else
      assert(palette and palette.background)
    end
    if triple:match('linux') then
      assert((config.enable_wayland == true) == wayland, 'Wayland forced on the wrong session')
    else
      assert(config.enable_wayland == nil)
    end
    local overrides = {}
    local window = {
      is_focused = function() return true end,
      window_id = function() return 1 end,
      get_config_overrides = function() return overrides end,
      set_config_overrides = function(_, value) overrides = value end,
    }
    events['toggle-opacity'](window, { get_foreground_process_name = function() return '' end })
    assert(overrides.window_background_opacity == (omarchy and 1.0 or 0.6), 'First toggle changed outside Omarchy')
    if triple:match('apple') then assert(config.default_prog[1] == '/opt/homebrew/bin/fish') end
    if triple:match('windows') then assert(config.default_prog[1]:match('pwsh.exe$')) end
    print('Platform scenario passed: ' .. triple .. ', ' .. tostring(release):gsub('\n', '') .. ', Wayland ' .. tostring(wayland))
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
  assert(ok, err)
end

local function check_theme()
  reset_modules()
  local events = {}
  package.preload.wezterm = function()
    return {
      target_triple = 'x86_64-unknown-linux-gnu',
      font_with_fallback = function() return {} end,
      json_encode = vim.json.encode,
      on = function(name, callback) events[name] = callback end,
    }
  end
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

local ok, err = pcall(function()
  check_modifiers()
  check_platforms()
  check_theme()
end)
if not ok then
  io.stderr:write(tostring(err) .. '\n')
  vim.cmd('cquit 1')
end
