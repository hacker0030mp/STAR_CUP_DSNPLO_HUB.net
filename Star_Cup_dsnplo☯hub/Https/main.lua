--[[
    STAR CUP DSNPLO HUB ☯ - Https Subsystem Entry (Https/main.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub

local Https = {}
Https.Client = Hub.LoadModule("Https/https.lua")
Https.Config = Hub.LoadModule("Https/main_https.lua")
Https.Script = Hub.LoadModule("Https/script_https.lua")

function Https.FetchModule(relativePath)
    if Https.Script then
        return Https.Script.Fetch(relativePath)
    end
    return false, "ScriptHttps unavailable"
end

Hub.Https = Https
return Https
