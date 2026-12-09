--[[
    STAR CUP DSNPLO HUB ☯ - Message Subsystem Entry (System operation/message/main.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub

local Message = {}
Message.Text = Hub.LoadModule("System operation/message/text_message.lua")
Message.UI = Hub.LoadModule("System operation/message/ui_message.lua")
Message.Bus = Hub.LoadModule("System operation/message/message_system.lua")

function Message.Notify(title, body, msgType, duration)
    if Message.UI then
        Message.UI.Show(title, body, msgType, duration)
    end
    if Message.Text then
        Message.Text.Print(string.upper(msgType or "INFO"), tostring(title) .. ": " .. tostring(body))
    end
    if Message.Bus then
        Message.Bus.Emit("notify", { title = title, body = body, type = msgType })
    end
    if Hub.Sound and Hub.Sound.PlayNotify then
        Hub.Sound.PlayNotify()
    end
end

Hub.Message = Message
return Message
