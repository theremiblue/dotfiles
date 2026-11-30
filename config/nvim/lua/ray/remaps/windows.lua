local STEP = 4

local function resize(vertical, delta)
    local win = vim.api.nvim_get_current_win()
    local pos = vim.api.nvim_win_get_position(win)

    if vertical then
        local at_bottom = pos[1] + vim.api.nvim_win_get_height(win) == vim.o.lines - vim.o.cmdheight - 1
        local sign = (at_bottom and -delta or delta) > 0 and "+" or "-"
        vim.cmd("horizontal resize " .. sign .. STEP)
        return
    end

    local at_right = pos[2] + vim.api.nvim_win_get_width(win) == vim.o.columns
    local sign = (at_right and -delta or delta) > 0 and "+" or "-"
    vim.cmd("vertical resize " .. sign .. STEP)
end

vim.keymap.set("n", "<M-h>", function() resize(false, -1) end, { desc = "Resize left" })
vim.keymap.set("n", "<M-j>", function() resize(true, 1) end, { desc = "Resize down" })
vim.keymap.set("n", "<M-k>", function() resize(true, -1) end, { desc = "Resize up" })
vim.keymap.set("n", "<M-l>", function() resize(false, 1) end, { desc = "Resize right" })
