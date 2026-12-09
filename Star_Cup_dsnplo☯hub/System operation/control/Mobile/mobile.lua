--[[
    STAR CUP DSNPLO HUB ☯ - Mobile Floating Toggle Button (System operation/control/Mobile/mobile.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub
local Services = Hub.Services

local Mobile = {
    ButtonGui = nil
}

function Mobile.CreateToggleButton(onToggleUI)
    local parent = Hub.Potex and Hub.Potex.GetHui()
    if not parent then return end

    local old = parent:FindFirstChild("StarCup_MobileToggle")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name = "StarCup_MobileToggle"
    sg.ResetOnSpawn = false
    sg.Parent = parent

    local btn = Instance.new("TextButton")
    btn.Name = "ToggleBtn"
    btn.Size = UDim2.new(0, 52, 0, 52)
    btn.Position = UDim2.new(0, 18, 0.35, 0)
    btn.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
    btn.Text = "☯"
    btn.TextSize = 24
    btn.Font = Enum.Font.GothamBold
    btn.TextColor3 = Color3.fromRGB(115, 190, 255)
    btn.AutoButtonColor = true
    btn.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(95, 175, 255)
    stroke.Thickness = 1.8
    stroke.Parent = btn

    -- Draggable support for touch & mouse
    local dragging, dragStart, startPos = false, nil, nil
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = btn.Position
        end
    end)
    local moveConn = Services.UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    local endConn = Services.UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    table.insert(Hub.Connections, moveConn)
    table.insert(Hub.Connections, endConn)

    btn.MouseButton1Click:Connect(function()
        if Hub.Sound then Hub.Sound.PlayClick() end
        if onToggleUI then onToggleUI() end
    end)

    Mobile.ButtonGui = sg
end

function Mobile.Destroy()
    if Mobile.ButtonGui then
        Mobile.ButtonGui:Destroy()
        Mobile.ButtonGui = nil
    end
end

return Mobile
