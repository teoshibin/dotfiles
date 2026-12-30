-- Ruff and ty both report an undefined name in Python. Show only the one from ty.
local function is_repeated(diagnostic)
    return diagnostic.code == "F821" and #vim.lsp.get_clients({ bufnr = diagnostic.bufnr, name = "ty" }) > 0
end

-- How many columns are left for a message that starts at this column of the window's text.
local function room_after(bufnr, column)
    local win = vim.fn.bufwinid(bufnr)
    if win == -1 then
        return 80
    end
    return math.max(vim.api.nvim_win_get_width(win) - vim.fn.getwininfo(win)[1].textoff - column, 20)
end

local function line_width(diagnostic, last_column)
    local line = vim.api.nvim_buf_get_lines(diagnostic.bufnr, diagnostic.lnum, diagnostic.lnum + 1, false)[1] or ""
    return vim.fn.strdisplaywidth(line:sub(1, last_column))
end

-- The first line of the message, cut to fit after the code.
local function short_message(diagnostic)
    if is_repeated(diagnostic) then
        return nil
    end
    local message = diagnostic.message:match("^[^\n]*")
    local room = room_after(diagnostic.bufnr, line_width(diagnostic) + 7) -- 7 for the gap and the marker
    if vim.fn.strdisplaywidth(message) > room then
        message = vim.fn.strcharpart(message, 0, room - 1) .. "…"
    end
    return message
end

-- The whole message, wrapped to fit below the code.
local function full_message(diagnostic)
    if is_repeated(diagnostic) then
        return nil
    end
    local room = room_after(diagnostic.bufnr, line_width(diagnostic, diagnostic.col) + 7) -- 7 for the connecting line
    local lines = {}
    for _, text in ipairs(vim.split(diagnostic.message, "\n", { trimempty = true })) do
        local current = ""
        for word in text:gmatch("%S+") do
            if current ~= "" and vim.fn.strdisplaywidth(current .. " " .. word) > room then
                table.insert(lines, current)
                current = word
            else
                current = current == "" and word or current .. " " .. word
            end
        end
        table.insert(lines, current)
    end
    return table.concat(lines, "\n")
end

-- Show errors and warnings short at the end of their line, and in full below the line with the cursor.
vim.diagnostic.config({
    virtual_text = { current_line = false, format = short_message },
    virtual_lines = { current_line = true, format = full_message },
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
