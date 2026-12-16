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
o.window("^Emulator$", { float = true, workspace = "5" })

-- Open Obsidian on workspace 9 by default.
o.window("^obsidian$", { workspace = "9" })
