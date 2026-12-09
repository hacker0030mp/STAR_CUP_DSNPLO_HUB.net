--[[
    STAR CUP DSNPLO HUB ☯ - Control Subsystem Entry (System operation/control/main.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub
local Services = Hub.Services

local Control = {}
Hub.Control = Control

Control.UI = Hub.LoadModule("System operation/control/script.lua")
Control.PC = Hub.LoadModule("System operation/control/PC/main.lua")
Control.Mobile = Hub.LoadModule("System operation/control/Mobile/main.lua")

local isMobile = Services.UserInputService.TouchEnabled and not Services.UserInputService.KeyboardEnabled
Control.Platform = isMobile and "Mobile" or "PC"

if Control.UI then
    Control.UI.Build(isMobile)
end

if isMobile and Control.Mobile and Control.Mobile.Touch then
    Control.Mobile.Touch.CreateToggleButton(function()
        if Control.UI then Control.UI.Toggle() end
    end)
elseif Control.PC and Control.PC.Input then
    Control.PC.Input.BindKeys(function()
        if Control.UI then Control.UI.Toggle() end
    end)
    -- Also show floating toggle on touch-capable laptops or Delta if desired
    if Services.UserInputService.TouchEnabled and Control.Mobile and Control.Mobile.Touch then
        Control.Mobile.Touch.CreateToggleButton(function()
            if Control.UI then Control.UI.Toggle() end
        end)
    end
end

return Control
