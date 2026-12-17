-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })

-- Load settings written by OmaSettings (omasettings:managed).
require("hypr.omasettings")

-- Open OmaConvert as a centered floating window.
o.window({ class = "^org\\.quickshell$", title = "^OmaConvert$" }, { float = true, center = true })

-- Center Modrinth's file selector without changing its main window or size.
o.window({ class = "^ModrinthApp$", title = "^Open File$" }, { float = true, center = true })

-- Let WezTerm control its own transparency without an extra compositor multiplier.
o.window("^org\\.wezfurlong\\.wezterm$", { tag = "-default-opacity", opacity = "1 1" })

-- Android Emulator: screen and its side toolbar open floating on workspace 5.
-- Fit the main screen vertically between the Omarchy bar and the bottom edge,
-- centered horizontally, while leaving the side toolbar untouched.
o.window("^Emulator$", { float = true, workspace = "5" })

local emulator_placed = {}
local function place_android_emulator(window)
  if not window or window.class ~= "Emulator" or emulator_placed[window.address] then
    return
  end
  if not (window.title and window.title:match("^Android Emulator")) then
    return
  end

  local monitor = window.monitor or hl.get_monitor()
  if not monitor then
    return
  end

  local mon_w = math.floor(monitor.width / monitor.scale)
  local mon_h = math.floor(monitor.height / monitor.scale)
  if (monitor.transform or 0) % 2 == 1 then
    mon_w, mon_h = mon_h, mon_w
  end

  local reserved = monitor.reserved or {}
  local usable_x = (monitor.x or 0) + (reserved.left or 0)
  local usable_y = (monitor.y or 0) + (reserved.top or 0)
  local usable_w = mon_w - (reserved.left or 0) - (reserved.right or 0)
  local usable_h = mon_h - (reserved.top or 0) - (reserved.bottom or 0)

  local border = hl.get_config("general.border_size") or 2
  local titlebar = (hl.plugin and hl.plugin.hyprbars and (hl.get_config("plugin.hyprbars.bar_height") or 30)) or 0

  local cur_w = window.size and window.size.x or 0
  local cur_h = window.size and window.size.y or 0
  local ratio = (cur_w > 0 and cur_h > 0) and (cur_w / cur_h) or (458 / 1018)

  local target_h = math.floor(usable_h - titlebar - border * 2)
  local target_w = math.floor(target_h * ratio + 0.5)
  local target_x = math.floor(usable_x + (usable_w - target_w) / 2)
  local target_y = math.floor(usable_y + border + titlebar)

  emulator_placed[window.address] = true
  local target = "address:" .. window.address
  hl.dispatch(hl.dsp.window.resize({ x = target_w, y = target_h, relative = false, window = target }))
  hl.dispatch(hl.dsp.window.move({ x = target_x, y = target_y, relative = false, window = target }))
end

hl.on("window.open", place_android_emulator)
hl.on("window.title", place_android_emulator)
hl.on("window.destroy", function(window)
  if window then
    emulator_placed[window.address] = nil
  end
end)

-- Open Obsidian on workspace 9 by default.
o.window("^obsidian$", { workspace = "9" })
