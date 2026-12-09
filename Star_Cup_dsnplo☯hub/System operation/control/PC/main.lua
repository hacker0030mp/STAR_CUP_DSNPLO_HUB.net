--[[
    STAR CUP DSNPLO HUB ☯ - PC Control Entry (System operation/control/PC/main.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub

local PCControl = {}
PCControl.Input = Hub.LoadModule("System operation/control/PC/pc.lua")
PCControl.Com = Hub.LoadModule("System operation/control/PC/pc.com.lua")
PCControl.Script = Hub.LoadModule("System operation/control/PC/script.lua")

return PCControl
