-- Desktop-specific behaviour must not be inferred from Linux alone.
local M = {}
local platform = require('lib.platform')
local omarchy = false

if platform.isLinux() then
    local file = io.open('/etc/os-release', 'r')
    if file then
        local text = file:read('*a')
        file:close()
        for line in text:gmatch('[^\r\n]+') do
            local id = line:match('^ID%s*=%s*["\']?([%w_-]+)')
            if id then omarchy = id == 'omarchy'; break end
        end
    end
end

function M.is_omarchy()
    return omarchy
end

function M.is_wayland()
    if not platform.isLinux() then return false end
    local display = os.getenv('WAYLAND_DISPLAY')
    return (display ~= nil and display ~= '') or os.getenv('XDG_SESSION_TYPE') == 'wayland'
end

return M
