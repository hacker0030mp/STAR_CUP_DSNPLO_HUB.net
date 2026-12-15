--[[
================================================================================
  ☯DSNPLO HUB☯ & VORTEX DELTA HUB — DELTA EXCLUSIVE EDITION
  Target Executor : Delta Executor (Android / iOS / Windows)
  Language        : Lua / Luau (Self-Contained Single Script)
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

local Hub = {
    Name = "☯DSNPLO HUB☯ x VORTEX DELTA HUB",
    Version = "4.0.0-DELTA",
    Discord = "https://discord.gg/XPQePu42kH",
    TikTok = "https://tiktok.com/@yin_yang_hub_olivia",
    Active = true,
    Connections = {},
    TextLabels = {},
    Settings = {
        Language = "TH", -- "TH" or "EN"
        FontIndex = 1,
        TextSize = 12,
        TextStroke = false,
        BoldText = true,
        TextOpacity = 1.0,
        AutoSave = true,
        AutoLoad = true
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
    Hub.Potex = Potex
end

-- ============================================================================
-- [2] SERVICES
-- ============================================================================
do
    local Services = {
        Players = game:GetService("Players"),
        RunService = game:GetService("RunService"),
        UserInputService = game:GetService("UserInputService"),
        TweenService = game:GetService("TweenService"),
        HttpService = game:GetService("HttpService"),
        SoundService = game:GetService("SoundService"),
        Workspace = game:GetService("Workspace"),
        Stats = game:GetService("Stats"),
        Lighting = game:GetService("Lighting")
    }
    function Services.GetLocalPlayer() return Services.Players.LocalPlayer end
    function Services.AddConn(c) if c then table.insert(Hub.Connections, c) end return c end
    Hub.Services = Services
end

-- ============================================================================
-- [3] NOTIFICATIONS
-- ============================================================================
do
    local Services = Hub.Services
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

    function Notify.Show(title, msg, color)
        local h = ensure()
        if not h then return end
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
        b.BackgroundTransparency = 1 t.ZIndex = 2 b.Position = UDim2.new(0, 10, 0, 24) b.Size = UDim2.new(1, -20, 0, 24)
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
-- [4] CHARACTER, MOVEMENT, TELEPORT & ESP ENGINE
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
            ESPShowDist = true
        },
        PlayerESP = {},
        ObjectESP = {},
        _origColors = {}
    }

    local function getHum()
        local lp = Services.GetLocalPlayer()
        return lp and lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
    end
    local function getRoot()
        local lp = Services.GetLocalPlayer()
        local c = lp and lp.Character
        return c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart)
    end

    -- Respawn Resilience & Memory Leak Cleanup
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

    -- Movement & Noclip Loop
    Services.AddConn(Services.RunService.Heartbeat:Connect(function()
        local hum = getHum()
        if hum then
            if Engine.State.SpeedEnabled then hum.WalkSpeed = Engine.State.WalkSpeed end
            if Engine.State.JumpEnabled then
                hum.UseJumpPower = true
                hum.JumpPower = Engine.State.JumpPower
            end
        end
    end))

    Services.AddConn(Services.RunService.Stepped:Connect(function()
        if not Engine.State.Noclip then return end
        local lp = Services.GetLocalPlayer()
        local char = lp and lp.Character
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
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
        Engine.State.Invisible = on
        local lp = Services.GetLocalPlayer()
        local char = lp and lp.Character
        if not char then return end
        for _, v in ipairs(char:GetDescendants()) do
            if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then
                if on then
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
                v.Transparency = on and 0.7 or 0
            end
        end
    end

    -- Map-Safe Ground Finder (stays inside map bounds)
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

    -- ESP Updater (Players + Objects)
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

    local espTimer, objScanTimer = 0, 0
    Services.AddConn(Services.RunService.Heartbeat:Connect(function(dt)
        espTimer = espTimer + dt
        objScanTimer = objScanTimer + dt
        if espTimer < 0.25 then return end
        espTimer = 0

        local lp = Services.GetLocalPlayer()
        local myRoot = getRoot()

        -- Player ESP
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

        -- Object ESP (Throttled scan every 1.5s to prevent lag on large maps)
        if not Engine.State.ESPObject then
            if next(Engine.ObjectESP) then clearESPTable(Engine.ObjectESP) Engine.ObjectESP = {} end
        elseif objScanTimer >= 1.5 then
            objScanTimer = 0
            for _, obj in ipairs(Services.Workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector") or (obj:IsA("Tool") and not obj:IsDescendantOf(lp.Character or Services.Workspace)) then
                    local target = obj:IsA("Tool") and (obj:FindFirstChild("Handle") or obj) or obj.Parent
                    if target and target:IsA("BasePart") and myRoot then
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
    end))

    Hub.Engine = Engine
end

-- ============================================================================
-- [5] MUSIC & AUDIO ENGINE (34 TRACKS + HALF-CD SPINNING WATERMARK)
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
        WatermarkGui = nil,
        CDDisc = nil,
        WatermarkTitle = nil,
        WatermarkPlayBtn = nil,
        WatermarkMuteBtn = nil,
        -- ใส่ ID เพลงจริงแทนที่ "00000000" ได้เลย (ใส่ตัวเลข ID ล้วน หรือ rbxassetid://... ก็ได้)
        Tracks = {
            { Name = "NOPE-DSNPLO_HUB-1",  Id = "110068178614777", FilePath = "all song/NOPE-DSNPLO_HUB-1" },
            { Name = "NOPE-DSNPLO_HUB-2",  Id = "78064284065456", FilePath = "all song/NOPE-DSNPLO_HUB-2" },
            { Name = "NOPE-DSNPLO_HUB-3",  Id = "105866311110793", FilePath = "all song/NOPE-DSNPLO_HUB-3" },
            { Name = "NOPE-DSNPLO_HUB-4",  Id = "87580990081288", FilePath = "all song/NOPE-DSNPLO_HUB-4" },
            { Name = "NOPE-DSNPLO_HUB-5",  Id = "00000000", FilePath = "all song/NOPE-DSNPLO_HUB-5" },
            -- หมายเลข 6 ยกเลิก
            { Name = "NOPE-DSNPLO_HUB-7",  Id = "105176598027770", FilePath = "all song/NOPE-DSNPLO_HUB-7" },
            { Name = "NOPE-DSNPLO_HUB-8",  Id = "88765113685718", FilePath = "all song/NOPE-DSNPLO_HUB-8" },
            { Name = "NOPE-DSNPLO_HUB-9",  Id = "106825712948501", FilePath = "all song/NOPE-DSNPLO_HUB-9" },
            { Name = "NOPE-DSNPLO_HUB-10", Id = "74720864771357", FilePath = "all song/NOPE-DSNPLO_HUB-10" },
            { Name = "NOPE-DSNPLO_HUB-11", Id = "81588484235927", FilePath = "all song/NOPE-DSNPLO_HUB-11" },
            { Name = "NOPE-DSNPLO_HUB-12", Id = "133947653055306", FilePath = "all song/NOPE-DSNPLO_HUB-12" },
            { Name = "NOPE-DSNPLO_HUB-13", Id = "80451682067405", FilePath = "all song/NOPE-DSNPLO_HUB-13" },
            { Name = "NOPE-DSNPLO_HUB-14", Id = "97198795888538", FilePath = "all song/NOPE-DSNPLO_HUB-14" },
            { Name = "NOPE-DSNPLO_HUB-15", Id = "71893896906222", FilePath = "all song/NOPE-DSNPLO_HUB-15" },
            { Name = "NOPE-DSNPLO_HUB-16", Id = "102454055304084", FilePath = "all song/NOPE-DSNPLO_HUB-16" },
            { Name = "NOPE-DSNPLO_HUB-17", Id = "94211563465177", FilePath = "all song/NOPE-DSNPLO_HUB-17" },
            { Name = "NOPE-DSNPLO_HUB-18", Id = "126348484265941", FilePath = "all song/NOPE-DSNPLO_HUB-18" },
            { Name = "NOPE-DSNPLO_HUB-19", Id = "117911123003329", FilePath = "all song/NOPE-DSNPLO_HUB-19" },
            { Name = "NOPE-DSNPLO_HUB-20", Id = "84429452526272", FilePath = "all song/NOPE-DSNPLO_HUB-20" },
            { Name = "NOPE-DSNPLO_HUB-21", Id = "112604765636629", FilePath = "all song/NOPE-DSNPLO_HUB-21" },
            { Name = "NOPE-DSNPLO_HUB-22", Id = "74909060790072", FilePath = "all song/NOPE-DSNPLO_HUB-22" },
            { Name = "NOPE-DSNPLO_HUB-23", Id = "72707891797690", FilePath = "all song/NOPE-DSNPLO_HUB-23" },
            { Name = "NOPE-DSNPLO_HUB-24", Id = "112288770947117", FilePath = "all song/NOPE-DSNPLO_HUB-24" },
            { Name = "NOPE-DSNPLO_HUB-25", Id = "119680000846544", FilePath = "all song/NOPE-DSNPLO_HUB-25" },
            { Name = "NOPE-DSNPLO_HUB-26", Id = "127204351988390", FilePath = "all song/NOPE-DSNPLO_HUB-26" },
            { Name = "NOPE-DSNPLO_HUB-27", Id = "74753569806380", FilePath = "all song/NOPE-DSNPLO_HUB-27" },
            { Name = "NOPE-DSNPLO_HUB-28", Id = "134959364864556", FilePath = "all song/NOPE-DSNPLO_HUB-28" },
            { Name = "NOPE-DSNPLO_HUB-29", Id = "107486711064374", FilePath = "all song/NOPE-DSNPLO_HUB-29" },
            { Name = "NOPE-DSNPLO_HUB-30", Id = "77358754364722", FilePath = "all song/NOPE-DSNPLO_HUB-30" },
            { Name = "NOPE-DSNPLO_HUB-31", Id = "77458111788429", FilePath = "all song/NOPE-DSNPLO_HUB-31" },
            { Name = "NOPE-DSNPLO_HUB-32", Id = "109699678262923", FilePath = "all song/NOPE-DSNPLO_HUB-32" },
            { Name = "NOPE-DSNPLO_HUB-33", Id = "127780759020629", FilePath = "all song/NOPE-DSNPLO_HUB-33" },
            { Name = "NOPE-DSNPLO_HUB-34", Id = "125304825487175", FilePath = "all song/NOPE-DSNPLO_HUB-34" },
        }
    }

    local function getAssetFn()
        if type(getcustomasset) == "function" then return getcustomasset end
        if type(getsynasset) == "function" then return getsynasset end
        return nil
    end

    local function resolveTrackAsset(basePath)
        local fn = getAssetFn()
        if not fn then return nil end
        local exts = { "", ".mp3", ".ogg", ".wav", ".m4a", ".flac" }
        for _, ext in ipairs(exts) do
            local full = basePath .. ext
            if type(isfile) == "function" and isfile(full) then
                local ok, url = pcall(fn, full)
                if ok and type(url) == "string" and url ~= "" then return url end
            end
        end
        return nil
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
            Audio.WatermarkPlayBtn.Text = Audio.IsPlaying and "❚❚" or "▶"
        end
        if Audio.WatermarkMuteBtn then
            Audio.WatermarkMuteBtn.Text = Audio.Enabled and "🔊" or "🔇"
        end
    end

    function Audio.Stop()
        Audio.IsPlaying = false
        if Audio.Sound then
            pcall(function() Audio.Sound:Stop() Audio.Sound:Destroy() end)
            Audio.Sound = nil
        end
        Audio.UpdateWatermark()
    end

    function Audio.PlayById(rawId, displayTitle)
        local str = tostring(rawId or ""):gsub("%s+", "")
        if str == "" then
            Hub.Notify.Show("Audio ID", "กรุณาใส่ ID เสียงหรือเพลงก่อน", Color3.fromRGB(255, 185, 65))
            return false
        end
        if string.match(str, "^%d+$") then
            str = "rbxassetid://" .. str
        end

        Audio.Stop()
        Audio.CustomTitle = displayTitle or str
        local ok, err = pcall(function()
            local s = Instance.new("Sound")
            s.Name = "DSNPLO_Track"
            s.SoundId = str
            s.Volume = Audio.Enabled and Audio.Volume or 0
            s.PlaybackSpeed = Audio.Speed
            s.Looped = not Audio.AutoNext
            Audio.ApplyEffects(s)
            s.Parent = Services.SoundService
            s:Play()

            s.Ended:Connect(function()
                if Audio.AutoNext and Audio.IsPlaying then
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

        local hasRealId = tr.Id and tr.Id ~= "" and tr.Id ~= "00000000" and tr.Id ~= "rbxassetid://00000000"
        local assetUrl = (hasRealId and tr.Id) or resolveTrackAsset(tr.FilePath) or (tr.Id and tr.Id ~= "" and tr.Id)
        if not assetUrl then
            Audio.Stop()
            Hub.Notify.Show("Audio", "ยังไม่มี ID หรือไฟล์สำหรับ " .. tr.Name, Color3.fromRGB(255, 185, 65))
            return
        end
        Audio.PlayById(assetUrl, tr.Name)
    end

    function Audio.AssignIdToCurrent(rawId)
        local str = tostring(rawId or ""):gsub("%s+", "")
        if str == "" then
            Hub.Notify.Show("Audio ID", "กรุณาใส่ ID ในช่องก่อนบันทึก", Color3.fromRGB(255, 185, 65))
            return
        end
        if string.match(str, "^%d+$") then str = "rbxassetid://" .. str end
        local tr = Audio.Tracks[Audio.CurrentIndex]
        if not tr then return end
        tr.Id = str
        Hub.Notify.Show("Audio ID", "ผูก ID กับ " .. tr.Name .. " แล้ว", Color3.fromRGB(0, 210, 170))
        Audio.PlayIndex(Audio.CurrentIndex)
    end

    function Audio.ScanLocalFolder()
        if type(listfiles) ~= "function" or type(isfolder) ~= "function" then
            Hub.Notify.Show("Audio", "ตัวรันนี้ไม่รองรับ listfiles() กรุณาใส่ ID แทน", Color3.fromRGB(255, 185, 65))
            return 0
        end
        if not isfolder("all song") then
            Hub.Notify.Show("Audio", "ไม่พบโฟลเดอร์ all song ใน Workspace", Color3.fromRGB(255, 185, 65))
            return 0
        end
        local fn = getAssetFn()
        if not fn then return 0 end
        local added = 0
        local ok, files = pcall(listfiles, "all song")
        if ok and type(files) == "table" then
            for _, fpath in ipairs(files) do
                local lower = string.lower(fpath)
                if string.match(lower, "%.mp3$") or string.match(lower, "%.wav$") or string.match(lower, "%.ogg$") or string.match(lower, "%.m4a$") then
                    local fname = string.match(fpath, "([^/\]+)$") or fpath
                    local exists = false
                    for _, tr in ipairs(Audio.Tracks) do
                        if tr.FilePath == fpath or tr.Name == fname then exists = true break end
                    end
                    if not exists then
                        table.insert(Audio.Tracks, { Name = fname, Id = "", FilePath = fpath })
                        added = added + 1
                    end
                end
            end
        end
        Hub.Notify.Show("Audio Scan", "พบไฟล์เพลงใน all song เพิ่ม " .. tostring(added) .. " เพลง", Color3.fromRGB(0, 210, 255))
        return added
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
        Audio.Volume = math.clamp(v, 0, 1)
        if Audio.Sound and Audio.Enabled then Audio.Sound.Volume = Audio.Volume end
    end

    function Audio.SetSpeed(v)
        Audio.Speed = math.clamp(v, 0.5, 2.0)
        if Audio.Sound then Audio.Sound.PlaybackSpeed = Audio.Speed end
    end

    -- Floating Cyan-Purple Music Player Widget (Draggable + CD Spin + Seek + Volume + Shuffle/Loop)
    Audio.Shuffle = false
    Audio.WatermarkVisible = true

    local function formatTime(sec)
        sec = math.max(0, math.floor(tonumber(sec) or 0))
        return string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
    end

    function Audio.SetWatermarkVisible(vis)
        Audio.WatermarkVisible = vis and true or false
        if Audio.WatermarkGui then
            Audio.WatermarkGui.Enabled = Audio.WatermarkVisible
        end
    end

    function Audio.ToggleShuffle()
        Audio.Shuffle = not Audio.Shuffle
        if Audio.ShuffleBtn then
            Audio.ShuffleBtn.TextColor3 = Audio.Shuffle and Color3.fromRGB(0, 225, 255) or Color3.fromRGB(165, 175, 195)
        end
    end

    function Audio.ToggleLoop()
        Audio.AutoNext = not Audio.AutoNext
        if Audio.Sound then Audio.Sound.Looped = not Audio.AutoNext end
        if Audio.LoopBtn then
            Audio.LoopBtn.TextColor3 = Audio.AutoNext and Color3.fromRGB(0, 225, 255) or Color3.fromRGB(165, 175, 195)
        end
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

        -- Top Row: Gradient Spinning CD + Title/Subtitle + Mute + Volume Slider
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

        local cdHole = Instance.new("Frame")
        cdHole.AnchorPoint = Vector2.new(0.5, 0.5)
        cdHole.Position = UDim2.new(0.5, 0, 0.5, 0)
        cdHole.Size = UDim2.new(0, 14, 0, 14)
        cdHole.BackgroundColor3 = Color3.fromRGB(16, 20, 34)
        cdHole.BorderSizePixel = 0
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
        title.Text = "NOPE-DSNPLO_HUB-1"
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
        muteB.BackgroundTransparency = 1
        muteB.Position = UDim2.new(0, 206, 0, 15)
        muteB.Size = UDim2.new(0, 22, 0, 22)
        muteB.Font = Enum.Font.GothamBold
        muteB.TextSize = 13
        muteB.TextColor3 = Color3.fromRGB(210, 220, 235)
        muteB.Text = "🔊"
        muteB.Parent = box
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

        -- Middle Row: Shuffle, Prev, Gradient Circle Play/Pause, Next, Loop
        local shufB = Instance.new("TextButton")
        shufB.BackgroundTransparency = 1
        shufB.Position = UDim2.new(0, 48, 0, 62)
        shufB.Size = UDim2.new(0, 26, 0, 26)
        shufB.Font = Enum.Font.GothamBold
        shufB.TextSize = 13
        shufB.TextColor3 = Color3.fromRGB(165, 175, 195)
        shufB.Text = "🔀"
        shufB.Parent = box
        shufB.MouseButton1Click:Connect(Audio.ToggleShuffle)

        local prevB = Instance.new("TextButton")
        prevB.BackgroundTransparency = 1
        prevB.Position = UDim2.new(0, 92, 0, 62)
        prevB.Size = UDim2.new(0, 26, 0, 26)
        prevB.Font = Enum.Font.GothamBold
        prevB.TextSize = 14
        prevB.TextColor3 = Color3.new(1, 1, 1)
        prevB.Text = "|◀"
        prevB.Parent = box
        prevB.MouseButton1Click:Connect(Audio.Prev)

        local playB = Instance.new("TextButton")
        playB.AnchorPoint = Vector2.new(0.5, 0.5)
        playB.Position = UDim2.new(0.5, 0, 0, 74)
        playB.Size = UDim2.new(0, 38, 0, 38)
        playB.BackgroundColor3 = Color3.new(1, 1, 1)
        playB.Font = Enum.Font.GothamBold
        playB.TextSize = 15
        playB.TextColor3 = Color3.new(1, 1, 1)
        playB.Text = "▶"
        playB.Parent = box
        local pbc = Instance.new("UICorner") pbc.CornerRadius = UDim.new(1, 0) pbc.Parent = playB
        local pbGrad = Instance.new("UIGradient")
        pbGrad.Color = ColorSequence.new(Color3.fromRGB(135, 95, 255), Color3.fromRGB(0, 215, 255))
        pbGrad.Rotation = 135
        pbGrad.Parent = playB
        playB.MouseButton1Click:Connect(Audio.TogglePlay)

        local nextB = Instance.new("TextButton")
        nextB.BackgroundTransparency = 1
        nextB.Position = UDim2.new(0, 192, 0, 62)
        nextB.Size = UDim2.new(0, 26, 0, 26)
        nextB.Font = Enum.Font.GothamBold
        nextB.TextSize = 14
        nextB.TextColor3 = Color3.new(1, 1, 1)
        nextB.Text = "▶|"
        nextB.Parent = box
        nextB.MouseButton1Click:Connect(Audio.Next)

        local loopB = Instance.new("TextButton")
        loopB.BackgroundTransparency = 1
        loopB.Position = UDim2.new(0, 236, 0, 62)
        loopB.Size = UDim2.new(0, 26, 0, 26)
        loopB.Font = Enum.Font.GothamBold
        loopB.TextSize = 13
        loopB.TextColor3 = Color3.fromRGB(0, 225, 255)
        loopB.Text = "🔁"
        loopB.Parent = box
        loopB.MouseButton1Click:Connect(Audio.ToggleLoop)

        -- Bottom Row: 00:00 + Seek Bar + 00:00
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

        -- Draggable Watermark Box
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
                    box.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
                end
            end
        end))
        Services.AddConn(Services.UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                drag = false volDrag = false seekDrag = false
            end
        end))

        -- Live CD Rotation & Seek Progress Update
        Services.AddConn(Services.RunService.RenderStepped:Connect(function(dt)
            if Audio.IsPlaying and cd and cd.Parent then
                cd.Rotation = (cd.Rotation + 90 * dt) % 360
            end
            if Audio.Sound and Audio.Sound.Parent and not seekDrag then
                local len = Audio.Sound.TimeLength
                local pos = Audio.Sound.TimePosition
                curTimeLbl.Text = formatTime(pos)
                totTimeLbl.Text = formatTime(len)
                if len > 0 then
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
-- [6] SAVE / LOAD CONFIG SYSTEM
-- ============================================================================
do
    local Services = Hub.Services
    local Config = { File = "DSNPLO_VORTEX_Config.json", Running = true }

    function Config.Save()
        if not Hub.Potex.HasFileAPI() then return false end
        local payload = {
            Settings = Hub.Settings,
            Engine = Hub.Engine.State
        }
        local ok, json = pcall(function() return Services.HttpService:JSONEncode(payload) end)
        if ok and json then
            pcall(writefile, Config.File, json)
            return true
        end
        return false
    end

    function Config.Load()
        if not Hub.Potex.HasFileAPI() or not isfile(Config.File) then return false end
        local ok, raw = pcall(readfile, Config.File)
        if not ok or not raw then return false end
        local dOk, data = pcall(function() return Services.HttpService:JSONDecode(raw) end)
        if dOk and type(data) == "table" then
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
            return true
        end
        return false
    end

    if Hub.Settings.AutoLoad then Config.Load() end
    task.spawn(function()
        while Config.Running and Hub.Active do
            task.wait(20)
            if Hub.Active and Hub.Settings.AutoSave then Config.Save() end
        end
    end)
    Hub.Config = Config
end

-- ============================================================================
-- [7] MAIN UI (8 CATEGORIES WITH REAL SLIDERS & LANGUAGE/FONT CONTROLS)
-- ============================================================================
do
    local Services = Hub.Services
    local E = Hub.Engine
    local A = Hub.Audio
    local FONTS = { Enum.Font.Gotham, Enum.Font.SourceSans, Enum.Font.FredokaOne, Enum.Font.Code, Enum.Font.RobotoMono }
    local FONT_NAMES = { "Gotham", "SourceSans", "FredokaOne", "Code", "RobotoMono" }

    local UI = { Gui = nil, Main = nil, MobileGui = nil, Visible = true, Tabs = {}, Pages = {}, Translatables = {} }

    local function corner(o, r)
        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r or 8) c.Parent = o return c
    end

    local function registerLabel(lbl, th, en)
        table.insert(Hub.TextLabels, lbl)
        if th and en then table.insert(UI.Translatables, { Lbl = lbl, TH = th, EN = en }) end
    end

    function UI.ApplyTextSettings()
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
        btn.MouseButton1Click:Connect(function() st = not st sync() if cb then cb(st) end end)
    end

    local function addSlider(parent, th, en, minV, maxV, defV, isFloat, cb)
        local val = math.clamp(defV, minV, maxV)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -10, 0, 48)
        row.BackgroundColor3 = Color3.fromRGB(28, 31, 44)
        row.BorderSizePixel = 0
        row.Parent = parent
        corner(row, 7)

        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1 lbl.Position = UDim2.new(0, 10, 0, 4) lbl.Size = UDim2.new(1, -70, 0, 18)
        lbl.Font = Enum.Font.GothamSemibold lbl.TextSize = 12 lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextColor3 = Color3.fromRGB(235, 240, 250) lbl.Text = th lbl.Parent = row
        registerLabel(lbl, th, en)

        local valLbl = Instance.new("TextLabel")
        valLbl.BackgroundTransparency = 1 lbl.ZIndex = 2 valLbl.Position = UDim2.new(1, -66, 0, 4) valLbl.Size = UDim2.new(0, 56, 0, 18)
        valLbl.Font = Enum.Font.GothamBold valLbl.TextSize = 12 valLbl.TextXAlignment = Enum.TextXAlignment.Right
        valLbl.TextColor3 = Color3.fromRGB(95, 180, 255) valLbl.Text = tostring(val) valLbl.Parent = row

        local track = Instance.new("Frame")
        track.Position = UDim2.new(0, 12, 0, 29) track.Size = UDim2.new(1, -24, 0, 8)
        track.BackgroundColor3 = Color3.fromRGB(45, 50, 68) track.BorderSizePixel = 0 track.Parent = row
        corner(track, 4)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new((val - minV) / (maxV - minV), 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(75, 160, 255) fill.BorderSizePixel = 0 fill.Parent = track
        corner(fill, 4)

        local dragging = false
        local function updateFromX(absX)
            local rel = math.clamp((absX - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            fill.Size = UDim2.new(rel, 0, 1, 0)
            local raw = minV + (maxV - minV) * rel
            val = isFloat and (math.floor(raw * 10) / 10) or math.floor(raw + 0.5)
            valLbl.Text = tostring(val)
            if cb then cb(val) end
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

        local isMob = Services.UserInputService.TouchEnabled and not Services.UserInputService.KeyboardEnabled
        local main = Instance.new("Frame")
        main.AnchorPoint = Vector2.new(0.5, 0.5) main.Position = UDim2.new(0.5, 0, 0.5, 0)
        main.Size = isMob and UDim2.new(0, 470, 0, 335) or UDim2.new(0, 580, 0, 405)
        main.BackgroundColor3 = Color3.fromRGB(16, 18, 26) main.BorderSizePixel = 0 main.Parent = sg
        corner(main, 12)
        local st = Instance.new("UIStroke") st.Color = Color3.fromRGB(85, 165, 255) st.Thickness = 1.5 st.Parent = main

        local LOGO_URL = "https://cdn.phototourl.com/member/2026-12-11-3e6a9d44-2146-4d7c-a0dc-42ec10e6a9d4.png"
        local LOGO_FILE = "DSNPLO_Hub_Logo.png"
        local logoCallbacks = {}
        local function registerLogoTarget(cb)
            table.insert(logoCallbacks, cb)
        end
        task.spawn(function()
            local assetFn = (type(getcustomasset) == "function" and getcustomasset) or (type(getsynasset) == "function" and getsynasset)
            if not assetFn then return end
            if type(isfile) == "function" and not isfile(LOGO_FILE) and type(writefile) == "function" then
                local body = nil
                local reqFn = (type(request) == "function" and request)
                    or (type(http_request) == "function" and http_request)
                    or (syn and type(syn.request) == "function" and syn.request)
                if reqFn then
                    local ok, res = pcall(reqFn, { Url = LOGO_URL, Method = "GET" })
                    if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 100 then
                        body = res.Body
                    end
                end
                if not body then
                    local ok, res = pcall(function() return game:HttpGet(LOGO_URL) end)
                    if ok and type(res) == "string" and #res > 100 then
                        body = res
                    end
                end
                if body then
                    pcall(writefile, LOGO_FILE, body)
                end
            end
            if type(isfile) == "function" and isfile(LOGO_FILE) then
                local ok, url = pcall(assetFn, LOGO_FILE)
                if ok and type(url) == "string" and url ~= "" then
                    for _, cb in ipairs(logoCallbacks) do
                        pcall(cb, url)
                    end
                end
            end
        end)

        local top = Instance.new("Frame")
        top.Size = UDim2.new(1, 0, 0, 40) top.BackgroundColor3 = Color3.fromRGB(22, 25, 36) top.BorderSizePixel = 0 top.Parent = main
        corner(top, 12)
        local headerLogo = Instance.new("ImageLabel")
        headerLogo.AnchorPoint = Vector2.new(0, 0.5) headerLogo.Position = UDim2.new(0, 10, 0.5, 0)
        headerLogo.Size = UDim2.new(0, 26, 0, 26) headerLogo.BackgroundTransparency = 1
        headerLogo.ScaleType = Enum.ScaleType.Fit headerLogo.Visible = false headerLogo.Parent = top
        corner(headerLogo, 13)

        local title = Instance.new("TextLabel")
        title.BackgroundTransparency = 1 title.Position = UDim2.new(0, 12, 0, 0) title.Size = UDim2.new(1, -50, 1, 0)
        title.Font = Enum.Font.GothamBold title.TextSize = 13 title.TextXAlignment = Enum.TextXAlignment.Left
        title.TextColor3 = Color3.new(1, 1, 1) title.Text = "☯DSNPLO HUB☯ x VORTEX DELTA HUB" title.Parent = top

        registerLogoTarget(function(url)
            headerLogo.Image = url
            headerLogo.Visible = true
            title.Position = UDim2.new(0, 42, 0, 0)
            title.Size = UDim2.new(1, -80, 1, 0)
        end)

        local xBtn = Instance.new("TextButton")
        xBtn.AnchorPoint = Vector2.new(1, 0.5) xBtn.Position = UDim2.new(1, -8, 0.5, 0) xBtn.Size = UDim2.new(0, 26, 0, 24)
        xBtn.BackgroundColor3 = Color3.fromRGB(205, 65, 75) xBtn.Font = Enum.Font.GothamBold xBtn.TextSize = 12
        xBtn.TextColor3 = Color3.new(1, 1, 1) xBtn.Text = "X" xBtn.Parent = top corner(xBtn, 6)
        xBtn.MouseButton1Click:Connect(UI.Toggle)

        -- Drag Top
        local d, ds, sp = false, nil, nil
        top.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                d = true ds = i.Position sp = main.Position
            end
        end)
        Services.AddConn(Services.UserInputService.InputChanged:Connect(function(i)
            if d and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local delta = i.Position - ds
                main.Position = UDim2.new(sp.X.Scale, sp.X.Offset + delta.X, sp.Y.Scale, sp.Y.Offset + delta.Y)
            end
        end))
        Services.AddConn(Services.UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then d = false end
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
            pcall(function()
                avatar.Image = Services.Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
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
        addSlider(charP, "ความเร็วเคลื่อนไหว", "WalkSpeed", 0, 600, E.State.WalkSpeed, false, function(v) E.State.WalkSpeed = v end)
        addToggle(charP, "เปิดใช้งานความสูงกระโดด", "Enable JumpPower", E.State.JumpEnabled, function(s) E.State.JumpEnabled = s end)
        addSlider(charP, "ความสูงกระโดด", "JumpPower", 0, 600, E.State.JumpPower, false, function(v) E.State.JumpPower = v end)
        addToggle(charP, "ล่องหน (ตัวเองเห็นเป็นสีเทา)", "Invisibility (Gray Local)", E.State.Invisible, E.SetInvisible)
        addToggle(charP, "กระโดดไม่จำกัด", "Infinite Jump", E.State.InfiniteJump, function(s) E.State.InfiniteJump = s end)
        addToggle(charP, "ทะลุ (กำแพง, พื้น, บล็อก)", "Noclip", E.State.Noclip, function(s) E.State.Noclip = s end)

        -- 3. TELEPORT
        local tpP = addTab("เทเลพอต", "Teleport")
        addSlider(tpP, "ความไกลของเทเลพอต", "Teleport Distance", 0, 600, E.State.TeleportDist, false, function(v) E.State.TeleportDist = v end)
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
        end
        addButton(tpP, "รีเฟรชรายชื่อผู้เล่น (Refresh)", "Refresh Players", refreshPlayerButtons, Color3.fromRGB(55, 85, 130))
        refreshPlayerButtons()
        Services.AddConn(Services.Players.PlayerAdded:Connect(refreshPlayerButtons))
        Services.AddConn(Services.Players.PlayerRemoving:Connect(function() task.defer(refreshPlayerButtons) end))

        -- 4. ESP (มอง)
        local espP = addTab("มอง (ESP)", "ESP")
        addToggle(espP, "มองผู้เล่น (Player)", "ESP Players", E.State.ESPPlayer, function(s) E.State.ESPPlayer = s end)
        addSlider(espP, "ระยะมองผู้เล่น", "Player ESP Range", 0, 600, E.State.ESPPlayerRange, false, function(v) E.State.ESPPlayerRange = v end)
        addToggle(espP, "มองสิ่งของ / วัตถุ", "ESP Objects", E.State.ESPObject, function(s) E.State.ESPObject = s end)
        addSlider(espP, "ระยะมองสิ่งของ / วัตถุ", "Object ESP Range", 0, 600, E.State.ESPObjectRange, false, function(v) E.State.ESPObjectRange = v end)
        addToggle(espP, "บอกชื่อวัตถุและผู้เล่น", "Show Names", E.State.ESPShowName, function(s) E.State.ESPShowName = s end)
        addToggle(espP, "บอกระยะทางวัตถุและผู้เล่น", "Show Distance", E.State.ESPShowDist, function(s) E.State.ESPShowDist = s end)

        -- 5. MUSIC & SOUND (34 TRACKS)
        local audioP = addTab("เพลงและเสียง", "Music & Audio")
        addToggle(audioP, "แสดงตัวเล่นเพลงลอย (Floating Player)", "Show Floating Music Player", A.WatermarkVisible, A.SetWatermarkVisible)
        addToggle(audioP, "เปิด/ปิด เพลงและเสียง", "Enable Audio", A.Enabled, function(s) A.Enabled = s if A.Sound then A.Sound.Volume = s and A.Volume or 0 end A.UpdateWatermark() end)
        addToggle(audioP, "ข้ามเพลงอัตโนมัติ", "Auto Next Track", A.AutoNext, function(s) A.AutoNext = s if A.Sound then A.Sound.Looped = not s end end)
        addSlider(audioP, "ความดังเพลง (%)", "Volume (%)", 0, 100, 60, false, function(v) A.SetVolume(v / 100) end)
        addSlider(audioP, "ความเร็วเพลง (x)", "Playback Speed", 0.5, 2.0, 1.0, true, A.SetSpeed)
        addButton(audioP, "เอฟเฟค: ปกติ (Normal)", "Effect: Normal", function() A.EffectMode = "Normal" A.ApplyEffects(A.Sound) end)
        addButton(audioP, "เอฟเฟค: ก้อง (Reverb)", "Effect: Reverb", function() A.EffectMode = "Reverb" A.ApplyEffects(A.Sound) end)
        addButton(audioP, "เอฟเฟค: เบสหนัก (Bass)", "Effect: Bass", function() A.EffectMode = "Bass" A.ApplyEffects(A.Sound) end)
        addButton(audioP, "เล่น / หยุด (Play / Pause)", "Play / Pause", A.TogglePlay, Color3.fromRGB(55, 145, 110))
        addButton(audioP, "เพลงถัดไป >>", "Next Track >>", A.Next)
        addButton(audioP, "<< เพลงก่อนหน้า", "<< Prev Track", A.Prev)
        addLabel(audioP, "ใส่ ID เพลง / เสียง (rbxassetid)", "Enter Sound / Music ID")
        local idBox = Instance.new("TextBox")
        idBox.Size = UDim2.new(1, -10, 0, 34)
        idBox.BackgroundColor3 = Color3.fromRGB(26, 30, 44)
        idBox.Font = Enum.Font.Gotham
        idBox.TextSize = 12
        idBox.TextColor3 = Color3.new(1, 1, 1)
        idBox.PlaceholderColor3 = Color3.fromRGB(140, 150, 175)
        idBox.PlaceholderText = "ใส่ ID เช่น 1848354536 หรือ rbxassetid://..."
        idBox.Text = ""
        idBox.ClearTextOnFocus = false
        idBox.Parent = audioP
        corner(idBox, 7)

        addButton(audioP, "เล่นเพลง/เสียงจาก ID นี้", "Play This ID", function()
            A.PlayById(idBox.Text)
        end, Color3.fromRGB(0, 165, 220))
        addButton(audioP, "ผูก ID นี้กับเพลงที่เลือกอยู่", "Bind ID to Current Track", function()
            A.AssignIdToCurrent(idBox.Text)
        end, Color3.fromRGB(95, 90, 210))
        addButton(audioP, "สแกนไฟล์เพลงในโฟลเดอร์ all song", "Scan Local 'all song' Folder", function()
            A.ScanLocalFolder()
        end, Color3.fromRGB(45, 130, 120))

        addLabel(audioP, "รายการเพลงทั้งหมด 33 เพลง (ยกเลิกหมายเลข 6 - เล่นแบบ ID)", "33 Tracks (No.6 Removed - ID Mode)")
        for i, tr in ipairs(A.Tracks) do
            addButton(audioP, tr.Name, tr.Name, function() A.PlayIndex(i) end, Color3.fromRGB(36, 46, 72))
        end

        -- 7. SETTINGS & MORE
        local setP = addTab("ตั้งค่าและเพิ่มเติม", "Settings")
        addButton(setP, "สลับภาษา: ไทย / English", "Switch Language: TH / EN", function()
            Hub.Settings.Language = (Hub.Settings.Language == "TH") and "EN" or "TH"
            UI.ApplyTextSettings()
        end)
        addButton(setP, "เปลี่ยนฟอนต์ตัวหนังสือ", "Cycle Font Style", function()
            Hub.Settings.FontIndex = (Hub.Settings.FontIndex % #FONTS) + 1
            UI.ApplyTextSettings()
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
        addButton(setP, "เซฟข้อมูล (Save)", "Save Config", function()
            if Hub.Config.Save() then Hub.Notify.Show("Config", "เซฟข้อมูลสำเร็จ", Color3.fromRGB(65, 205, 130)) end
        end, Color3.fromRGB(55, 145, 110))
        addButton(setP, "โหลดข้อมูล (Load)", "Load Config", function()
            if Hub.Config.Load() then UI.ApplyTextSettings() Hub.Notify.Show("Config", "โหลดข้อมูลสำเร็จ") end
        end)
        addToggle(setP, "เซฟอัตโนมัติ", "Auto Save", Hub.Settings.AutoSave, function(s) Hub.Settings.AutoSave = s end)
        addToggle(setP, "โหลดอัตโนมัติ", "Auto Load", Hub.Settings.AutoLoad, function(s) Hub.Settings.AutoLoad = s end)

        -- 8. NEWS & SOCIALS
        local newsP = addTab("ติดตามข่าวสาร", "News & Socials")
        addLabel(newsP, "☯DSNPLO HUB☯ & VORTEX DELTA HUB", "☯DSNPLO HUB☯ & VORTEX DELTA HUB", Color3.fromRGB(120, 210, 255))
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
        UI.ApplyTextSettings()

        if Services.UserInputService.TouchEnabled then
            local mOld = p:FindFirstChild("Vortex_MobileToggle")
            if mOld then mOld:Destroy() end
            local mSg = Instance.new("ScreenGui") mSg.Name = "Vortex_MobileToggle" mSg.ResetOnSpawn = false mSg.Parent = p
            local tb = Instance.new("TextButton")
            tb.Size = UDim2.new(0, 48, 0, 48) tb.Position = UDim2.new(0, 16, 0.35, 0)
            tb.BackgroundColor3 = Color3.fromRGB(20, 22, 32) tb.Text = "☯" tb.TextSize = 22
            tb.Font = Enum.Font.GothamBold tb.TextColor3 = Color3.fromRGB(95, 185, 255) tb.Parent = mSg
            corner(tb, 24)
            local mLogo = Instance.new("ImageLabel")
            mLogo.AnchorPoint = Vector2.new(0.5, 0.5) mLogo.Position = UDim2.new(0.5, 0, 0.5, 0)
            mLogo.Size = UDim2.new(1, -4, 1, -4) mLogo.BackgroundTransparency = 1
            mLogo.ScaleType = Enum.ScaleType.Fit mLogo.Visible = false mLogo.Parent = tb
            corner(mLogo, 22)
            registerLogoTarget(function(url)
                mLogo.Image = url
                mLogo.Visible = true
                tb.Text = ""
            end)
            local ms = Instance.new("UIStroke") ms.Color = Color3.fromRGB(95, 185, 255) ms.Thickness = 1.6 ms.Parent = tb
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
                    tb.Position = UDim2.new(mPos.X.Scale, mPos.X.Offset + delta.X, mPos.Y.Scale, mPos.Y.Offset + delta.Y)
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
-- [8] SHUTDOWN
-- ============================================================================
do
    local End = {}
    function End.Shutdown()
        Hub.Active = false
        if Hub.Config then Hub.Config.Running = false end
        if Hub.Engine then
            pcall(function() Hub.Engine.SetInvisible(false) end)
            Hub.Engine.State.ESPPlayer = false
            Hub.Engine.State.ESPObject = false
        end
        if Hub.Audio then pcall(Hub.Audio.Destroy) end
        if Hub.UI and Hub.UI.Gui then Hub.UI.Gui:Destroy() end
        if Hub.UI and Hub.UI.MobileGui then Hub.UI.MobileGui:Destroy() end
        if Hub.Notify then pcall(Hub.Notify.Destroy) end
        for _, c in ipairs(Hub.Connections) do
            pcall(function() if c and c.Connected then c:Disconnect() end end)
        end
        env.DSNPLO_VortexHub = nil
    end
    Hub.End = End
end

Hub.Notify.Show("☯DSNPLO HUB☯ & VORTEX DELTA", "พร้อมใช้งานบน " .. Hub.Potex.GetExecutor(), Color3.fromRGB(65, 205, 130))
return Hub
