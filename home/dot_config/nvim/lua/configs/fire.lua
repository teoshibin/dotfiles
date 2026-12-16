
-- NOTE: Do not name this file as firenvim, it causes the browser extension to crash.

if vim.g.started_by_firenvim == true then
    local g = vim.g
    local api = vim.api
    local firenvim_kotlin_dir = vim.fn.stdpath("cache") .. "/firenvim-kotlin"

    vim.fn.mkdir(firenvim_kotlin_dir, "p")
    vim.fn.writefile({
        "return {",
        '    build_tool = "",',
        "}",
    }, firenvim_kotlin_dir .. "/.kotlin-lsp.lua")

    local leetcode = require("lib.leetcode")
    leetcode.setup()
    api.nvim_create_user_command("LeetSave", function()
        local ok, status, note = pcall(leetcode.save_buffer,
            api.nvim_buf_get_name(0), api.nvim_buf_get_lines(0, 0, -1, false), vim.bo.filetype)
        if not ok then
            vim.notify("LeetSave failed: " .. status, vim.log.levels.ERROR)
            return
        end
        local messages = {
            added = "added to " .. tostring(note),
            no_note = "no matching note, clip the problem first",
            empty = "buffer is empty, nothing saved",
        }
        if status == "no_notes_dir" then
            vim.notify("LeetSave: notes folder not found at " .. note .. ", set notes_dir in setup()",
                vim.log.levels.WARN)
            return
        end
        vim.notify("LeetSave: " .. messages[status])
    end, { desc = "Save this LeetCode solution to its Obsidian note" })
    vim.keymap.set("n", "<leader>ls", "<Cmd>LeetSave<CR>", { desc = "LeetCode: save solution to Obsidian" })
    vim.keymap.set("n", "<leader>lr", function() leetcode.click_button("run") end,
        { desc = "LeetCode: run tests" })
    vim.keymap.set("n", "<leader>lx", function() leetcode.click_button("submit") end,
        { desc = "LeetCode: submit" })

    -- Firefox keeps Ctrl-N (and Ctrl-P is unreliable), and fcitx5 owns
    -- Ctrl-Alt-P, so in the browser use Alt-N/P. remap = true sends them
    -- through whatever <C-n>/<C-p> do in the current buffer (blink
    -- completion, Telescope prompt, native).
    vim.keymap.set({ "i", "c" }, "<M-n>", "<C-n>", { remap = true, desc = "Next item (Firefox-safe)" })
    vim.keymap.set({ "i", "c" }, "<M-p>", "<C-p>", { remap = true, desc = "Previous item (Firefox-safe)" })

    g.firenvim_config = {
        localSettings = {
            [".*?leetcode.com.*"] = {
                takeover = "always",
                cmdline = "firenvim",
                filename = firenvim_kotlin_dir .. "/leetcode_{pathname%100}_{timestamp%32}.kt",
            },
            [".*"] = {
                takeover = "never",
                cmdline = "firenvim"
            }
        }
    }

    api.nvim_set_keymap( "n", "<Esc><Esc>", "<Cmd>call firenvim#focus_page()<CR>", {})
    api.nvim_set_keymap( "n", "<C-z>", "<Cmd>call firenvim#hide_frame()<CR>", {})

    vim.api.nvim_create_autocmd({'TextChanged', 'TextChangedI'}, {
        nested = true,
        callback = function(args)
            -- Only autosave real file buffers; Telescope prompts and other
            -- special buffers (buftype set) cannot be written.
            local bo = vim.bo[args.buf]
            if bo.buftype == "" and bo.modifiable and api.nvim_buf_get_name(args.buf) ~= "" then
                vim.cmd("silent write")
            end
        end,
    })
    vim.api.nvim_create_autocmd({'BufEnter'}, {
        pattern = "leetcode.com_*.txt",
        command = "set filetype=kotlin"
    })
end
