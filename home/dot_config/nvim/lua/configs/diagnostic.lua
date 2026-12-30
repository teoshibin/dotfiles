-- How errors and warnings look, for every language.
local diagnostic = require("lib.diagnostic")
local severity = vim.diagnostic.severity

diagnostic.show_one_per_line()
vim.diagnostic.config({
    virtual_text = { format = diagnostic.short_message },
    severity_sort = true, -- the most severe symbol in the gutter, and first in <leader>E
    -- The same symbols as in the status line
    signs = {
        text = {
            [severity.ERROR] = "󰅚",
            [severity.WARN] = "󰀪",
            [severity.INFO] = "󰋽",
            [severity.HINT] = "󰌶",
        },
    },
})
