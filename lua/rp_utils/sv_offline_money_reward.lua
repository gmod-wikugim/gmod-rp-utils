
function rp_utils.CreateTable()
    rp_utils.QueryFormat([[
        CREATE TABLE IF NOT EXISTS rp_utils_offline_money_rewards (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            sPlayerID VARCHAR(255) NOT NULL,
            amount INTEGER NOT NULL,
            message TEXT,
            timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
        );
    ]], {}, nil, nil)


end

---@class rp_utils.offline_money_reward
---@field id number
---@field sPlayerID string
---@field amount number
---@field message string
---@field timestamp string

--- Saves an offline money reward for a player.
--- @param sPlayerID string The player to save the reward for.
--- @param amount number The amount of money to reward.
--- @param message string|nil An optional message associated with the reward.
function rp_utils.SaveOfflineMoneyReward(sPlayerID, amount, message)
    assert(type(sPlayerID) == "string", "sPlayerID must be a string")
    assert(type(amount) == "number", "amount must be a number")
    assert(amount > 0, "amount must be greater than 0")
    assert(message == nil or type(message) == "string", "message must be a string or nil")

    rp_utils.QueryFormat([[
        INSERT INTO rp_utils_offline_money_rewards (sPlayerID, amount, message)
        VALUES (%s, %d, %s);
    ]], {sPlayerID, amount, message or sql.SQLStr("")}, function (result)
        print("[rp_utils] Saved offline money reward for " .. sPlayerID)
    end, function (errorMsg)
        print("[rp_utils] Failed to save offline money reward for " .. sPlayerID .. ": " .. errorMsg)
    end)
end


-- Get offline money rewards for a player.
---@param sPlayerID string The player to get rewards for.
---@param onSuccess? fun(rewards: rp_utils.offline_money_reward[]) Callback function to handle the retrieved rewards.
function rp_utils.GetOfflineMoneyRewards(sPlayerID, onSuccess)
    assert(type(sPlayerID) == "string", "sPlayerID must be a string")
    assert(onSuccess == nil or type(onSuccess) == "function", "onSuccess must be a function or nil")

    rp_utils.QueryFormat([[
        SELECT * FROM rp_utils_offline_money_rewards
        WHERE sPlayerID = %s;
    ]], {sPlayerID}, function (result)
        if onSuccess then onSuccess(result or {}) end
    end, function (errorMsg)
        print("[rp_utils] Failed to get offline money rewards for " .. sPlayerID .. ": " .. errorMsg)
        if onSuccess then onSuccess({}) end
    end)
end

-- Remove offline money rewards ids
---@param rewardIDs number[] List of reward IDs to remove.
---@param onSuccess? fun() Callback function to be called on success.
---@param onFailure? fun(errorMsg: string) Callback function to be called on failure.
function rp_utils.RemoveOfflineMoneyRewards(rewardIDs, onSuccess, onFailure)
    assert(type(rewardIDs) == "table", "rewardIDs must be a table")
    assert(onSuccess == nil or type(onSuccess) == "function", "onSuccess must be a function or nil")
    assert(onFailure == nil or type(onFailure) == "function", "onFailure must be a function or nil")

    if #rewardIDs == 0 then
        if onSuccess then onSuccess() end
        return
    end

    rp_utils.QueryFormat([[
        DELETE FROM rp_utils_offline_money_rewards
        WHERE id IN (%s);
    ]], {table.concat(rewardIDs, ",")}, function (result)
        if onSuccess then onSuccess() end
    end, function (errorMsg)
        if onFailure then onFailure(errorMsg) end
    end)
end

hook.Add("InitPostEntity", "rp_utils_CreateOfflineMoneyRewardsTable", function()
    pcall(rp_utils.CreateTable, ErrorNoHaltWithStack)
end)
if gmod.GetGamemode() != nil then rp_utils.CreateTable() end -- Live-reload support


-- Server-console command to save an offline money reward for testing.
concommand.Add("rp_utils_save_offline_money_reward", function(ply, cmd, args)
    if IsValid(ply) then
        ply:ChatPrint("This command can only be run from the server console.")
        return
    end

    local sPlayerID = args[1]
    local amount = tonumber(args[2])
    local message = args[3] or ""
    if not sPlayerID or not amount then
        print("Usage: rp_utils_save_offline_money_reward <sPlayerID> <amount> [message]")
        return
    end

    rp_utils.SaveOfflineMoneyReward(sPlayerID, amount, message)
end)

-- Server-console command to remove offline money rewards for testing.
concommand.Add("rp_utils_remove_offline_money_rewards", function(ply, cmd, args)
    if IsValid(ply) then
        ply:ChatPrint("This command can only be run from the server console.")
        return
    end

    local rewardIDs = {}
    for i = 1, #args do
        local id = tonumber(args[i])
        if id then
            table.insert(rewardIDs, id)
        end
    end

    if #rewardIDs == 0 then
        print("Usage: rp_utils_remove_offline_money_rewards <rewardID1> <rewardID2> ...")
        return
    end

    rp_utils.RemoveOfflineMoneyRewards(rewardIDs, function()
        print("Successfully removed offline money rewards.")
    end, function(errorMsg)
        print("Failed to remove offline money rewards: " .. errorMsg)
    end)
end)