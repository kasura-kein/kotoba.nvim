local M = {}

--- @class DictConfig
local defaults = {
    tinysegments = true,
    default_dict = nil,
    hightlight = true,
    preview = {
        border = 'rounded',
        focus_id = 'KBLookup',
        max_width = 80,
        max_height = 25,
        focus = true,
    },
    keymaps = {
        search = nil,
        close = '<leader>q',
    },
}

-- initialize default config
M.config = vim.deepcopy(defaults)

--- @param opts DictConfig
function M.setup(opts)
    M.config = vim.tbl_deep_extend('force', {}, defaults, opts or {})
    if M.config.keymaps.search then
        vim.keymap.set({ 'n', 'v' }, M.config.keymaps.search, ':KBDict<cr>', { desc = 'Dictionary lookup' })
    end
end

--- Create a *dict* command ie. { 'dict', '-d', 'Sanseido', '食べる' }
--- @param words string[]
--- @param dict string?
--- @return string[]
local function get_dictd_cmd(words, dict)
    local cmd = { 'dict' }

    -- set a specific dictionary
    if dict then
        local cmd_args = { '-d', dict }
        for i = 1, #cmd_args do
            cmd[#cmd + 1] = cmd_args[i]
        end
    end

    -- set search words
    for i = 1, #words do
        cmd[#cmd + 1] = words[i]
    end

    return cmd
end

--- @param search_cmd string[]
local function search(search_cmd)
    vim.system(search_cmd, { text = true }, function(obj)
        vim.schedule(function()
            -- dict exits with 20 (no match) or 21 (approx match) while still printing useful output
            if obj.code ~= 0 and obj.code ~= 20 and obj.code ~= 21 then
                local err = (obj.stderr and obj.stderr ~= '') and obj.stderr or 'dictd lookup failed'
                vim.notify(vim.trim(err), vim.log.levels.ERROR)
                return
            end

            local output = (obj.stdout and obj.stdout ~= '') and obj.stdout or
                (obj.stderr and obj.stderr ~= '') and obj.stderr or ''
            local lines = vim.split(vim.trim(output), '\n')

            -- open a floating window matching LSP hover/signature help
            local bufnr, winid = vim.lsp.util.open_floating_preview(lines, 'text', M.config.preview)

            -- focus preview window
            if M.config.preview.focus then
                if winid and vim.api.nvim_win_is_valid(winid) then
                    vim.api.nvim_set_current_win(winid)
                end
            end

            if M.config.keymaps.close then
                -- allow closing quickly with 'q' when focused inside the float
                vim.keymap.set('n', M.config.keymaps.close, '<cmd>close<cr>',
                    { buffer = bufnr, silent = true, desc = 'Close dict preview' })
            end
        end)
    end)
end

vim.api.nvim_create_user_command('KBDict', function(opts)
    local text_parser = require('kotoba.text_parser')
    local utils = require('kotoba.utils')

    local parsed = utils.parse_args(opts.fargs)

    local words = {}

    if opts.range > 0 then
        words = next(parsed.args) and parsed.args or text_parser.get_text_region(M.config.tinysegments)
    else
        words = next(parsed.args) and parsed.args or { text_parser.get_word_under_cursor(M.config.tinysegments) }
    end

    -- set default if kw not set
    local dict = parsed.kwargs.dict
    if dict == nil then
        dict = M.config.default_dict
    end

    if M.config.hightlight then
        vim.fn.setreg('/', table.concat(words, ''))
        vim.v.hlsearch = 1
    end
    local dict_cmd = get_dictd_cmd(words, dict and dict or nil) -- set dict as nill if kw is empty (dict=)
    search(dict_cmd)
end, {
    nargs = '*',
    range = true,
    desc = 'Look up word definition via dictd'
})

return M
