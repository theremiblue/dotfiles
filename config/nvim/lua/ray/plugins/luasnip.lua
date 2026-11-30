local luasnip = require("luasnip")
local luasnip_util_types = require("luasnip.util.types")
local luasnip_loaders_from_lua = require("luasnip.loaders.from_lua")

local snippets_directory_path = vim.fn.stdpath("config") .. "/lua/ray/snippets"

luasnip.config.set_config({
    history = true,
    updateevents = "TextChanged,TextChangedI",
    ext_opts = {
        [luasnip_util_types.insertNode] = {
            active = {
                hl_group = "LuaSnipActiveTabstop",
            },
        },
        [luasnip_util_types.choiceNode] = {
            active = {
                hl_group = "LuaSnipChoiceTabstop",
            },
        },
    },
    region_check_events = "CursorMoved,CursorMovedI",
    delete_check_events = "TextChanged,InsertLeave",
})

vim.api.nvim_set_hl(0, "LuaSnipActiveTabstop", {
    bg = "#3b4261",
    fg = "#ffffff",
    bold = true,
    underline = true,
})
vim.api.nvim_set_hl(0, "LuaSnipChoiceTabstop", {
    bg = "#4a2d4a",
    fg = "#d4a5d4",
    italic = true,
    bold = true,
})

luasnip_loaders_from_lua.load({ paths = snippets_directory_path })

vim.keymap.set("n", "<leader>ds", function()
    local available_snippets = luasnip.available()
    local current_filetype = vim.bo.filetype
    local lines = { "Available snippets for " .. current_filetype .. ":" }
    for trigger, _ in pairs(available_snippets[current_filetype] or {}) do
        table.insert(lines, "  " .. trigger)
    end
    vim.notify(table.concat(lines, "\n"))
end, { desc = "Debug: Show available snippets" })

vim.keymap.set("n", "<leader>rs", function()
    luasnip_loaders_from_lua.load({ paths = snippets_directory_path })
    vim.notify("Snippets reloaded")
end, { desc = "Reload snippets" })

local modes = { "i", "s" }

vim.keymap.set(modes, "<C-l>", function()
    if luasnip.choice_active() then
        luasnip.change_choice(1)
    end
end)

for _, key in ipairs({ "<Esc>", "<C-c>" }) do
    vim.keymap.set(modes, key, function()
        if luasnip.in_snippet() then
            luasnip.unlink_current()
        end
        return key
    end, { expr = true, silent = true })
end
