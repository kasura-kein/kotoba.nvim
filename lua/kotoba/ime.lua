local M = {}

--- @class ImeConfig
local defaults = {
    auto_switch = true,
    keep_insert_state = true,
}

-- initialize default config
M.config = vim.deepcopy(defaults)


--- @enum FcitxStates
local FcitxStates = {
    CLOSE = '0',
    INACTIVE = '1',
    ACTIVE = '2',
}

--- @type FcitxStates
local current_state = FcitxStates.CLOSE


--- Switch ime on/off
local function switch()
    vim.system({ 'fcitx5-remote', '-t' }, { text = true }, function(obj)
        vim.schedule(function()
            if obj.code ~= 0 then
                local err = (obj.stderr and obj.stderr ~= '') and obj.stderr or 'dictd lookup failed'
                vim.notify('error: ' .. vim.trim(err), vim.log.levels.INFO)
                return
            end
        end)
    end)
end


--- @param opts ImeConfig
function M.setup(opts)
    M.config = vim.tbl_deep_extend('force', {}, defaults, opts or {})
    local startup_autogroup = vim.api.nvim_create_augroup("StartupCommands", { clear = true })

    vim.api.nvim_create_autocmd('VimEnter', {
        group = startup_autogroup,
        callback = function()
            vim.system({ 'fcitx5-remote' }, { text = true }, function(obj)
                vim.schedule(function()
                    if obj.code ~= 0 then
                        local err = (obj.stderr and obj.stderr ~= '') and obj.stderr or 'dictd lookup failed'
                        vim.notify('error: ' .. vim.trim(err), vim.log.levels.INFO)
                        return
                    end

                    current_state = obj.stdout and vim.trim(obj.stdout) or current_state
                end)
            end)
        end,
    })

    -- set ime off:normal <-> on:insert
    if M.config.auto_switch then
        vim.api.nvim_create_autocmd({ 'InsertEnter', 'InsertLeave' }, {
            pattern = '*',
            group = startup_autogroup,
            callback = function()
                vim.system({ 'fcitx5-remote' }, { text = true }, function(obj)
                    vim.schedule(function()
                        if obj.code ~= 0 then
                            local err = (obj.stderr and obj.stderr ~= '') and obj.stderr or 'dictd lookup failed'
                            vim.notify('error: ' .. vim.trim(err), vim.log.levels.INFO)
                            return
                        end

                        local ime_state = vim.trim(obj.stdout)

                        -- if 'keep_insert_state' is true and you turn off ime during insert mode
                        -- the state will stay off next time you switch to insert mode
                        if current_state ~= ime_state then
                            switch()
                        elseif ! M.config.keep_insert_state then
                            -- on insert, ime will be turn on allways
                            if ime_state == FcitxStates.ACTIVE then
                                ime_state = FcitxStates.INACTIVE
                            elseif ime_state == FcitxStates.INACTIVE then
                                ime_state = FcitxStates.ACTIVE
                            end
                        end

                        current_state = ime_state
                    end)
                end)
            end,
        })
    end
end

return M
