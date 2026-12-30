-- Helpers for showing errors and warnings, for any language.
local M = {}

local virtual_text = vim.diagnostic.handlers.virtual_text
local merged = vim.api.nvim_create_namespace("user-most-severe")

--- The first line of a message, cut to fit after the code, with a count of the others on that line: "(+1)".
function M.short_message(diagnostic)
    local bufnr = diagnostic.bufnr
    local message = diagnostic.message:match("^[^\n]*")
    local count = (diagnostic.others or 0) > 0 and (" (+%d)"):format(diagnostic.others) or ""
    local win = vim.fn.bufwinid(bufnr)
    if win == -1 then
        return message .. count
    end
    local code = vim.api.nvim_buf_get_lines(bufnr, diagnostic.lnum, diagnostic.lnum + 1, false)[1] or ""
    -- 7 for the gap and the marker
    local used = vim.fn.getwininfo(win)[1].textoff + vim.fn.strdisplaywidth(code) + #count + 7
    local room = math.max(vim.api.nvim_win_get_width(win) - used, 20)
    if vim.fn.strdisplaywidth(message) > room then
        message = vim.fn.strcharpart(message, 0, room - 1) .. "…"
    end
    return message .. count
end

local function show_most_severe(_, bufnr)
    virtual_text.hide(merged, bufnr)
    if not vim.api.nvim_buf_is_loaded(bufnr) then
        return
    end
    local most_severe = {}
    for _, diagnostic in ipairs(vim.diagnostic.get(bufnr, { enabled = true })) do
        local current = most_severe[diagnostic.lnum]
        local others = current and current.others + 1 or 0
        if not current or diagnostic.severity < current.severity then
            current = vim.tbl_extend("force", diagnostic, {}) -- a copy, so that the count stays out of the shared list
            most_severe[diagnostic.lnum] = current
        end
        current.others = others
    end
    virtual_text.show(merged, bufnr, vim.tbl_values(most_severe), vim.diagnostic.config())
end

--- Only show the most severe message of each line, whichever tool it comes from.
--- Adapted from :h diagnostic-handlers-example. Signs, the float and Trouble still have all of them.
function M.show_one_per_line()
    vim.diagnostic.handlers.virtual_text = { show = show_most_severe, hide = show_most_severe }
end

return M
