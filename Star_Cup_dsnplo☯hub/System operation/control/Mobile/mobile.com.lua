--[[
    STAR CUP DSNPLO HUB ☯ - Mobile Command Bridge (System operation/control/Mobile/mobile.com.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub

local MobileCom = {}

function MobileCom.Execute(cmd, ...)
    local F = Hub.Functions and Hub.Functions.Script
    if not F then return end
    if type(F[cmd]) == "function" then
        return F[cmd](...)
    end
end

return MobileCom
