-- Laptop screen refresh rate by power source: 120 Hz plugged in, 60 Hz on battery.
--
-- Only the running session changes; the rate saved in monitors.lua stays. A rate
-- picked in the Display panel lasts until the charger is next plugged or unplugged.

-- Only this laptop's screen, so other computers using these dotfiles are left alone.
local SCREEN = "Samsung Display Corp. ATNA40HQ02-0"
local CHARGER_FILE = "/sys/class/power_supply/AC/online"
local PLUGGED_RATE = 120
local BATTERY_RATE = 60
local CHECK_EVERY_MS = 2000

-- true or false, or nil when this computer has no such charger file.
local function is_plugged_in()
  local file = io.open(CHARGER_FILE, "r")
  if not file then
    return nil
  end
  local value = file:read("*l")
  file:close()
  if value == "1" then
    return true
  elseif value == "0" then
    return false
  end
end

local function set_rate(rate)
  for _, monitor in ipairs(hl.get_monitors()) do
    if monitor.description == SCREEN and not monitor.is_mirror then
      hl.monitor({
        output = "desc:" .. SCREEN,
        mode = string.format("%dx%d@%d", monitor.width, monitor.height, rate),
        position = string.format("%dx%d", monitor.x, monitor.y),
        scale = monitor.scale,
        transform = monitor.transform or 0,
        vrr = 1,
      })
    end
  end
end

local plugged_in = is_plugged_in()
if plugged_in == nil then
  return
end

-- Loading the config applies the saved rate, so only battery needs a change here.
local function apply_on_battery()
  if not plugged_in then
    set_rate(BATTERY_RATE)
  end
end

apply_on_battery()
hl.on("monitor.added", apply_on_battery)

hl.timer(function()
  local now = is_plugged_in()
  if now ~= nil and now ~= plugged_in then
    plugged_in = now
    set_rate(now and PLUGGED_RATE or BATTERY_RATE)
  end
end, { timeout = CHECK_EVERY_MS, type = "repeat" })
