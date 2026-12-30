return {
    "nvim-telescope/telescope.nvim",
    tag = "v0.1.9",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-telescope/telescope-ui-select.nvim" },
    init = function()
        -- Load Telescope the first time Neovim asks to pick from a list, such as LSP code actions.
        -- The ui-select extension then puts its own picker here.
        vim.ui.select = function(...)
            require("lazy").load({ plugins = { "telescope.nvim" } })
            vim.ui.select(...)
        end
    end,
    opts = function()
        local action_state = require("telescope.actions.state")
        local state = require("telescope.state")

        -- Additional preview scroll
        -- https://github.com/nvim-telescope/telescope.nvim/issues/2602
        local full_page_scroll = function(prompt_bufnr, direction)
            local previewer = action_state.get_current_picker(prompt_bufnr).previewer
            local status = state.get_status(prompt_bufnr)
            -- Check if we actually have a previewer and a preview window
            if type(previewer) ~= "table" or previewer.scroll_fn == nil or status.preview_win == nil then
                return
            end
            local speed = vim.api.nvim_win_get_height(status.preview_win)
            previewer:scroll_fn(speed * direction)
        end

        return {
            defaults = {
                prompt_prefix = "   ",
                -- selection_caret = " ",
                -- entry_prefix = " ",
                sorting_strategy = "ascending",
                layout_config = {
                    horizontal = {
                        prompt_position = "top",
                        preview_width = 0.55,
                    },
                    width = 0.87,
                    height = 0.80,
                },
                mappings = {
                    n = {
                        ["q"] = require("telescope.actions").close,
                        ["<C-s>"] = require("telescope.actions").select_horizontal,
                    },
                    i = {
                        ["<C-b>"] = function(bufnr)
                            full_page_scroll(bufnr, 1)
                        end,
                        ["<C-f>"] = function(bufnr)
                            full_page_scroll(bufnr, -1)
                        end,
                        ["<C-s>"] = require("telescope.actions").select_horizontal,
                    },
                },
            },
            extensions = {
                ["ui-select"] = { require("telescope.themes").get_cursor() },
            },
        }
    end,
    config = function(_, opts)
        local telescope = require("telescope")
        telescope.setup(opts)
        telescope.load_extension("ui-select")
    end,
    keys = {
        { "<leader>sf", "<cmd>Telescope find_files<cr>", desc = "Telescope find files" },
        { "<leader>sw", "<cmd>Telescope live_grep<cr>",  desc = "Telescope live grep" },
        { "<leader>sb", "<cmd>Telescope buffers<cr>",    desc = "Telescope buffers" },
        { "<leader>sh", "<cmd>Telescope help_tags<cr>",  desc = "Telescope help tags" },
        { "<leader>sk", "<cmd>Telescope keymaps<cr>",    desc = "Telescope keymaps" },
    },
}
