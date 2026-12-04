local M = {}

--- @param fargs string[]
--- @return table { args = {}, kwargs = {} }
function M.parse_args(fargs)
    local parsed = { args = {}, kwargs = {}, }

    for _, arg in ipairs(fargs) do
        -- match 'key=value' (splits on the first '=' only)
        local key, value = arg:match('^([^=]+)=(.*)$')
        if key and value then
            parsed.kwargs[key] = value ~= '' and value or false
        else
            table.insert(parsed.args, arg)
        end
    end

    return parsed
end

return M
