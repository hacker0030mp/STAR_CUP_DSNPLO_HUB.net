--[[
================================================================================
  ☯DSNPLO HUB☯ & VORTEX DELTA HUB — 2027.2 ALL-IN-ONE DELTA EDITION
  Target Executor : Delta Executor (Android / iOS / Windows)
  Language        : Lua / Luau (Self-Contained Single Script)
  Features        : Silent AutoSave, Custom Tracks, Search (Name/ID), Copy ID
  Discord         : https://discord.gg/XPQePu42kH
  TikTok          : https://tiktok.com/@yin_yang_hub_olivia
================================================================================
]]

if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end

local env = (type(getgenv) == "function" and getgenv()) or _G

if env.DSNPLO_VortexHub and env.DSNPLO_VortexHub.End then
    pcall(env.DSNPLO_VortexHub.End.Shutdown)
    task.wait(0.12)
end

local MAX_NOTIFY_CARDS = 5

local Registry = { _conns = {} }
function Registry.Add(conn)
    if conn then
        table.insert(Registry._conns, conn)
    end
    return conn
end
function Registry.DisconnectAll()
    for i = #Registry._conns, 1, -1 do
        local c = Registry._conns[i]
        pcall(function()
            if c and c.Connected then
                c:Disconnect()
            end
        end)
        Registry._conns[i] = nil
    end
end

local Hub = {
    Name = "☯DSNPLO HUB☯ x VORTEX DELTA HUB",
    Version = "2027.2-AIO",
    Discord = "https://discord.gg/XPQePu42kH",
    TikTok = "https://tiktok.com/@yin_yang_hub_olivia",
    Active = true,
    Connections = Registry._conns,
    TextLabels = {},
    Settings = {
        Language = "TH", -- "TH" or "EN"
        FontIndex = 1,
        TextSize = 12,
        TextStroke = false,
        BoldText = true,
        TextOpacity = 1.0,
        AutoSave = true,
        SilentAutoSave = true,
        AutoLoad = true,
        LogoIndex = 1,
        SliderMax = 600
    }
}
env.DSNPLO_VortexHub = Hub

-- ============================================================================
-- [1] EXECUTOR & CLIPBOARD HELPERS
-- ============================================================================
do
    local Potex = {}
    function Potex.GetExecutor()
        if type(identifyexecutor) == "function" then
            local ok, n, v = pcall(identifyexecutor)
            if ok and n then return tostring(n) .. (v and (" " .. tostring(v)) or "") end
        end
        return "Delta Executor"
    end

    function Potex.GetHui()
        if type(gethui) == "function" then
            local ok, h = pcall(gethui)
            if ok and h then return h end
        end
        local CoreGui = game:GetService("CoreGui")
        if pcall(function() return CoreGui.Name end) then return CoreGui end
        local lp = game:GetService("Players").LocalPlayer
        return lp and lp:FindFirstChildOfClass("PlayerGui")
    end

    function Potex.Copy(txt)
        local fn = (type(setclipboard) == "function" and setclipboard)
            or (type(toclipboard) == "function" and toclipboard)
        if fn then return pcall(fn, tostring(txt)) end
        return false
    end

    function Potex.HasFileAPI()
        return type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"
    end

    Potex.Logos = {
        "rbxassetid://101092168567041", -- โลโก้ 1
        "rbxassetid://120974851886069", -- โลโก้ 2
        "rbxassetid://122986231348813"  -- โลโก้ 3
    }
    Potex.LogoTargets = {}

    function Potex.GetLogoUrl()
        local idx = tonumber(Hub.Settings.LogoIndex) or 1
        if idx < 1 or idx > #Potex.Logos then idx = 1 end
        return Potex.Logos[idx]
    end

    function Potex.RegisterLogoTarget(img)
        if not img then return end
        table.insert(Potex.LogoTargets, img)
        pcall(function() img.Image = Potex.GetLogoUrl() end)
    end

    function Potex.SetLogo(index)
        local idx = math.clamp(math.floor(tonumber(index) or 1), 1, #Potex.Logos)
        Hub.Settings.LogoIndex = idx
        local url = Potex.Logos[idx]
        for i = #Potex.LogoTargets, 1, -1 do
            local img = Potex.LogoTargets[i]
            if img and img.Parent then
                pcall(function() img.Image = url end)
            else
                table.remove(Potex.LogoTargets, i)
            end
        end
        if Hub.Config then Hub.Config.MarkDirty() end
        return url
    end

    Hub.Potex = Potex
end

-- ============================================================================
-- [2] SERVICES & REGISTRY
-- ============================================================================
do
    local Services = {
        Players = game:GetService("Players"),
        RunService = game:GetService("RunService"),
        UserInputService = game:GetService("UserInputService"),
        TweenService = game:GetService("TweenService"),
        HttpService = game:GetService("HttpService"),
        SoundService = game:GetService("SoundService"),
        Lighting = game:GetService("Lighting"),
        Workspace = game:GetService("Workspace"),
        Stats = game:GetService("Stats")
    }
    function Services.GetLocalPlayer() return Services.Players.LocalPlayer end
    function Services.AddConn(c) return Registry.Add(c) end
    Hub.Services = Services
end

-- ============================================================================
-- [3] BOUNDED NOTIFICATIONS (MAX 5)
-- ============================================================================
do
    local Notify = { Gui = nil, Holder = nil }
    local function ensure()
        if Notify.Gui and Notify.Gui.Parent then return Notify.Holder end
        local p = Hub.Potex.GetHui()
        if not p then return nil end
        local old = p:FindFirstChild("Vortex_Notify")
        if old then old:Destroy() end
        local sg = Instance.new("ScreenGui")
        sg.Name = "Vortex_Notify"
        sg.ResetOnSpawn = false
        sg.Parent = p
        local h = Instance.new("Frame")
        h.AnchorPoint = Vector2.new(1, 1)
        h.Position = UDim2.new(1, -16, 1, -16)
        h.Size = UDim2.new(0, 270, 0.45, 0)
        h.BackgroundTransparency = 1
        h.Parent = sg
        local l = Instance.new("UIListLayout")
        l.VerticalAlignment = Enum.VerticalAlignment.Bottom
        l.Padding = UDim.new(0, 6)
        l.Parent = h
        Notify.Gui, Notify.Holder = sg, h
        return h
    end

    local function enforceCardLimit(holder)
        local cards = {}
        for _, ch in ipairs(holder:GetChildren()) do
            if ch:IsA("Frame") then
                table.insert(cards, ch)
            end
        end
        while #cards >= MAX_NOTIFY_CARDS do
            local oldest = table.remove(cards, 1)
            if oldest and oldest.Parent then
                oldest:Destroy()
            end
        end
    end

    function Notify.Show(title, msg, color)
        local h = ensure()
        if not h then return end
        enforceCardLimit(h)

        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 54)
        card.BackgroundColor3 = Color3.fromRGB(16, 18, 25)
        card.BorderSizePixel = 0
        card.Parent = h
        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 8) c.Parent = card
        local s = Instance.new("UIStroke") s.Color = color or Color3.fromRGB(85, 165, 255) s.Thickness = 1.2 s.Parent = card
        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1 t.Position = UDim2.new(0, 10, 0, 5) t.Size = UDim2.new(1, -20, 0, 18)
        t.Font = Enum.Font.GothamBold t.TextSize = 12 t.TextXAlignment = Enum.TextXAlignment.Left
        t.TextColor3 = Color3.new(1, 1, 1) t.Text = tostring(title) t.Parent = card
        local b = Instance.new("TextLabel")
        b.BackgroundTransparency = 1 b.ZIndex = 2 b.Position = UDim2.new(0, 10, 0, 24) b.Size = UDim2.new(1, -20, 0, 24)
        b.Font = Enum.Font.Gotham b.TextSize = 11 b.TextWrapped = true b.TextXAlignment = Enum.TextXAlignment.Left
        b.TextColor3 = Color3.fromRGB(200, 210, 225) b.Text = tostring(msg) b.Parent = card
        task.delay(2.8, function()
            if card and card.Parent then card:Destroy() end
        end)
    end
    function Notify.Destroy() if Notify.Gui then Notify.Gui:Destroy() end end
    Hub.Notify = Notify
end

-- ============================================================================
-- [4] CHARACTER, MOVEMENT, TELEPORT, GRAPHICS & ESP ENGINE
-- ============================================================================
do
    local Services = Hub.Services
    local Engine = {
        State = {
            SpeedEnabled = false,
            WalkSpeed = 16,
            JumpEnabled = false,
            JumpPower = 50,
            Invisible = false,
            InfiniteJump = false,
            Noclip = false,
            TeleportDist = 50,
            ESPPlayer = false,
            ESPPlayerRange = 300,
            ESPObject = false,
            ESPObjectRange = 250,
            ESPShowName = true,
            ESPShowDist = true,
            FlyEnabled = false,
            FlySpeed = 60,
            FullBright = false,
            AntiAFK = true,
            FPSBoost = false,
            UnlimitedItems = false
        },
        UNLIMITED_DISPLAY = "ไม่จำกัด",
        UNLIMITED_REAL_VALUE = 9.60478956e36,
        _origToolVals = {},
        PlayerESP = {},
        ObjectESP = {},
        _origColors = {}
    }

    local function markDirty()
        if Hub.Config then Hub.Config.MarkDirty() end
    end

    local function getHum()
        local lp = Services.GetLocalPlayer()
        return lp and lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
    end
    local function getRoot()
        local lp = Services.GetLocalPlayer()
        local c = lp and lp.Character
        return c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart)
    end

    local lpInit = Services.GetLocalPlayer()
    if lpInit then
        Services.AddConn(lpInit.CharacterAdded:Connect(function()
            Engine._origColors = {}
            task.wait(0.25)
            if Engine.State.Invisible then
                pcall(function() Engine.SetInvisible(true) end)
            end
        end))
    end
    Services.AddConn(Services.Players.PlayerRemoving:Connect(function(plr)
        if Engine.PlayerESP[plr] then
            pcall(function() if Engine.PlayerESP[plr].HL then Engine.PlayerESP[plr].HL:Destroy() end end)
            pcall(function() if Engine.PlayerESP[plr].BB then Engine.PlayerESP[plr].BB:Destroy() end end)
            Engine.PlayerESP[plr] = nil
        end
    end))

    local prevSpeedOn, prevJumpOn, prevNoclipOn = false, false, false
    Services.AddConn(Services.RunService.Heartbeat:Connect(function()
        local hum = getHum()
        if hum then
            if Engine.State.SpeedEnabled then
                hum.WalkSpeed = Engine.State.WalkSpeed
                prevSpeedOn = true
            elseif prevSpeedOn then
                hum.WalkSpeed = 16
                prevSpeedOn = false
            end
            if Engine.State.JumpEnabled then
                hum.UseJumpPower = true
                hum.JumpPower = Engine.State.JumpPower
                prevJumpOn = true
            elseif prevJumpOn then
                hum.JumpPower = 50
                prevJumpOn = false
            end
        end
    end))

    Services.AddConn(Services.RunService.Stepped:Connect(function()
        local lp = Services.GetLocalPlayer()
        local char = lp and lp.Character
        if Engine.State.Noclip then
            prevNoclipOn = true
            if char then
                for _, p in ipairs(char:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
                end
            end
        elseif prevNoclipOn then
            prevNoclipOn = false
            if char then
                for _, name in ipairs({ "HumanoidRootPart", "Torso", "UpperTorso", "LowerTorso", "Head" }) do
                    local part = char:FindFirstChild(name)
                    if part and part:IsA("BasePart") then part.CanCollide = true end
                end
            end
        end
    end))

    Services.AddConn(Services.UserInputService.JumpRequest:Connect(function()
        if Engine.State.InfiniteJump then
            local hum = getHum()
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end))

    function Engine.SetInvisible(on)
        Engine.State.Invisible = on and true or false
        local lp = Services.GetLocalPlayer()
        local char = lp and lp.Character
        if char then
            for _, v in ipairs(char:GetDescendants()) do
                if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then
                    if Engine.State.Invisible then
                        if not Engine._origColors[v] then
                            Engine._origColors[v] = { Color = v.Color, Trans = v.Transparency }
                        end
                        v.Color = Color3.fromRGB(135, 138, 145)
                        v.Transparency = 0.55
                    elseif Engine._origColors[v] then
                        v.Color = Engine._origColors[v].Color
                        v.Transparency = Engine._origColors[v].Trans
                    end
                elseif v:IsA("Decal") then
                    v.Transparency = Engine.State.Invisible and 0.7 or 0
                end
            end
        end
        markDirty()
    end

    local function getMapBounds()
        local minX, maxX, minZ, maxZ, maxY = -250, 250, -250, 250, 120
        local count = 0
        for _, obj in ipairs(Services.Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.CanCollide and obj.Size.Magnitude > 8 then
                local p = obj.Position
                if count == 0 then
                    minX, maxX, minZ, maxZ, maxY = p.X, p.X, p.Z, p.Z, p.Y + 80
                else
                    if p.X < minX then minX = p.X end
                    if p.X > maxX then maxX = p.X end
                    if p.Z < minZ then minZ = p.Z end
                    if p.Z > maxZ then maxZ = p.Z end
                    if p.Y + 80 > maxY then maxY = p.Y + 80 end
                end
                count = count + 1
                if count > 250 then break end
            end
        end
        return minX, maxX, minZ, maxZ, maxY
    end

    local function raycastGround(x, z, startY)
        local params = RaycastParams.new()
        local lp = Services.GetLocalPlayer()
        params.FilterDescendantsInstances = lp and lp.Character and { lp.Character } or {}
        params.FilterType = Enum.RaycastFilterType.Exclude
        local res = Services.Workspace:Raycast(Vector3.new(x, startY, z), Vector3.new(0, -500, 0), params)
        if res and res.Position then
            return res.Position + Vector3.new(0, 4, 0)
        end
        return nil
    end

    function Engine.TeleportForward()
        local r = getRoot()
        if r then r.CFrame = r.CFrame * CFrame.new(0, 0, -Engine.State.TeleportDist) end
    end

    function Engine.TeleportEscape()
        local r = getRoot()
        if not r then return end
        local minX, maxX, minZ, maxZ, maxY = getMapBounds()
        for _ = 1, 15 do
            local ang = math.random() * math.pi * 2
            local dist = math.clamp(Engine.State.TeleportDist, 30, 300)
            local tx = math.clamp(r.Position.X + math.cos(ang) * dist, minX + 10, maxX - 10)
            local tz = math.clamp(r.Position.Z + math.sin(ang) * dist, minZ + 10, maxZ - 10)
            local pos = raycastGround(tx, tz, maxY)
            if pos then
                r.CFrame = CFrame.new(pos)
                Hub.Notify.Show("Teleport Escape", "หลบหนีไปยังจุดปลอดภัยในแมพแล้ว", Color3.fromRGB(65, 205, 130))
                return
            end
        end
    end

    function Engine.TeleportRandom()
        local r = getRoot()
        if not r then return end
        local minX, maxX, minZ, maxZ, maxY = getMapBounds()
        for _ = 1, 20 do
            local tx = math.random(math.floor(minX + 10), math.floor(maxX - 10))
            local tz = math.random(math.floor(minZ + 10), math.floor(maxZ - 10))
            local pos = raycastGround(tx, tz, maxY)
            if pos then
                r.CFrame = CFrame.new(pos)
                Hub.Notify.Show("Random Teleport", "วาร์ปแบบสุ่มภายในแมพแล้ว", Color3.fromRGB(85, 165, 255))
                return
            end
        end
    end

    function Engine.TeleportToPlayer(plr)
        local r = getRoot()
        local tr = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        if r and tr then
            r.CFrame = tr.CFrame * CFrame.new(0, 3, 3)
            Hub.Notify.Show("Teleport", "วาร์ปไปหา " .. plr.DisplayName, Color3.fromRGB(65, 205, 130))
        end
    end

    local function clearESPTable(tbl)
        for _, entry in pairs(tbl) do
            pcall(function() if entry.HL then entry.HL:Destroy() end end)
            pcall(function() if entry.BB then entry.BB:Destroy() end end)
        end
    end

    local function makeESP(adornee, titleText, color)
        local hl = Instance.new("Highlight")
        hl.Name = "Vortex_ESP_HL"
        hl.FillColor = color
        hl.FillTransparency = 0.65
        hl.OutlineColor = Color3.new(1, 1, 1)
        hl.Adornee = adornee
        hl.Parent = adornee

        local bb = Instance.new("BillboardGui")
        bb.Name = "Vortex_ESP_Tag"
        bb.Size = UDim2.new(0, 170, 0, 34)
        bb.StudsOffset = Vector3.new(0, 2.5, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = adornee
        bb.Parent = adornee

        local lbl = Instance.new("TextLabel")
        lbl.Name = "Txt"
        lbl.BackgroundTransparency = 1
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 12
        lbl.TextColor3 = color
        lbl.TextStrokeTransparency = 0.25
        lbl.Text = titleText
        lbl.Parent = bb
        return { HL = hl, BB = bb, Lbl = lbl }
    end

    local espTimer = 0
    Services.AddConn(Services.RunService.Heartbeat:Connect(function(dt)
        espTimer = espTimer + dt
        if espTimer < 0.25 then return end
        espTimer = 0

        local lp = Services.GetLocalPlayer()
        local myRoot = getRoot()

        if not Engine.State.ESPPlayer then
            if next(Engine.PlayerESP) then clearESPTable(Engine.PlayerESP) Engine.PlayerESP = {} end
        else
            for _, plr in ipairs(Services.Players:GetPlayers()) do
                if plr ~= lp and plr.Character then
                    local tr = plr.Character:FindFirstChild("HumanoidRootPart")
                    local dist = (myRoot and tr) and math.floor((myRoot.Position - tr.Position).Magnitude) or 9999
                    if dist <= Engine.State.ESPPlayerRange then
                        if not Engine.PlayerESP[plr] or not Engine.PlayerESP[plr].HL.Parent then
                            Engine.PlayerESP[plr] = makeESP(plr.Character, plr.DisplayName, Color3.fromRGB(95, 185, 255))
                        end
                        local e = Engine.PlayerESP[plr]
                        local parts = {}
                        if Engine.State.ESPShowName then table.insert(parts, plr.DisplayName) end
                        if Engine.State.ESPShowDist then table.insert(parts, string.format("[%dm]", dist)) end
                        e.Lbl.Text = table.concat(parts, " ")
                        e.BB.Enabled = #parts > 0
                    elseif Engine.PlayerESP[plr] then
                        clearESPTable({ Engine.PlayerESP[plr] })
                        Engine.PlayerESP[plr] = nil
                    end
                end
            end
        end

        if not Engine.State.ESPObject then
            if next(Engine.ObjectESP) then clearESPTable(Engine.ObjectESP) Engine.ObjectESP = {} end
        else
            if not Engine._objCacheInit then
                Engine._objCacheInit = true
                Engine._objCache = {}
                local function trackObj(obj)
                    if obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector") or obj:IsA("Tool") then
                        Engine._objCache[obj] = true
                    end
                end
                for _, obj in ipairs(Services.Workspace:GetDescendants()) do trackObj(obj) end
                Services.AddConn(Services.Workspace.DescendantAdded:Connect(trackObj))
                Services.AddConn(Services.Workspace.DescendantRemoving:Connect(function(obj)
                    if Engine._objCache then Engine._objCache[obj] = nil end
                end))
            end

            for target, entry in pairs(Engine.ObjectESP) do
                if not target or not target.Parent then
                    clearESPTable({ entry })
                    Engine.ObjectESP[target] = nil
                end
            end

            if myRoot and Engine._objCache then
                for obj in pairs(Engine._objCache) do
                    if not obj or not obj.Parent then
                        Engine._objCache[obj] = nil
                    elseif not obj:IsA("Tool") or (not lp or not lp.Character or not obj:IsDescendantOf(lp.Character)) then
                        local target = obj:IsA("Tool") and (obj:FindFirstChild("Handle") or obj) or obj.Parent
                        if target and target:IsA("BasePart") then
                            local dist = math.floor((myRoot.Position - target.Position).Magnitude)
                            if dist <= Engine.State.ESPObjectRange then
                                if not Engine.ObjectESP[target] or not Engine.ObjectESP[target].HL.Parent then
                                    Engine.ObjectESP[target] = makeESP(target, target.Name, Color3.fromRGB(255, 200, 75))
                                end
                                local e = Engine.ObjectESP[target]
                                local parts = {}
                                if Engine.State.ESPShowName then table.insert(parts, target.Name) end
                                if Engine.State.ESPShowDist then table.insert(parts, string.format("[%dm]", dist)) end
                                e.Lbl.Text = table.concat(parts, " ")
                                e.BB.Enabled = #parts > 0
                            elseif Engine.ObjectESP[target] then
                                clearESPTable({ Engine.ObjectESP[target] })
                                Engine.ObjectESP[target] = nil
                            end
                        end
                    end
                end
            end
        end
    end))

    local flyBV, flyBG = nil, nil
    local function stopFly()
        if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
        if flyBG then pcall(function() flyBG:Destroy() end) flyBG = nil end
        local hum = getHum()
        if hum then hum.PlatformStand = false end
    end

    function Engine.SetFly(on)
        Engine.State.FlyEnabled = on and true or false
        if not Engine.State.FlyEnabled then
            stopFly()
            markDirty()
            return
        end
        local root = getRoot()
        local hum = getHum()
        if not root or not hum then return end
        stopFly()
        hum.PlatformStand = true
        flyBV = Instance.new("BodyVelocity")
        flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        flyBV.Velocity = Vector3.zero
        flyBV.Parent = root

        flyBG = Instance.new("BodyGyro")
        flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        flyBG.P = 9e4
        flyBG.CFrame = root.CFrame
        flyBG.Parent = root
        markDirty()
    end

    Services.AddConn(Services.RunService.RenderStepped:Connect(function()
        if not Engine.State.FlyEnabled then return end
        local root = getRoot()
        local hum = getHum()
        local cam = Services.Workspace.CurrentCamera
        if not root or not hum or not cam then return end
        if not flyBV or not flyBV.Parent then Engine.SetFly(true) return end
        local moveDir = hum.MoveDirection
        local vel = Vector3.zero
        if moveDir.Magnitude > 0.05 then
            local camCF = cam.CFrame
            local lookFlat = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
            local rightFlat = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)
            local fwdAmt = lookFlat.Magnitude > 0.01 and moveDir:Dot(lookFlat.Unit) or 0
            local sideAmt = rightFlat.Magnitude > 0.01 and moveDir:Dot(rightFlat.Unit) or 0
            vel = (camCF.LookVector * fwdAmt + camCF.RightVector * sideAmt)
            if vel.Magnitude > 0.01 then vel = vel.Unit * Engine.State.FlySpeed end
        end
        if Services.UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            vel = vel + Vector3.new(0, Engine.State.FlySpeed, 0)
        elseif Services.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            vel = vel - Vector3.new(0, Engine.State.FlySpeed, 0)
        end
        flyBV.Velocity = vel
        flyBG.CFrame = cam.CFrame
    end))

    local origLight = nil
    function Engine.SetFullBright(on)
        Engine.State.FullBright = on and true or false
        local L = Services.Lighting
        if Engine.State.FullBright then
            if not origLight then
                origLight = {
                    Brightness = L.Brightness,
                    ClockTime = L.ClockTime,
                    FogEnd = L.FogEnd,
                    GlobalShadows = L.GlobalShadows,
                    Ambient = L.Ambient
                }
            end
            L.Brightness = 2.5
            L.ClockTime = 14
            L.FogEnd = 100000
            L.GlobalShadows = false
            L.Ambient = Color3.fromRGB(190, 190, 190)
        elseif origLight then
            L.Brightness = origLight.Brightness
            L.ClockTime = origLight.ClockTime
            L.FogEnd = origLight.FogEnd
            L.GlobalShadows = origLight.GlobalShadows
            L.Ambient = origLight.Ambient
            origLight = nil
        end
        markDirty()
    end

    if lpInit then
        Services.AddConn(lpInit.Idled:Connect(function()
            if Engine.State.AntiAFK then
                pcall(function()
                    local vu = game:GetService("VirtualUser")
                    vu:CaptureController()
                    vu:ClickButton2(Vector2.new())
                end)
            end
        end))
    end

    local origGraphics = { GlobalShadows = nil, Effects = {} }
    function Engine.SetFPSBoost(on)
        Engine.State.FPSBoost = on and true or false
        if Engine.State.FPSBoost then
            if origGraphics.GlobalShadows == nil then
                pcall(function() origGraphics.GlobalShadows = Services.Lighting.GlobalShadows end)
            end
            pcall(function() Services.Lighting.GlobalShadows = false end)
            for _, v in ipairs(Services.Workspace:GetDescendants()) do
                if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke")
                    or v:IsA("Fire") or v:IsA("Sparkles") then
                    if origGraphics.Effects[v] == nil then
                        origGraphics.Effects[v] = v.Enabled
                    end
                    pcall(function() v.Enabled = false end)
                end
            end
            Hub.Notify.Show("FPS Boost", "เปิดโหมดเร่งประสิทธิภาพ FPS แล้ว!", Color3.fromRGB(65, 205, 130))
        else
            if origGraphics.GlobalShadows ~= nil then
                pcall(function() Services.Lighting.GlobalShadows = origGraphics.GlobalShadows end)
                origGraphics.GlobalShadows = nil
            end
            for obj, prevEnabled in pairs(origGraphics.Effects) do
                if obj and obj.Parent then
                    pcall(function() obj.Enabled = prevEnabled end)
                end
            end
            origGraphics.Effects = {}
            Hub.Notify.Show("FPS Boost", "คืนค่ากราฟิกเดิมเรียบร้อยแล้ว", Color3.fromRGB(160, 190, 225))
        end
        markDirty()
    end

    local function applyUnlimitedToContainer(container, on)
        if not container then return end
        for _, obj in ipairs(container:GetDescendants()) do
            if obj:IsA("NumberValue") or obj:IsA("IntValue") then
                local n = string.lower(obj.Name)
                if n == "amount" or n == "count" or n == "quantity" or n == "stack" or n == "uses" or n == "ammo" or n == "maxammo" or n == "durability" then
                    if on then
                        if Engine._origToolVals[obj] == nil then
                            Engine._origToolVals[obj] = obj.Value
                        end
                        if obj:IsA("IntValue") then
                            pcall(function() obj.Value = 2147483647 end)
                        else
                            pcall(function() obj.Value = Engine.UNLIMITED_REAL_VALUE end)
                        end
                    elseif Engine._origToolVals[obj] ~= nil then
                        pcall(function() obj.Value = Engine._origToolVals[obj] end)
                        Engine._origToolVals[obj] = nil
                    end
                end
            end
        end
    end

    function Engine.SetUnlimitedItems(on)
        Engine.State.UnlimitedItems = on and true or false
        local lp = Services.GetLocalPlayer()
        if lp then
            applyUnlimitedToContainer(lp:FindFirstChildOfClass("Backpack"), Engine.State.UnlimitedItems)
            applyUnlimitedToContainer(lp.Character, Engine.State.UnlimitedItems)
        end
        if Engine.State.UnlimitedItems then
            Hub.Notify.Show("ของของเราไม่จำกัด", "เปิดใช้งาน: " .. Engine.UNLIMITED_DISPLAY, Color3.fromRGB(0, 225, 255))
        else
            Engine._origToolVals = {}
            Hub.Notify.Show("ของของเราไม่จำกัด", "ปิดใช้งานแล้ว", Color3.fromRGB(200, 200, 210))
        end
        markDirty()
    end

    Hub.Engine = Engine
end

-- ============================================================================
-- [5] MUSIC & AUDIO ENGINE (14 VERIFIED TRACKS + CUSTOM + SEARCH + COPY ID)
-- ============================================================================
do
    local Services = Hub.Services
    local Audio = {
        Enabled = true,
        AutoNext = true,
        Volume = 0.6,
        Speed = 1.0,
        EffectMode = "Normal", -- Normal, Reverb, Bass
        CurrentIndex = 1,
        IsPlaying = false,
        Sound = nil,
        _endedConn = nil,
        WatermarkGui = nil,
        CDDisc = nil,
        WatermarkTitle = nil,
        WatermarkPlayBtn = nil,
        WatermarkMuteBtn = nil,
        Shuffle = false,
        LoopSingle = false,
        WatermarkVisible = true,
        Tracks = {
            { Name = "NOPE-DSNPLO_HUB-3",  Id = "105866311110793" },
            { Name = "NOPE-DSNPLO_HUB-4",  Id = "87580990081288" },
            { Name = "NOPE-DSNPLO_HUB-7",  Id = "105176598027770" },
            { Name = "NOPE-DSNPLO_HUB-14", Id = "97198795888538" },
            { Name = "NOPE-DSNPLO_HUB-16", Id = "102454055304084" },
            { Name = "NOPE-DSNPLO_HUB-17", Id = "84542700763523" },
            { Name = "NOPE-DSNPLO_HUB-18", Id = "126348484265941" },
            { Name = "NOPE-DSNPLO_HUB-21", Id = "112604765636629" },
            { Name = "NOPE-DSNPLO_HUB-28", Id = "134959364864556" },
            { Name = "NOPE-DSNPLO_HUB-29", Id = "107486711064374" },
            { Name = "NOPE-DSNPLO_HUB-30", Id = "77358754364722" },
            { Name = "NOPE-DSNPLO_HUB-31", Id = "77458111788429" },
            { Name = "NOPE-DSNPLO_HUB-32", Id = "109699678262923" },
            { Name = "NOPE-DSNPLO_HUB-33", Id = "127780759020629" },
        }
    }

    local function markDirty()
        if Hub.Config then Hub.Config.MarkDirty() end
    end

    function Audio.ExtractNumericId(rawId)
        local digits = tostring(rawId or ""):match("%d+")
        return digits or tostring(rawId or "")
    end

    function Audio.NormalizeAssetId(rawId)
        local clean = tostring(rawId or ""):gsub("%s+", "")
        if clean == "" then return nil end
        if string.match(clean, "^%d+$") then
            return "rbxassetid://" .. clean
        end
        return clean
    end

    function Audio.AddCustomTrack(name, rawId)
        local assetId = Audio.NormalizeAssetId(rawId)
        if not assetId then return false end
        local cleanName = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if cleanName == "" then
            cleanName = "Custom_" .. Audio.ExtractNumericId(assetId)
        end
        table.insert(Audio.Tracks, { Name = cleanName, Id = assetId, Custom = true })
        if Hub.Config then
            Hub.Config.MarkDirty()
            if Hub.Settings.AutoSave then
                pcall(Hub.Config.SaveSilent)
            end
        end
        return true
    end

    function Audio.SearchTracks(query)
        local q = string.lower(tostring(query or ""):gsub("^%s+", ""):gsub("%s+$", ""))
        local results = {}
        for i, tr in ipairs(Audio.Tracks) do
            local hay = string.lower(tostring(tr.Name) .. " " .. tostring(tr.Id))
            if q == "" or string.find(hay, q, 1, true) then
                table.insert(results, { index = i, track = tr })
            end
        end
        return results
    end

    function Audio.ApplyEffects(s)
        if not s then return end
        for _, ch in ipairs(s:GetChildren()) do ch:Destroy() end
        if Audio.EffectMode == "Reverb" then
            local rev = Instance.new("ReverbSoundEffect")
            rev.DecayTime = 2.2
            rev.WetLevel = -4
            rev.Parent = s
        elseif Audio.EffectMode == "Bass" then
            local eq = Instance.new("EqualizerSoundEffect")
            eq.LowGain = 8
            eq.MidGain = 0
            eq.HighGain = -4
            eq.Parent = s
        end
    end

    function Audio.UpdateWatermark()
        if Audio.WatermarkTitle then
            local tr = Audio.Tracks[Audio.CurrentIndex]
            Audio.WatermarkTitle.Text = Audio.CustomTitle or (tr and tr.Name) or "None"
        end
        if Audio.WatermarkPlayBtn then
            Audio.WatermarkPlayBtn.Text = Audio.IsPlaying and "⏸️" or "▶️"
        end
        if Audio.WatermarkMuteBtn then
            Audio.WatermarkMuteBtn.Text = Audio.Enabled and "🔊" or "🔇"
            Audio.WatermarkMuteBtn.BackgroundColor3 = Audio.Enabled and Color3.fromRGB(28, 36, 58) or Color3.fromRGB(65, 32, 42)
        end
        if Audio.LoopBtn then
            Audio.LoopBtn.Text = Audio.LoopSingle and "🔂" or "🔁"
            Audio.LoopBtn.TextColor3 = Color3.fromRGB(0, 225, 255)
        end
        if Audio.ShuffleBtn then
            Audio.ShuffleBtn.TextColor3 = Audio.Shuffle and Color3.fromRGB(0, 225, 255) or Color3.fromRGB(165, 175, 195)
        end
    end

    function Audio.Stop()
        Audio.IsPlaying = false
        if Audio._endedConn then
            pcall(function() Audio._endedConn:Disconnect() end)
            Audio._endedConn = nil
        end
        if Audio.Sound then
            pcall(function() Audio.Sound:Stop() Audio.Sound:Destroy() end)
            Audio.Sound = nil
        end
        Audio.UpdateWatermark()
    end

    function Audio.PlayById(rawId, displayTitle)
        local str = Audio.NormalizeAssetId(rawId)
        if not str then
            Hub.Notify.Show("Audio ID", "กรุณาใส่ ID เสียงหรือเพลงก่อน", Color3.fromRGB(255, 185, 65))
            return false
        end

        Audio.Stop()
        Audio.CustomTitle = displayTitle or str
        local ok, err = pcall(function()
            local s = Instance.new("Sound")
            s.Name = "DSNPLO_Track"
            s.SoundId = str
            s.Volume = Audio.Enabled and Audio.Volume or 0
            s.PlaybackSpeed = Audio.Speed
            s.Looped = Audio.LoopSingle or (not Audio.AutoNext)
            Audio.ApplyEffects(s)
            s.Parent = Services.SoundService
            s:Play()

            Audio._endedConn = s.Ended:Connect(function()
                if Audio.AutoNext and not Audio.LoopSingle and Audio.IsPlaying then
                    task.defer(Audio.Next)
                else
                    Audio.IsPlaying = false
                    Audio.UpdateWatermark()
                end
            end)

            Audio.Sound = s
            Audio.IsPlaying = true
            Audio.UpdateWatermark()
        end)
        if not ok then
            Hub.Notify.Show("Audio Error", tostring(err), Color3.fromRGB(240, 80, 90))
        end
        return ok
    end

    function Audio.PlayIndex(idx)
        Audio.CurrentIndex = ((idx - 1) % #Audio.Tracks) + 1
        local tr = Audio.Tracks[Audio.CurrentIndex]
        if not tr then return end
        local assetUrl = (tr.Id and tr.Id ~= "" and tr.Id ~= "00000000" and tr.Id ~= "rbxassetid://00000000") and tr.Id or nil
        if not assetUrl then
            Audio.Stop()
            Hub.Notify.Show("Audio", "ยังไม่มี ID สำหรับ " .. tr.Name, Color3.fromRGB(255, 185, 65))
            return
        end
        Audio.PlayById(assetUrl, tr.Name)
        markDirty()
    end

    function Audio.AssignIdToCurrent(rawId)
        local str = Audio.NormalizeAssetId(rawId)
        if not str then
            Hub.Notify.Show("Audio ID", "กรุณาใส่ ID ในช่องก่อนบันทึก", Color3.fromRGB(255, 185, 65))
            return
        end
        local tr = Audio.Tracks[Audio.CurrentIndex]
        if not tr then return end
        tr.Id = str
        markDirty()
        if Hub.Settings.AutoSave then pcall(Hub.Config.SaveSilent) end
        if Hub.UI and Hub.UI.RefreshTrackSearch then
            pcall(Hub.UI.RefreshTrackSearch, Hub.UI.LastTrackQuery or "")
        end
        Hub.Notify.Show("Audio ID", "ผูก ID กับ " .. tr.Name .. " แล้ว", Color3.fromRGB(0, 210, 170))
        Audio.PlayIndex(Audio.CurrentIndex)
    end

    function Audio.TogglePlay()
        if Audio.Sound then
            if Audio.IsPlaying then
                Audio.Sound:Pause()
                Audio.IsPlaying = false
            else
                Audio.Sound:Resume()
                Audio.IsPlaying = true
            end
            Audio.UpdateWatermark()
        else
            Audio.PlayIndex(Audio.CurrentIndex)
        end
    end

    function Audio.ToggleMute()
        Audio.Enabled = not Audio.Enabled
        if Audio.Sound then Audio.Sound.Volume = Audio.Enabled and Audio.Volume or 0 end
        Audio.UpdateWatermark()
        markDirty()
    end

    function Audio.Next()
        if Audio.Shuffle and #Audio.Tracks > 1 then
            Audio.PlayIndex(math.random(1, #Audio.Tracks))
        else
            Audio.PlayIndex(Audio.CurrentIndex + 1)
        end
    end
    function Audio.Prev() Audio.PlayIndex(Audio.CurrentIndex - 1) end

    function Audio.SetVolume(v)
        Audio.Volume = math.clamp(tonumber(v) or 0.6, 0, 1)
        if Audio.Sound and Audio.Enabled then Audio.Sound.Volume = Audio.Volume end
        markDirty()
    end

    function Audio.SetSpeed(v)
        Audio.Speed = math.clamp(tonumber(v) or 1.0, 0.5, 2.0)
        if Audio.Sound then Audio.Sound.PlaybackSpeed = Audio.Speed end
        markDirty()
    end

    local function formatTime(sec)
        sec = math.max(0, math.floor(tonumber(sec) or 0))
        return string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
    end

    function Audio.SetWatermarkVisible(vis)
        Audio.WatermarkVisible = vis and true or false
        if Audio.WatermarkGui then
            Audio.WatermarkGui.Enabled = Audio.WatermarkVisible
        end
        markDirty()
    end

    function Audio.ToggleShuffle()
        Audio.Shuffle = not Audio.Shuffle
        Audio.UpdateWatermark()
        markDirty()
    end

    function Audio.ToggleLoop()
        Audio.LoopSingle = not Audio.LoopSingle
        Audio.AutoNext = not Audio.LoopSingle
        if Audio.Sound then Audio.Sound.Looped = Audio.LoopSingle end
        Audio.UpdateWatermark()
        markDirty()
        Hub.Notify.Show("Loop Mode", Audio.LoopSingle and "🔂 วนซ้ำเพลงนี้เพลงเดียว" or "🔁 วนซ้ำทั้งหมด", Color3.fromRGB(0, 210, 255))
    end

    function Audio.CreateWatermark()
        local p = Hub.Potex.GetHui()
        if not p then return end
        local old = p:FindFirstChild("DSNPLO_MusicWatermark")
        if old then old:Destroy() end

        local sg = Instance.new("ScreenGui")
        sg.Name = "DSNPLO_MusicWatermark"
        sg.ResetOnSpawn = false
        sg.Enabled = Audio.WatermarkVisible
        sg.Parent = p

        local box = Instance.new("Frame")
        box.Size = UDim2.new(0, 310, 0, 128)
        box.Position = UDim2.new(0, 16, 1, -144)
        box.BackgroundColor3 = Color3.fromRGB(16, 20, 34)
        box.BorderSizePixel = 0
        box.Parent = sg
        local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0, 14) bc.Parent = box
        local bs = Instance.new("UIStroke") bs.Color = Color3.fromRGB(45, 65, 105) bs.Thickness = 1.2 bs.Parent = box

        local cd = Instance.new("Frame")
        cd.Size = UDim2.new(0, 38, 0, 38)
        cd.Position = UDim2.new(0, 12, 0, 10)
        cd.BackgroundColor3 = Color3.new(1, 1, 1)
        cd.BorderSizePixel = 0
        cd.Parent = box
        local cdc = Instance.new("UICorner") cdc.CornerRadius = UDim.new(1, 0) cdc.Parent = cd
        local cdGrad = Instance.new("UIGradient")
        cdGrad.Color = ColorSequence.new(Color3.fromRGB(0, 225, 255), Color3.fromRGB(145, 95, 255))
        cdGrad.Rotation = 45
        cdGrad.Parent = cd

        local cdLogo = Instance.new("ImageLabel")
        cdLogo.AnchorPoint = Vector2.new(0.5, 0.5)
        cdLogo.Position = UDim2.new(0.5, 0, 0.5, 0)
        cdLogo.Size = UDim2.new(1, -4, 1, -4)
        cdLogo.BackgroundTransparency = 1
        cdLogo.ScaleType = Enum.ScaleType.Fit
        cdLogo.Image = Hub.Potex.GetLogoUrl()
        cdLogo.Visible = true
        cdLogo.Parent = cd
        Hub.Potex.RegisterLogoTarget(cdLogo)
        local cdlc = Instance.new("UICorner") cdlc.CornerRadius = UDim.new(1, 0) cdlc.Parent = cdLogo

        local cdHole = Instance.new("Frame")
        cdHole.AnchorPoint = Vector2.new(0.5, 0.5)
        cdHole.Position = UDim2.new(0.5, 0, 0.5, 0)
        cdHole.Size = UDim2.new(0, 12, 0, 12)
        cdHole.BackgroundColor3 = Color3.fromRGB(16, 20, 34)
        cdHole.BorderSizePixel = 0
        cdHole.ZIndex = 2
        cdHole.Parent = cd
        local hc = Instance.new("UICorner") hc.CornerRadius = UDim.new(1, 0) hc.Parent = cdHole

        local title = Instance.new("TextLabel")
        title.BackgroundTransparency = 1
        title.Position = UDim2.new(0, 58, 0, 10)
        title.Size = UDim2.new(0, 145, 0, 18)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 12
        title.TextTruncate = Enum.TextTruncate.AtEnd
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.TextColor3 = Color3.fromRGB(245, 248, 255)
        title.Text = "NOPE-DSNPLO_HUB-3"
        title.Parent = box

        local subTitle = Instance.new("TextLabel")
        subTitle.BackgroundTransparency = 1
        subTitle.Position = UDim2.new(0, 58, 0, 28)
        subTitle.Size = UDim2.new(0, 145, 0, 14)
        subTitle.Font = Enum.Font.Gotham
        subTitle.TextSize = 10
        subTitle.TextXAlignment = Enum.TextXAlignment.Left
        subTitle.TextColor3 = Color3.fromRGB(150, 162, 185)
        subTitle.Text = "DSNPLO HUB • AUDIO"
        subTitle.Parent = box

        local muteB = Instance.new("TextButton")
        muteB.Position = UDim2.new(0, 204, 0, 14)
        muteB.Size = UDim2.new(0, 24, 0, 24)
        muteB.BackgroundColor3 = Color3.fromRGB(28, 36, 58)
        muteB.Font = Enum.Font.GothamBold
        muteB.TextSize = 13
        muteB.TextColor3 = Color3.fromRGB(0, 225, 255)
        muteB.Text = "🔊"
        muteB.Parent = box
        local mbc = Instance.new("UICorner") mbc.CornerRadius = UDim.new(1, 0) mbc.Parent = muteB
        local mbs = Instance.new("UIStroke") mbs.Color = Color3.fromRGB(0, 195, 235) mbs.Thickness = 1 mbs.Parent = muteB
        muteB.MouseButton1Click:Connect(Audio.ToggleMute)

        local volTrack = Instance.new("Frame")
        volTrack.Position = UDim2.new(0, 232, 0, 24)
        volTrack.Size = UDim2.new(0, 66, 0, 5)
        volTrack.BackgroundColor3 = Color3.fromRGB(45, 54, 78)
        volTrack.BorderSizePixel = 0
        volTrack.Parent = box
        local vtc = Instance.new("UICorner") vtc.CornerRadius = UDim.new(1, 0) vtc.Parent = volTrack

        local volFill = Instance.new("Frame")
        volFill.Size = UDim2.new(Audio.Volume, 0, 1, 0)
        volFill.BackgroundColor3 = Color3.fromRGB(0, 225, 255)
        volFill.BorderSizePixel = 0
        volFill.Parent = volTrack
        local vfc = Instance.new("UICorner") vfc.CornerRadius = UDim.new(1, 0) vfc.Parent = volFill

        local volKnob = Instance.new("Frame")
        volKnob.AnchorPoint = Vector2.new(0.5, 0.5)
        volKnob.Position = UDim2.new(Audio.Volume, 0, 0.5, 0)
        volKnob.Size = UDim2.new(0, 11, 0, 11)
        volKnob.BackgroundColor3 = Color3.fromRGB(0, 230, 255)
        volKnob.BorderSizePixel = 0
        volKnob.Parent = volTrack
        local vkc = Instance.new("UICorner") vkc.CornerRadius = UDim.new(1, 0) vkc.Parent = volKnob

        local volDrag = false
        local function setVolFromX(ax)
            local rel = math.clamp((ax - volTrack.AbsolutePosition.X) / math.max(volTrack.AbsoluteSize.X, 1), 0, 1)
            Audio.SetVolume(rel)
            volFill.Size = UDim2.new(rel, 0, 1, 0)
            volKnob.Position = UDim2.new(rel, 0, 0.5, 0)
        end
        volTrack.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                volDrag = true setVolFromX(inp.Position.X)
            end
        end)

        local shufB = Instance.new("TextButton")
        shufB.BackgroundTransparency = 1
        shufB.Position = UDim2.new(0, 42, 0, 61)
        shufB.Size = UDim2.new(0, 28, 0, 28)
        shufB.Font = Enum.Font.GothamBold
        shufB.TextSize = 14
        shufB.TextColor3 = Color3.fromRGB(165, 175, 195)
        shufB.Text = "🔀"
        shufB.Parent = box
        shufB.MouseButton1Click:Connect(Audio.ToggleShuffle)

        local loopB = Instance.new("TextButton")
        loopB.BackgroundTransparency = 1
        loopB.Position = UDim2.new(0, 88, 0, 61)
        loopB.Size = UDim2.new(0, 28, 0, 28)
        loopB.Font = Enum.Font.GothamBold
        loopB.TextSize = 14
        loopB.TextColor3 = Color3.fromRGB(0, 225, 255)
        loopB.Text = "🔁"
        loopB.Parent = box
        loopB.MouseButton1Click:Connect(Audio.ToggleLoop)

        local playB = Instance.new("TextButton")
        playB.AnchorPoint = Vector2.new(0.5, 0.5)
        playB.Position = UDim2.new(0.5, 0, 0, 75)
        playB.Size = UDim2.new(0, 38, 0, 38)
        playB.BackgroundColor3 = Color3.new(1, 1, 1)
        playB.Font = Enum.Font.GothamBold
        playB.TextSize = 15
        playB.TextColor3 = Color3.new(1, 1, 1)
        playB.Text = "▶️"
        playB.Parent = box
        local pbc = Instance.new("UICorner") pbc.CornerRadius = UDim.new(1, 0) pbc.Parent = playB
        local pbGrad = Instance.new("UIGradient")
        pbGrad.Color = ColorSequence.new(Color3.fromRGB(135, 95, 255), Color3.fromRGB(0, 215, 255))
        pbGrad.Rotation = 135
        pbGrad.Parent = playB
        playB.MouseButton1Click:Connect(Audio.TogglePlay)

        local nextB = Instance.new("TextButton")
        nextB.BackgroundTransparency = 1
        nextB.Position = UDim2.new(0, 194, 0, 61)
        nextB.Size = UDim2.new(0, 28, 0, 28)
        nextB.Font = Enum.Font.GothamBold
        nextB.TextSize = 14
        nextB.TextColor3 = Color3.new(1, 1, 1)
        nextB.Text = "⏭️"
        nextB.Parent = box
        nextB.MouseButton1Click:Connect(Audio.Next)

        local prevB = Instance.new("TextButton")
        prevB.BackgroundTransparency = 1
        prevB.Position = UDim2.new(0, 240, 0, 61)
        prevB.Size = UDim2.new(0, 28, 0, 28)
        prevB.Font = Enum.Font.GothamBold
        prevB.TextSize = 14
        prevB.TextColor3 = Color3.new(1, 1, 1)
        prevB.Text = "⏮️"
        prevB.Parent = box
        prevB.MouseButton1Click:Connect(Audio.Prev)

        local curTimeLbl = Instance.new("TextLabel")
        curTimeLbl.BackgroundTransparency = 1
        curTimeLbl.Position = UDim2.new(0, 12, 0, 102)
        curTimeLbl.Size = UDim2.new(0, 36, 0, 16)
        curTimeLbl.Font = Enum.Font.Gotham
        curTimeLbl.TextSize = 10
        curTimeLbl.TextXAlignment = Enum.TextXAlignment.Left
        curTimeLbl.TextColor3 = Color3.fromRGB(170, 180, 200)
        curTimeLbl.Text = "00:00"
        curTimeLbl.Parent = box

        local seekTrack = Instance.new("Frame")
        seekTrack.Position = UDim2.new(0, 52, 0, 108)
        seekTrack.Size = UDim2.new(1, -104, 0, 5)
        seekTrack.BackgroundColor3 = Color3.fromRGB(45, 54, 78)
        seekTrack.BorderSizePixel = 0
        seekTrack.Parent = box
        local stc = Instance.new("UICorner") stc.CornerRadius = UDim.new(1, 0) stc.Parent = seekTrack

        local seekFill = Instance.new("Frame")
        seekFill.Size = UDim2.new(0, 0, 1, 0)
        seekFill.BackgroundColor3 = Color3.fromRGB(0, 225, 255)
        seekFill.BorderSizePixel = 0
        seekFill.Parent = seekTrack
        local sfc = Instance.new("UICorner") sfc.CornerRadius = UDim.new(1, 0) sfc.Parent = seekFill

        local seekKnob = Instance.new("Frame")
        seekKnob.AnchorPoint = Vector2.new(0.5, 0.5)
        seekKnob.Position = UDim2.new(0, 0, 0.5, 0)
        seekKnob.Size = UDim2.new(0, 11, 0, 11)
        seekKnob.BackgroundColor3 = Color3.fromRGB(0, 230, 255)
        seekKnob.BorderSizePixel = 0
        seekKnob.Parent = seekTrack
        local skc = Instance.new("UICorner") skc.CornerRadius = UDim.new(1, 0) skc.Parent = seekKnob

        local totTimeLbl = Instance.new("TextLabel")
        totTimeLbl.BackgroundTransparency = 1
        totTimeLbl.Position = UDim2.new(1, -48, 0, 102)
        totTimeLbl.Size = UDim2.new(0, 36, 0, 16)
        totTimeLbl.Font = Enum.Font.Gotham
        totTimeLbl.TextSize = 10
        totTimeLbl.TextXAlignment = Enum.TextXAlignment.Right
        totTimeLbl.TextColor3 = Color3.fromRGB(170, 180, 200)
        totTimeLbl.Text = "00:00"
        totTimeLbl.Parent = box

        local seekDrag = false
        local function seekFromX(ax)
            local rel = math.clamp((ax - seekTrack.AbsolutePosition.X) / math.max(seekTrack.AbsoluteSize.X, 1), 0, 1)
            seekFill.Size = UDim2.new(rel, 0, 1, 0)
            seekKnob.Position = UDim2.new(rel, 0, 0.5, 0)
            if Audio.Sound and Audio.Sound.TimeLength > 0 then
                Audio.Sound.TimePosition = rel * Audio.Sound.TimeLength
            end
        end
        seekTrack.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                seekDrag = true seekFromX(inp.Position.X)
            end
        end)

        local drag, dStart, sPos = false, nil, nil
        box.InputBegan:Connect(function(inp)
            if not volDrag and not seekDrag and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                drag = true dStart = inp.Position sPos = box.Position
            end
        end)
        Services.AddConn(Services.UserInputService.InputChanged:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
                if volDrag then
                    setVolFromX(inp.Position.X)
                elseif seekDrag then
                    seekFromX(inp.Position.X)
                elseif drag then
                    local d = inp.Position - dStart
                    local cam = Services.Workspace.CurrentCamera
                    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
                    local curAbs = Vector2.new(sPos.X.Offset + d.X, sPos.Y.Offset + d.Y)
                    if sPos.X.Scale ~= 0 or sPos.Y.Scale ~= 0 then
                        curAbs = Vector2.new(sPos.X.Scale * vp.X + sPos.X.Offset + d.X, sPos.Y.Scale * vp.Y + sPos.Y.Offset + d.Y)
                    end
                    local cx = math.clamp(curAbs.X, 8, math.max(8, vp.X - box.AbsoluteSize.X - 8))
                    local cy = math.clamp(curAbs.Y, 8, math.max(8, vp.Y - box.AbsoluteSize.Y - 8))
                    box.Position = UDim2.new(0, cx, 0, cy)
                end
            end
        end))
        Services.AddConn(Services.UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                drag = false volDrag = false seekDrag = false
            end
        end))

        local lastPosSec, lastLenSec = -1, -1
        Services.AddConn(Services.RunService.RenderStepped:Connect(function(dt)
            if not Audio.WatermarkVisible then return end
            if Audio.IsPlaying and cd and cd.Parent then
                cd.Rotation = (cd.Rotation + 90 * dt) % 360
            end
            if Audio.Sound and Audio.Sound.Parent and not seekDrag then
                local len = Audio.Sound.TimeLength
                local pos = Audio.Sound.TimePosition
                local pSec, lSec = math.floor(pos), math.floor(len)
                if pSec ~= lastPosSec then
                    lastPosSec = pSec
                    curTimeLbl.Text = formatTime(pos)
                end
                if lSec ~= lastLenSec then
                    lastLenSec = lSec
                    totTimeLbl.Text = formatTime(len)
                end
                if len > 0 and Audio.IsPlaying then
                    local ratio = math.clamp(pos / len, 0, 1)
                    seekFill.Size = UDim2.new(ratio, 0, 1, 0)
                    seekKnob.Position = UDim2.new(ratio, 0, 0.5, 0)
                end
            end
        end))

        Audio.WatermarkGui = sg
        Audio.CDDisc = cd
        Audio.WatermarkTitle = title
        Audio.WatermarkPlayBtn = playB
        Audio.WatermarkMuteBtn = muteB
        Audio.ShuffleBtn = shufB
        Audio.LoopBtn = loopB
        Audio.UpdateWatermark()
    end

    function Audio.Destroy()
        Audio.Stop()
        if Audio.WatermarkGui then Audio.WatermarkGui:Destroy() end
    end

    Audio.CreateWatermark()
    Hub.Audio = Audio
end

-- ============================================================================
-- [6] SAVE / LOAD CONFIG SYSTEM (SILENT AUTOSAVE + CUSTOM TRACKS)
-- ============================================================================
do
    local Services = Hub.Services
    local Config = {
        SchemaVersion = 3,
        File = "DSNPLO_VORTEX_Config.json",
        Running = true,
        _dirty = false,
        _loopStarted = false
    }

    function Config.MarkDirty()
        Config._dirty = true
    end

    local function buildPayload()
        local customTracks = {}
        if Hub.Audio and type(Hub.Audio.Tracks) == "table" then
            for _, tr in ipairs(Hub.Audio.Tracks) do
                if tr.Custom then
                    table.insert(customTracks, {
                        Name = tostring(tr.Name),
                        Id = tostring(tr.Id),
                        Custom = true
                    })
                end
            end
        end
        return {
            SchemaVersion = Config.SchemaVersion,
            Settings = Hub.Settings,
            Engine = Hub.Engine.State,
            CustomTracks = customTracks,
            Audio = Hub.Audio and {
                Enabled = Hub.Audio.Enabled,
                AutoNext = Hub.Audio.AutoNext,
                Volume = Hub.Audio.Volume,
                Speed = Hub.Audio.Speed,
                EffectMode = Hub.Audio.EffectMode,
                WatermarkVisible = Hub.Audio.WatermarkVisible,
                Shuffle = Hub.Audio.Shuffle,
                LoopSingle = Hub.Audio.LoopSingle,
                CurrentIndex = Hub.Audio.CurrentIndex
            } or nil
        }
    end

    function Config.SaveSilent()
        if not Hub.Potex.HasFileAPI() then return false end
        local ok, json = pcall(function() return Services.HttpService:JSONEncode(buildPayload()) end)
        if ok and json then
            return pcall(writefile, Config.File, json)
        end
        return false
    end

    function Config.Save()
        return Config.SaveSilent()
    end

    function Config.Load()
        if not Hub.Potex.HasFileAPI() then return false end
        local existsOk, exists = pcall(isfile, Config.File)
        if not existsOk or not exists then return false end
        local ok, raw = pcall(readfile, Config.File)
        if not ok or type(raw) ~= "string" or raw == "" then return false end
        local dOk, data = pcall(function() return Services.HttpService:JSONDecode(raw) end)
        if not dOk or type(data) ~= "table" then return false end

        if type(data.Settings) == "table" then
            for k, v in pairs(data.Settings) do
                if Hub.Settings[k] ~= nil then Hub.Settings[k] = v end
            end
        end
        if type(data.Engine) == "table" then
            for k, v in pairs(data.Engine) do
                if Hub.Engine.State[k] ~= nil then Hub.Engine.State[k] = v end
            end
        end
        if type(data.CustomTracks) == "table" and Hub.Audio then
            local existing = {}
            for _, tr in ipairs(Hub.Audio.Tracks) do
                existing[tostring(tr.Name) .. "|" .. tostring(tr.Id)] = true
            end
            for _, ctr in ipairs(data.CustomTracks) do
                if type(ctr) == "table" and ctr.Id then
                    local key = tostring(ctr.Name or "") .. "|" .. tostring(ctr.Id)
                    if not existing[key] then
                        table.insert(Hub.Audio.Tracks, {
                            Name = tostring(ctr.Name or "Custom"),
                            Id = tostring(ctr.Id),
                            Custom = true
                        })
                        existing[key] = true
                    end
                end
            end
        end
        if type(data.Audio) == "table" and Hub.Audio then
            for k, v in pairs(data.Audio) do
                if Hub.Audio[k] ~= nil then Hub.Audio[k] = v end
            end
            pcall(function()
                Hub.Audio.SetVolume(Hub.Audio.Volume)
                Hub.Audio.SetSpeed(Hub.Audio.Speed)
                Hub.Audio.SetWatermarkVisible(Hub.Audio.WatermarkVisible)
                Hub.Audio.UpdateWatermark()
            end)
        end
        if Hub.Potex and Hub.Potex.SetLogo then
            pcall(Hub.Potex.SetLogo, Hub.Settings.LogoIndex)
        end
        if Hub.UI and Hub.UI.SetSliderMax then
            pcall(Hub.UI.SetSliderMax, Hub.Settings.SliderMax)
        end
        if Hub.UI and Hub.UI.RefreshTrackSearch then
            pcall(Hub.UI.RefreshTrackSearch, Hub.UI.LastTrackQuery or "")
        end
        if Hub.UI and Hub.UI.ApplyTextSettings then
            pcall(Hub.UI.ApplyTextSettings)
        end
        Config._dirty = false
        return true
    end

    function Config.StartAutoSave(isActiveFn, isAutoSaveFn, saveFn)
        if Config._loopStarted then return end
        Config._loopStarted = true

        task.spawn(function()
            while Config.Running and isActiveFn() do
                task.wait(20)
                if Config.Running and isActiveFn() and isAutoSaveFn() and Config._dirty then
                    if saveFn() then
                        Config._dirty = false
                    end
                end
            end
        end)
    end

    Hub.Config = Config
end

-- ============================================================================
-- [7] MAIN UI (7 TABS + CUSTOM TRACKS + SEARCH + COPY ID)
-- ============================================================================
do
    local Services = Hub.Services
    local E = Hub.Engine
    local A = Hub.Audio
    local FONTS = { Enum.Font.Gotham, Enum.Font.SourceSans, Enum.Font.FredokaOne, Enum.Font.Code, Enum.Font.RobotoMono }
    local FONT_NAMES = { "Gotham", "SourceSans", "FredokaOne", "Code", "RobotoMono" }

    local UI = {
        Gui = nil,
        Main = nil,
        MobileGui = nil,
        Visible = true,
        Tabs = {},
        Pages = {},
        Translatables = {},
        ScalableSliders = {},
        LastTrackQuery = "",
        RefreshTrackSearch = nil
    }

    local function markDirty()
        if Hub.Config then Hub.Config.MarkDirty() end
    end

    local function corner(o, r)
        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r or 8) c.Parent = o return c
    end

    local function registerLabel(lbl, th, en)
        table.insert(Hub.TextLabels, lbl)
        if th and en then table.insert(UI.Translatables, { Lbl = lbl, TH = th, EN = en }) end
    end

    function UI.PruneLabels()
        local aliveLabels = {}
        for _, lbl in ipairs(Hub.TextLabels) do
            if lbl and lbl.Parent then
                table.insert(aliveLabels, lbl)
            end
        end
        Hub.TextLabels = aliveLabels

        local aliveTrans = {}
        for _, item in ipairs(UI.Translatables) do
            if item.Lbl and item.Lbl.Parent then
                table.insert(aliveTrans, item)
            end
        end
        UI.Translatables = aliveTrans
    end

    function UI.ApplyTextSettings()
        UI.PruneLabels()
        local f = FONTS[Hub.Settings.FontIndex] or Enum.Font.Gotham
        for _, lbl in ipairs(Hub.TextLabels) do
            if lbl and lbl.Parent then
                lbl.Font = f
                lbl.TextSize = Hub.Settings.TextSize
                lbl.TextStrokeTransparency = Hub.Settings.TextStroke and 0.2 or 1
                lbl.TextTransparency = 1 - math.clamp(Hub.Settings.TextOpacity, 0.1, 1)
            end
        end
        for _, item in ipairs(UI.Translatables) do
            if item.Lbl and item.Lbl.Parent then
                item.Lbl.Text = (Hub.Settings.Language == "TH") and item.TH or item.EN
            end
        end
    end

    function UI.Toggle()
        if UI.Main then
            UI.Visible = not UI.Visible
            UI.Main.Visible = UI.Visible
        end
    end

    local function addToggle(parent, th, en, def, cb)
        local st = def and true or false
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -10, 0, 34)
        row.BackgroundColor3 = Color3.fromRGB(28, 31, 44)
        row.BorderSizePixel = 0
        row.Parent = parent
        corner(row, 7)

        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1 lbl.Position = UDim2.new(0, 10, 0, 0) lbl.Size = UDim2.new(1, -70, 1, 0)
        lbl.Font = Enum.Font.GothamSemibold lbl.TextSize = 12 lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextColor3 = Color3.fromRGB(235, 240, 250) lbl.Text = th lbl.Parent = row
        registerLabel(lbl, th, en)

        local btn = Instance.new("TextButton")
        btn.AnchorPoint = Vector2.new(1, 0.5) btn.Position = UDim2.new(1, -8, 0.5, 0)
        btn.Size = UDim2.new(0, 48, 0, 22) btn.Font = Enum.Font.GothamBold btn.TextSize = 11
        btn.TextColor3 = Color3.new(1, 1, 1) btn.Parent = row
        corner(btn, 6)

        local function sync()
            btn.BackgroundColor3 = st and Color3.fromRGB(65, 195, 125) or Color3.fromRGB(68, 72, 90)
            btn.Text = st and "ON" or "OFF"
        end
        sync()
        btn.MouseButton1Click:Connect(function()
            st = not st
            sync()
            if cb then cb(st) end
            markDirty()
        end)
    end

    function UI.SetSliderMax(newMax)
        local n = math.clamp(math.floor(tonumber(newMax) or 600), 100, 9000000)
        Hub.Settings.SliderMax = n
        for _, s in ipairs(UI.ScalableSliders) do
            s.SetMax(n)
        end
        markDirty()
        return n
    end

    function UI.SetAllScalableValues(toMax)
        for _, s in ipairs(UI.ScalableSliders) do
            s.SetVal(toMax and (tonumber(Hub.Settings.SliderMax) or 600) or 0)
        end
        markDirty()
    end

    local function addSlider(parent, th, en, minV, maxV, defV, isFloat, cb, isScalable)
        local curMax = isScalable and (tonumber(Hub.Settings.SliderMax) or maxV) or maxV
        local val = math.clamp(defV, minV, curMax)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -10, 0, 48)
        row.BackgroundColor3 = Color3.fromRGB(28, 31, 44)
        row.BorderSizePixel = 0
        row.Parent = parent
        corner(row, 7)

        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1 lbl.Position = UDim2.new(0, 10, 0, 4) lbl.Size = UDim2.new(1, -110, 0, 18)
        lbl.Font = Enum.Font.GothamSemibold lbl.TextSize = 12 lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextColor3 = Color3.fromRGB(235, 240, 250) lbl.Text = th lbl.Parent = row
        registerLabel(lbl, th, en)

        local valLbl = Instance.new("TextLabel")
        valLbl.BackgroundTransparency = 1 valLbl.ZIndex = 2 valLbl.Position = UDim2.new(1, -105, 0, 4) valLbl.Size = UDim2.new(0, 95, 0, 18)
        valLbl.Font = Enum.Font.GothamBold valLbl.TextSize = 12 valLbl.TextXAlignment = Enum.TextXAlignment.Right
        valLbl.TextColor3 = Color3.fromRGB(95, 180, 255) valLbl.Text = tostring(val) valLbl.Parent = row

        local track = Instance.new("Frame")
        track.Position = UDim2.new(0, 12, 0, 29) track.Size = UDim2.new(1, -24, 0, 8)
        track.BackgroundColor3 = Color3.fromRGB(45, 50, 68) track.BorderSizePixel = 0 track.Parent = row
        corner(track, 4)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(math.clamp((val - minV) / math.max(curMax - minV, 1), 0, 1), 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(75, 160, 255) fill.BorderSizePixel = 0 fill.Parent = track
        corner(fill, 4)

        local dragging = false
        local function updateFromX(absX)
            local rel = math.clamp((absX - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            fill.Size = UDim2.new(rel, 0, 1, 0)
            local raw = minV + (curMax - minV) * rel
            val = isFloat and (math.floor(raw * 10) / 10) or math.floor(raw + 0.5)
            valLbl.Text = tostring(val)
            if cb then cb(val) end
            markDirty()
        end

        if isScalable then
            table.insert(UI.ScalableSliders, {
                SetMax = function(newMax)
                    curMax = math.max(minV + 1, newMax)
                    if val > curMax then
                        val = curMax
                        valLbl.Text = tostring(val)
                        if cb then cb(val) end
                    end
                    local rel = math.clamp((val - minV) / math.max(curMax - minV, 1), 0, 1)
                    fill.Size = UDim2.new(rel, 0, 1, 0)
                end,
                SetVal = function(newVal)
                    val = math.clamp(math.floor(tonumber(newVal) or 0), minV, curMax)
                    valLbl.Text = tostring(val)
                    local rel = math.clamp((val - minV) / math.max(curMax - minV, 1), 0, 1)
                    fill.Size = UDim2.new(rel, 0, 1, 0)
                    if cb then cb(val) end
                end
            })
        end

        track.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = true updateFromX(inp.Position.X)
            end
        end)
        Services.AddConn(Services.UserInputService.InputChanged:Connect(function(inp)
            if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                updateFromX(inp.Position.X)
            end
        end))
        Services.AddConn(Services.UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end))
    end

    local function addButton(parent, th, en, cb, col)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -10, 0, 32)
        btn.BackgroundColor3 = col or Color3.fromRGB(45, 95, 185)
        btn.Font = Enum.Font.GothamBold btn.TextSize = 12 btn.TextColor3 = Color3.new(1, 1, 1)
        btn.Text = th btn.Parent = parent corner(btn, 7)
        registerLabel(btn, th, en)
        btn.MouseButton1Click:Connect(function() if cb then cb() end end)
        return btn
    end

    local function addLabel(parent, th, en, col)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, -10, 0, 26) l.BackgroundColor3 = Color3.fromRGB(22, 25, 36)
        l.Font = Enum.Font.GothamBold l.TextSize = 12
        l.TextColor3 = col or Color3.fromRGB(145, 200, 255) l.Text = "  " .. th
        l.TextXAlignment = Enum.TextXAlignment.Left l.Parent = parent corner(l, 6)
        registerLabel(l, "  " .. th, en and ("  " .. en) or nil)
        return l
    end

    local p = Hub.Potex.GetHui()
    if p then
        local old = p:FindFirstChild("Vortex_MainUI")
        if old then old:Destroy() end
        local sg = Instance.new("ScreenGui")
        sg.Name = "Vortex_MainUI" sg.ResetOnSpawn = false sg.Parent = p

        local function getViewport()
            local cam = Services.Workspace.CurrentCamera
            return cam and cam.ViewportSize or Vector2.new(1280, 720)
        end

        local function clampPosOffset(absX, absY, w, h, margin)
            local vp = getViewport()
            local m = margin or 8
            local maxX = math.max(m, vp.X - w - m)
            local maxY = math.max(m, vp.Y - h - m)
            return math.clamp(absX, m, maxX), math.clamp(absY, m, maxY)
        end

        local isMob = Services.UserInputService.TouchEnabled and not Services.UserInputService.KeyboardEnabled
        local initW = isMob and 470 or 580
        local initH = isMob and 335 or 405
        local vp0 = getViewport()
        local initX, initY = clampPosOffset((vp0.X - initW) / 2, (vp0.Y - initH) / 2, initW, initH, 8)

        local main = Instance.new("Frame")
        main.AnchorPoint = Vector2.new(0, 0)
        main.Position = UDim2.new(0, initX, 0, initY)
        main.Size = UDim2.new(0, initW, 0, initH)
        main.ClipsDescendants = true
        main.BackgroundColor3 = Color3.fromRGB(16, 18, 26) main.BorderSizePixel = 0 main.Parent = sg
        corner(main, 12)
        local st = Instance.new("UIStroke") st.Color = Color3.fromRGB(85, 165, 255) st.Thickness = 1.5 st.Parent = main

        local top = Instance.new("Frame")
        top.Size = UDim2.new(1, 0, 0, 40) top.BackgroundColor3 = Color3.fromRGB(22, 25, 36) top.BorderSizePixel = 0 top.Parent = main
        corner(top, 12)
        local headerLogo = Instance.new("ImageLabel")
        headerLogo.AnchorPoint = Vector2.new(0, 0.5) headerLogo.Position = UDim2.new(0, 10, 0.5, 0)
        headerLogo.Size = UDim2.new(0, 26, 0, 26) headerLogo.BackgroundTransparency = 1
        headerLogo.ScaleType = Enum.ScaleType.Fit headerLogo.Image = Hub.Potex.GetLogoUrl() headerLogo.Visible = true headerLogo.Parent = top
        corner(headerLogo, 13)
        Hub.Potex.RegisterLogoTarget(headerLogo)

        local title = Instance.new("TextLabel")
        title.BackgroundTransparency = 1 title.Position = UDim2.new(0, 42, 0, 0) title.Size = UDim2.new(1, -80, 1, 0)
        title.Font = Enum.Font.GothamBold title.TextSize = 13 title.TextXAlignment = Enum.TextXAlignment.Left
        title.TextColor3 = Color3.new(1, 1, 1) title.Text = "☯DSNPLO HUB☯ x VORTEX DELTA HUB [2027.2 AIO]" title.Parent = top

        local xBtn = Instance.new("TextButton")
        xBtn.AnchorPoint = Vector2.new(1, 0.5) xBtn.Position = UDim2.new(1, -8, 0.5, 0) xBtn.Size = UDim2.new(0, 26, 0, 24)
        xBtn.BackgroundColor3 = Color3.fromRGB(205, 65, 75) xBtn.Font = Enum.Font.GothamBold xBtn.TextSize = 12
        xBtn.TextColor3 = Color3.new(1, 1, 1) xBtn.Text = "X" xBtn.Parent = top corner(xBtn, 6)
        xBtn.MouseButton1Click:Connect(UI.Toggle)

        local d, ds, sp = false, nil, nil
        top.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                d = true ds = i.Position sp = Vector2.new(main.AbsolutePosition.X, main.AbsolutePosition.Y)
            end
        end)
        Services.AddConn(Services.UserInputService.InputChanged:Connect(function(i)
            if d and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local delta = i.Position - ds
                local cx, cy = clampPosOffset(sp.X + delta.X, sp.Y + delta.Y, main.AbsoluteSize.X, main.AbsoluteSize.Y, 8)
                main.Position = UDim2.new(0, cx, 0, cy)
            end
        end))
        Services.AddConn(Services.UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then d = false end
        end))

        local MIN_W, MIN_H = 340, 240
        local MAX_W, MAX_H = 860, 620
        local resizeBtn = Instance.new("TextButton")
        resizeBtn.Name = "ResizeHandle"
        resizeBtn.AnchorPoint = Vector2.new(1, 1)
        resizeBtn.Position = UDim2.new(1, -2, 1, -2)
        resizeBtn.Size = UDim2.new(0, 22, 0, 22)
        resizeBtn.BackgroundColor3 = Color3.fromRGB(35, 42, 62)
        resizeBtn.BackgroundTransparency = 0.25
        resizeBtn.Text = "↘"
        resizeBtn.Font = Enum.Font.GothamBold
        resizeBtn.TextSize = 13
        resizeBtn.TextColor3 = Color3.fromRGB(0, 225, 255)
        resizeBtn.ZIndex = 10
        resizeBtn.Parent = main
        corner(resizeBtn, 6)

        local rDrag, rStart, rSize = false, nil, nil
        resizeBtn.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                rDrag = true rStart = i.Position rSize = main.AbsoluteSize
            end
        end)
        Services.AddConn(Services.UserInputService.InputChanged:Connect(function(i)
            if rDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local delta = i.Position - rStart
                local vp = getViewport()
                local limW = math.min(MAX_W, math.max(MIN_W, vp.X - main.AbsolutePosition.X - 8))
                local limH = math.min(MAX_H, math.max(MIN_H, vp.Y - main.AbsolutePosition.Y - 8))
                local newW = math.clamp(rSize.X + delta.X, MIN_W, limW)
                local newH = math.clamp(rSize.Y + delta.Y, MIN_H, limH)
                main.Size = UDim2.new(0, newW, 0, newH)
            end
        end))
        Services.AddConn(Services.UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then rDrag = false end
        end))

        local side = Instance.new("ScrollingFrame")
        side.Position = UDim2.new(0, 8, 0, 48) side.Size = UDim2.new(0, 132, 1, -56)
        side.BackgroundColor3 = Color3.fromRGB(22, 25, 36) side.BorderSizePixel = 0 side.ScrollBarThickness = 2
        side.AutomaticCanvasSize = Enum.AutomaticSize.Y side.CanvasSize = UDim2.new(0, 0, 0, 0) side.Parent = main
        corner(side, 8)
        local sl = Instance.new("UIListLayout") sl.Padding = UDim.new(0, 5) sl.HorizontalAlignment = Enum.HorizontalAlignment.Center sl.Parent = side
        local spad = Instance.new("UIPadding") spad.PaddingTop = UDim.new(0, 6) spad.PaddingBottom = UDim.new(0, 6) spad.Parent = side

        local content = Instance.new("Frame")
        content.Position = UDim2.new(0, 148, 0, 48) content.Size = UDim2.new(1, -156, 1, -56)
        content.BackgroundColor3 = Color3.fromRGB(20, 22, 32) content.BorderSizePixel = 0 content.Parent = main
        corner(content, 8)

        local function addTab(th, en)
            local page = Instance.new("ScrollingFrame")
            page.Size = UDim2.new(1, -10, 1, -10) page.Position = UDim2.new(0, 5, 0, 5)
            page.BackgroundTransparency = 1 page.ScrollBarThickness = 4 page.Visible = false
            page.AutomaticCanvasSize = Enum.AutomaticSize.Y page.CanvasSize = UDim2.new(0, 0, 0, 0) page.Parent = content
            local pl = Instance.new("UIListLayout") pl.Padding = UDim.new(0, 6) pl.Parent = page

            local tb = Instance.new("TextButton")
            tb.Size = UDim2.new(1, -10, 0, 30) tb.BackgroundColor3 = Color3.fromRGB(32, 36, 50)
            tb.Font = Enum.Font.GothamSemibold tb.TextSize = 11 tb.TextColor3 = Color3.fromRGB(220, 226, 240)
            tb.Text = th tb.Parent = side corner(tb, 6)
            registerLabel(tb, th, en)

            tb.MouseButton1Click:Connect(function()
                for _, pg in pairs(UI.Pages) do pg.Visible = false end
                for _, b in pairs(UI.Tabs) do b.BackgroundColor3 = Color3.fromRGB(32, 36, 50) end
                page.Visible = true
                tb.BackgroundColor3 = Color3.fromRGB(55, 120, 225)
            end)
            table.insert(UI.Pages, page)
            table.insert(UI.Tabs, tb)
            return page, tb
        end

        -- 1. HOME
        local homeP, homeB = addTab("Home", "Home")
        local lp = Services.GetLocalPlayer()
        if lp then
            local avatar = Instance.new("ImageLabel")
            avatar.Size = UDim2.new(0, 68, 0, 68) avatar.BackgroundColor3 = Color3.fromRGB(30, 34, 48)
            avatar.Parent = homeP corner(avatar, 10)
            task.spawn(function()
                local ok, img = pcall(function()
                    return Services.Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
                end)
                if ok and img and avatar and avatar.Parent then avatar.Image = img end
            end)
            addLabel(homeP, "ตัวละคร: " .. lp.DisplayName .. " (@" .. lp.Name .. ")", "Character: " .. lp.DisplayName)
        end
        local pingLbl = addLabel(homeP, "Ping: ... ms", "Ping: ... ms")
        local fpsLbl = addLabel(homeP, "FPS: ...", "FPS: ...")
        local ramLbl = addLabel(homeP, "RAM: ... MB", "RAM: ... MB")
        local srvLbl = addLabel(homeP, "ผู้เล่นใน Server: ...", "Players in Server: ...")

        local fpsCount, fpsLast = 0, os.clock()
        Services.AddConn(Services.RunService.RenderStepped:Connect(function()
            fpsCount = fpsCount + 1
            local now = os.clock()
            if now - fpsLast >= 0.5 then
                local fps = math.floor(fpsCount / (now - fpsLast))
                fpsCount, fpsLast = 0, now
                fpsLbl.Text = "  FPS: " .. tostring(fps)
                local ping = 0
                pcall(function() ping = math.floor(Services.Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
                pingLbl.Text = "  Ping: " .. tostring(ping) .. " ms"
                local ram = 0
                pcall(function() ram = math.floor(Services.Stats:GetTotalMemoryUsageMb()) end)
                ramLbl.Text = "  RAM: " .. tostring(ram) .. " MB"
                srvLbl.Text = string.format("  Server: %d / %d", #Services.Players:GetPlayers(), Services.Players.MaxPlayers)
            end
        end))

        -- 2. CHARACTER
        local charP = addTab("ตัวละคร", "Character")
        addToggle(charP, "เปิดใช้งานความเร็วเคลื่อนไหว", "Enable WalkSpeed", E.State.SpeedEnabled, function(s) E.State.SpeedEnabled = s end)
        addSlider(charP, "ความเร็วเคลื่อนไหว", "WalkSpeed", 0, 600, E.State.WalkSpeed, false, function(v) E.State.WalkSpeed = v end, true)
        addToggle(charP, "เปิดใช้งานความสูงกระโดด", "Enable JumpPower", E.State.JumpEnabled, function(s) E.State.JumpEnabled = s end)
        addSlider(charP, "ความสูงกระโดด", "JumpPower", 0, 600, E.State.JumpPower, false, function(v) E.State.JumpPower = v end, true)
        addToggle(charP, "บินอิสระ (Fly)", "Fly Mode", E.State.FlyEnabled, E.SetFly)
        addSlider(charP, "ความเร็วในการบิน", "Fly Speed", 0, 600, E.State.FlySpeed, false, function(v) E.State.FlySpeed = v end, true)
        addToggle(charP, "ล่องหน (ตัวเองเห็นเป็นสีเทา)", "Invisibility (Gray Local)", E.State.Invisible, E.SetInvisible)
        addToggle(charP, "กระโดดไม่จำกัด", "Infinite Jump", E.State.InfiniteJump, function(s) E.State.InfiniteJump = s end)
        addToggle(charP, "ทะลุ (กำแพง, พื้น, บล็อก)", "Noclip", E.State.Noclip, function(s) E.State.Noclip = s end)
        addToggle(charP, "สว่างทั้งแมพ (FullBright)", "FullBright", E.State.FullBright, E.SetFullBright)
        addToggle(charP, "กันหลุด AFK อัตโนมัติ", "Anti-AFK", E.State.AntiAFK, function(s) E.State.AntiAFK = s end)
        addToggle(charP, "โหมดเร่ง FPS (ลดแลค + คืนค่าได้)", "FPS Boost (Restorable)", E.State.FPSBoost, E.SetFPSBoost)
        local unlimLbl = addLabel(charP, "สถานะของของเรา: ปกติ", "Item Status: Normal", Color3.fromRGB(160, 215, 255))
        local function syncUnlimLabel()
            if E.State.UnlimitedItems then
                unlimLbl.Text = "  สถานะของของเรา: " .. E.UNLIMITED_DISPLAY
            else
                unlimLbl.Text = "  สถานะของของเรา: ปกติ"
            end
        end
        addToggle(charP, "ของของเราไม่จำกัด", "Unlimited Items", E.State.UnlimitedItems, function(s)
            E.SetUnlimitedItems(s)
            syncUnlimLabel()
        end)
        syncUnlimLabel()

        -- 3. TELEPORT
        local tpP = addTab("เทเลพอต", "Teleport")
        addSlider(tpP, "ความไกลของเทเลพอต", "Teleport Distance", 0, 600, E.State.TeleportDist, false, function(v) E.State.TeleportDist = v end, true)
        addButton(tpP, "เทเลพอตไปข้างหน้า", "Teleport Forward", E.TeleportForward)
        addButton(tpP, "เทเลพอตหลบหนี (ไม่ออกนอกแมพ)", "Escape Teleport (In-Map)", E.TeleportEscape, Color3.fromRGB(55, 145, 110))
        addButton(tpP, "เทเลพอตแบบสุ่ม (ไม่ออกนอกแมพ)", "Random Teleport (In-Map)", E.TeleportRandom, Color3.fromRGB(85, 115, 200))
        addLabel(tpP, "เทเลพอตไปหาผู้เล่นใน Server", "Teleport to Player")
        local playerListHolder = Instance.new("Frame")
        playerListHolder.Size = UDim2.new(1, 0, 0, 0)
        playerListHolder.AutomaticSize = Enum.AutomaticSize.Y
        playerListHolder.BackgroundTransparency = 1
        playerListHolder.Parent = tpP
        local plLayout = Instance.new("UIListLayout")
        plLayout.Padding = UDim.new(0, 6)
        plLayout.Parent = playerListHolder

        local function refreshPlayerButtons()
            for _, ch in ipairs(playerListHolder:GetChildren()) do
                if ch:IsA("GuiObject") then ch:Destroy() end
            end
            for _, plr in ipairs(Services.Players:GetPlayers()) do
                if plr ~= lp then
                    addButton(playerListHolder, "TP -> " .. plr.DisplayName, "TP -> " .. plr.DisplayName, function() E.TeleportToPlayer(plr) end, Color3.fromRGB(40, 58, 95))
                end
            end
            UI.PruneLabels()
            UI.ApplyTextSettings()
        end
        addButton(tpP, "รีเฟรชรายชื่อผู้เล่น (Refresh)", "Refresh Players", refreshPlayerButtons, Color3.fromRGB(55, 85, 130))
        refreshPlayerButtons()
        Services.AddConn(Services.Players.PlayerAdded:Connect(refreshPlayerButtons))
        Services.AddConn(Services.Players.PlayerRemoving:Connect(function() task.defer(refreshPlayerButtons) end))

        -- 4. ESP (มอง)
        local espP = addTab("มอง (ESP)", "ESP")
        addToggle(espP, "มองผู้เล่น (Player)", "ESP Players", E.State.ESPPlayer, function(s) E.State.ESPPlayer = s end)
        addSlider(espP, "ระยะมองผู้เล่น", "Player ESP Range", 0, 600, E.State.ESPPlayerRange, false, function(v) E.State.ESPPlayerRange = v end, true)
        addToggle(espP, "มองสิ่งของ / วัตถุ", "ESP Objects", E.State.ESPObject, function(s) E.State.ESPObject = s end)
        addSlider(espP, "ระยะมองสิ่งของ / วัตถุ", "Object ESP Range", 0, 600, E.State.ESPObjectRange, false, function(v) E.State.ESPObjectRange = v end, true)
        addToggle(espP, "บอกชื่อวัตถุและผู้เล่น", "Show Names", E.State.ESPShowName, function(s) E.State.ESPShowName = s end)
        addToggle(espP, "บอกระยะทางวัตถุและผู้เล่น", "Show Distance", E.State.ESPShowDist, function(s) E.State.ESPShowDist = s end)

        -- 5. MUSIC & SOUND (CUSTOM + SEARCH + COPY ID)
        local audioP = addTab("เพลงและเสียง", "Music & Audio")
        addToggle(audioP, "แสดงตัวเล่นเพลงลอย (Floating Player)", "Show Floating Music Player", A.WatermarkVisible, A.SetWatermarkVisible)
        addToggle(audioP, "เปิด/ปิด เพลงและเสียง", "Enable Audio", A.Enabled, function(s) A.Enabled = s if A.Sound then A.Sound.Volume = s and A.Volume or 0 end A.UpdateWatermark() end)
        addToggle(audioP, "ข้ามเพลงอัตโนมัติ", "Auto Next Track", A.AutoNext, function(s) A.AutoNext = s if A.Sound then A.Sound.Looped = not s end end)
        addSlider(audioP, "ความดังเพลง (%)", "Volume (%)", 0, 100, 60, false, function(v) A.SetVolume(v / 100) end)
        addSlider(audioP, "ความเร็วเพลง (x)", "Playback Speed", 0.5, 2.0, 1.0, true, A.SetSpeed)
        addButton(audioP, "เอฟเฟค: ปกติ (Normal)", "Effect: Normal", function() A.EffectMode = "Normal" A.ApplyEffects(A.Sound) markDirty() end)
        addButton(audioP, "เอฟเฟค: ก้อง (Reverb)", "Effect: Reverb", function() A.EffectMode = "Reverb" A.ApplyEffects(A.Sound) markDirty() end)
        addButton(audioP, "เอฟเฟค: เบสหนัก (Bass)", "Effect: Bass", function() A.EffectMode = "Bass" A.ApplyEffects(A.Sound) markDirty() end)
        addButton(audioP, "เล่น / หยุด (Play / Pause)", "Play / Pause", A.TogglePlay, Color3.fromRGB(55, 145, 110))
        addButton(audioP, "เพลงถัดไป >>", "Next Track >>", A.Next)
        addButton(audioP, "<< เพลงก่อนหน้า", "<< Prev Track", A.Prev)

        addLabel(audioP, "เพิ่มเพลง/เสียงลงลิสต์ (บันทึกเงียบอัตโนมัติ)", "Add Track (Silent AutoSave)")
        local nameInput = Instance.new("TextBox")
        nameInput.Size = UDim2.new(1, -10, 0, 32)
        nameInput.BackgroundColor3 = Color3.fromRGB(26, 30, 44)
        nameInput.Font = Enum.Font.Gotham
        nameInput.TextSize = 12
        nameInput.TextColor3 = Color3.new(1, 1, 1)
        nameInput.PlaceholderColor3 = Color3.fromRGB(140, 150, 175)
        nameInput.PlaceholderText = "ชื่อเพลง/เสียง (เช่น Space Love)"
        nameInput.Text = ""
        nameInput.ClearTextOnFocus = false
        nameInput.Parent = audioP
        corner(nameInput, 7)

        local idInput = Instance.new("TextBox")
        idInput.Size = UDim2.new(1, -10, 0, 32)
        idInput.BackgroundColor3 = Color3.fromRGB(26, 30, 44)
        idInput.Font = Enum.Font.Gotham
        idInput.TextSize = 12
        idInput.TextColor3 = Color3.new(1, 1, 1)
        idInput.PlaceholderColor3 = Color3.fromRGB(140, 150, 175)
        idInput.PlaceholderText = "ID หรือ rbxassetid://..."
        idInput.Text = ""
        idInput.ClearTextOnFocus = false
        idInput.Parent = audioP
        corner(idInput, 7)

        addButton(audioP, "เพิ่มเพลง & บันทึกเงียบ", "Add Track & Silent Save", function()
            if A.AddCustomTrack(nameInput.Text, idInput.Text) then
                nameInput.Text = ""
                idInput.Text = ""
                if UI.RefreshTrackSearch then UI.RefreshTrackSearch(UI.LastTrackQuery) end
            end
        end, Color3.fromRGB(0, 165, 135))

        addButton(audioP, "เล่นเพลง/เสียงจาก ID นี้ทันที", "Play This ID", function()
            A.PlayById(idInput.Text)
        end, Color3.fromRGB(0, 165, 220))
        addButton(audioP, "ผูก ID นี้กับเพลงที่เลือกอยู่", "Bind ID to Current Track", function()
            A.AssignIdToCurrent(idInput.Text)
        end, Color3.fromRGB(95, 90, 210))

        addLabel(audioP, "ค้นหาเพลง/เสียง (ชื่อ หรือ ID) + ก๊อป ID", "Search Tracks (Name/ID) & Copy ID")
        local searchBox = Instance.new("TextBox")
        searchBox.Size = UDim2.new(1, -10, 0, 32)
        searchBox.BackgroundColor3 = Color3.fromRGB(26, 30, 44)
        searchBox.Font = Enum.Font.Gotham
        searchBox.TextSize = 12
        searchBox.TextColor3 = Color3.new(1, 1, 1)
        searchBox.PlaceholderColor3 = Color3.fromRGB(140, 150, 175)
        searchBox.PlaceholderText = "พิมพ์ชื่อเพลง หรือ ID..."
        searchBox.Text = ""
        searchBox.ClearTextOnFocus = false
        searchBox.Parent = audioP
        corner(searchBox, 7)

        local resultHolder = Instance.new("Frame")
        resultHolder.Size = UDim2.new(1, -10, 0, 0)
        resultHolder.AutomaticSize = Enum.AutomaticSize.Y
        resultHolder.BackgroundTransparency = 1
        resultHolder.Parent = audioP
        local resLayout = Instance.new("UIListLayout")
        resLayout.Padding = UDim.new(0, 5)
        resLayout.Parent = resultHolder

        function UI.RefreshTrackSearch(q)
            UI.LastTrackQuery = tostring(q or "")
            for _, ch in ipairs(resultHolder:GetChildren()) do
                if ch:IsA("GuiObject") then ch:Destroy() end
            end
            for _, item in ipairs(A.SearchTracks(UI.LastTrackQuery)) do
                local tr = item.track
                local numId = A.ExtractNumericId(tr.Id)
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 34)
                row.BackgroundColor3 = Color3.fromRGB(28, 32, 48)
                row.BorderSizePixel = 0
                row.Parent = resultHolder
                corner(row, 6)

                local playBtn = Instance.new("TextButton")
                playBtn.Size = UDim2.new(0.73, -4, 1, 0)
                playBtn.Position = UDim2.new(0, 0, 0, 0)
                playBtn.BackgroundColor3 = Color3.fromRGB(36, 46, 72)
                playBtn.Font = Enum.Font.GothamSemibold
                playBtn.TextSize = 11
                playBtn.TextTruncate = Enum.TextTruncate.AtEnd
                playBtn.TextXAlignment = Enum.TextXAlignment.Left
                playBtn.TextColor3 = Color3.new(1, 1, 1)
                playBtn.Text = string.format("  %s  |  %s", tostring(tr.Name), tostring(numId))
                playBtn.Parent = row
                corner(playBtn, 6)
                playBtn.MouseButton1Click:Connect(function() A.PlayIndex(item.index) end)

                local copyBtn = Instance.new("TextButton")
                copyBtn.Size = UDim2.new(0.27, 0, 1, 0)
                copyBtn.Position = UDim2.new(0.73, 0, 0, 0)
                copyBtn.BackgroundColor3 = Color3.fromRGB(0, 155, 195)
                copyBtn.Font = Enum.Font.GothamBold
                copyBtn.TextSize = 11
                copyBtn.TextColor3 = Color3.new(1, 1, 1)
                copyBtn.Text = "Copy ID"
                copyBtn.Parent = row
                corner(copyBtn, 6)
                copyBtn.MouseButton1Click:Connect(function()
                    Hub.Potex.Copy(numId)
                    copyBtn.Text = "Copied!"
                    task.delay(1.0, function()
                        if copyBtn and copyBtn.Parent then copyBtn.Text = "Copy ID" end
                    end)
                end)
            end
            UI.PruneLabels()
        end

        searchBox:GetPropertyChangedSignal("Text"):Connect(function()
            UI.RefreshTrackSearch(searchBox.Text)
        end)
        UI.RefreshTrackSearch("")

        -- 6. SETTINGS & MORE
        local setP = addTab("ตั้งค่าและเพิ่มเติม", "Settings")
        addButton(setP, "สลับภาษา: ไทย / English", "Switch Language: TH / EN", function()
            Hub.Settings.Language = (Hub.Settings.Language == "TH") and "EN" or "TH"
            UI.ApplyTextSettings()
            markDirty()
        end)
        addButton(setP, "เปลี่ยนฟอนต์ตัวหนังสือ", "Cycle Font Style", function()
            Hub.Settings.FontIndex = (Hub.Settings.FontIndex % #FONTS) + 1
            UI.ApplyTextSettings()
            markDirty()
            Hub.Notify.Show("Font", FONT_NAMES[Hub.Settings.FontIndex])
        end)
        addSlider(setP, "ขนาดตัวหนังสือ", "Text Size", 10, 18, Hub.Settings.TextSize, false, function(v)
            Hub.Settings.TextSize = v UI.ApplyTextSettings()
        end)
        addToggle(setP, "เอฟเฟคขอบตัวหนังสือ", "Text Stroke Effect", Hub.Settings.TextStroke, function(s)
            Hub.Settings.TextStroke = s UI.ApplyTextSettings()
        end)
        addToggle(setP, "ความหนาตัวหนังสือ (Bold)", "Bold Font Weight", Hub.Settings.BoldText, function(s)
            Hub.Settings.BoldText = s
            Hub.Settings.FontIndex = s and 1 or 2
            UI.ApplyTextSettings()
        end)
        addSlider(setP, "ความชัดตัวหนังสือ (%)", "Text Opacity (%)", 20, 100, 100, false, function(v)
            Hub.Settings.TextOpacity = v / 100 UI.ApplyTextSettings()
        end)
        addToggle(setP, "บันทึกอัตโนมัติแบบเงียบ (ไม่มีแจ้งเตือน)", "Silent AutoSave", Hub.Settings.SilentAutoSave, function(s)
            Hub.Settings.SilentAutoSave = s
        end)
        addToggle(setP, "เปิดใช้งาน AutoSave", "Auto Save", Hub.Settings.AutoSave, function(s) Hub.Settings.AutoSave = s end)
        addToggle(setP, "โหลดอัตโนมัติ", "Auto Load", Hub.Settings.AutoLoad, function(s) Hub.Settings.AutoLoad = s end)

        addLabel(setP, "ตั้งค่าค่าสูงสุดของสไลเดอร์ (สูงสุด 9,000,000)", "Slider Max Limit (Up to 9,000,000)")
        local maxBox = Instance.new("TextBox")
        maxBox.Size = UDim2.new(1, -10, 0, 34)
        maxBox.BackgroundColor3 = Color3.fromRGB(26, 30, 44)
        maxBox.Font = Enum.Font.Gotham
        maxBox.TextSize = 12
        maxBox.TextColor3 = Color3.new(1, 1, 1)
        maxBox.PlaceholderColor3 = Color3.fromRGB(140, 150, 175)
        maxBox.PlaceholderText = "ใส่ค่าสูงสุดของสไลเดอร์ (100 - 9000000)"
        maxBox.Text = tostring(Hub.Settings.SliderMax or 600)
        maxBox.ClearTextOnFocus = false
        maxBox.Parent = setP
        corner(maxBox, 7)

        local function applyCustomMax(n)
            local applied = UI.SetSliderMax(n)
            maxBox.Text = tostring(applied)
            Hub.Notify.Show("Slider Max", "ตั้งค่าสูงสุดสไลเดอร์เป็น " .. tostring(applied) .. " แล้ว", Color3.fromRGB(0, 210, 255))
        end

        addButton(setP, "ใช้ค่าสูงสุดที่กรอกนี้", "Apply Custom Max", function() applyCustomMax(maxBox.Text) end, Color3.fromRGB(0, 165, 220))
        addButton(setP, "ค่าสูงสุด: 600 (มาตรฐาน)", "Preset Max: 600", function() applyCustomMax(600) end)
        addButton(setP, "ค่าสูงสุด: 5,000", "Preset Max: 5,000", function() applyCustomMax(5000) end)
        addButton(setP, "ค่าสูงสุด: 50,000", "Preset Max: 50,000", function() applyCustomMax(50000) end)
        addButton(setP, "ค่าสูงสุด: 500,000", "Preset Max: 500,000", function() applyCustomMax(500000) end)
        addButton(setP, "ค่าสูงสุด: 9,000,000 (9 ล้าน)", "Preset Max: 9,000,000", function() applyCustomMax(9000000) end, Color3.fromRGB(145, 75, 225))

        local minMaxRow = Instance.new("Frame")
        minMaxRow.Size = UDim2.new(1, -10, 0, 34)
        minMaxRow.BackgroundTransparency = 1
        minMaxRow.Parent = setP

        local leftMinBtn = Instance.new("TextButton")
        leftMinBtn.Size = UDim2.new(0.49, 0, 1, 0)
        leftMinBtn.Position = UDim2.new(0, 0, 0, 0)
        leftMinBtn.BackgroundColor3 = Color3.fromRGB(55, 75, 115)
        leftMinBtn.Font = Enum.Font.GothamBold leftMinBtn.TextSize = 11 leftMinBtn.TextColor3 = Color3.new(1, 1, 1)
        leftMinBtn.Text = "ปรับค่าเป็น 0 (ต่ำสุด)" leftMinBtn.Parent = minMaxRow corner(leftMinBtn, 7)
        registerLabel(leftMinBtn, "ปรับค่าเป็น 0 (ต่ำสุด)", "Set All 0 (Min)")
        leftMinBtn.MouseButton1Click:Connect(function()
            UI.SetAllScalableValues(false)
            Hub.Notify.Show("Sliders", "ปรับค่าสไลเดอร์ทั้งหมดเป็น 0 (ต่ำสุด) แล้ว", Color3.fromRGB(95, 185, 255))
        end)

        local rightMaxBtn = Instance.new("TextButton")
        rightMaxBtn.Size = UDim2.new(0.49, 0, 1, 0)
        rightMaxBtn.Position = UDim2.new(0.51, 0, 0, 0)
        rightMaxBtn.BackgroundColor3 = Color3.fromRGB(0, 165, 220)
        rightMaxBtn.Font = Enum.Font.GothamBold rightMaxBtn.TextSize = 11 rightMaxBtn.TextColor3 = Color3.new(1, 1, 1)
        rightMaxBtn.Text = "ปรับค่าเป็นสูงสุด (Max)" rightMaxBtn.Parent = minMaxRow corner(rightMaxBtn, 7)
        registerLabel(rightMaxBtn, "ปรับค่าเป็นสูงสุด (Max)", "Set All Max")
        rightMaxBtn.MouseButton1Click:Connect(function()
            UI.SetAllScalableValues(true)
            Hub.Notify.Show("Sliders", "ปรับค่าสไลเดอร์ทั้งหมดเป็นสูงสุด (" .. tostring(Hub.Settings.SliderMax) .. ") แล้ว", Color3.fromRGB(0, 225, 255))
        end)

        addLabel(setP, "เลือกโลโก้ค่าย (เปลี่ยนพร้อมกันทุกจุด)", "Select Hub Logo (All UI)")
        addButton(setP, "ใช้โลโก้ 1 (Logo 1)", "Use Logo 1", function() Hub.Potex.SetLogo(1) Hub.Notify.Show("Logo", "เปลี่ยนทุกจุดเป็นโลโก้ 1 แล้ว", Color3.fromRGB(0, 210, 255)) end, Color3.fromRGB(40, 110, 195))
        addButton(setP, "ใช้โลโก้ 2 (Logo 2)", "Use Logo 2", function() Hub.Potex.SetLogo(2) Hub.Notify.Show("Logo", "เปลี่ยนทุกจุดเป็นโลโก้ 2 แล้ว", Color3.fromRGB(110, 90, 210)) end, Color3.fromRGB(95, 75, 185))
        addButton(setP, "ใช้โลโก้ 3 (Logo 3)", "Use Logo 3", function() Hub.Potex.SetLogo(3) Hub.Notify.Show("Logo", "เปลี่ยนทุกจุดเป็นโลโก้ 3 แล้ว", Color3.fromRGB(0, 185, 155)) end, Color3.fromRGB(40, 145, 125))

        -- 7. NEWS & SOCIALS
        local newsP = addTab("ติดตามข่าวสาร", "News & Socials")
        addLabel(newsP, "☯DSNPLO HUB☯ & VORTEX DELTA HUB (2027.2 AIO)", "☯DSNPLO HUB☯ & VORTEX DELTA HUB (2027.2 AIO)", Color3.fromRGB(120, 210, 255))
        addButton(newsP, "Discord: " .. Hub.Discord, "Copy Discord Link", function()
            Hub.Potex.Copy(Hub.Discord)
            Hub.Notify.Show("Discord", "คัดลอกลิงก์แล้ว!", Color3.fromRGB(88, 101, 242))
        end, Color3.fromRGB(88, 101, 242))
        addButton(newsP, "TikTok: " .. Hub.TikTok, "Copy TikTok Link", function()
            Hub.Potex.Copy(Hub.TikTok)
            Hub.Notify.Show("TikTok", "คัดลอกลิงก์แล้ว!", Color3.fromRGB(235, 65, 115))
        end, Color3.fromRGB(190, 45, 95))

        homeP.Visible = true
        homeB.BackgroundColor3 = Color3.fromRGB(55, 120, 225)
        UI.Gui, UI.Main = sg, main

        -- Floating Camp Logo Ball
        do
            local mOld = p:FindFirstChild("Vortex_MobileToggle")
            if mOld then mOld:Destroy() end
            local mSg = Instance.new("ScreenGui")
            mSg.Name = "Vortex_MobileToggle"
            mSg.ResetOnSpawn = false
            mSg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            mSg.Parent = p

            local tb = Instance.new("TextButton")
            tb.Size = UDim2.new(0, 52, 0, 52)
            tb.Position = UDim2.new(0, 16, 0.35, 0)
            tb.BackgroundColor3 = Color3.fromRGB(16, 20, 34)
            tb.Text = ""
            tb.AutoButtonColor = false
            tb.Parent = mSg
            corner(tb, 26)

            local mLogo = Instance.new("ImageLabel")
            mLogo.AnchorPoint = Vector2.new(0.5, 0.5)
            mLogo.Position = UDim2.new(0.5, 0, 0.5, 0)
            mLogo.Size = UDim2.new(1, -6, 1, -6)
            mLogo.BackgroundTransparency = 1
            mLogo.ScaleType = Enum.ScaleType.Fit
            mLogo.Image = Hub.Potex.GetLogoUrl()
            mLogo.Visible = true
            mLogo.Parent = tb
            corner(mLogo, 24)
            Hub.Potex.RegisterLogoTarget(mLogo)

            local ms = Instance.new("UIStroke")
            ms.Color = Color3.new(1, 1, 1)
            ms.Thickness = 2
            ms.Parent = tb
            local msGrad = Instance.new("UIGradient")
            msGrad.Color = ColorSequence.new(Color3.fromRGB(0, 225, 255), Color3.fromRGB(145, 95, 255))
            msGrad.Rotation = 45
            msGrad.Parent = ms

            local mDrag, mStart, mPos, mMoved = false, nil, nil, false
            tb.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    mDrag = true mMoved = false mStart = inp.Position mPos = tb.Position
                end
            end)
            Services.AddConn(Services.UserInputService.InputChanged:Connect(function(inp)
                if mDrag and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement) then
                    local delta = inp.Position - mStart
                    if delta.Magnitude > 6 then mMoved = true end
                    local vp = getViewport()
                    local baseAbsX = mPos.X.Scale * vp.X + mPos.X.Offset
                    local baseAbsY = mPos.Y.Scale * vp.Y + mPos.Y.Offset
                    local cx, cy = clampPosOffset(baseAbsX + delta.X, baseAbsY + delta.Y, tb.AbsoluteSize.X, tb.AbsoluteSize.Y, 8)
                    tb.Position = UDim2.new(0, cx, 0, cy)
                end
            end))
            Services.AddConn(Services.UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    mDrag = false
                end
            end))
            tb.MouseButton1Click:Connect(function()
                if not mMoved then UI.Toggle() end
            end)
            UI.MobileGui = mSg
        end

        Services.AddConn(Services.UserInputService.InputBegan:Connect(function(i, gp)
            if not gp and i.KeyCode == Enum.KeyCode.RightShift then UI.Toggle() end
        end))
    end
    Hub.UI = UI
end

-- ============================================================================
-- [8] BOOTSTRAP & SHUTDOWN
-- ============================================================================
if Hub.Config then
    if Hub.Settings.AutoLoad then
        pcall(Hub.Config.Load)
    end
    if Hub.UI and Hub.UI.RefreshTrackSearch then
        pcall(Hub.UI.RefreshTrackSearch, Hub.UI.LastTrackQuery or "")
    end
    if Hub.UI and Hub.UI.ApplyTextSettings then
        pcall(Hub.UI.ApplyTextSettings)
    end
    Hub.Config.StartAutoSave(
        function() return Hub.Active end,
        function() return Hub.Settings.AutoSave end,
        function()
            if Hub.Settings.SilentAutoSave then
                return Hub.Config.SaveSilent()
            end
            return Hub.Config.Save()
        end
    )
end

do
    local End = {}
    function End.Shutdown()
        Hub.Active = false
        if Hub.Config then Hub.Config.Running = false end
        if Hub.Engine then
            pcall(function() Hub.Engine.SetInvisible(false) end)
            pcall(function() Hub.Engine.SetFly(false) end)
            pcall(function() Hub.Engine.SetFullBright(false) end)
            pcall(function() Hub.Engine.SetFPSBoost(false) end)
            pcall(function() Hub.Engine.SetUnlimitedItems(false) end)
            Hub.Engine.State.ESPPlayer = false
            Hub.Engine.State.ESPObject = false
        end
        if Hub.Audio then pcall(Hub.Audio.Destroy) end
        if Hub.UI and Hub.UI.Gui then Hub.UI.Gui:Destroy() end
        if Hub.UI and Hub.UI.MobileGui then Hub.UI.MobileGui:Destroy() end
        if Hub.Notify then pcall(Hub.Notify.Destroy) end
        Registry.DisconnectAll()
        env.DSNPLO_VortexHub = nil
    end
    Hub.End = End
end

Hub.Notify.Show("☯DSNPLO HUB☯ & VORTEX DELTA [2027.2]", "พร้อมใช้งานบน " .. Hub.Potex.GetExecutor(), Color3.fromRGB(65, 205, 130))
return Hub