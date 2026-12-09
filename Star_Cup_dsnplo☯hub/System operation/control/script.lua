--[[
    STAR CUP DSNPLO HUB ☯ - Unified Adaptive GUI (System operation/control/script.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub
local Services = Hub.Services

local HubUI = {
    ScreenGui = nil,
    MainFrame = nil,
    Visible = true,
    Tabs = {},
    Pages = {}
}

local function makeCorner(inst, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = inst
    return c
end

function HubUI.Toggle()
    if not HubUI.MainFrame then return end
    HubUI.Visible = not HubUI.Visible
    HubUI.MainFrame.Visible = HubUI.Visible
end

function HubUI.Destroy()
    if HubUI.ScreenGui then
        HubUI.ScreenGui:Destroy()
        HubUI.ScreenGui = nil
        HubUI.MainFrame = nil
    end
end

local function createToggle(parent, labelText, defaultState, callback)
    local state = defaultState and true or false
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -10, 0, 38)
    row.BackgroundColor3 = Color3.fromRGB(30, 33, 45)
    row.BorderSizePixel = 0
    row.Parent = parent
    makeCorner(row, 7)

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.Size = UDim2.new(1, -76, 1, 0)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Color3.fromRGB(235, 238, 248)
    lbl.Text = labelText
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.AnchorPoint = Vector2.new(1, 0.5)
    btn.Position = UDim2.new(1, -10, 0.5, 0)
    btn.Size = UDim2.new(0, 50, 0, 24)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Parent = row
    makeCorner(btn, 6)

    local function refresh()
        btn.BackgroundColor3 = state and Color3.fromRGB(65, 195, 125) or Color3.fromRGB(70, 75, 92)
        btn.Text = state and "ON" or "OFF"
    end
    refresh()

    btn.MouseButton1Click:Connect(function()
        state = not state
        refresh()
        if Hub.Sound then Hub.Sound.PlayClick() end
        if callback then callback(state) end
    end)
    return row
end

local function createButton(parent, labelText, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 36)
    btn.BackgroundColor3 = Color3.fromRGB(45, 95, 185)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = labelText
    btn.Parent = parent
    makeCorner(btn, 7)

    btn.MouseButton1Click:Connect(function()
        if Hub.Sound then Hub.Sound.PlayClick() end
        if callback then callback() end
    end)
    return btn
end

local function createStepper(parent, labelText, minVal, maxVal, step, defaultVal, onChange)
    local val = defaultVal
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -10, 0, 40)
    row.BackgroundColor3 = Color3.fromRGB(30, 33, 45)
    row.BorderSizePixel = 0
    row.Parent = parent
    makeCorner(row, 7)

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.Size = UDim2.new(1, -130, 1, 0)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Color3.fromRGB(235, 238, 248)
    lbl.Text = string.format("%s: %d", labelText, val)
    lbl.Parent = row

    local minus = Instance.new("TextButton")
    minus.AnchorPoint = Vector2.new(1, 0.5)
    minus.Position = UDim2.new(1, -66, 0.5, 0)
    minus.Size = UDim2.new(0, 44, 0, 26)
    minus.BackgroundColor3 = Color3.fromRGB(60, 65, 82)
    minus.Font = Enum.Font.GothamBold
    minus.TextSize = 15
    minus.TextColor3 = Color3.new(1, 1, 1)
    minus.Text = "-"
    minus.Parent = row
    makeCorner(minus, 6)

    local plus = Instance.new("TextButton")
    plus.AnchorPoint = Vector2.new(1, 0.5)
    plus.Position = UDim2.new(1, -12, 0.5, 0)
    plus.Size = UDim2.new(0, 44, 0, 26)
    plus.BackgroundColor3 = Color3.fromRGB(65, 130, 225)
    plus.Font = Enum.Font.GothamBold
    plus.TextSize = 15
    plus.TextColor3 = Color3.new(1, 1, 1)
    plus.Text = "+"
    plus.Parent = row
    makeCorner(plus, 6)

    local function update(newV)
        val = math.clamp(newV, minVal, maxVal)
        lbl.Text = string.format("%s: %d", labelText, val)
        if onChange then onChange(val) end
    end

    minus.MouseButton1Click:Connect(function()
        if Hub.Sound then Hub.Sound.PlayClick() end
        update(val - step)
    end)
    plus.MouseButton1Click:Connect(function()
        if Hub.Sound then Hub.Sound.PlayClick() end
        update(val + step)
    end)
    return row
end

function HubUI.Build(isMobile)
    HubUI.Destroy()
    local parent = Hub.Potex and Hub.Potex.GetHui()
    if not parent then return end

    local sg = Instance.new("ScreenGui")
    sg.Name = "StarCup_MainUI"
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.Parent = parent

    local main = Instance.new("Frame")
    main.Name = "MainFrame"
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.Position = UDim2.new(0.5, 0, 0.5, 0)
    main.Size = isMobile and UDim2.new(0, 440, 0, 310) or UDim2.new(0, 520, 0, 360)
    main.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
    main.BorderSizePixel = 0
    main.Parent = sg
    makeCorner(main, 12)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(85, 155, 245)
    stroke.Thickness = 1.4
    stroke.Parent = main

    -- Top Bar
    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 42)
    topBar.BackgroundColor3 = Color3.fromRGB(24, 27, 38)
    topBar.BorderSizePixel = 0
    topBar.Parent = main
    makeCorner(topBar, 12)

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.new(0, 14, 0, 0)
    title.Size = UDim2.new(1, -100, 1, 0)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color3.fromRGB(245, 248, 255)
    local badge = Hub.Functions and Hub.Functions.Teg and Hub.Functions.Teg.GetBadgeText() or "STAR CUP ☯"
    title.Text = badge
    title.Parent = topBar

    local closeBtn = Instance.new("TextButton")
    closeBtn.AnchorPoint = Vector2.new(1, 0.5)
    closeBtn.Position = UDim2.new(1, -10, 0.5, 0)
    closeBtn.Size = UDim2.new(0, 28, 0, 26)
    closeBtn.BackgroundColor3 = Color3.fromRGB(210, 70, 80)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 13
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Text = "X"
    closeBtn.Parent = topBar
    makeCorner(closeBtn, 6)
    closeBtn.MouseButton1Click:Connect(function()
        HubUI.Toggle()
    end)

    -- Draggable TopBar
    local dragging, dragStart, startPos = false, nil, nil
    topBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end)
    table.insert(Hub.Connections, Services.UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    table.insert(Hub.Connections, Services.UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    -- Sidebar Tabs
    local sidebar = Instance.new("Frame")
    sidebar.Position = UDim2.new(0, 10, 0, 52)
    sidebar.Size = UDim2.new(0, 115, 1, -62)
    sidebar.BackgroundColor3 = Color3.fromRGB(24, 27, 38)
    sidebar.BorderSizePixel = 0
    sidebar.Parent = main
    makeCorner(sidebar, 8)

    local sideLayout = Instance.new("UIListLayout")
    sideLayout.Padding = UDim.new(0, 6)
    sideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    sideLayout.Parent = sidebar

    local sidePad = Instance.new("UIPadding")
    sidePad.PaddingTop = UDim.new(0, 8)
    sidePad.Parent = sidebar

    local contentArea = Instance.new("Frame")
    contentArea.Position = UDim2.new(0, 134, 0, 52)
    contentArea.Size = UDim2.new(1, -144, 1, -62)
    contentArea.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
    contentArea.BorderSizePixel = 0
    contentArea.Parent = main
    makeCorner(contentArea, 8)

    local function addTab(name)
        local page = Instance.new("ScrollingFrame")
        page.Name = name .. "_Page"
        page.Size = UDim2.new(1, -12, 1, -12)
        page.Position = UDim2.new(0, 6, 0, 6)
        page.BackgroundTransparency = 1
        page.ScrollBarThickness = 4
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.Visible = false
        page.Parent = contentArea

        local pLayout = Instance.new("UIListLayout")
        pLayout.Padding = UDim.new(0, 8)
        pLayout.Parent = page

        local tabBtn = Instance.new("TextButton")
        tabBtn.Size = UDim2.new(1, -14, 0, 34)
        tabBtn.BackgroundColor3 = Color3.fromRGB(34, 38, 52)
        tabBtn.Font = Enum.Font.GothamSemibold
        tabBtn.TextSize = 12
        tabBtn.TextColor3 = Color3.fromRGB(215, 220, 235)
        tabBtn.Text = name
        tabBtn.Parent = sidebar
        makeCorner(tabBtn, 6)

        tabBtn.MouseButton1Click:Connect(function()
            if Hub.Sound then Hub.Sound.PlayClick() end
            for _, p in pairs(HubUI.Pages) do p.Visible = false end
            for _, b in pairs(HubUI.Tabs) do b.BackgroundColor3 = Color3.fromRGB(34, 38, 52) end
            page.Visible = true
            tabBtn.BackgroundColor3 = Color3.fromRGB(55, 115, 215)
        end)

        HubUI.Pages[name] = page
        HubUI.Tabs[name] = tabBtn
        return page, tabBtn
    end

    local F = Hub.Functions and Hub.Functions.Script

    -- Tab 1: Player
    local playerPage, playerBtn = addTab("Player")
    createToggle(playerPage, "Enable WalkSpeed", false, function(s) if F then F.SetWalkSpeed(F.State.WalkSpeed, s) end end)
    createStepper(playerPage, "WalkSpeed", 16, 250, 8, 32, function(v) if F then F.SetWalkSpeed(v) end end)
    createToggle(playerPage, "Enable JumpPower", false, function(s) if F then F.SetJumpPower(F.State.JumpPower, s) end end)
    createStepper(playerPage, "JumpPower", 50, 300, 15, 80, function(v) if F then F.SetJumpPower(v) end end)
    createToggle(playerPage, "Infinite Jump", false, function(s) if F then F.SetInfiniteJump(s) end end)
    createToggle(playerPage, "Noclip", false, function(s) if F then F.SetNoclip(s) end end)
    createToggle(playerPage, "Fly (WASD / Joystick)", false, function(s) if F then F.SetFly(s) end end)

    -- Tab 2: Visuals
    local visualPage = addTab("Visuals")
    createToggle(visualPage, "Player ESP + Distance Tag", false, function(s) if F then F.SetESP(s) end end)
    createToggle(visualPage, "FullBright", false, function(s) if F then F.SetFullBright(s) end end)
    createButton(visualPage, "FPS Boost (Low Graphics)", function() if F then F.FPSBoost() end end)

    -- Tab 3: Audio
    local audioPage = addTab("Audio")
    createToggle(audioPage, "UI Sound Effects", true, function(s) if Hub.Sound then Hub.Sound.Enabled = s end end)
    createStepper(audioPage, "Music Volume (%)", 0, 100, 10, 50, function(v)
        if Hub.Song then Hub.Song.SetVolume(v / 100) end
    end)
    createButton(audioPage, "Next Track  >>", function() if Hub.Song then Hub.Song.Next() end end)
    createButton(audioPage, "<<  Previous Track", function() if Hub.Song then Hub.Song.Prev() end end)
    createButton(audioPage, "Stop Music", function() if Hub.Song then Hub.Song.Stop() end end)
    if Hub.Song then
        local songs = Hub.Song.ScanLocalSongs()
        for idx, track in ipairs(songs) do
            createButton(audioPage, string.format("%02d. %s", idx, track.Name), function()
                Hub.Song.PlayIndex(idx)
            end)
        end
    end

    -- Tab 4: System
    local sysPage = addTab("System")
    createToggle(sysPage, "Anti-AFK Protection", true, function(s) if Hub.Prevent then Hub.Prevent.SetAntiAFK(s) end end)
    createButton(sysPage, "Rejoin Server", function() if F then F.Rejoin() end end)
    createButton(sysPage, "Server Hop", function() if F then F.ServerHop() end end)
    createButton(sysPage, "Unload Hub (End)", function() if Hub.End then Hub.End.Shutdown() end end)

    -- Open default tab
    playerPage.Visible = true
    playerBtn.BackgroundColor3 = Color3.fromRGB(55, 115, 215)

    HubUI.ScreenGui = sg
    HubUI.MainFrame = main
    return sg
end

return HubUI
