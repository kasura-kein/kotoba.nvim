local M = {}

--- @class KotobaConfig
local defaults = {
    --- @type DictConfig
    dictd = {
        tinysegments = true,
        default_dict = nil,
        preview = {
            border = 'rounded',
            focus_id = 'dict_lookup',
            max_width = 80,
            max_height = 25,
            focus = true,
        },
        keymaps = {
            search = nil,
            close = '<leader>q',
        },
    },
    --- @type ImeConfig
    ime = {
        auto_switch = false,
        keep_insert_state = true,
    },
}

-- initialize default config
M.config = vim.deepcopy(defaults)

--- @param opts KotobaConfig
function M.setup(opts)
    M.config = vim.tbl_deep_extend('force', {}, defaults, opts or {})
    require('kotoba.dictd').setup(M.config.dictd)
    if M.config.ime.auto_switch then
        require('kotoba.ime').setup(M.config.ime)
    end
end

vim.keymap.set("n", "gd", function()
    local line = vim.api.nvim_get_current_line()
    -- Extract #anchor-name from [text](#anchor-name)
    local anchor = line:match("%(#([^%)]+)%)")
    if anchor then
        -- Convert hyphens to flexible whitespace/punctuation pattern and jump
        local pattern = "^#\\+\\s*" .. anchor:gsub("%-", "[%%s%%p]+")
        vim.fn.search(pattern, "w")
    else
        -- Fall back to normal gf if it's a file link
        vim.cmd("normal! gf")
    end
end, { buffer = true, desc = "Follow Markdown heading or file link" })

return M
