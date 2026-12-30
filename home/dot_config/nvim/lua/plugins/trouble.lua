return {
    "folke/trouble.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
        warn_no_results = false,
    },
    cmd = "Trouble",
    keys = {
        {
            "<leader>ee",
            "<cmd>Trouble diagnostics toggle<cr>",
            desc = "Trouble Diagnostics",
        },
        {
            "<leader>eb",
            "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
            desc = "Trouble Buffer Diagnostics",
        },
        {
            "<leader>es",
            "<cmd>Trouble symbols toggle focus=false<cr>",
            desc = "Trouble Symbols",
        },
        {
            "<leader>er",
            "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
            desc = "Trouble LSP Reference Sidebar",
        },
        {
            "<leader>el",
            "<cmd>Trouble loclist toggle<cr>",
            desc = "Trouble Location List",
        },
        {
            "<leader>eq",
            "<cmd>Trouble qflist toggle<cr>",
            desc = "Trouble Quickfix List",
        },
    },
}
