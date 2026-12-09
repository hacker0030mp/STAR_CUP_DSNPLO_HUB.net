--[[
    STAR CUP DSNPLO HUB ☯ - PC Command Bridge (System operation/control/PC/pc.com.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub

local PCCom = {}

function PCCom.Execute(cmd, ...)
    local F = Hub.Functions and Hub.Functions.Script
    if not F then return end
    if type(F[cmd]) == "function" then
        return F[cmd](...)
    end
end

return PCCom
