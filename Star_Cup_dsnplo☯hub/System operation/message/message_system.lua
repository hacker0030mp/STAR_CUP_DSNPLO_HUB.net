--[[
    STAR CUP DSNPLO HUB ☯ - Central Message Bus (System operation/message/message_system.lua)
]]

local MessageSystem = {
    Listeners = {}
}

function MessageSystem.OnMessage(cb)
    if type(cb) == "function" then
        table.insert(MessageSystem.Listeners, cb)
    end
end

function MessageSystem.Emit(channel, payload)
    for _, cb in ipairs(MessageSystem.Listeners) do
        pcall(cb, channel, payload)
    end
end

return MessageSystem
