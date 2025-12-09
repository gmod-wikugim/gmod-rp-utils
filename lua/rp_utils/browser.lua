local function includeCl(path) AddCSLuaFile(path) if CLIENT then include(path) end end
local function includeSv(path) if SERVER then include(path) end end
local function includeSh(path) AddCSLuaFile(path) include(path) end

includeSv("rp_utils/sv_offline_money_reward.lua")