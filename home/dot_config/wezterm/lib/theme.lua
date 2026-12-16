-- Read Omarchy's flat colour palette as data, never as executable Lua.
local M = {}
local environment = require('lib.environment')
local cache = {}

function M.parse(text)
    local values = {}
    for line in text:gmatch('[^\r\n]+') do
        local key, value = line:match('^%s*([%w_]+)%s*=%s*[\"\'](#%x+)[\"\']%s*#?.*$')
        if key and #value == 7 then values[key] = value end
    end
    if not values.background or not values.foreground then return nil end
    -- Omarchy 4.6 names its colours instead of numbering them; map the names
    -- to ANSI slots the same way Omarchy's own alacritty.toml.tpl does.
    local named = {
        'background', 'red', 'green', 'yellow', 'blue', 'magenta', 'cyan', 'foreground',
        'muted', 'bright_red', 'bright_green', 'bright_yellow', 'bright_blue',
        'bright_magenta', 'bright_cyan', 'bright_foreground',
    }
    local ansi, brights = {}, {}
    for index = 0, 15 do
        local colour = values['color' .. index] or values[named[index + 1]]
        if not colour then return nil end
        table.insert(index < 8 and ansi or brights, colour)
    end
    local background, foreground = values.background, values.foreground
    local accent = values.accent or values.color4 or values.blue
    local inactive = values.lighter_bg or values.lighter_background or background
    local cursor = values.cursor or values.bright_foreground or foreground
    return {
        foreground = foreground,
        background = background,
        cursor_bg = cursor,
        cursor_border = cursor,
        cursor_fg = background,
        selection_bg = values.selection_background or values.selection or accent,
        selection_fg = values.selection_foreground or (values.selection and foreground) or background,
        scrollbar_thumb = values.muted or values.color8,
        split = accent,
        ansi = ansi,
        brights = brights,
        tab_bar = {
            background = background,
            active_tab = { bg_color = accent, fg_color = background },
            inactive_tab = { bg_color = inactive, fg_color = foreground },
            inactive_tab_hover = { bg_color = accent, fg_color = background },
            new_tab = { bg_color = background, fg_color = foreground },
            new_tab_hover = { bg_color = accent, fg_color = background },
        },
    }
end

function M.read(path)
    local file = io.open(path, 'r')
    if not file then return nil end
    local text = file:read('*a')
    file:close()
    local entry = cache[path]
    if entry and entry.text == text then return entry.palette end
    local palette = M.parse(text)
    cache[path] = { text = text, palette = palette }
    return palette
end

function M.current()
    if not environment.is_omarchy() then return nil end
    local home = os.getenv('HOME')
    if not home then return nil end
    local state = os.getenv('XDG_STATE_HOME') or (home .. '/.local/state')
    return M.read(state .. '/omarchy/current/theme/colors.toml')
end

return M
