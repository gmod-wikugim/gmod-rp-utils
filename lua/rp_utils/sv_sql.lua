
-- Executes a formatted SQL query with proper escaping for string parameters.
---@param query string
---@param args? number[]|string[]
---@param onSuccess? fun(result: table)
---@param onFailure? fun(errorMsg: string)
---@return table|nil
function rp_utils.QueryFormat(query, args, onSuccess, onFailure)

    if type(args) == "table" then
        for i = 1, #args do
            if type(args[i]) == "string" then
                args[i] = sql.SQLStr(args[i])
            else
                args[i] = tostring(args[i])
            end
        end
    end

    query = string.format(query, unpack(args or {}))

    local result = sql.Query(query)
    if result == false then
        ErrorNoHalt("[rp_utils] SQL Query Error: " .. sql.LastError() .. "\n")
        MsgN("[rp_utils] Failed Query: " .. query .. "\n")
        if onFailure then
            onFailure(sql.LastError())
        end
        return
    end

    if onSuccess then
        onSuccess(result)
    end
end