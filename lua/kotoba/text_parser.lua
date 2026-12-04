local M = {}

--- @param tinysegmenter boolean
--- @return string[]
function M.get_text_region(tinysegmenter)
    local lines = vim.fn.getregion(vim.fn.getpos("'<"), vim.fn.getpos("'>"))

    if tinysegmenter then
        local ok, segmenter = pcall(require, 'tinysegmenter')
        if ok then
            local text = table.concat(lines, "\n")
            return segmenter.segment(text)
        end
    end

    return lines
end

--- @param tinysegmenter boolean
--- @return string
function M.get_word_under_cursor(tinysegmenter)
    if tinysegmenter then
        local ok, segmenter = pcall(require, 'tinysegmenter')
        if ok then
            local line = vim.api.nvim_get_current_line()
            local tokens = segmenter.segment(line)

            local byte_pos = 1
            local col = vim.fn.col('.') -- 1-indexed byte offset
            for _, token in ipairs(tokens) do
                local token_end = byte_pos + #token - 1
                if col >= byte_pos and col <= token_end then
                    return token
                end
                byte_pos = token_end + 1
            end
        end
    end

    return vim.fn.expand('<cword>')
end

return M
