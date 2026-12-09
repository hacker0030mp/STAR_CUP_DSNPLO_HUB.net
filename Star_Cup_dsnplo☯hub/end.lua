--[[
    STAR CUP DSNPLO HUB ☯ - Clean Shutdown & Unload (end.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub

local EndModule = {}

function EndModule.Shutdown()
    if not Hub then return end
    Hub.Active = false

    if Hub.BackyardAd then
        Hub.BackyardAd.Running = false
    end

    if Hub.Functions and Hub.Functions.Script then
        local F = Hub.Functions.Script
        pcall(function() F.SetFly(false) end)
        pcall(function() F.SetNoclip(false) end)
        pcall(function() F.SetESP(false) end)
        pcall(function() F.SetFullBright(false) end)
        pcall(function() F.SetWalkSpeed(16, false) end)
        pcall(function() F.SetJumpPower(50, false) end)
    end

    if Hub.Song then pcall(Hub.Song.Stop) end
    if Hub.Control and Hub.Control.UI then pcall(Hub.Control.UI.Destroy) end
    if Hub.Control and Hub.Control.Mobile and Hub.Control.Mobile.Touch then
        pcall(Hub.Control.Mobile.Touch.Destroy)
    end
    if Hub.Message and Hub.Message.UI then pcall(Hub.Message.UI.Destroy) end

    if type(Hub.Connections) == "table" then
        for _, conn in ipairs(Hub.Connections) do
            pcall(function()
                if conn and conn.Connected then
                    conn:Disconnect()
                end
            end)
        end
        Hub.Connections = {}
    end

    env.StarCupHub = nil
end

if Hub then
    Hub.End = EndModule
end

return EndModule
