-- Save a LeetCode solution from a Firenvim buffer into its Obsidian note.
local M = {}

local options = {
    notes_dir = "~/Obsidian/resources/leetcode",
    lang = nil, -- overrides the buffer filetype
}

-- LeetCode pages that may follow the problem slug in the path.
local page_tails = {
    description = true,
    submissions = true,
    solutions = true,
    editorial = true,
    discuss = true,
    post = true,
}

-- Shortest `{pathname%N}` ever used: a shorter path part was never cut.
local min_cut_length = 32

function M.setup(opts)
    options = vim.tbl_extend("force", options, opts or {})
end

--- "…/leetcode_<path>_<timestamp>.kt" -> "<path>", or nil for other buffers.
function M.parse_page_path(bufname)
    local name = bufname:match("[^/\\]*$")
    return name:match("^leetcode_(.+)_%d%d%d%d%-%d%d%-%d%dT%d%d%-%d%d%-%d%d%-%d%d%dZ%.%w+$")
end

-- Length of the path part that `slug` explains, or nil if it does not match.
local function match_length(page_path, slug)
    local full = "problems-" .. slug
    local cut = #page_path >= min_cut_length
    local best
    for stop = 1, #page_path do
        local head, rest = page_path:sub(1, stop), page_path:sub(stop + 1)
        local word, after = rest:match("^%-(%a+)(.?)")
        local is_tail = rest == "" or (page_tails[word] and (after == "" or after == "-"))
        if is_tail and (head == full or (cut and full:sub(-#head) == head)) then
            best = stop
        end
    end
    return best
end

--- Pick the slug for a path part. `slugs` maps slug -> value.
--- The longest match wins; a tie (a cut slug fitting two notes) matches nothing.
function M.match_slug(page_path, slugs)
    local found, best, tied = nil, 0, false
    for slug, value in pairs(slugs) do
        local length = match_length(page_path, slug)
        if length and length > best then
            found, best, tied = value, length, false
        elseif length == best then
            tied = true
        end
    end
    if not tied then
        return found
    end
end

local function read_file(path)
    local file = assert(io.open(path, "rb"))
    local content = file:read("*a")
    file:close()
    return content
end

local function note_slug(content)
    local frontmatter = content:match("^%-%-%-\r?\n(.-)\n%-%-%-")
    return frontmatter and ("\n" .. frontmatter):match("\nurl:%s*[\"']?https?://leetcode%.com/problems/([%w%-]+)")
end

--- Path of the note for a path part, or nil.
function M.find_note(page_path, notes_dir)
    notes_dir = vim.fs.normalize(notes_dir or options.notes_dir)
    local slugs = {}
    for name, kind in vim.fs.dir(notes_dir) do
        if kind ~= "directory" and name:match("%.md$") then
            local path = notes_dir .. "/" .. name
            local slug = note_slug(read_file(path))
            if slug then
                slugs[slug] = path
            end
        end
    end
    return M.match_slug(page_path, slugs)
end

function M.normalize(code)
    local text = code:gsub("\r\n?", "\n"):gsub("[ \t]+\n", "\n"):gsub("%s+$", "")
    return (text:gsub("^\n+", ""))
end

-- Fence-aware scan of the last "Attempts" section.
-- `stop` is the byte offset of the next heading at the "Attempts" heading's level
-- or higher (or end of file).
local function scan(content)
    local section, fence
    local offset = 1
    for line in content:gmatch("[^\n]*\n?") do
        local text = line:gsub("\r?\n$", "")
        if fence then
            local close = text:match("^%s*([`~]+)%s*$")
            if close and close:sub(1, #fence.marker) == fence.marker then
                if section and not section.stop then
                    table.insert(section.blocks, table.concat(fence.lines, "\n"))
                end
                fence = nil
            else
                table.insert(fence.lines, (text:gsub("^" .. string.rep(" ?", fence.indent), "")))
            end
        else
            local prefix, marker = text:match("^(%s*[-*+]?%s*)([`~][`~][`~]+)")
            local level, title = text:match("^(#+)%s+(.-)%s*$")
            if marker then
                fence = { marker = marker, indent = #prefix, lines = {} }
            elseif level then
                local ends = section and not section.stop and #level <= section.level
                if title == "Attempts" and (not section or section.stop or ends) then
                    section = { level = #level, blocks = {} }
                elseif ends then
                    section.stop = offset
                end
            end
        end
        offset = offset + #line
    end
    if section then
        section.stop = section.stop or #content + 1
    end
    return section, fence ~= nil
end

--- Code of every fenced block in the Attempts section.
function M.attempt_blocks(content)
    local section = scan(content)
    return section and section.blocks or {}
end

-- Line breaks needed so that `text` ends with a blank line.
local function gap(text, eol)
    if text == "" or text:match("\n[ \t]*\r?\n$") then
        return ""
    end
    return text:match("\n$") and eol or eol .. eol
end

local function attempt_block(code, lang, level, eol)
    local ticks = 3
    for run in ("\n" .. code):gmatch("\n%s*(```+)") do
        ticks = math.max(ticks, #run + 1)
    end
    local fence = string.rep("`", ticks)
    local body = code:gsub("\r?\n$", ""):gsub("\r?\n", eol)
    return table.concat({
        string.rep("#", level) .. " Attempt " .. os.date("%Y-%m-%d %H:%M"),
        "",
        fence .. lang,
        body,
        fence,
        "",
    }, eol)
end

-- Byte length of `text` up to its last non-blank line, plus one blank line if present.
local function insert_point(text)
    local last = text:find("%S%s*$")
    local line_end = last and text:find("\n", last, true)
    if not line_end then
        return #text
    end
    local _, blank_end = text:find("^[ \t]*\r?\n", line_end + 1)
    return blank_end or line_end
end

-- Write beside the note, then rename, so a crash never leaves half a note.
local function replace_file(path, content)
    path = vim.uv.fs_realpath(path) or path
    local tmp = path .. ".leetsave.tmp"
    local file = assert(io.open(tmp, "wb"))
    assert(file:write(content))
    assert(file:close())
    assert(os.rename(tmp, path))
end

--- Append `code` to the note's Attempts section, only ever inserting text.
--- Returns "added"; raises on I/O errors or an unclosed fence.
function M.save(note_path, code, lang)
    local content = read_file(note_path)
    local eol = content:find("\r\n", 1, true) and "\r\n" or "\n"
    local section, unclosed = scan(content)
    assert(not unclosed, "note has an unclosed code fence: " .. note_path)

    local stop = section and section.stop or #content + 1
    local cut = insert_point(content:sub(1, stop - 1))
    local before, after = content:sub(1, cut), content:sub(cut + 1)
    lang = options.lang or (lang ~= "" and lang) or "kotlin"
    local block = attempt_block(code, lang, (section and section.level or 2) + 1, eol)
    if not section then
        block = "## Attempts" .. eol .. eol .. block
    end
    -- Separate from a following heading, unless a blank line is already there.
    if after:find("^#") then
        block = block .. eol
    end
    replace_file(note_path, before .. gap(before, eol) .. block .. after)
    return "added"
end

--- Save a Firenvim buffer to its note.
--- Returns "added"|"no_note"|"empty"|"no_notes_dir", plus the note
--- name if found, or the expanded folder path for "no_notes_dir".
function M.save_buffer(bufname, lines, filetype)
    -- The vault is not on every machine, and can appear or vanish while running.
    local notes_dir = vim.fs.normalize(options.notes_dir)
    if vim.fn.isdirectory(notes_dir) == 0 then
        return "no_notes_dir", notes_dir
    end
    local code = table.concat(lines, "\n")
    if M.normalize(code) == "" then
        return "empty"
    end
    local page_path = M.parse_page_path(bufname)
    local note = page_path and M.find_note(page_path)
    if not note then
        return "no_note"
    end
    return M.save(note, code, filetype), vim.fs.basename(note)
end

-- LeetCode page buttons, by the data-e2e-locator attribute LeetCode puts on them.
M.buttons = {
    run = "console-run-button",
    submit = "console-submit-button",
}

--- JavaScript that clicks the LeetCode button with this locator.
function M.click_js(locator)
    return ('document.querySelector(\'[data-e2e-locator="%s"]\')?.click()'):format(locator)
end

--- Firenvim only: write the buffer so the page has the latest code, then click
--- the button after a short delay so the page editor has synced.
function M.click_button(name, delay_ms)
    local locator = M.buttons[name]
    if not locator then
        error("unknown LeetCode button: " .. tostring(name))
    end
    vim.cmd("silent write")
    vim.defer_fn(function()
        vim.fn["firenvim#eval_js"](M.click_js(locator))
    end, delay_ms or 150)
end

return M
