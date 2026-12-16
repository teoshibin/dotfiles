-- On Omarchy, follow the desktop theme through aether.nvim, built from the
-- theme's colors.toml. Everywhere else, catppuccin-mocha.
local lib_os = require("lib.os")

local omarchy_dir = vim.fn.expand("~/.local/state/omarchy/current")

-- The active theme's colors.toml as a flat { key = "#hex" } table, or nil.
local function read_palette()
    local file = lib_os.isOmarchy() and io.open(omarchy_dir .. "/theme/colors.toml")
    if not file then
        return nil
    end
    local palette = {}
    for line in file:lines() do
        local key, value = line:match('^([%w_]+)%s*=%s*"([^"]*)"')
        if key then
            palette[key] = value
        end
    end
    file:close()
    return next(palette) and palette or nil
end

-- Translate an Omarchy palette into aether's color names. Stock themes spell
-- shades long (dark_background), generated ones short (dark_bg).
local function aether_colors(p)
    local function pick(long, short) return p[long] or p[short] end
    local fg = pick("foreground", "fg")
    local bright_fg = pick("bright_foreground", "bright_fg") or fg
    local colors = {
        bg = pick("background", "bg"),
        dark_bg = pick("dark_background", "dark_bg"),
        darker_bg = pick("darker_background", "darker_bg"),
        lighter_bg = pick("lighter_background", "lighter_bg"),
        fg = fg,
        dark_fg = pick("dark_foreground", "dark_fg"),
        light_fg = pick("light_foreground", "light_fg"),
        bright_fg = bright_fg,
        cursor = bright_fg,
        selection = p.selection or p.selection_background,
        selection_foreground = p.selection_foreground or bright_fg,
    }
    colors.background = colors.bg
    colors.foreground = colors.fg
    colors.selection_background = p.selection_background or colors.selection
    for _, name in ipairs({
        "accent", "muted", "red", "yellow", "orange", "green", "cyan", "blue", "magenta", "brown",
        "bright_red", "bright_yellow", "bright_green", "bright_cyan", "bright_blue", "bright_magenta",
    }) do
        colors[name] = p[name]
    end
    return colors
end

local palette = read_palette()

local function apply_aether()
    require("aether").setup({ colors = aether_colors(palette) })
    vim.cmd.colorscheme("aether")
end

-- Omarchy swaps the theme inside omarchy_dir on every theme change.
local function follow_theme_changes()
    local timer = assert(vim.uv.new_timer())
    local reload = vim.schedule_wrap(function()
        local new = read_palette()
        if new and not vim.deep_equal(new, palette) then
            palette = new
            apply_aether()
        end
    end)
    assert(vim.uv.new_fs_event()):start(omarchy_dir, {}, function()
        timer:start(200, 0, reload) -- one reload per burst of file events
    end)
end

return {
    {
        "catppuccin/nvim",
        name = "catppuccin",
        priority = 1000,
        opts = {
            auto_integrations = true
        },
        config = function(_, opts)
            require("catppuccin").setup(opts)
            if not palette then
                vim.cmd.colorscheme("catppuccin-mocha")
            end
        end
    },
    {
        "omacom/aether.nvim",
        branch = "v3",
        name = "aether",
        priority = 1000,
        cond = palette ~= nil,
        config = function()
            -- Turn off aether's own theme watcher: on a stock Omarchy theme it
            -- switches to the colorscheme named in Omarchy's LazyVim file (for
            -- example tokyonight), which is not installed here.
            package.loaded["aether.hotreload"] = { setup = function() end }
            apply_aether()
            follow_theme_changes()
        end
    },
}
