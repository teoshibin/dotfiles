return {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
        { "mason-org/mason.nvim", opts = {} },
        "neovim/nvim-lspconfig",
    },
    opts = {
        automatic_enable = { exclude = { "kotlin_lsp", "rust_analyzer" } },
        ensure_installed = {
            "lua_ls",
            "kotlin_lsp",
            "ty",
            "ruff",
        },
    },
    config = function(_, opts)
        require("mason-lspconfig").setup(opts)
    end,
}
