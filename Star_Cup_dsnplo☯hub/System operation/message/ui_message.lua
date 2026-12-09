--[[
    STAR CUP DSNPLO HUB ☯ - Toast Notification UI (System operation/message/ui_message.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub
local Services = Hub.Services

local UIMessage = {
    Gui = nil,
    Container = nil
}

local TYPE_COLORS = {
    info = Color3.fromRGB(70, 150, 255),
    success = Color3.fromRGB(65, 205, 130),
    warn = Color3.fromRGB(255, 185, 65),
    error = Color3.fromRGB(240, 80, 90)
}

function UIMessage.EnsureGui()
    if UIMessage.Gui and UIMessage.Gui.Parent then
        return UIMessage.Container
    end

    local parent = Hub.Potex and Hub.Potex.GetHui()
    if not parent then return nil end

    local old = parent:FindFirstChild("StarCup_Notifications")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name = "StarCup_Notifications"
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.Parent = parent

    local holder = Instance.new("Frame")
    holder.Name = "Holder"
    holder.AnchorPoint = Vector2.new(1, 1)
    holder.Position = UDim2.new(1, -16, 1, -16)
    holder.Size = UDim2.new(0, 290, 0.5, 0)
    holder.BackgroundTransparency = 1
    holder.Parent = sg

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    layout.Padding = UDim.new(0, 8)
    layout.Parent = holder

    UIMessage.Gui = sg
    UIMessage.Container = holder
    return holder
end

function UIMessage.Show(title, body, msgType, duration)
    local holder = UIMessage.EnsureGui()
    if not holder then return end

    local accent = TYPE_COLORS[msgType or "info"] or TYPE_COLORS.info
    local dur = duration or 3.2

    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 62)
    card.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
    card.BackgroundTransparency = 0.08
    card.BorderSizePixel = 0
    card.Parent = holder

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = accent
    stroke.Thickness = 1.2
    stroke.Parent = card

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 4, 1, -12)
    bar.Position = UDim2.new(0, 6, 0, 6)
    bar.BackgroundColor3 = accent
    bar.BorderSizePixel = 0
    bar.Parent = card
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 3)
    barCorner.Parent = bar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.BackgroundTransparency = 1
    titleLbl.Position = UDim2.new(0, 18, 0, 7)
    titleLbl.Size = UDim2.new(1, -24, 0, 20)
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 13
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextColor3 = Color3.fromRGB(245, 245, 250)
    titleLbl.Text = tostring(title or "STAR CUP HUB ☯")
    titleLbl.Parent = card

    local bodyLbl = Instance.new("TextLabel")
    bodyLbl.BackgroundTransparency = 1
    bodyLbl.Position = UDim2.new(0, 18, 0, 27)
    bodyLbl.Size = UDim2.new(1, -24, 0, 28)
    bodyLbl.Font = Enum.Font.Gotham
    bodyLbl.TextSize = 12
    bodyLbl.TextWrapped = true
    bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
    bodyLbl.TextYAlignment = Enum.TextYAlignment.Top
    bodyLbl.TextColor3 = Color3.fromRGB(195, 200, 215)
    bodyLbl.Text = tostring(body or "")
    bodyLbl.Parent = card

    task.delay(dur, function()
        if card and card.Parent then
            local tw = Services.TweenService:Create(card, TweenInfo.new(0.25), { BackgroundTransparency = 1 })
            tw:Play()
            tw.Completed:Wait()
            if card then card:Destroy() end
        end
    end)
end

function UIMessage.Destroy()
    if UIMessage.Gui then
        UIMessage.Gui:Destroy()
        UIMessage.Gui = nil
        UIMessage.Container = nil
    end
end

return UIMessage
