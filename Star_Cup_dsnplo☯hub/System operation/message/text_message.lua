--[[
    STAR CUP DSNPLO HUB ☯ - Text & Chat Formatter (System operation/message/text_message.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub
local Services = Hub.Services

local TextMessage = {
    Prefix = "[STAR CUP ☯]"
}

function TextMessage.Format(tag, msg)
    return string.format("%s [%s] %s", TextMessage.Prefix, tostring(tag or "INFO"), tostring(msg or ""))
end

function TextMessage.Print(tag, msg)
    print(TextMessage.Format(tag, msg))
end

function TextMessage.Warn(tag, msg)
    warn(TextMessage.Format(tag, msg))
end

function TextMessage.SystemChat(msg, color)
    pcall(function()
        Services.StarterGui:SetCore("ChatMakeSystemMessage", {
            Text = TextMessage.Prefix .. " " .. tostring(msg),
            Color = color or Color3.fromRGB(130, 200, 255),
            Font = Enum.Font.GothamBold,
            TextSize = 16
        })
    end)
end

return TextMessage
