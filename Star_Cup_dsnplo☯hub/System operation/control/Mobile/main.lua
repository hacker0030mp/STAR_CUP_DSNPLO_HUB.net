--[[
    STAR CUP DSNPLO HUB ☯ - Mobile Control Entry (System operation/control/Mobile/main.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub

local MobileControl = {}
MobileControl.Touch = Hub.LoadModule("System operation/control/Mobile/mobile.lua")
MobileControl.Com = Hub.LoadModule("System operation/control/Mobile/mobile.com.lua")
MobileControl.Script = Hub.LoadModule("System operation/control/Mobile/script.lua")

return MobileControl
