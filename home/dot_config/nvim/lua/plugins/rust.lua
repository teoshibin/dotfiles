return {
    "mrcjkb/rustaceanvim",
    version = "^9",
    lazy = false, -- the plugin loads itself on Rust files
    init = function()
        vim.g.rustaceanvim = {
            server = {
                -- Runs after LspAttach, so these replace the shared LSP mappings.
                on_attach = function(_, bufnr)
                    local function bind(modes, lhs, command, description)
                        vim.keymap.set(modes, lhs, function()
                            vim.cmd.RustLsp(command)
                        end, { buffer = bufnr, desc = description, silent = true })
                    end

                    bind("n", "K", { "hover", "actions" }, "Rust hover actions")
                    bind("n", "<leader>a", "codeAction", "Rust code action")
                    bind("n", "<A-CR>", "codeAction", "Rust code action")
                end,
            },
        }
    end,
}
