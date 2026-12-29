-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding by unbinding it first, then binding the key again.
-- This example changes SUPER+SPACE from the launcher to the Omarchy root menu.
-- hl.unbind("SUPER + SPACE")
-- o.bind("SUPER + SPACE", "Omarchy menu", "omarchy-menu toggle root")

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

-- OmaConvert: compress videos and images to an upload limit.
o.bind("SUPER + SHIFT + PERIOD", "OmaConvert", "omarchy-shell shell toggle io.github.smorshenniygus.omaconvert")

-- navigation
hl.unbind("SUPER + H")
hl.unbind("SUPER + J")
hl.unbind("SUPER + K")
hl.unbind("SUPER + L")
o.bind("SUPER + H", "Focus left", hl.dsp.focus({ direction = "left" }))
o.bind("SUPER + J", "Focus down", hl.dsp.focus({ direction = "down" }))
o.bind("SUPER + K", "Focus up", hl.dsp.focus({ direction = "up" }))
o.bind("SUPER + L", "Focus right", hl.dsp.focus({ direction = "right" }))

-- rebind toggle split
o.bind(
  "SUPER + CTRL + J",
  "Toggle window position",
  hl.dsp.layout("togglesplit")
)

-- rebind herdr keybindings and show keybindings
hl.unbind("SUPER + CTRL + K")
o.bind(
  "SUPER + CTRL + K",
  "Show key bindings",
  "omarchy-menu-keybindings"
)
o.bind(
  "SUPER + CTRL + SHIFT + K",
  "Herdr key bindings",
  "omarchy-menu-herdr-keybindings"
)

-- rebind toggle workspace layout (originally SUPER + L)
o.bind(
  "SUPER + CTRL + SHIFT + L",
  "Toggle workspace layout",
  "omarchy-hyprland-workspace-layout-toggle"
)

-- swap
hl.unbind("SUPER + SHIFT + LEFT")
hl.unbind("SUPER + SHIFT + RIGHT")
hl.unbind("SUPER + SHIFT + UP")
hl.unbind("SUPER + SHIFT + DOWN")

-- Helper function to conditionally swap tiled or nudge floating window
local function move_or_swap(direction, dx, dy)
  return function()
    local win = hl.get_active_window()
    if not win then return end

    if win.floating then
      -- Floating: nudge position by dx, dy
      hl.dispatch(hl.dsp.window.move({ x = dx, y = dy, relative = true }))
    else
      -- Tiled: swap position directionally
      hl.dispatch(hl.dsp.window.swap({ direction = direction }))
    end
  end
end

-- Smart H/J/K/L bindings: Swap if tiled, Nudge if floating
local NUDGE_STEP = 50 -- pixel nudge distance
o.bind("SUPER + SHIFT + H", "Swap tiled or nudge floating left",  move_or_swap("left",  -NUDGE_STEP, 0), { repeating = true })
o.bind("SUPER + SHIFT + J", "Swap tiled or nudge floating down",  move_or_swap("down",  0, NUDGE_STEP),  { repeating = true })
o.bind("SUPER + SHIFT + K", "Swap tiled or nudge floating up",    move_or_swap("up",    0, -NUDGE_STEP), { repeating = true })
o.bind("SUPER + SHIFT + L", "Swap tiled or nudge floating right", move_or_swap("right", NUDGE_STEP, 0),  { repeating = true })

-- move group
hl.unbind("SUPER + ALT + H")
hl.unbind("SUPER + ALT + J")
hl.unbind("SUPER + ALT + K")
hl.unbind("SUPER + ALT + L")
o.bind("SUPER + ALT + H", "Move window into group left",  hl.dsp.window.move({ direction = "left"  }))
o.bind("SUPER + ALT + J", "Move window into group down",  hl.dsp.window.move({ direction = "down"  }))
o.bind("SUPER + ALT + K", "Move window into group up",    hl.dsp.window.move({ direction = "up"    }))
o.bind("SUPER + ALT + L", "Move window into group right", hl.dsp.window.move({ direction = "right" }))

-- move workspace to another monitor
hl.unbind("SUPER + SHIFT + ALT + LEFT")
hl.unbind("SUPER + SHIFT + ALT + RIGHT")
hl.unbind("SUPER + SHIFT + ALT + UP")
hl.unbind("SUPER + SHIFT + ALT + DOWN")
-- Horizontal monitor moves
o.bind("SUPER + SHIFT + ALT + H", "Move workspace to left monitor", hl.dsp.workspace.move({ monitor = "left" }))
o.bind("SUPER + SHIFT + ALT + L", "Move workspace to right monitor", hl.dsp.workspace.move({ monitor = "right" }))
-- Cycle previous / next monitor (replaces invalid up/down)
o.bind("SUPER + SHIFT + ALT + J", "Move workspace to next monitor", hl.dsp.workspace.move({ monitor = "+1" }))
o.bind("SUPER + SHIFT + ALT + K", "Move workspace to prev monitor", hl.dsp.workspace.move({ monitor = "-1" }))

-- previous workspace
hl.unbind("SUPER + CTRL + TAB")
o.bind(
  "SUPER + D",
  "Jump to previous workspace",
  hl.dsp.focus({ workspace = "previous" })
)

-- cycle next
o.bind("CTRL + SPACE", "Cycle focus next window", hl.dsp.window.cycle_next({ next = true }))
o.bind("CTRL + SHIFT + SPACE", "Cycle focus prev window", hl.dsp.window.cycle_next({ next = false }))

-- resize submap (modal resizing)
o.bind("SUPER + R", "Enter resize mode", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
  local RESIZE_STEP = 50
  o.bind("H", "Shrink width",  hl.dsp.window.resize({ x = -RESIZE_STEP, y = 0, relative = true }), { repeating = true })
  o.bind("L", "Expand width",  hl.dsp.window.resize({ x =  RESIZE_STEP, y = 0, relative = true }), { repeating = true })
  o.bind("J", "Shrink height", hl.dsp.window.resize({ x = 0, y = -RESIZE_STEP, relative = true }), { repeating = true })
  o.bind("K", "Expand height", hl.dsp.window.resize({ x = 0, y =  RESIZE_STEP, relative = true }), { repeating = true })
  -- Reuse normal movement without leaving resize mode.
  o.bind("SUPER + SHIFT + H", "Swap tiled or nudge floating left",  move_or_swap("left",  -NUDGE_STEP, 0), { repeating = true })
  o.bind("SUPER + SHIFT + J", "Swap tiled or nudge floating down",  move_or_swap("down",  0, NUDGE_STEP),  { repeating = true })
  o.bind("SUPER + SHIFT + K", "Swap tiled or nudge floating up",    move_or_swap("up",    0, -NUDGE_STEP), { repeating = true })
  o.bind("SUPER + SHIFT + L", "Swap tiled or nudge floating right", move_or_swap("right", NUDGE_STEP, 0),  { repeating = true })
  o.bind("RETURN", "Exit resize mode", hl.dsp.submap("reset"))
  o.bind("SUPER + R", "Exit resize mode", hl.dsp.submap("reset"))
  o.bind("ESCAPE", "Exit resize mode", hl.dsp.submap("reset"))
end)


-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end

-- Toggle the Plan board pop-up (shows over everything; same key hides it).
o.bind("SUPER + P", "Plan board", "~/Projects/personal/orca-skills/skills/plan-work-lanes/plan-popup")
