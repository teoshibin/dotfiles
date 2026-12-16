-- Run: nvim -l tests/leetcode_test.lua
local repo_root = vim.fs.dirname(vim.fs.dirname(vim.fs.abspath(arg[0])))
local leetcode = dofile(repo_root .. "/home/dot_config/nvim/lua/lib/leetcode.lua")

local failures = 0
local function check(name, actual, expected)
    local ok = vim.deep_equal(actual, expected)
    failures = failures + (ok and 0 or 1)
    print((ok and "ok   " or "FAIL ") .. name)
    if not ok then
        print("     expected " .. vim.inspect(expected) .. "\n     actual   " .. vim.inspect(actual))
    end
end

local function read(path)
    local file = assert(io.open(path, "rb"))
    local content = file:read("*a")
    file:close()
    return content
end

local function write(path, content)
    local file = assert(io.open(path, "wb"))
    file:write(content)
    file:close()
end

local dir = vim.fn.tempname()
vim.fn.mkdir(dir, "p")
local function note(name, url, body)
    write(dir .. "/" .. name, "---\nurl: " .. url .. "\n---\n\n" .. (body or "## Attempts\n"))
    return dir .. "/" .. name
end

-- Path parsing, on the three real Firenvim file names.
local real_names = {
    { "leetcode_problems-valid-anagram_2026-12-14T02-47-44-550Z.kt", "problems-valid-anagram" },
    { "leetcode_oblems-valid-anagram-description_2026-12-13T17-06-09-529Z.kt", "oblems-valid-anagram-description" },
    { "leetcode_d-anagram-submissions-2216508270_2026-12-14T02-53-10-498Z.kt", "d-anagram-submissions-2216508270" },
}

-- Temp copies of two real notes, or stand-ins on a machine without them.
local function copy(name, url, attempts)
    local real = vim.fs.normalize("~/Obsidian/resources/leetcode/" .. name)
    if vim.uv.fs_stat(real) then
        write(dir .. "/" .. name, read(real))
    else
        print("note: real note missing, using a stand-in for " .. name)
        note(name, url, "# Title\n\n## Solution\n\n## Remarks\n\n## Attempts\n" .. attempts)
    end
    return dir .. "/" .. name
end
local anagram = copy("242. Valid Anagram.md", "https://leetcode.com/problems/valid-anagram/",
    "\n### Attempt 2026-12-14 12:11\n\n```kotlin\nclass Solution\n```\n")
local ones = copy("1004. Max Consecutive Ones III.md",
    "https://leetcode.com/problems/max-consecutive-ones-iii/", "")
note("49. Group Anagrams.md", "https://leetcode.com/problems/group-anagrams/")
note("1. Two Sum.md", "https://leetcode.com/problems/two-sum/")

for _, case in ipairs(real_names) do
    local page_path = leetcode.parse_page_path("/home/x/.cache/nvim/firenvim-kotlin/" .. case[1])
    check("parse " .. case[2], page_path, case[2])
    check("find  " .. case[2], leetcode.find_note(page_path, dir), anagram)
end
check("parse other buffer", leetcode.parse_page_path("/tmp/init.lua"), nil)

local slugs = {
    ["two-sum"] = "1",
    ["two-sum-ii-input-array-is-sorted"] = "167",
    ["max-average-ii"] = "a",
    ["min-window-ii"] = "b",
}
check("exact slug", leetcode.match_slug("problems-two-sum", slugs), "1")
check("longer slug", leetcode.match_slug("problems-two-sum-ii-input-array-is-sorted", slugs), "167")
check("solutions page", leetcode.match_slug("problems-two-sum-solutions-12-my-way", slugs), "1")
check("unclipped sibling", leetcode.match_slug("problems-two-sum-iii-design", slugs), nil)
check("short path is not a cut", leetcode.match_slug("sum", slugs), nil)
check("ambiguous cut", leetcode.match_slug("ii-submissions-22165082701234567", slugs), nil)

check("normalize", leetcode.normalize("\r\n\r\n  a  \r\nb\t\r\n\r\n"), "  a\nb")

check("blocks: only in Attempts, comments are not headings",
    leetcode.attempt_blocks("## Solution\n```\nout\n```\n## Attempts\n```python\n# c\nx\n```\n- ```kt\n  y\n  ```\n## Next\n```\nz\n```\n"),
    { "# c\nx", "y" })

-- Replace attempt timestamps so written blocks can be compared exactly.
local function timeless(text)
    return (text:gsub("Attempt %d%d%d%d%-%d%d%-%d%d %d%d:%d%d\n", "Attempt <time>\n")
        :gsub("Attempt %d%d%d%d%-%d%d%-%d%d %d%d:%d%d\r\n", "Attempt <time>\r\n"))
end

-- The text inserted into `old` to give `new`, or nil if anything else changed.
local function inserted(old, new, at)
    local head, tail = old:sub(1, at), old:sub(at + 1)
    if new:sub(1, #head) == head and new:sub(#new - #tail + 1) == tail then
        return timeless(new:sub(#head + 1, #new - #tail))
    end
end

local function block(body, level)
    return (level or "###") .. " Attempt <time>\n\n```kotlin\n" .. body .. "\n```\n"
end

-- Save on the temp copy of 242.
local code = "class Solution {\n    fun isAnagram(s: String, t: String): Boolean {  \n        return true\n    }\n}"
local before = read(anagram)
local existing = leetcode.attempt_blocks(before)
check("existing attempt is found", #existing > 0, true)
check("first save", leetcode.save(anagram, code, "kotlin"), "added")
local after = read(anagram)
check("appended after the existing attempt, rest identical",
    inserted(before, after, #before), "\n" .. block(code))
check("identical code saved again", leetcode.save(anagram, code, "kotlin"), "added")
check("second attempt appended, rest identical", inserted(after, read(anagram), #after), "\n" .. block(code))
check("different code", leetcode.save(anagram, "val x = 1", ""), "added")
local added = vim.list_extend(vim.deepcopy(existing), { leetcode.normalize(code), leetcode.normalize(code), "val x = 1" })
check("all kept, in order", vim.tbl_map(leetcode.normalize, leetcode.attempt_blocks(read(anagram))),
    vim.tbl_map(leetcode.normalize, added))

-- 1004: a save lands under its Attempts section.
local empty = read(ones)
local had = #leetcode.attempt_blocks(empty)
check("1004: save", leetcode.save(ones, "val k = 2", "kotlin"), "added")
check("1004: block under Attempts, rest identical",
    inserted(empty, read(ones), #empty), "\n" .. block("val k = 2"))
if had == 0 then
    check("1004: directly under the heading",
        timeless(read(ones)):find("\n## Attempts\n\n" .. block("val k = 2"), 1, true) ~= nil, true)
end

-- The real note with a section after Attempts: only the block is inserted.
local followed = dir .. "/followed.txt" -- not *.md: the URL must stay unique
local tail = "## Notes\n\n```\nnot an attempt\n```\n"
write(followed, before .. "\n" .. tail)
check("followed: save", leetcode.save(followed, "not an attempt", "kotlin"), "added")
check("followed: inserted after the attempt, rest identical",
    inserted(before .. "\n" .. tail, read(followed), #before + 1), block("not an attempt") .. "\n")

-- Insert `new` into `body`; `at` is the text the insertion goes before ("" for the end).
local function case(name, body, at, expected)
    local path = note("case.md", "u", body)
    local original = read(path)
    check(name .. ": save", leetcode.save(path, "new", "kotlin"), "added")
    local offset = at == "" and #original or original:find(at, 1, true) - 1
    check(name .. ": insert", inserted(original, read(path), offset), expected)
    os.remove(path)
end

local new = block("new")
case("level 1", "# Attempts\n\n```\n# not a heading\n```\n\n# Next\n", "# Next",
    block("new", "##") .. "\n")
case("level 3", "### Attempts\n\n#### Old\n\n## Top\n", "## Top", block("new", "####") .. "\n")
case("no blank before next heading", "## Attempts\n## Notes\nkeep\n", "## Notes", "\n" .. new .. "\n")
case("two blanks before next heading", "## Attempts\n\n\n## Notes\n", "\n## Notes", new)
case("empty section, blank line at end", "## Attempts\n\n", "", new)
case("no newline at end", "## Attempts", "", "\n\n" .. new)
case("no Attempts heading", "# Title\n\n## Solution\n\nmine\n\n## Remarks\n", "",
    "\n## Attempts\n\n" .. new)
case("no Attempts, no newline at end", "Problem text", "", "\n\n## Attempts\n\n" .. new)
case("no Attempts, blank line at end", "Problem text\n\n", "", "## Attempts\n\n" .. new)
case("Attempts only inside a fence", "```\n## Attempts\n```\n", "", "\n## Attempts\n\n" .. new)

local crlf = note("c.md", "u", "## Attempts\n\n## Notes\n")
write(crlf, (read(crlf):gsub("\n", "\r\n")))
before = read(crlf)
leetcode.save(crlf, "a\nb", "kotlin")
check("CRLF note stays CRLF", (read(crlf):gsub("\r\n", "")):find("[\r\n]"), nil)
check("CRLF insert", inserted(before, read(crlf), before:find("## Notes", 1, true) - 1),
    (block("a\nb") .. "\n"):gsub("\n", "\r\n"))

local broken = note("b.md", "u", "## Attempts\n```\nopen\n")
before = read(broken)
check("unclosed fence raises", pcall(leetcode.save, broken, "x", "kotlin"), false)
check("unclosed fence untouched", read(broken), before)

-- The buffer entry point used by :LeetSave.
leetcode.setup({ notes_dir = dir })
local bufname = "/c/" .. real_names[1][1]
check("buffer: added", { leetcode.save_buffer(bufname, { "val y = 2" }, "kotlin") }, { "added", "242. Valid Anagram.md" })
check("buffer: identical code", (leetcode.save_buffer(bufname, { "val y = 2" }, "kotlin")), "added")
check("buffer: two identical attempts",
    #vim.tbl_filter(function(b) return b == "val y = 2" end, leetcode.attempt_blocks(read(anagram))), 2)
check("buffer: 1004",
    { leetcode.save_buffer("/c/leetcode_problems-max-consecutive-ones-iii_2026-12-14T02-47-44-550Z.kt", { "val o = 1" },
        "kotlin") }, { "added", "1004. Max Consecutive Ones III.md" })
check("buffer: empty", (leetcode.save_buffer(bufname, { "" }, "kotlin")), "empty")
check("buffer: no note",
    (leetcode.save_buffer("/c/leetcode_problems-3sum_2026-12-14T02-47-44-550Z.kt", { "x" }, "kotlin")),
    "no_note")

-- A machine without the vault.
local missing = dir .. "/no-vault"
check("setup: missing folder does not raise", pcall(leetcode.setup, { notes_dir = missing }), true)
check("missing folder", { leetcode.save_buffer(bufname, { "x" }, "kotlin") }, { "no_notes_dir", missing })
check("missing folder is checked first", (leetcode.save_buffer("/tmp/other", { "" }, "")), "no_notes_dir")
check("missing folder is not created", vim.uv.fs_stat(missing), nil)
leetcode.setup({ notes_dir = anagram })
check("a file is not a notes folder", (leetcode.save_buffer(bufname, { "x" }, "kotlin")), "no_notes_dir")
leetcode.setup({ notes_dir = "~/leetsave-no-such-vault" })
check("reported path is expanded", select(2, leetcode.save_buffer(bufname, { "x" }, "kotlin")),
    vim.uv.os_homedir() .. "/leetsave-no-such-vault")
leetcode.setup({ notes_dir = missing })
vim.fn.mkdir(missing, "p")
check("folder that appears later is used", (leetcode.save_buffer(bufname, { "x" }, "kotlin")), "no_note")

vim.fn.delete(dir, "rf")
print(failures == 0 and "all passed" or failures .. " failed")
os.exit(failures == 0 and 0 or 1)
