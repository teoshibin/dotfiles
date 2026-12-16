return {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
        { "mason-org/mason.nvim", opts = {} },
        "neovim/nvim-lspconfig",
    },
    opts = {
        automatic_enable = { exclude = { "kotlin_lsp" } },
        ensure_installed = {
            "lua_ls",
            "kotlin_lsp",
        },
    },
    config = function(_, opts)
        require("mason-lspconfig").setup(opts)
    end,
}
