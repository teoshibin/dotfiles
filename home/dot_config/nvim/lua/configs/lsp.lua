-- The first line of a message, cut to fit after the code.
local function short_message(diagnostic)
    local bufnr = diagnostic.bufnr
    local message = diagnostic.message:match("^[^\n]*")
    local win = vim.fn.bufwinid(bufnr)
    if win == -1 then
        return message
    end
    local code = vim.api.nvim_buf_get_lines(bufnr, diagnostic.lnum, diagnostic.lnum + 1, false)[1] or ""
    local used = vim.fn.getwininfo(win)[1].textoff + vim.fn.strdisplaywidth(code) + 7 -- 7 for the gap and the marker
    local room = math.max(vim.api.nvim_win_get_width(win) - used, 20)
    if vim.fn.strdisplaywidth(message) > room then
        message = vim.fn.strcharpart(message, 0, room - 1) .. "…"
    end
    return message
end

-- Only show the most severe message of each line, whichever language server it comes from.
-- Adapted from :h diagnostic-handlers-example. Signs, <leader>E and Trouble still have all of them.
local virtual_text = vim.diagnostic.handlers.virtual_text
local merged = vim.api.nvim_create_namespace("user-most-severe")
local function show_most_severe(_, bufnr)
    virtual_text.hide(merged, bufnr)
    if not vim.api.nvim_buf_is_loaded(bufnr) then
        return
    end
    local most_severe = {}
    for _, diagnostic in ipairs(vim.diagnostic.get(bufnr, { enabled = true })) do
        local current = most_severe[diagnostic.lnum]
        if not current or diagnostic.severity < current.severity then
            most_severe[diagnostic.lnum] = diagnostic
        end
    end
    virtual_text.show(merged, bufnr, vim.tbl_values(most_severe), vim.diagnostic.config())
end
vim.diagnostic.handlers.virtual_text = { show = show_most_severe, hide = show_most_severe }

-- Show errors and warnings short at the end of their line. <leader>E shows the full text.
vim.diagnostic.config({
    virtual_text = { format = short_message },
    severity_sort = true, -- the most severe symbol in the gutter, and first in <leader>E
    -- The same symbols as in the status line
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "󰅚",
            [vim.diagnostic.severity.WARN] = "󰀪",
            [vim.diagnostic.severity.INFO] = "󰋽",
            [vim.diagnostic.severity.HINT] = "󰌶",
        },
    },
})

-- Keep language-server mappings local to buffers with an attached LSP.
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("user-lsp-mappings", { clear = true }),
    callback = function(event)
        local function bind(modes, lhs, rhs, description)
            vim.keymap.set(modes, lhs, rhs, {
                buffer = event.buf,
                desc = description,
                silent = true,
            })
        end

        bind("n", "K", vim.lsp.buf.hover, "LSP hover")
        bind("n", "gD", vim.lsp.buf.declaration, "LSP declaration")
        bind("n", "gd", vim.lsp.buf.definition, "LSP definition")
        bind("n", "gi", vim.lsp.buf.implementation, "LSP implementation")
        bind("n", "gr", vim.lsp.buf.references, "LSP references")
        bind("n", "<leader>D", vim.lsp.buf.type_definition, "LSP type definition")
        bind("n", "<leader>sh", vim.lsp.buf.signature_help, "LSP signature help")
        bind("n", "<leader>r", vim.lsp.buf.rename, "LSP rename")
        bind({ "n", "v" }, "<leader>a", vim.lsp.buf.code_action, "LSP code action")
        bind("n", "<A-CR>", vim.lsp.buf.code_action, "LSP code action")
        bind({ "n", "x" }, "<leader>f", vim.lsp.buf.format, "LSP format buffer or selection")
        bind("n", "<leader>E", vim.diagnostic.open_float, "Show line diagnostics")
    end,
})
