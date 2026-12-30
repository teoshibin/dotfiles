-- Show the first line of each error and warning at the end of its code line. <leader>E shows the full text.
vim.diagnostic.config({
    virtual_text = {
        format = function(diagnostic)
            return diagnostic.message:match("^[^\n]*")
        end,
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
