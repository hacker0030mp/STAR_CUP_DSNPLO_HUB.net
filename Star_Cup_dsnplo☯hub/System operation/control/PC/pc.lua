--[[
    STAR CUP DSNPLO HUB ☯ - PC Input Handler (System operation/control/PC/pc.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub
local Services = Hub.Services

local PC = {
    ToggleKey = Enum.KeyCode.RightShift
}

function PC.BindKeys(onToggleUI)
    local conn = Services.UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == PC.ToggleKey then
            if onToggleUI then onToggleUI() end
        end
    end)
    table.insert(Hub.Connections, conn)
end

return PC
