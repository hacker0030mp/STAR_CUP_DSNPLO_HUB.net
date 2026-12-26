--[[
    ====================================================================
    Termux:game v6.0 — 7-Tab Clean Luau Dev Suite (Finder + Design)
    Filename : Termux-Game.lua.txt
    Language : Luau (Roblox Studio & Mobile/PC Compatible)
    Theme    : Obsidian Black & Neon Purple (ดำม่วง)
    Tabs (5 Clean Categories):
      1. Home            — Live FPS / Ping / Memory / Uptime Telemetry
      2. Visual          — Live UI Design Preview & Real-Time Customizer
                           (Export tuned design directly to Luau code!)
      3. Termux ($_)     — Dedicated Terminal Shell (npm C://, cat, start)
      4. code-the-vscode — Dedicated Code Editor + Left Finder (200x300)
                           Auto-Save, ⋯ Menu, Green/Red Syntax Sensor,
                           Prefix/Suffix/Substring Autocomplete
      5. Settings        — UI Scale, Transparency, 5 Purple Palettes,
                           JSON Config Save/Load/Delete & Unload
    ====================================================================
]]

-- Clean up previous instance if re-executed
do
    local env = (type(getgenv) == "function" and getgenv()) or _G
    if type(env.__TERMUX_GAME_CLEANUP) == "function" then
        pcall(env.__TERMUX_GAME_CLEANUP)
    end
end

--// Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end

--// Connection & Cleanup Manager (Zero Memory Leaks)
local Connections = {}
local CleanupCallbacks = {}
local Destroyed = false
local StartClock = os.clock()

local function TrackConnection(conn)
    if conn then table.insert(Connections, conn) end
    return conn
end

local function OnCleanup(fn)
    if type(fn) == "function" then table.insert(CleanupCallbacks, fn) end
end

--// Safe Utility Helpers
local function SafeParentGui(gui)
    local parent = nil
    if type(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and typeof(res) == "Instance" then parent = res end
    end
    if not parent then
        local ok, core = pcall(function() return game:GetService("CoreGui") end)
        if ok and core then
            local testOk = pcall(function() gui.Parent = core end)
            if testOk then return end
        end
    end
    if not parent then
        parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    gui.Parent = parent
end

local function Clamp(val, minVal, maxVal)
    if val < minVal then return minVal end
    if val > maxVal then return maxVal end
    return val
end

local function Round(val, decimals)
    local factor = 10 ^ (decimals or 0)
    return math.floor(val * factor + 0.5) / factor
end

local function SafeCopy(text)
    if type(setclipboard) == "function" then
        local ok = pcall(setclipboard, tostring(text))
        return ok
    end
    return false
end

local function GetExecutorName()
    if type(identifyexecutor) == "function" then
        local ok, name = pcall(identifyexecutor)
        if ok and name then return tostring(name) end
    end
    return "Roblox Studio / Luau"
end

local function GetExtension(filename)
    return tostring(filename or ""):match("%.([%w_]+)$") or ""
end

local function NormalizeFilePath(raw)
    local s = tostring(raw or "")
    s = s:gsub("\\", "/")
    s = s:gsub("^%a+://+", "")
    s = s:gsub("^/+", "")
    s = s:match("^%s*(.-)%s*$")
    return s
end

--// Theme Configuration (Obsidian Black & Neon Purple)
local Theme = {
    BgPrimary     = Color3.fromRGB(11, 8, 18),
    BgSecondary   = Color3.fromRGB(18, 13, 30),
    BgCard        = Color3.fromRGB(26, 18, 43),
    BgInput       = Color3.fromRGB(14, 10, 22),
    BgEditor      = Color3.fromRGB(12, 9, 20),
    Accent        = Color3.fromRGB(168, 85, 247),
    AccentBright  = Color3.fromRGB(192, 132, 252),
    AccentDark    = Color3.fromRGB(98, 40, 168),
    TextPrimary   = Color3.fromRGB(245, 240, 255),
    TextMuted     = Color3.fromRGB(166, 150, 194),
    TextTerminal  = Color3.fromRGB(216, 180, 254),
    Border        = Color3.fromRGB(68, 41, 112),
    Success       = Color3.fromRGB(74, 222, 128),
    Warning       = Color3.fromRGB(250, 204, 21),
    Danger        = Color3.fromRGB(248, 113, 113),
}

local AccentPresets = {
    purple = {
        Accent = Color3.fromRGB(168, 85, 247),
        AccentBright = Color3.fromRGB(192, 132, 252),
        AccentDark = Color3.fromRGB(98, 40, 168),
        Border = Color3.fromRGB(68, 41, 112),
    },
    violet = {
        Accent = Color3.fromRGB(139, 92, 246),
        AccentBright = Color3.fromRGB(167, 139, 250),
        AccentDark = Color3.fromRGB(76, 29, 149),
        Border = Color3.fromRGB(62, 42, 118),
    },
    cyber = {
        Accent = Color3.fromRGB(217, 70, 239),
        AccentBright = Color3.fromRGB(232, 121, 249),
        AccentDark = Color3.fromRGB(134, 25, 143),
        Border = Color3.fromRGB(94, 34, 108),
    },
    midnight = {
        Accent = Color3.fromRGB(129, 140, 248),
        AccentBright = Color3.fromRGB(165, 180, 252),
        AccentDark = Color3.fromRGB(55, 48, 163),
        Border = Color3.fromRGB(52, 48, 108),
    },
    amethyst = {
        Accent = Color3.fromRGB(192, 38, 211),
        AccentBright = Color3.fromRGB(240, 171, 252),
        AccentDark = Color3.fromRGB(112, 26, 117),
        Border = Color3.fromRGB(88, 32, 98),
    },
}

local AccentBinders = {}
local function BindAccent(fn)
    table.insert(AccentBinders, fn)
    pcall(fn)
end

local function ApplyAccentPreset(name)
    local preset = AccentPresets[string.lower(tostring(name or ""))]
    if not preset then return false end
    Theme.Accent = preset.Accent
    Theme.AccentBright = preset.AccentBright
    Theme.AccentDark = preset.AccentDark
    Theme.Border = preset.Border
    for _, fn in ipairs(AccentBinders) do
        pcall(fn)
    end
    return true
end

--// Runtime State (100% Clean Dev Tool State)
local State = {
    WindowOpen = true,
    SplitRatio = "3:2",
    AutoSave = true,
    UIScale = 1.0,
    Transparency = 0.06,
    WatermarkVisible = true,
    WatermarkTagVisible = true,
    ActiveAccent = "purple",
}

-- Live UI Designer Preview State (Visual Tab)
local PreviewState = {
    Title = "Termux:game Card",
    Subtitle = "ตัวอย่างดีไซน์แบบเรียลไทม์ ปรับค่าได้ทันที",
    ButtonText = "Action Button",
    CornerRadius = 10,
    StrokeThickness = 1.5,
    CardTransparency = 0.1,
    TitleSize = 14,
    ShowStroke = true,
    ShowGradient = true,
    ShowBadge = true,
}

local CustomTagPrefix = "Termux:game"
local LatestFPS = 0
local LatestPing = 0
local LatestMemMB = 0
local CommandHistory = {}
local MAX_HISTORY = 50

--// Virtual File System (VFS)
local VFS = {
    Installed = {},
    ActiveFileId = nil,
    NextId = 1,
    Items = {},
}

local VFSFolderDisk = "TermuxGame_VFS"

local function EnsureVFSFolder()
    if type(isfolder) == "function" and type(makefolder) == "function" then
        pcall(function()
            if not isfolder(VFSFolderDisk) then makefolder(VFSFolderDisk) end
        end)
    end
end

local function SaveFileToDisk(item)
    if not item or item.kind ~= "file" then return false end
    if type(writefile) ~= "function" then return false end
    EnsureVFSFolder()
    local safeName = tostring(item.name):gsub("[^%w%._%-]", "_")
    if safeName == "" then return false end
    local ok = pcall(function()
        writefile(VFSFolderDisk .. "/" .. safeName, tostring(item.content or ""))
    end)
    return ok
end

local function FindVFSItemById(id)
    for _, item in ipairs(VFS.Items) do
        if item.id == id then return item end
    end
    return nil
end

local function FindVFSItemByName(name)
    local target = string.lower(NormalizeFilePath(name))
    for _, item in ipairs(VFS.Items) do
        if string.lower(item.name) == target then return item end
        local full = (item.folder and item.folder ~= "" and (item.folder .. "/" .. item.name)) or item.name
        if string.lower(full) == target then return item end
    end
    return nil
end

local function AddVFSItem(name, kind, content, folder)
    local cleanName = tostring(name or ""):match("^%s*(.-)%s*$")
    if cleanName == "" then
        cleanName = (kind == "folder") and ("folder_" .. VFS.NextId) or ("script_" .. VFS.NextId .. ".lua")
    end
    if kind == "file" and not cleanName:find("%.") then
        cleanName = cleanName .. ".lua"
    end
    local existing = FindVFSItemByName(cleanName)
    if existing and existing.kind == kind then
        if content ~= nil then existing.content = tostring(content) end
        return existing, false
    end
    local item = {
        id = VFS.NextId,
        name = cleanName,
        kind = kind or "file",
        content = tostring(content or ""),
        folder = folder or "",
        order = #VFS.Items + 1,
    }
    VFS.NextId += 1
    table.insert(VFS.Items, item)
    return item, true
end

do
    local mainItem = AddVFSItem(
        "main.lua",
        "file",
        "-- Termux:game v5.0 Starter Script (main.lua)\nlocal Players = game:GetService(\"Players\")\nlocal lp = Players.LocalPlayer\nprint(\"Hello from Termux:game, \" .. lp.Name)\ntask.wait(0.1)\nprint(\"Ready!\")\n",
        ""
    )
    AddVFSItem("scripts", "folder", "", "")
    AddVFSItem("notes.txt", "file", "Termux:game v5.0 Clean Dev Suite\nCommands:\n  npm C://main.lua\n  cat main.lua\n  npm main.lua start\n", "")
    AddVFSItem("config.json", "file", "{\n  \"project\": \"Termux:game\",\n  \"edition\": \"v5.0-clean\",\n  \"theme\": \"dark-purple\"\n}\n", "scripts")
    VFS.ActiveFileId = mainItem.id
    VFS.Installed[string.lower(mainItem.name)] = true
end

--// Deprecated API & Syntax Sensor
local DeprecatedRules = {
    { pattern = "%f[%w_]wait%s*%(",        msg = "ใช้ wait() ซึ่งเลิกแนะนำแล้ว — ควรเปลี่ยนเป็น task.wait()" },
    { pattern = "%f[%w_]spawn%s*%(",       msg = "ใช้ spawn() ซึ่งเลิกแนะนำแล้ว — ควรเปลี่ยนเป็น task.spawn()" },
    { pattern = "%f[%w_]delay%s*%(",       msg = "ใช้ delay() ซึ่งเลิกแนะนำแล้ว — ควรเปลี่ยนเป็น task.delay()" },
    { pattern = "%f[%w_]ypcall%s*%(",      msg = "ypcall() เลิกใช้งานแล้ว — ควรใช้ pcall()" },
    { pattern = "%f[%w_]LoadLibrary%s*%(", msg = "LoadLibrary() ถูกยกเลิกใน Roblox แล้ว" },
    { pattern = ":Remove%s*%(",            msg = ":Remove() เลิกใช้งานแล้ว — ควรใช้ :Destroy()" },
    { pattern = "Instance%.new%s*%(%s*[\"'][^\"']+[\"']%s*,", msg = "ไม่แนะนำให้ส่ง parent เป็นอาร์กิวเมนต์ที่ 2 ของ Instance.new()" },
}

local function StripCommentsAndStrings(src)
    local out, i, n = {}, 1, #src
    while i <= n do
        local c4 = src:sub(i, i + 3)
        local c2 = src:sub(i, i + 1)
        local ch = src:sub(i, i)
        if c4 == "--[[" then
            local j = src:find("]]", i + 4, true)
            if not j then return nil, "Unclosed block comment '--[['" end
            out[#out + 1] = src:sub(i, j + 1):gsub("[^\n]", " ")
            i = j + 2
        elseif c2 == "--" then
            local j = src:find("\n", i, true)
            if not j then break end
            out[#out + 1] = string.rep(" ", j - i)
            i = j
        elseif ch == "\"" or ch == "'" then
            local j, closed = i + 1, false
            while j <= n do
                local cj = src:sub(j, j)
                if cj == "\\" then j = j + 2
                elseif cj == ch then closed = true; j = j + 1; break
                else j = j + 1 end
            end
            if not closed then return nil, "Unclosed string literal (" .. ch .. ")" end
            out[#out + 1] = src:sub(i, j - 1):gsub("[^\n]", " ")
            i = j
        else
            out[#out + 1] = ch
            i = i + 1
        end
    end
    return table.concat(out), nil
end

local function CheckSyntax(src, filename)
    local ext = string.lower(GetExtension(filename or "main.lua"))
    if ext == "txt" then return true, "TEXT OK (" .. tostring(#src) .. " chars)", {} end
    if ext == "json" then
        local ok, err = pcall(function() return HttpService:JSONDecode(src) end)
        if ok then return true, "JSON VALID ✓", {} end
        return false, "JSON ERROR: " .. tostring(err):sub(1, 80), {}
    end

    local cleaned, lexErr = StripCommentsAndStrings(tostring(src or ""))
    if lexErr then return false, "SYNTAX ERROR: " .. lexErr, {} end

    local bstack, match, line = {}, { [")"] = "(", ["}"] = "{", ["]"] = "[" }, 1
    for i = 1, #cleaned do
        local ch = cleaned:sub(i, i)
        if ch == "\n" then line += 1
        elseif ch == "(" or ch == "{" or ch == "[" then table.insert(bstack, { ch = ch, line = line })
        elseif ch == ")" or ch == "}" or ch == "]" then
            if #bstack == 0 or bstack[#bstack].ch ~= match[ch] then
                return false, string.format("SYNTAX ERROR: วงเล็บ '%s' ไม่ตรง (บรรทัด %d)", ch, line), {}
            end
            table.remove(bstack)
        end
    end
    if #bstack > 0 then
        local last = bstack[#bstack]
        return false, string.format("SYNTAX ERROR: ลืมปิด '%s' (บรรทัด %d)", last.ch, last.line), {}
    end

    local kstack, kline, pos, len = {}, 1, 1, #cleaned
    while pos <= len do
        local ch = cleaned:sub(pos, pos)
        if ch == "\n" then kline += 1; pos += 1
        elseif ch:match("[%a_]") then
            local s, e = cleaned:find("^[%a_][%w_]*", pos)
            local word = cleaned:sub(s, e)
            if word == "function" or word == "if" or word == "for" or word == "while" or word == "repeat" then
                table.insert(kstack, { word = word, line = kline })
            elseif word == "do" then
                local top = kstack[#kstack]
                if not (top and (top.word == "for" or top.word == "while")) then
                    table.insert(kstack, { word = "do", line = kline })
                end
            elseif word == "end" then
                if #kstack == 0 or kstack[#kstack].word == "repeat" then
                    return false, string.format("SYNTAX ERROR: พบ 'end' เกิน (บรรทัด %d)", kline), {}
                end
                table.remove(kstack)
            elseif word == "until" then
                if #kstack == 0 or kstack[#kstack].word ~= "repeat" then
                    return false, string.format("SYNTAX ERROR: พบ 'until' ไม่มี 'repeat' (บรรทัด %d)", kline), {}
                end
                table.remove(kstack)
            end
            pos = e + 1
        else
            pos += 1
        end
    end
    if #kstack > 0 then
        local last = kstack[#kstack]
        return false, string.format("SYNTAX ERROR: '%s' ยังไม่มี 'end' ปิด (บรรทัด %d)", last.word, last.line), {}
    end

    if type(loadstring) == "function" then
        local fn, compErr = loadstring(src)
        if not fn then return false, "LUA ERROR: " .. tostring(compErr):sub(1, 90), {} end
    end

    local warnings = {}
    for _, rule in ipairs(DeprecatedRules) do
        if cleaned:find(rule.pattern) then table.insert(warnings, rule.msg) end
    end
    if #warnings > 0 then return false, "DEPRECATED: " .. warnings[1], warnings end

    return true, "SYNTAX OK ✓ ไม่พบข้อผิดพลาด", {}
end

--// Autocomplete (Prefix / Suffix / Substring from Code & Luau API)
local BaseSuggestions = {
    "local", "function", "return", "if", "then", "elseif", "else", "end", "for", "in",
    "pairs", "ipairs", "while", "do", "repeat", "until", "break", "continue", "true",
    "false", "nil", "and", "or", "not", "game", "workspace", "script", "Players",
    "LocalPlayer", "RunService", "UserInputService", "TweenService", "HttpService",
    "Stats", "GetService", "FindFirstChild", "FindFirstChildOfClass", "WaitForChild",
    "GetChildren", "GetDescendants", "IsA", "Connect", "Disconnect", "Destroy", "Clone",
    "Instance.new", "Vector2.new", "Vector3.new", "CFrame.new", "Color3.fromRGB",
    "UDim2.new", "UDim.new", "TweenInfo.new", "Enum", "task.wait", "task.spawn",
    "task.delay", "task.defer", "print", "warn", "error", "pcall", "xpcall",
    "tostring", "tonumber", "type", "typeof", "table.insert", "table.remove",
    "table.concat", "table.sort", "string.format", "string.lower", "string.upper",
    "string.sub", "string.find", "string.gsub", "string.gmatch", "string.match",
    "math.floor", "math.ceil", "math.random", "math.clamp", "math.abs", "math.min",
    "math.max", "os.clock", "os.date", "ScreenGui", "Frame", "TextLabel", "TextButton",
    "TextBox", "ScrollingFrame", "UICorner", "UIStroke", "UIListLayout", "UIPadding",
    "UIGradient", "UIScale", "ColorSequence", "ColorSequenceKeypoint",
}

local function BuildAutocompleteMatches(query, codeText)
    local q = string.lower(tostring(query or ""))
    if q == "" then return {} end
    local seen, prefix, suffix, contains = {}, {}, {}, {}
    local function consider(word)
        if #word < 2 then return end
        local lw = string.lower(word)
        if seen[lw] then return end
        if lw:sub(1, #q) == q then seen[lw] = true; table.insert(prefix, word)
        elseif lw:sub(-#q) == q then seen[lw] = true; table.insert(suffix, word)
        elseif lw:find(q, 1, true) then seen[lw] = true; table.insert(contains, word) end
    end
    if codeText and codeText ~= "" then
        for w in codeText:gmatch("[%a_][%w_%.]*") do consider(w) end
    end
    for _, w in ipairs(BaseSuggestions) do consider(w) end
    local out = {}
    for _, list in ipairs({ prefix, suffix, contains }) do
        for _, w in ipairs(list) do
            table.insert(out, w)
            if #out >= 8 then return out end
        end
    end
    return out
end

--// Config Persistence
local ConfigFile = "TermuxGame_Config.json"
local function SaveConfig()
    if type(writefile) ~= "function" then return false, "writefile ไม่รองรับในสภาพแวดล้อมนี้" end
    local payload = { State = State, PreviewState = PreviewState, CustomTagPrefix = CustomTagPrefix }
    local ok, err = pcall(function() writefile(ConfigFile, HttpService:JSONEncode(payload)) end)
    if ok then return true, "บันทึกการตั้งค่าแล้ว: " .. ConfigFile end
    return false, "บันทึกไม่สำเร็จ: " .. tostring(err)
end

local function LoadConfig()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return false, "readfile ไม่รองรับ" end
    local exists = false
    pcall(function() exists = isfile(ConfigFile) end)
    if not exists then return false, "ยังไม่พบไฟล์ " .. ConfigFile end
    local ok, raw = pcall(function() return readfile(ConfigFile) end)
    if not ok or type(raw) ~= "string" then return false, "อ่านไฟล์ไม่สำเร็จ" end
    local decOk, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not decOk or type(data) ~= "table" then return false, "JSON ไม่ถูกต้อง" end
    if type(data.State) == "table" then
        for k, v in pairs(data.State) do
            if State[k] ~= nil and type(v) == type(State[k]) then State[k] = v end
        end
    end
    if type(data.PreviewState) == "table" then
        for k, v in pairs(data.PreviewState) do
            if PreviewState[k] ~= nil and type(v) == type(PreviewState[k]) then PreviewState[k] = v end
        end
    end
    if type(data.CustomTagPrefix) == "string" and data.CustomTagPrefix ~= "" then
        CustomTagPrefix = data.CustomTagPrefix
    end
    return true, "โหลดการตั้งค่าสำเร็จ"
end

local function DeleteConfig()
    if type(delfile) ~= "function" or type(isfile) ~= "function" then return false, "delfile ไม่รองรับ" end
    local exists = false
    pcall(function() exists = isfile(ConfigFile) end)
    if not exists then return false, "ไม่พบไฟล์ให้ลบ" end
    local ok = pcall(function() delfile(ConfigFile) end)
    return ok, ok and "ลบไฟล์แล้ว" or "ลบไม่สำเร็จ"
end

--// UI Constructors
local function Create(className, props, children)
    local inst = Instance.new(className)
    if props then for k, v in pairs(props) do inst[k] = v end end
    if children then for _, c in ipairs(children) do c.Parent = inst end end
    return inst
end
local function AddCorner(parent, r) return Create("UICorner", { CornerRadius = UDim.new(0, r or 8), Parent = parent }) end
local function AddStroke(parent, c, t, tr)
    return Create("UIStroke", { Color = c or Theme.Border, Thickness = t or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = parent })
end
local function AddPadding(parent, t, b, l, r)
    return Create("UIPadding", { PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or t or 0), PaddingLeft = UDim.new(0, l or t or 0), PaddingRight = UDim.new(0, r or l or t or 0), Parent = parent })
end
local function Tween(inst, props, dur, style, dir)
    if not inst or not inst.Parent then return nil end
    local tw = TweenService:Create(inst, TweenInfo.new(dur or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function MakeDraggable(handle, target, onClick)
    local dragging, moved, dragInput, dragStart, startPos = false, false, nil, nil, nil
    TrackConnection(handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; moved = false; dragStart = input.Position; startPos = target.Position; dragInput = input
            local endedConn
            endedConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if endedConn then endedConn:Disconnect() end
                    if not moved and type(onClick) == "function" then onClick() end
                end
            end)
            TrackConnection(endedConn)
        end
    end))
    TrackConnection(handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end))
    TrackConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            if delta.Magnitude > 6 then moved = true end
            if moved then
                local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
                local absSize = target.AbsoluteSize
                target.Position = UDim2.new(
                    startPos.X.Scale, Clamp(startPos.X.Offset + delta.X, 4, math.max(4, vp.X - absSize.X - 4)),
                    startPos.Y.Scale, Clamp(startPos.Y.Offset + delta.Y, 4, math.max(4, vp.Y - absSize.Y - 4))
                )
            end
        end
    end))
end

--// Root ScreenGui
local ScreenGui = Create("ScreenGui", {
    Name = "TermuxGame_UI_v5",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
})
SafeParentGui(ScreenGui)

--// Toast Notifications
local ToastHolder = Create("Frame", {
    Name = "ToastHolder", AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -16, 1, -16), Size = UDim2.new(0, 280, 0, 220),
    BackgroundTransparency = 1, Parent = ScreenGui,
})
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 8), Parent = ToastHolder })

local function Notify(title, message, duration, kind)
    if Destroyed or not ToastHolder.Parent then return end
    local accentColor = (kind == "success" and Theme.Success) or (kind == "warn" and Theme.Warning) or (kind == "error" and Theme.Danger) or Theme.Accent
    local toast = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = Theme.BgSecondary,
        BackgroundTransparency = 0.08, BorderSizePixel = 0, ClipsDescendants = true, Parent = ToastHolder,
    })
    AddCorner(toast, 10)
    AddStroke(toast, accentColor, 1.2, 0.25)
    Create("Frame", { Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = accentColor, BorderSizePixel = 0, Parent = toast })
    Create("TextLabel", { Position = UDim2.new(0, 12, 0, 6), Size = UDim2.new(1, -20, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = tostring(title), TextColor3 = Theme.TextPrimary, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    Create("TextLabel", { Position = UDim2.new(0, 12, 0, 24), Size = UDim2.new(1, -20, 0, 22), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = tostring(message), TextColor3 = Theme.TextMuted, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Parent = toast })
    task.delay(duration or 2.6, function()
        if toast and toast.Parent then
            local tw = Tween(toast, { BackgroundTransparency = 1 }, 0.24)
            for _, d in ipairs(toast:GetDescendants()) do
                if d:IsA("TextLabel") then Tween(d, { TextTransparency = 1 }, 0.24)
                elseif d:IsA("UIStroke") then Tween(d, { Transparency = 1 }, 0.24)
                elseif d:IsA("Frame") then Tween(d, { BackgroundTransparency = 1 }, 0.24) end
            end
            if tw then tw.Completed:Wait() end
            if toast then toast:Destroy() end
        end
    end)
end

--// Draggable Circular Watermark (Top-Left)
local WatermarkBtn = Create("TextButton", {
    Name = "TermuxWatermarkCircle", Position = UDim2.new(0, 18, 0, 18),
    Size = UDim2.new(0, 54, 0, 54), BackgroundColor3 = Theme.BgPrimary,
    BackgroundTransparency = 0.05, Text = "", AutoButtonColor = false, ZIndex = 50, Parent = ScreenGui,
})
AddCorner(WatermarkBtn, 999)
local WatermarkStroke = AddStroke(WatermarkBtn, Theme.Accent, 2, 0.05)
Create("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 18, 68)), ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 8, 22)) }), Rotation = 45, Parent = WatermarkBtn })
local WatermarkInner = Create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(1, -10, 1, -10), BackgroundTransparency = 1, ZIndex = 51, Parent = WatermarkBtn })
AddCorner(WatermarkInner, 999)
local WatermarkInnerStroke = AddStroke(WatermarkInner, Theme.AccentBright, 1, 0.6)
local WatermarkSymbol = Create("TextLabel", { Position = UDim2.new(0, 0, 0, 6), Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "$_", TextColor3 = Theme.AccentBright, TextSize = 18, ZIndex = 52, Parent = WatermarkBtn })
Create("TextLabel", { Position = UDim2.new(0, 0, 0, 30), Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "TERMUX", TextColor3 = Theme.TextPrimary, TextSize = 8, ZIndex = 52, Parent = WatermarkBtn })
local WatermarkDot = Create("Frame", { Position = UDim2.new(1, -11, 0, 3), Size = UDim2.new(0, 10, 0, 10), BackgroundColor3 = Theme.Success, BorderSizePixel = 0, ZIndex = 53, Parent = WatermarkBtn })
AddCorner(WatermarkDot, 99); AddStroke(WatermarkDot, Theme.BgPrimary, 1.5, 0)

local WatermarkTag = Create("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(1, 8, 0.5, 0), Size = UDim2.new(0, 168, 0, 26), BackgroundColor3 = Theme.BgPrimary, BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 49, Parent = WatermarkBtn })
AddCorner(WatermarkTag, 8)
local WatermarkTagStroke = AddStroke(WatermarkTag, Theme.Border, 1, 0.2)
local WatermarkTagText = Create("TextLabel", { Size = UDim2.new(1, -10, 1, 0), Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "Termux:game | -- FPS", TextColor3 = Theme.TextTerminal, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 50, Parent = WatermarkTag })

BindAccent(function()
    WatermarkStroke.Color = Theme.Accent
    WatermarkInnerStroke.Color = Theme.AccentBright
    WatermarkSymbol.TextColor3 = Theme.AccentBright
    WatermarkTagStroke.Color = Theme.Border
end)

--// Main Window
local BaseWidth = 740
local DefaultHeight = 430

local MainWindow = Create("Frame", {
    Name = "MainWindow", Position = UDim2.new(0, 18, 0, 84),
    Size = UDim2.new(0, BaseWidth, 0, DefaultHeight),
    BackgroundColor3 = Theme.BgPrimary, BackgroundTransparency = State.Transparency,
    BorderSizePixel = 0, ClipsDescendants = true, Parent = ScreenGui,
})
AddCorner(MainWindow, 12)
local MainStroke = AddStroke(MainWindow, Theme.Accent, 1.4, 0.15)
local MainUIScale = Create("UIScale", { Scale = 1, Parent = MainWindow })

local function UpdateResponsiveScale()
    local cam = workspace.CurrentCamera
    if not cam then MainUIScale.Scale = State.UIScale; return end
    local vp = cam.ViewportSize
    local autoScale = Clamp(math.min((vp.X - 24) / BaseWidth, (vp.Y - 100) / DefaultHeight, 1.0), 0.56, 1.0)
    MainUIScale.Scale = Clamp(autoScale * State.UIScale, 0.50, 1.25)
end
UpdateResponsiveScale()
if workspace.CurrentCamera then
    TrackConnection(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateResponsiveScale))
end
BindAccent(function() MainStroke.Color = Theme.Accent end)

-- Title Bar
local TitleBar = Create("Frame", { Name = "TitleBar", Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = Theme.BgSecondary, BorderSizePixel = 0, Parent = MainWindow })
Create("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 18, 60)), ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 27)) }), Parent = TitleBar })
Create("Frame", { Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Theme.Border, BorderSizePixel = 0, Parent = TitleBar })

local HamburgerBtn = Create("TextButton", {
    Position = UDim2.new(0, 10, 0.5, -13), Size = UDim2.new(0, 30, 0, 26),
    BackgroundColor3 = Theme.BgCard, Font = Enum.Font.GothamBold, Text = "≡",
    TextColor3 = Theme.AccentBright, TextSize = 18, AutoButtonColor = false, Parent = TitleBar,
})
AddCorner(HamburgerBtn, 6)
local HamburgerStroke = AddStroke(HamburgerBtn, Theme.Border, 1, 0.25)

local TitleText = Create("TextLabel", {
    Position = UDim2.new(0, 48, 0, 0), Size = UDim2.new(0, 240, 1, 0),
    BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "Termux:game v6 ~$ _",
    TextColor3 = Theme.TextPrimary, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, Parent = TitleBar,
})

local StatusBadge = Create("TextLabel", {
    Position = UDim2.new(0, 250, 0.5, -10), Size = UDim2.new(0, 96, 0, 20),
    BackgroundColor3 = Theme.BgCard, Font = Enum.Font.Code, Text = "● CLEAN DEV",
    TextColor3 = Theme.Success, TextSize = 10, Parent = TitleBar,
})
AddCorner(StatusBadge, 6); AddStroke(StatusBadge, Theme.Border, 1, 0.3)

local HeaderBtnHolder = Create("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 118, 0, 26), BackgroundTransparency = 1, Parent = TitleBar })
local RatioBtn = Create("TextButton", { Size = UDim2.new(0, 48, 0, 26), BackgroundColor3 = Theme.BgCard, Font = Enum.Font.Code, Text = "3:2", TextColor3 = Theme.TextTerminal, TextSize = 11, AutoButtonColor = false, Visible = false, Parent = HeaderBtnHolder })
AddCorner(RatioBtn, 6); AddStroke(RatioBtn, Theme.Border, 1, 0.3)
local MinBtn = Create("TextButton", { Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(0, 56, 0, 0), BackgroundColor3 = Theme.BgCard, Font = Enum.Font.GothamBold, Text = "–", TextColor3 = Theme.TextPrimary, TextSize = 15, AutoButtonColor = false, Parent = HeaderBtnHolder })
AddCorner(MinBtn, 6); AddStroke(MinBtn, Theme.Border, 1, 0.3)
local CloseBtn = Create("TextButton", { Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(0, 88, 0, 0), BackgroundColor3 = Color3.fromRGB(58, 20, 40), Font = Enum.Font.GothamBold, Text = "×", TextColor3 = Theme.Danger, TextSize = 15, AutoButtonColor = false, Parent = HeaderBtnHolder })
AddCorner(CloseBtn, 6); AddStroke(CloseBtn, Theme.Danger, 1, 0.55)

-- Sidebar (152px wide) & ContentArea
local Sidebar = Create("Frame", {
    Name = "Sidebar", Position = UDim2.new(0, 0, 0, 42), Size = UDim2.new(0, 152, 1, -42),
    BackgroundColor3 = Theme.BgSecondary, BackgroundTransparency = 0.12, BorderSizePixel = 0, Parent = MainWindow,
})
Create("Frame", { Position = UDim2.new(1, -1, 0, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = Theme.Border, BorderSizePixel = 0, Parent = Sidebar })
AddPadding(Sidebar, 10, 10, 8, 8)
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = Sidebar })

local ContentArea = Create("Frame", {
    Name = "ContentArea", Position = UDim2.new(0, 152, 0, 42), Size = UDim2.new(1, -152, 1, -42),
    BackgroundTransparency = 1, ClipsDescendants = true, Parent = MainWindow,
})

--// Tab Builder
local Tabs, ActiveTabName = {}, nil
local SelectTab

local function CreateTab(name, icon, order)
    local btn = Create("TextButton", {
        Name = "Tab_" .. name, LayoutOrder = order or 1,
        Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Theme.BgCard, BackgroundTransparency = 0.45,
        Text = "", AutoButtonColor = false, Parent = Sidebar,
    })
    AddCorner(btn, 8)
    local indicator = Create("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(0, 3, 0.62, 0), BackgroundColor3 = Theme.AccentBright, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = btn })
    AddCorner(indicator, 99)
    local label = Create("TextLabel", { Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -14, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamSemibold, Text = (icon and (icon .. "  ") or "") .. name, TextColor3 = Theme.TextMuted, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = btn })
    local page = Create("ScrollingFrame", {
        Name = "Page_" .. name, Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 4, ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false, Parent = ContentArea,
    })
    AddPadding(page, 12, 16, 12, 14)
    Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = page })

    BindAccent(function()
        indicator.BackgroundColor3 = Theme.AccentBright
        page.ScrollBarImageColor3 = Theme.Accent
        if ActiveTabName == name then btn.BackgroundColor3 = Theme.AccentDark end
    end)
    TrackConnection(btn.MouseButton1Click:Connect(function() SelectTab(name) end))

    local tabObj = { Page = page, Button = btn, Indicator = indicator, Label = label }
    Tabs[name] = tabObj

    function tabObj:AddSection(title)
        return Create("TextLabel", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "// " .. string.upper(tostring(title)), TextColor3 = Theme.AccentBright, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = page })
    end

    function tabObj:AddInfoText(labelText, initialValue)
        local card = Create("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Theme.BgCard, BackgroundTransparency = 0.15, BorderSizePixel = 0, Parent = page })
        AddCorner(card, 8); local stroke = AddStroke(card, Theme.Border, 1, 0.35)
        BindAccent(function() stroke.Color = Theme.Border end)
        Create("TextLabel", { Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(0.45, 0, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = tostring(labelText), TextColor3 = Theme.TextMuted, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
        local right = Create("TextLabel", { Position = UDim2.new(0.45, 0, 0, 0), Size = UDim2.new(0.55, -12, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = tostring(initialValue or ""), TextColor3 = Theme.TextPrimary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })
        return { Set = function(_, v) right.Text = tostring(v) end }
    end

    function tabObj:AddToggle(title, subtitle, defaultVal, callback)
        local value = defaultVal == true
        local h = (subtitle and subtitle ~= "") and 46 or 36
        local row = Create("TextButton", { Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = Theme.BgCard, BackgroundTransparency = 0.12, Text = "", AutoButtonColor = false, Parent = page })
        AddCorner(row, 8); local stroke = AddStroke(row, Theme.Border, 1, 0.3)
        Create("TextLabel", { Position = UDim2.new(0, 12, 0, (subtitle and subtitle ~= "") and 6 or 0), Size = UDim2.new(1, -68, 0, (subtitle and subtitle ~= "") and 18 or h), BackgroundTransparency = 1, Font = Enum.Font.GothamSemibold, Text = tostring(title), TextColor3 = Theme.TextPrimary, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = row })
        if subtitle and subtitle ~= "" then
            Create("TextLabel", { Position = UDim2.new(0, 12, 0, 24), Size = UDim2.new(1, -68, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = tostring(subtitle), TextColor3 = Theme.TextMuted, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
        end
        local sw = Create("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.new(0, 40, 0, 20), BackgroundColor3 = value and Theme.Accent or Color3.fromRGB(45, 34, 65), BorderSizePixel = 0, Parent = row })
        AddCorner(sw, 99)
        local knob = Create("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = value and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0), Size = UDim2.new(0, 14, 0, 14), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, Parent = sw })
        AddCorner(knob, 99)
        local function Render(fire)
            Tween(sw, { BackgroundColor3 = value and Theme.Accent or Color3.fromRGB(45, 34, 65) }, 0.14)
            Tween(knob, { Position = value and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }, 0.14)
            if fire and type(callback) == "function" then pcall(callback, value) end
        end
        BindAccent(function() stroke.Color = Theme.Border; if value then sw.BackgroundColor3 = Theme.Accent end end)
        TrackConnection(row.MouseButton1Click:Connect(function() value = not value; Render(true) end))
        return { Set = function(_, v, f) value = v == true; Render(f == true) end, Get = function() return value end }
    end

    function tabObj:AddSlider(title, minVal, maxVal, defaultVal, decimals, suffix, callback)
        local currentVal = Clamp(tonumber(defaultVal) or minVal, minVal, maxVal)
        local dec, suf = decimals or 0, suffix or ""
        local card = Create("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = Theme.BgCard, BackgroundTransparency = 0.12, BorderSizePixel = 0, Parent = page })
        AddCorner(card, 8); local stroke = AddStroke(card, Theme.Border, 1, 0.3)
        Create("TextLabel", { Position = UDim2.new(0, 12, 0, 6), Size = UDim2.new(0.65, 0, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamSemibold, Text = tostring(title), TextColor3 = Theme.TextPrimary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
        local valLabel = Create("TextLabel", { Position = UDim2.new(0.65, 0, 0, 6), Size = UDim2.new(0.35, -12, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = tostring(Round(currentVal, dec)) .. suf, TextColor3 = Theme.AccentBright, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, Parent = card })
        local track = Create("Frame", { Position = UDim2.new(0, 12, 0, 31), Size = UDim2.new(1, -24, 0, 9), BackgroundColor3 = Color3.fromRGB(40, 29, 60), BorderSizePixel = 0, Parent = card })
        AddCorner(track, 99)
        local fill = Create("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = track })
        AddCorner(fill, 99)
        local knob = Create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(0, 14, 0, 14), BackgroundColor3 = Color3.fromRGB(245, 240, 255), BorderSizePixel = 0, ZIndex = 3, Parent = track })
        AddCorner(knob, 99); local ks = AddStroke(knob, Theme.Accent, 2, 0)
        BindAccent(function() stroke.Color = Theme.Border; fill.BackgroundColor3 = Theme.Accent; ks.Color = Theme.Accent; valLabel.TextColor3 = Theme.AccentBright end)
        local function ApplyVisual(val, fire)
            currentVal = Clamp(Round(val, dec), minVal, maxVal)
            local ratio = (maxVal > minVal) and ((currentVal - minVal) / (maxVal - minVal)) or 0
            fill.Size = UDim2.new(ratio, 0, 1, 0); knob.Position = UDim2.new(ratio, 0, 0.5, 0)
            valLabel.Text = tostring(currentVal) .. suf
            if fire and type(callback) == "function" then pcall(callback, currentVal) end
        end
        local sliding = false
        local function UpdateFromInput(input)
            ApplyVisual(minVal + (maxVal - minVal) * Clamp((input.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1), true)
        end
        local hit = Create("TextButton", { Position = UDim2.new(0, -4, 0, -8), Size = UDim2.new(1, 8, 1, 16), BackgroundTransparency = 1, Text = "", ZIndex = 4, Parent = track })
        TrackConnection(hit.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then sliding = true; UpdateFromInput(inp) end
        end))
        TrackConnection(UserInputService.InputChanged:Connect(function(inp)
            if sliding and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then UpdateFromInput(inp) end
        end))
        TrackConnection(UserInputService.InputEnded:Connect(function(inp)
            if sliding and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then sliding = false end
        end))
        ApplyVisual(currentVal, false)
        return { Set = function(_, v, f) ApplyVisual(tonumber(v) or minVal, f == true) end, Get = function() return currentVal end }
    end

    function tabObj:AddButton(title, callback, styleKind)
        local bg = (styleKind == "danger" and Color3.fromRGB(115, 32, 48)) or (styleKind == "secondary" and Theme.BgCard) or Theme.AccentDark
        local btn = Create("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = bg, BackgroundTransparency = 0.08, Font = Enum.Font.GothamSemibold, Text = tostring(title), TextColor3 = Theme.TextPrimary, TextSize = 12, AutoButtonColor = false, Parent = page })
        AddCorner(btn, 8); local stroke = AddStroke(btn, (styleKind == "danger") and Theme.Danger or Theme.Border, 1, 0.25)
        if styleKind ~= "danger" and styleKind ~= "secondary" then BindAccent(function() btn.BackgroundColor3 = Theme.AccentDark; stroke.Color = Theme.Border end) end
        TrackConnection(btn.MouseButton1Click:Connect(function() if type(callback) == "function" then pcall(callback) end end))
        return btn
    end

    function tabObj:AddButtonRow(items)
        local holder = Create("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Parent = page })
        local count = math.max(1, #items)
        Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = holder })
        for idx, item in ipairs(items) do
            local b = Create("TextButton", { LayoutOrder = idx, Size = UDim2.new(1 / count, -((count - 1) * 6) / count, 1, 0), BackgroundColor3 = Theme.BgCard, Font = Enum.Font.Code, Text = tostring(item.Text or ""), TextColor3 = Theme.TextTerminal, TextSize = 11, AutoButtonColor = false, Parent = holder })
            AddCorner(b, 7); local st = AddStroke(b, Theme.Border, 1, 0.25); BindAccent(function() st.Color = Theme.Border end)
            TrackConnection(b.MouseButton1Click:Connect(function() if type(item.Callback) == "function" then pcall(item.Callback) end end))
        end
        return holder
    end

    function tabObj:AddTextBox(title, placeholder, defaultText, onSubmit)
        local card = Create("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundColor3 = Theme.BgCard, BackgroundTransparency = 0.12, BorderSizePixel = 0, Parent = page })
        AddCorner(card, 8); local stroke = AddStroke(card, Theme.Border, 1, 0.3)
        Create("TextLabel", { Position = UDim2.new(0, 12, 0, 5), Size = UDim2.new(1, -24, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamSemibold, Text = tostring(title), TextColor3 = Theme.TextPrimary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
        local box = Create("TextBox", { Position = UDim2.new(0, 12, 0, 25), Size = UDim2.new(1, -24, 0, 25), BackgroundColor3 = Theme.BgInput, Font = Enum.Font.Code, PlaceholderText = tostring(placeholder or ""), PlaceholderColor3 = Theme.TextMuted, Text = tostring(defaultText or ""), TextColor3 = Theme.TextTerminal, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = card })
        AddCorner(box, 6); local bs = AddStroke(box, Theme.Border, 1, 0.2); AddPadding(box, 0, 0, 8, 8)
        BindAccent(function() stroke.Color = Theme.Border; bs.Color = Theme.Border end)
        TrackConnection(box.Focused:Connect(function() Tween(bs, { Color = Theme.AccentBright, Transparency = 0 }, 0.12) end))
        TrackConnection(box.FocusLost:Connect(function(enter)
            Tween(bs, { Color = Theme.Border, Transparency = 0.2 }, 0.12)
            if type(onSubmit) == "function" then pcall(onSubmit, box.Text, enter) end
        end))
        return { SetText = function(_, t) box.Text = tostring(t or "") end, GetText = function() return box.Text end, Box = box }
    end

    return tabObj
end

--// Create Exactly 5 Clean Tabs (NO Player Tab!)
local HomeTab     = CreateTab("Home", "⌘", 1)
local VisualTab   = CreateTab("Visual", "◐", 2)
local FinderTab   = CreateTab("Finder", "▤", 3)
local DesignTab   = CreateTab("Design", "✦", 4)
local TermuxTab   = CreateTab("Termux", "$_", 5)
local VSCodeTab   = CreateTab("code-the-vscode", "</>", 6)
local SettingsTab = CreateTab("Settings", "⚙", 7)

-- Forward declarations
local RefreshExplorer, RefreshFinder, RefreshDesignGallery, SelectFileById, RefreshSensorAndAutocomplete, TermuxPrint, ExecuteTermuxCommand, CleanupAll

--// TAB 1: HOME
HomeTab:AddSection("System Telemetry")
HomeTab:AddInfoText("User", LocalPlayer.Name .. " (@" .. LocalPlayer.DisplayName .. ")")
HomeTab:AddInfoText("Environment", GetExecutorName())
HomeTab:AddInfoText("Place ID", tostring(game.PlaceId))
local InfoPlayers = HomeTab:AddInfoText("Players", tostring(#Players:GetPlayers()))
local InfoFPS     = HomeTab:AddInfoText("Performance", "-- FPS")
local InfoPing    = HomeTab:AddInfoText("Network Ping", "-- ms")
local InfoMem     = HomeTab:AddInfoText("Memory Usage", "-- MB")
local InfoUptime  = HomeTab:AddInfoText("Session Uptime", "00:00")

HomeTab:AddSection("Quick Jump")
HomeTab:AddButtonRow({
    { Text = "Visual Designer", Callback = function() SelectTab("Visual") end },
    { Text = "Termux Shell", Callback = function() SelectTab("Termux") end },
    { Text = "code-the-vscode", Callback = function() SelectTab("code-the-vscode") end },
})

--// TAB 2: VISUAL — LIVE UI DESIGN PREVIEW & REAL-TIME CUSTOMIZER
VisualTab:AddSection("Live UI Design Preview")

local PreviewStage = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 128),
    BackgroundColor3 = Theme.BgInput,
    BorderSizePixel = 0,
    Parent = VisualTab.Page,
})
AddCorner(PreviewStage, 10)
AddStroke(PreviewStage, Theme.Border, 1, 0.4)

local PreviewCard = Create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(1, -28, 0, 96),
    BackgroundColor3 = Theme.BgCard,
    BackgroundTransparency = PreviewState.CardTransparency,
    BorderSizePixel = 0,
    Parent = PreviewStage,
})
local PreviewCorner = AddCorner(PreviewCard, PreviewState.CornerRadius)
local PreviewStroke = AddStroke(PreviewCard, Theme.Accent, PreviewState.StrokeThickness, 0.1)
local PreviewGrad = Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 22, 84)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 12, 32)),
    }),
    Rotation = 35,
    Enabled = PreviewState.ShowGradient,
    Parent = PreviewCard,
})

local PreviewBadge = Create("TextLabel", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -12, 0, 10),
    Size = UDim2.new(0, 62, 0, 18),
    BackgroundColor3 = Theme.AccentDark,
    Font = Enum.Font.Code,
    Text = "PREVIEW",
    TextColor3 = Theme.Success,
    TextSize = 9,
    Visible = PreviewState.ShowBadge,
    Parent = PreviewCard,
})
AddCorner(PreviewBadge, 5)

local PreviewTitle = Create("TextLabel", {
    Position = UDim2.new(0, 14, 0, 10),
    Size = UDim2.new(1, -92, 0, 24),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = PreviewState.Title,
    TextColor3 = Theme.TextPrimary,
    TextSize = PreviewState.TitleSize,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Parent = PreviewCard,
})

local PreviewSub = Create("TextLabel", {
    Position = UDim2.new(0, 14, 0, 34),
    Size = UDim2.new(1, -28, 0, 18),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    Text = PreviewState.Subtitle,
    TextColor3 = Theme.TextMuted,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Parent = PreviewCard,
})

local PreviewBtn = Create("TextButton", {
    Position = UDim2.new(0, 14, 1, -34),
    Size = UDim2.new(0, 136, 0, 24),
    BackgroundColor3 = Theme.Accent,
    Font = Enum.Font.GothamSemibold,
    Text = PreviewState.ButtonText,
    TextColor3 = Theme.TextPrimary,
    TextSize = 11,
    AutoButtonColor = false,
    Parent = PreviewCard,
})
local PreviewBtnCorner = AddCorner(PreviewBtn, math.max(4, math.floor(PreviewState.CornerRadius * 0.6)))

local function ApplyPreviewDesign()
    PreviewCorner.CornerRadius = UDim.new(0, PreviewState.CornerRadius)
    PreviewBtnCorner.CornerRadius = UDim.new(0, math.max(4, math.floor(PreviewState.CornerRadius * 0.6)))
    PreviewStroke.Thickness = PreviewState.StrokeThickness
    PreviewStroke.Enabled = PreviewState.ShowStroke
    PreviewStroke.Color = Theme.Accent
    PreviewCard.BackgroundTransparency = PreviewState.CardTransparency
    PreviewGrad.Enabled = PreviewState.ShowGradient
    PreviewBadge.Visible = PreviewState.ShowBadge
    PreviewBadge.BackgroundColor3 = Theme.AccentDark
    PreviewTitle.Text = PreviewState.Title
    PreviewTitle.TextSize = PreviewState.TitleSize
    PreviewSub.Text = PreviewState.Subtitle
    PreviewBtn.Text = PreviewState.ButtonText
    PreviewBtn.BackgroundColor3 = Theme.Accent
end

BindAccent(ApplyPreviewDesign)

local function GeneratePreviewLuauCode()
    local c = Theme.Accent
    return string.format([[-- Generated by Termux:game v5.0 Visual Designer
local Card = Instance.new("Frame")
Card.Size = UDim2.new(0, 320, 0, 96)
Card.BackgroundColor3 = Color3.fromRGB(26, 18, 43)
Card.BackgroundTransparency = %.2f
Card.BorderSizePixel = 0

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, %d)
Corner.Parent = Card

local Stroke = Instance.new("UIStroke")
Stroke.Enabled = %s
Stroke.Thickness = %.1f
Stroke.Color = Color3.fromRGB(%d, %d, %d)
Stroke.Parent = Card

local Title = Instance.new("TextLabel")
Title.Text = %q
Title.TextSize = %d
Title.Font = Enum.Font.GothamBold
Title.TextColor3 = Color3.fromRGB(245, 240, 255)
Title.BackgroundTransparency = 1
Title.Parent = Card

local Button = Instance.new("TextButton")
Button.Text = %q
Button.BackgroundColor3 = Color3.fromRGB(%d, %d, %d)
Button.TextColor3 = Color3.fromRGB(245, 240, 255)
Button.Parent = Card
]],
        PreviewState.CardTransparency,
        PreviewState.CornerRadius,
        tostring(PreviewState.ShowStroke),
        PreviewState.StrokeThickness,
        math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5),
        PreviewState.Title,
        PreviewState.TitleSize,
        PreviewState.ButtonText,
        math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)
    )
end

VisualTab:AddSection("Adjust Design Properties")
VisualTab:AddTextBox("Title Text", "พิมพ์ชื่อหัวข้อบนการ์ดตัวอย่าง...", PreviewState.Title, function(txt)
    PreviewState.Title = (txt ~= "" and txt) or "Termux:game Card"
    ApplyPreviewDesign()
end)
VisualTab:AddTextBox("Button Text", "พิมพ์ข้อความบนปุ่ม...", PreviewState.ButtonText, function(txt)
    PreviewState.ButtonText = (txt ~= "" and txt) or "Action Button"
    ApplyPreviewDesign()
end)
VisualTab:AddSlider("Corner Radius", 0, 24, PreviewState.CornerRadius, 0, " px", function(v)
    PreviewState.CornerRadius = v; ApplyPreviewDesign()
end)
VisualTab:AddSlider("Border Thickness", 0, 4, PreviewState.StrokeThickness, 1, " px", function(v)
    PreviewState.StrokeThickness = v; ApplyPreviewDesign()
end)
VisualTab:AddSlider("Card Transparency", 0, 0.8, PreviewState.CardTransparency, 2, "", function(v)
    PreviewState.CardTransparency = v; ApplyPreviewDesign()
end)
VisualTab:AddSlider("Title Font Size", 10, 22, PreviewState.TitleSize, 0, " px", function(v)
    PreviewState.TitleSize = v; ApplyPreviewDesign()
end)
VisualTab:AddToggle("Show Border Stroke", "แสดงเส้นขอบการ์ด", PreviewState.ShowStroke, function(v)
    PreviewState.ShowStroke = v; ApplyPreviewDesign()
end)
VisualTab:AddToggle("Show Glow Gradient", "เปิดพื้นหลังไล่สีม่วงดำ", PreviewState.ShowGradient, function(v)
    PreviewState.ShowGradient = v; ApplyPreviewDesign()
end)
VisualTab:AddToggle("Show Status Badge", "แสดงป้าย PREVIEW มุมขวาบน", PreviewState.ShowBadge, function(v)
    PreviewState.ShowBadge = v; ApplyPreviewDesign()
end)

VisualTab:AddSection("Accent & Export to Code")
VisualTab:AddButtonRow({
    { Text = "Purple", Callback = function() State.ActiveAccent = "purple"; ApplyAccentPreset("purple") end },
    { Text = "Violet", Callback = function() State.ActiveAccent = "violet"; ApplyAccentPreset("violet") end },
    { Text = "Cyber", Callback = function() State.ActiveAccent = "cyber"; ApplyAccentPreset("cyber") end },
    { Text = "Amethyst", Callback = function() State.ActiveAccent = "amethyst"; ApplyAccentPreset("amethyst") end },
})
VisualTab:AddButtonRow({
    { Text = "Copy Luau Code", Callback = function()
        local code = GeneratePreviewLuauCode()
        local ok = SafeCopy(code)
        Notify("Visual Designer", ok and "คัดลอกโค้ด Luau ของดีไซน์นี้แล้ว!" or "พร้อมส่งเข้า code-the-vscode แล้ว", 2.4, "success")
    end },
    { Text = "Send to code-the-vscode", Callback = function()
        local item = AddVFSItem("ui_preview.lua", "file", GeneratePreviewLuauCode(), "")
        SelectFileById(item.id)
        SelectTab("code-the-vscode")
        Notify("Exported", "ส่งโค้ดไปยังไฟล์ ui_preview.lua เรียบร้อยแล้ว", 2.4, "success")
    end },
})


--// TAB 3: FINDER (Full File Manager with ⋮ Vertical 3-Dot Menu)
FinderTab:AddSection("Finder — File Manager")

local FinderFilter = ""
local FinderActionMenu = Create("Frame", {
    Name = "FinderActionMenu",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -18, 0, 56),
    Size = UDim2.new(0, 168, 0, 174),
    BackgroundColor3 = Theme.BgSecondary,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 95,
    Parent = ContentArea,
})
AddCorner(FinderActionMenu, 8)
AddStroke(FinderActionMenu, Theme.Accent, 1.3, 0.15)
AddPadding(FinderActionMenu, 6, 6, 6, 6)
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3), Parent = FinderActionMenu })

local FinderRenameBar = Create("Frame", {
    Name = "FinderRenameBar",
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Theme.BgCard,
    BorderSizePixel = 0,
    Visible = false,
    Parent = FinderTab.Page,
})
AddCorner(FinderRenameBar, 7)
AddStroke(FinderRenameBar, Theme.AccentBright, 1, 0.2)
local FinderRenameBox = Create("TextBox", {
    Position = UDim2.new(0, 8, 0.5, -11),
    Size = UDim2.new(1, -76, 0, 22),
    BackgroundColor3 = Theme.BgInput,
    Font = Enum.Font.Code,
    PlaceholderText = "ชื่อไฟล์ใหม่ เช่น app.lua",
    PlaceholderColor3 = Theme.TextMuted,
    Text = "",
    TextColor3 = Theme.TextPrimary,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
    Parent = FinderRenameBar,
})
AddCorner(FinderRenameBox, 5)
AddPadding(FinderRenameBox, 0, 0, 6, 6)
local FinderRenameSaveBtn = Create("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -6, 0.5, 0),
    Size = UDim2.new(0, 58, 0, 22),
    BackgroundColor3 = Theme.AccentDark,
    Font = Enum.Font.Code,
    Text = "บันทึก",
    TextColor3 = Theme.Success,
    TextSize = 10,
    AutoButtonColor = false,
    Parent = FinderRenameBar,
})
AddCorner(FinderRenameSaveBtn, 5)

local FinderRenameTargetId = nil
local FinderActionTargetId = nil

local function AddFinderMenuBtn(order, label, callback, color)
    local b = Create("TextButton", {
        LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundColor3 = Theme.BgCard,
        Font = Enum.Font.GothamSemibold,
        Text = "  " .. label,
        TextColor3 = color or Theme.TextPrimary,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        ZIndex = 96,
        Parent = FinderActionMenu,
    })
    AddCorner(b, 5)
    TrackConnection(b.MouseButton1Click:Connect(function()
        FinderActionMenu.Visible = false
        local target = FindVFSItemById(FinderActionTargetId)
        if target and type(callback) == "function" then
            pcall(callback, target)
        end
    end))
    return b
end

AddFinderMenuBtn(1, "เปิดใช้งาน (Open)", function(it)
    SelectFileById(it.id)
    SelectTab("code-the-vscode")
    Notify("Finder", "เปิดไฟล์ " .. it.name .. " ใน code-the-vscode", 2, "success")
end, Theme.Success)

AddFinderMenuBtn(2, "ลบ (Delete)", function(it)
    if #VFS.Items <= 1 then
        Notify("Finder", "ต้องเหลืออย่างน้อย 1 รายการ", 2, "warn")
        return
    end
    for i, v in ipairs(VFS.Items) do
        if v.id == it.id then table.remove(VFS.Items, i); break end
    end
    if VFS.ActiveFileId == it.id then
        SelectFileById(VFS.Items[1].id)
    else
        RefreshExplorer()
    end
    if RefreshFinder then RefreshFinder() end
    Notify("Finder", "ลบ " .. it.name .. " เรียบร้อย", 2, "warn")
end, Theme.Danger)

AddFinderMenuBtn(3, "คัดลอก (Copy)", function(it)
    if it.kind == "file" then
        local base = it.name:gsub("%.([%w_]+)$", "")
        local ext = GetExtension(it.name)
        local copyName = base .. "_copy." .. (ext ~= "" and ext or "lua")
        local dup = AddVFSItem(copyName, "file", it.content or "", it.folder or "")
        SafeCopy(it.content or "")
        if RefreshExplorer then RefreshExplorer() end
        if RefreshFinder then RefreshFinder() end
        Notify("Finder", "คัดลอกเป็น " .. dup.name .. " แล้ว", 2.2, "success")
    else
        SafeCopy(it.name)
        Notify("Finder", "คัดลอกชื่อโฟลเดอร์ " .. it.name, 2, "success")
    end
end)

AddFinderMenuBtn(4, "เปลี่ยนชื่อ (Rename)", function(it)
    FinderRenameTargetId = it.id
    FinderRenameBox.Text = it.name
    FinderRenameBar.Visible = true
    FinderRenameBox:CaptureFocus()
end)

AddFinderMenuBtn(5, "แชร์ (Share)", function(it)
    local shareText = "-- Shared from Termux:game Finder: " .. it.name .. "\n" .. tostring(it.content or "")
    local ok = SafeCopy(shareText)
    Notify("Share", ok and ("คัดลอกลิงก์/โค้ดสำหรับแชร์ " .. it.name .. " แล้ว") or ("พร้อมแชร์ไฟล์ " .. it.name), 2.5, "success")
end, Theme.AccentBright)

AddFinderMenuBtn(6, "ย้าย (Move)", function(it)
    if it.kind ~= "file" then
        Notify("Move", "ย้ายได้เฉพาะไฟล์สคริปต์", 2, "warn")
        return
    end
    local folders = { "" }
    for _, v in ipairs(VFS.Items) do
        if v.kind == "folder" then table.insert(folders, v.name) end
    end
    local curIdx = 1
    for i, f in ipairs(folders) do
        if f == (it.folder or "") then curIdx = i; break end
    end
    local nextFolder = folders[(curIdx % #folders) + 1]
    it.folder = nextFolder
    if RefreshExplorer then RefreshExplorer() end
    if RefreshFinder then RefreshFinder() end
    Notify("Move", "ย้าย " .. it.name .. " → " .. (nextFolder ~= "" and (nextFolder .. "/") or "root/"), 2.2, "success")
end)

TrackConnection(FinderRenameSaveBtn.MouseButton1Click:Connect(function()
    local target = FindVFSItemById(FinderRenameTargetId)
    local nn = tostring(FinderRenameBox.Text or ""):match("^%s*(.-)%s*$")
    if target and nn ~= "" then
        if target.kind == "file" and not nn:find("%.") then nn = nn .. ".lua" end
        target.name = nn
        if VFS.ActiveFileId == target.id then FileNameInput.Text = nn end
        SaveFileToDisk(target)
        if RefreshExplorer then RefreshExplorer() end
        if RefreshFinder then RefreshFinder() end
        Notify("Renamed", "เปลี่ยนชื่อเป็น " .. nn .. " แล้ว", 2, "success")
    end
    FinderRenameBar.Visible = false
end))

local FinderSearchBox = FinderTab:AddTextBox("ค้นหาไฟล์ใน Finder", "พิมพ์ชื่อไฟล์หรือนามสกุล เช่น .lua, .txt, main", "", function(txt)
    FinderFilter = string.lower(tostring(txt or ""))
    if RefreshFinder then RefreshFinder() end
end)
TrackConnection(FinderSearchBox.Box:GetPropertyChangedSignal("Text"):Connect(function()
    FinderFilter = string.lower(FinderSearchBox.Box.Text or "")
    if RefreshFinder then RefreshFinder() end
end))

FinderTab:AddButtonRow({
    { Text = "+ New File", Callback = function()
        local it = AddVFSItem("script_" .. VFS.NextId .. ".lua", "file", "-- New file created in Finder\nprint(\"Hello Finder\")\n", "")
        SelectFileById(it.id)
        if RefreshFinder then RefreshFinder() end
        Notify("Finder", "สร้าง " .. it.name .. " แล้ว", 2, "success")
    end },
    { Text = "+ New Folder", Callback = function()
        local it = AddVFSItem("folder_" .. VFS.NextId, "folder", "", "")
        if RefreshExplorer then RefreshExplorer() end
        if RefreshFinder then RefreshFinder() end
        Notify("Finder", "สร้างโฟลเดอร์ " .. it.name .. " แล้ว", 2, "success")
    end },
    { Text = "Refresh", Callback = function()
        if RefreshFinder then RefreshFinder() end
    end },
})

local FinderListContainer = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    Parent = FinderTab.Page,
})
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5), Parent = FinderListContainer })

RefreshFinder = function()
    for _, ch in ipairs(FinderListContainer:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end
    for idx, item in ipairs(VFS.Items) do
        local fullPath = ((item.folder and item.folder ~= "") and (item.folder .. "/" .. item.name) or item.name)
        if FinderFilter == "" or string.lower(fullPath):find(FinderFilter, 1, true) then
            local row = Create("Frame", {
                LayoutOrder = idx,
                Size = UDim2.new(1, 0, 0, 40),
                BackgroundColor3 = (item.id == VFS.ActiveFileId) and Theme.AccentDark or Theme.BgCard,
                BackgroundTransparency = (item.id == VFS.ActiveFileId) and 0.1 or 0.18,
                BorderSizePixel = 0,
                Parent = FinderListContainer,
            })
            AddCorner(row, 8)
            AddStroke(row, (item.id == VFS.ActiveFileId) and Theme.AccentBright or Theme.Border, 1, 0.3)

            local icon = (item.kind == "folder") and "📁" or "📄"
            local sizeText = (item.kind == "folder") and "FOLDER" or (tostring(#tostring(item.content or "")) .. " B")
            local tag = VFS.Installed[string.lower(item.name)] and " • npm" or ""

            local openBtn = Create("TextButton", {
                Position = UDim2.new(0, 10, 0, 4),
                Size = UDim2.new(1, -52, 0, 18),
                BackgroundTransparency = 1,
                Font = Enum.Font.Code,
                Text = icon .. " " .. fullPath,
                TextColor3 = Theme.TextPrimary,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = row,
            })
            Create("TextLabel", {
                Position = UDim2.new(0, 10, 0, 22),
                Size = UDim2.new(1, -52, 0, 14),
                BackgroundTransparency = 1,
                Font = Enum.Font.Code,
                Text = sizeText .. tag,
                TextColor3 = Theme.TextMuted,
                TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = row,
            })

            -- Vertical 3-dot button (⋮) near the far right of each file row
            local vDotBtn = Create("TextButton", {
                Name = "FinderDotBtn",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -6, 0.5, 0),
                Size = UDim2.new(0, 28, 0, 28),
                BackgroundColor3 = Theme.BgInput,
                Font = Enum.Font.GothamBold,
                Text = "⋮",
                TextColor3 = Theme.AccentBright,
                TextSize = 16,
                AutoButtonColor = false,
                Parent = row,
            })
            AddCorner(vDotBtn, 6)

            TrackConnection(openBtn.MouseButton1Click:Connect(function()
                SelectFileById(item.id)
                if item.kind == "file" then
                    SelectTab("code-the-vscode")
                end
            end))

            TrackConnection(vDotBtn.MouseButton1Click:Connect(function()
                FinderActionTargetId = item.id
                FinderActionMenu.Visible = not FinderActionMenu.Visible
            end))
        end
    end
end

--// TAB 4: DESIGN (UI & GUI Template Library with Cloud Upload ☁↑ to Finder)
DesignTab:AddSection("Design — UI & GUI Library")

local DesignTemplates = {
    {
        id = 1,
        name = "Dark Purple Window",
        filename = "dark_purple_window.lua",
        category = "GUI",
        desc = "หน้าต่างหลักดำม่วงพร้อม Title Bar, Corner และ UIStroke",
        code = "-- Design: Dark Purple Window (Cloned to Finder)\nlocal sg = Instance.new(\"ScreenGui\")\nsg.Name = \"DarkPurpleWindow\"\nlocal win = Instance.new(\"Frame\")\nwin.Size = UDim2.new(0, 420, 0, 280)\nwin.Position = UDim2.new(0.5, -210, 0.5, -140)\nwin.BackgroundColor3 = Color3.fromRGB(16, 11, 27)\nlocal corner = Instance.new(\"UICorner\")\ncorner.CornerRadius = UDim.new(0, 12)\ncorner.Parent = win\nwin.Parent = sg\n",
    },
    {
        id = 2,
        name = "Floating Circle Watermark",
        filename = "floating_watermark.lua",
        category = "UI",
        desc = "วงกลมลายน้ำลากได้พร้อมขอบนีออนม่วง",
        code = "-- Design: Floating Circle Watermark\nlocal btn = Instance.new(\"TextButton\")\nbtn.Size = UDim2.new(0, 54, 0, 54)\nbtn.Position = UDim2.new(0, 18, 0, 18)\nbtn.BackgroundColor3 = Color3.fromRGB(18, 13, 30)\nbtn.Text = \"$_\"\nbtn.TextColor3 = Color3.fromRGB(192, 132, 252)\nlocal c = Instance.new(\"UICorner\")\nc.CornerRadius = UDim.new(1, 0)\nc.Parent = btn\n",
    },
    {
        id = 3,
        name = "Toast Notification Card",
        filename = "toast_card.lua",
        category = "UI",
        desc = "การ์ดแจ้งเตือนด้านขวาล่างพร้อมแถบสีสถานะ",
        code = "-- Design: Toast Notification Card\nlocal toast = Instance.new(\"Frame\")\ntoast.Size = UDim2.new(0, 260, 0, 52)\ntoast.BackgroundColor3 = Color3.fromRGB(26, 18, 43)\nlocal bar = Instance.new(\"Frame\")\nbar.Size = UDim2.new(0, 4, 1, 0)\nbar.BackgroundColor3 = Color3.fromRGB(74, 222, 128)\nbar.Parent = toast\n",
    },
    {
        id = 4,
        name = "Top Status HUD Bar",
        filename = "status_hud_bar.lua",
        category = "HUD",
        desc = "แถบแสดง FPS / Ping / ชื่อระบบด้านบน",
        code = "-- Design: Top Status HUD Bar\nlocal hud = Instance.new(\"TextLabel\")\nhud.Size = UDim2.new(0, 200, 0, 28)\nhud.BackgroundColor3 = Color3.fromRGB(14, 10, 22)\nhud.Text = \"Termux:game | 144 FPS\"\nhud.TextColor3 = Color3.fromRGB(216, 180, 254)\n",
    },
    {
        id = 5,
        name = "Modern Action Card",
        filename = "action_card.lua",
        category = "Component",
        desc = "การ์ดแสดงหัวข้อ + คำอธิบาย + ปุ่มกดสีม่วง",
        code = GeneratePreviewLuauCode(),
    },
}
local NextDesignId = 6

DesignTab:AddButtonRow({
    { Text = "+ Add From Visual", Callback = function()
        table.insert(DesignTemplates, {
            id = NextDesignId,
            name = PreviewState.Title,
            filename = "design_" .. tostring(NextDesignId) .. ".lua",
            category = "UI",
            desc = "เพิ่มจาก Visual Designer โดยตรง",
            code = GeneratePreviewLuauCode(),
        })
        NextDesignId += 1
        RefreshDesignGallery()
        Notify("Design", "เพิ่มดีไซน์ใหม่เข้าคลังเรียบร้อย!", 2.2, "success")
    end },
    { Text = "+ Add From Editor", Callback = function()
        local active = FindVFSItemById(VFS.ActiveFileId)
        if not active or active.kind ~= "file" then return end
        table.insert(DesignTemplates, {
            id = NextDesignId,
            name = active.name:gsub("%.([%w_]+)$", ""),
            filename = active.name,
            category = "Custom",
            desc = "นำเข้าจาก code-the-vscode (" .. active.name .. ")",
            code = active.content or "",
        })
        NextDesignId += 1
        RefreshDesignGallery()
        Notify("Design", "เพิ่ม " .. active.name .. " เข้าคลัง Design แล้ว!", 2.2, "success")
    end },
})

local DesignListContainer = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    Parent = DesignTab.Page,
})
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = DesignListContainer })

RefreshDesignGallery = function()
    for _, ch in ipairs(DesignListContainer:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end
    for idx, tpl in ipairs(DesignTemplates) do
        local card = Create("Frame", {
            LayoutOrder = idx,
            Size = UDim2.new(1, 0, 0, 62),
            BackgroundColor3 = Theme.BgCard,
            BackgroundTransparency = 0.14,
            BorderSizePixel = 0,
            Parent = DesignListContainer,
        })
        AddCorner(card, 8)
        AddStroke(card, Theme.Border, 1, 0.3)

        local badge = Create("TextLabel", {
            Position = UDim2.new(0, 10, 0, 7),
            Size = UDim2.new(0, 58, 0, 16),
            BackgroundColor3 = Theme.AccentDark,
            Font = Enum.Font.Code,
            Text = tpl.category or "UI",
            TextColor3 = Theme.TextPrimary,
            TextSize = 9,
            Parent = card,
        })
        AddCorner(badge, 4)

        Create("TextLabel", {
            Position = UDim2.new(0, 74, 0, 6),
            Size = UDim2.new(1, -158, 0, 18),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            Text = tpl.name,
            TextColor3 = Theme.TextPrimary,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        })

        Create("TextLabel", {
            Position = UDim2.new(0, 10, 0, 28),
            Size = UDim2.new(1, -110, 0, 26),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            Text = tpl.desc or "",
            TextColor3 = Theme.TextMuted,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = card,
        })

        -- Cloud Upload Button (☁ ↑): clones template into Finder WITHOUT modifying original Design!
        local uploadBtn = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -34, 0.5, 0),
            Size = UDim2.new(0, 64, 0, 28),
            BackgroundColor3 = Theme.AccentDark,
            Font = Enum.Font.Code,
            Text = "☁↑ Finder",
            TextColor3 = Theme.Success,
            TextSize = 9,
            AutoButtonColor = false,
            Parent = card,
        })
        AddCorner(uploadBtn, 6)
        AddStroke(uploadBtn, Theme.Success, 1, 0.45)

        local delTplBtn = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -6, 0.5, 0),
            Size = UDim2.new(0, 22, 0, 28),
            BackgroundColor3 = Theme.BgInput,
            Font = Enum.Font.GothamBold,
            Text = "×",
            TextColor3 = Theme.Danger,
            TextSize = 13,
            AutoButtonColor = false,
            Parent = card,
        })
        AddCorner(delTplBtn, 6)

        TrackConnection(uploadBtn.MouseButton1Click:Connect(function()
            -- Clone a separate editable copy into Finder/VFS so the original Design is untouched!
            local cloneFile = AddVFSItem(tpl.filename, "file", tpl.code, "")
            SaveFileToDisk(cloneFile)
            SelectFileById(cloneFile.id)
            if RefreshFinder then RefreshFinder() end
            Notify("Design → Finder", "อัพโหลดสำเนา " .. cloneFile.name .. " ไปยัง Finder แล้ว (ต้นฉบับไม่เปลี่ยน)", 2.8, "success")
            SelectTab("code-the-vscode")
        end))

        TrackConnection(delTplBtn.MouseButton1Click:Connect(function()
            for i, d in ipairs(DesignTemplates) do
                if d.id == tpl.id then table.remove(DesignTemplates, i); break end
            end
            RefreshDesignGallery()
            Notify("Design", "ลบแม่แบบ " .. tpl.name .. " แล้ว", 2, "warn")
        end))
    end
end


--// TAB 5: TERMUX (Dedicated Terminal Only)
TermuxTab:AddSection("Termux:game Shell v5.0")

local ConsoleFrame = Create("Frame", { Size = UDim2.new(1, 0, 0, 224), BackgroundColor3 = Theme.BgInput, BorderSizePixel = 0, Parent = TermuxTab.Page })
AddCorner(ConsoleFrame, 8)
local ConsoleStroke = AddStroke(ConsoleFrame, Theme.Border, 1, 0.2)
BindAccent(function() ConsoleStroke.Color = Theme.Border end)

local ConsoleScroll = Create("ScrollingFrame", {
    Position = UDim2.new(0, 8, 0, 8), Size = UDim2.new(1, -16, 1, -16),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    Parent = ConsoleFrame,
})
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = ConsoleScroll })

local ConsoleLineCount = 0
TermuxPrint = function(text, color)
    ConsoleLineCount += 1
    local line = Create("TextLabel", {
        LayoutOrder = ConsoleLineCount, Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, Font = Enum.Font.Code, Text = tostring(text),
        TextColor3 = color or Theme.TextTerminal, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true, Parent = ConsoleScroll,
    })
    local children = ConsoleScroll:GetChildren()
    if #children > 101 then
        for _, child in ipairs(children) do if child:IsA("TextLabel") then child:Destroy(); break end end
    end
    task.defer(function()
        if ConsoleScroll and ConsoleScroll.Parent then
            ConsoleScroll.CanvasPosition = Vector2.new(0, ConsoleScroll.AbsoluteCanvasSize.Y)
        end
    end)
    return line
end

local function ClearConsole()
    for _, child in ipairs(ConsoleScroll:GetChildren()) do if child:IsA("TextLabel") then child:Destroy() end end
end

local function RunLuaCodeSafely(src, displayName)
    local label = tostring(displayName or "script.lua")
    local okSyntax, sensorMsg = CheckSyntax(src, label)
    if not okSyntax and sensorMsg:sub(1, 6) ~= "DEPREC" then
        TermuxPrint("[ERROR] " .. sensorMsg, Theme.Danger)
        Notify("Run Failed", sensorMsg, 3, "error")
        return false
    end
    if type(loadstring) ~= "function" then
        TermuxPrint("[WARN] loadstring() ไม่พร้อมใช้งานในสภาพแวดล้อมนี้", Theme.Warning)
        return false
    end
    local chunk, compErr = loadstring(src)
    if not chunk then
        TermuxPrint("[COMPILE ERR] " .. tostring(compErr), Theme.Danger)
        return false
    end
    if type(setfenv) == "function" then
        local env = setmetatable({
            print = function(...)
                local p = {}
                for i = 1, select("#", ...) do p[i] = tostring(select(i, ...)) end
                TermuxPrint(table.concat(p, " "), Theme.TextPrimary)
            end,
            warn = function(...)
                local p = {}
                for i = 1, select("#", ...) do p[i] = tostring(select(i, ...)) end
                TermuxPrint("[WARN] " .. table.concat(p, " "), Theme.Warning)
            end,
        }, { __index = getfenv(0) })
        pcall(setfenv, chunk, env)
    end
    local ok, err = pcall(chunk)
    if ok then
        TermuxPrint("[OK] Executed " .. label .. " successfully.", Theme.Success)
        Notify("Executed", "รัน " .. label .. " สำเร็จ", 2.2, "success")
        return true
    end
    TermuxPrint("[RUNTIME ERR] " .. tostring(err), Theme.Danger)
    return false
end

ExecuteTermuxCommand = function(rawInput)
    local trimmed = tostring(rawInput or ""):match("^%s*(.-)%s*$")
    if trimmed == "" then return end
    if trimmed == "!!" then
        if #CommandHistory > 0 then trimmed = CommandHistory[#CommandHistory]
        else TermuxPrint("history empty.", Theme.Warning); return end
    end
    table.insert(CommandHistory, trimmed)
    if #CommandHistory > MAX_HISTORY then table.remove(CommandHistory, 1) end
    TermuxPrint("~/termux-game $ " .. trimmed, Theme.AccentBright)

    local parts = {}
    for token in string.gmatch(trimmed, "%S+") do table.insert(parts, token) end
    local cmd = string.lower(parts[1] or "")
    local arg1, arg2, arg3 = parts[2], parts[3], parts[4]

    if cmd == "npm" and arg1 then
        if arg2 and string.lower(arg2) == "start" then
            local targetName = NormalizeFilePath(arg1)
            local item = FindVFSItemByName(targetName)
            if not item then
                TermuxPrint("npm ERR! 404 Not Found: " .. targetName .. " (ลองพิมพ์: npm C://" .. targetName .. ")", Theme.Danger)
                return
            end
            TermuxPrint("> termux-game@5.0.0 start " .. item.name, Theme.TextMuted)
            if VFS.ActiveFileId ~= item.id then SelectFileById(item.id) end
            RunLuaCodeSafely(item.content, item.name)
            return
        else
            local targetPath = NormalizeFilePath(arg1)
            local folderPart = targetPath:match("^(.+)/[^/]+$") or ""
            local filePart = targetPath:match("[^/]+$") or targetPath
            if not filePart:find("%.") then filePart = filePart .. ".lua" end
            local existing = FindVFSItemByName(filePart)
            if not existing then
                existing = AddVFSItem(filePart, "file", "-- Installed via npm C://" .. filePart .. "\nprint(\"" .. filePart .. " ready!\")\n", folderPart)
            end
            VFS.Installed[string.lower(existing.name)] = true
            SaveFileToDisk(existing)
            TermuxPrint("added 1 package (" .. existing.name .. ") in 0.42s", Theme.Success)
            TermuxPrint("status: installed ✓  (run: npm " .. existing.name .. " start)", Theme.TextMuted)
            SelectFileById(existing.id)
            return
        end
    elseif cmd == "cat" and arg1 then
        local targetName = NormalizeFilePath(arg1)
        local item = FindVFSItemByName(targetName)
        if not item then TermuxPrint("cat: " .. targetName .. ": No such file", Theme.Danger); return end
        if item.kind == "folder" then TermuxPrint("cat: " .. item.name .. ": Is a directory", Theme.Warning); return end
        SelectFileById(item.id)
        TermuxPrint("--- " .. item.name .. " (loaded into code-the-vscode) ---", Theme.AccentBright)
        local n = 0
        for line in (tostring(item.content or "") .. "\n"):gmatch("([^\n]*)\n") do
            n += 1
            if n <= 20 then TermuxPrint(string.format("%2d | %s", n, line), Theme.TextPrimary) end
        end
    elseif cmd == "touch" and arg1 then
        local it = AddVFSItem(arg1, "file", "-- " .. arg1 .. "\n", "")
        SelectFileById(it.id); TermuxPrint("created: " .. it.name, Theme.Success)
    elseif cmd == "mkdir" and arg1 then
        local it = AddVFSItem(arg1, "folder", "", "")
        RefreshExplorer(); TermuxPrint("mkdir: " .. it.name, Theme.Success)
    elseif cmd == "rm" and arg1 then
        local it = FindVFSItemByName(arg1)
        if not it then TermuxPrint("rm: not found: " .. arg1, Theme.Danger); return end
        for i, v in ipairs(VFS.Items) do if v.id == it.id then table.remove(VFS.Items, i); break end end
        RefreshExplorer(); TermuxPrint("removed: " .. it.name, Theme.Warning)
    elseif cmd == "ls" then
        local list = {}
        for _, it in ipairs(VFS.Items) do table.insert(list, it.kind == "folder" and (it.name .. "/") or it.name) end
        TermuxPrint(table.concat(list, "  "), Theme.TextPrimary)
    elseif cmd == "code" or cmd == "vscode" or cmd == "code-the-vscode" then
        SelectTab("code-the-vscode")
    elseif cmd == "visual" then
        SelectTab("Visual")
    elseif cmd == "finder" then
        SelectTab("Finder")
    elseif cmd == "design" then
        SelectTab("Design")
    elseif cmd == "help" then
        TermuxPrint("=== Termux:game v5.0 (Clean Dev Commands) ===", Theme.Success)
        TermuxPrint("  npm C://main.lua   — ติดตั้งไฟล์เข้า workspace", Theme.AccentBright)
        TermuxPrint("  cat main.lua       — เลือกและดูไฟล์", Theme.AccentBright)
        TermuxPrint("  npm main.lua start — รันไฟล์ที่เลือก", Theme.AccentBright)
        TermuxPrint("  ls, touch <f>, mkdir <d>, rm <f>, pwd", Theme.TextPrimary)
        TermuxPrint("  whoami, id, uname, neofetch, fps, ping, mem, date, uptime", Theme.TextPrimary)
        TermuxPrint("  echo <msg>, calc <a> <op> <b>, rand <a> <b>, history, !!", Theme.TextPrimary)
        TermuxPrint("  code / visual / theme <name> / save / load / clear / exit", Theme.TextPrimary)
    elseif cmd == "clear" or cmd == "cls" then ClearConsole(); TermuxPrint("Termux ready.", Theme.TextMuted)
    elseif cmd == "pwd" then TermuxPrint("/data/data/com.termux/files/home/termux-game", Theme.Success)
    elseif cmd == "whoami" then TermuxPrint(LocalPlayer.Name .. " (" .. LocalPlayer.DisplayName .. ")", Theme.Success)
    elseif cmd == "id" then TermuxPrint("uid=" .. tostring(LocalPlayer.UserId) .. " place=" .. tostring(game.PlaceId), Theme.Success)
    elseif cmd == "uname" then TermuxPrint("Termux:game Luau 5.0 (" .. GetExecutorName() .. ")", Theme.Success)
    elseif cmd == "neofetch" or cmd == "sysinfo" then
        local s = math.floor(os.clock() - StartClock)
        TermuxPrint("Termux:game v5.0 Clean Dev Suite", Theme.AccentBright)
        TermuxPrint("FPS: " .. LatestFPS .. " | Ping: " .. LatestPing .. " ms | Mem: " .. LatestMemMB .. " MB", Theme.Success)
        TermuxPrint("Files: " .. #VFS.Items .. " | Uptime: " .. string.format("%02d:%02d", math.floor(s / 60), s % 60), Theme.TextPrimary)
    elseif cmd == "date" then TermuxPrint(os.date("%Y-%m-%d %H:%M:%S"), Theme.Success)
    elseif cmd == "uptime" then local s = math.floor(os.clock() - StartClock); TermuxPrint(string.format("up %02d:%02d", math.floor(s / 60), s % 60), Theme.Success)
    elseif cmd == "fps" then TermuxPrint("FPS: " .. LatestFPS, Theme.Success)
    elseif cmd == "ping" then TermuxPrint("Ping: " .. LatestPing .. " ms", Theme.Success)
    elseif cmd == "mem" then TermuxPrint("Memory: " .. LatestMemMB .. " MB", Theme.Success)
    elseif cmd == "history" then for i, h in ipairs(CommandHistory) do TermuxPrint(string.format("%2d  %s", i, h), Theme.TextMuted) end
    elseif cmd == "echo" then TermuxPrint(trimmed:sub(6), Theme.TextPrimary)
    elseif cmd == "calc" then
        local a, op, b = tonumber(arg1), arg2, tonumber(arg3)
        if a and op and b then
            local r = (op == "+" and a + b) or (op == "-" and a - b) or ((op == "*" or op == "x") and a * b) or (op == "/" and (b ~= 0 and a / b or "ERR")) or (op == "^" and a ^ b) or "ERR"
            TermuxPrint("= " .. tostring(r), Theme.Success)
        else TermuxPrint("Usage: calc <a> <+|-|*|/|^> <b>", Theme.Warning) end
    elseif cmd == "rand" then
        local a, b = math.floor(tonumber(arg1) or 1), math.floor(tonumber(arg2) or 100)
        if a > b then a, b = b, a end
        TermuxPrint("random -> " .. math.random(a, b), Theme.Success)
    elseif cmd == "theme" and arg1 then
        if ApplyAccentPreset(arg1) then State.ActiveAccent = string.lower(arg1); TermuxPrint("Theme -> " .. State.ActiveAccent, Theme.Success)
        else TermuxPrint("Themes: purple, violet, cyber, midnight, amethyst", Theme.Warning) end
    elseif cmd == "save" then local ok, m = SaveConfig(); TermuxPrint(m, ok and Theme.Success or Theme.Warning)
    elseif cmd == "load" then local ok, m = LoadConfig(); TermuxPrint(m, ok and Theme.Success or Theme.Warning)
    elseif cmd == "exit" or cmd == "unload" then CleanupAll()
    else TermuxPrint("bash: " .. cmd .. ": command not found (type 'help')", Theme.Danger) end
end

local TermuxInput
TermuxInput = TermuxTab:AddTextBox("Terminal Input", "npm C://main.lua | cat main.lua | npm main.lua start", "", function(txt, enter)
    if enter and txt ~= "" then ExecuteTermuxCommand(txt); TermuxInput:SetText("") end
end)

TermuxTab:AddButtonRow({
    { Text = "npm install", Callback = function() ExecuteTermuxCommand("npm C://main.lua") end },
    { Text = "cat main", Callback = function() ExecuteTermuxCommand("cat main.lua") end },
    { Text = "npm start", Callback = function() ExecuteTermuxCommand("npm main.lua start") end },
    { Text = "clear", Callback = function() ExecuteTermuxCommand("clear") end },
})

TermuxPrint("Termux:game v5.0 ready (clean dev shell).", Theme.Success)
TermuxPrint("Type 'help' | 'npm C://main.lua' | 'cat main.lua' | 'npm main.lua start'", Theme.TextMuted)

--// TAB 4: code-the-vscode (Left Explorer 200x300 scaled + Right Full Code Editor)
local IDEWorkspace = Create("Frame", {
    Name = "CodeTheVSCodeWorkspace",
    Size = UDim2.new(1, 0, 0, 360),
    BackgroundColor3 = Theme.BgSecondary,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Parent = VSCodeTab.Page,
})
AddCorner(IDEWorkspace, 8)
local IDEWorkspaceStroke = AddStroke(IDEWorkspace, Theme.Border, 1, 0.25)

local IDEToolbar = Create("Frame", {
    Position = UDim2.new(0, 8, 0, 6), Size = UDim2.new(1, -16, 0, 32),
    BackgroundColor3 = Theme.BgCard, BorderSizePixel = 0, Parent = IDEWorkspace,
})
AddCorner(IDEToolbar, 7)

local FileNameInput = Create("TextBox", {
    Position = UDim2.new(0, 8, 0.5, -11), Size = UDim2.new(1, -154, 0, 22),
    BackgroundColor3 = Theme.BgInput, Font = Enum.Font.Code,
    PlaceholderText = "ชื่อไฟล์ เช่น main.lua", PlaceholderColor3 = Theme.TextMuted,
    Text = "main.lua", TextColor3 = Theme.TextPrimary, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = IDEToolbar,
})
AddCorner(FileNameInput, 5); AddPadding(FileNameInput, 0, 0, 6, 6)

local SaveBadge = Create("TextLabel", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -76, 0.5, 0),
    Size = UDim2.new(0, 62, 0, 20), BackgroundTransparency = 1,
    Font = Enum.Font.Code, Text = "AUTO:ON", TextColor3 = Theme.Success,
    TextSize = 9, TextXAlignment = Enum.TextXAlignment.Right, Parent = IDEToolbar,
})
local RunIDEBtn = Create("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -38, 0.5, 0),
    Size = UDim2.new(0, 32, 0, 22), BackgroundColor3 = Theme.AccentDark,
    Font = Enum.Font.GothamBold, Text = "▶", TextColor3 = Theme.Success,
    TextSize = 11, AutoButtonColor = false, Parent = IDEToolbar,
})
AddCorner(RunIDEBtn, 5)
local ThreeDotBtn = Create("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0),
    Size = UDim2.new(0, 26, 0, 22), BackgroundColor3 = Theme.BgInput,
    Font = Enum.Font.GothamBold, Text = "⋯", TextColor3 = Theme.TextPrimary,
    TextSize = 16, AutoButtonColor = false, Parent = IDEToolbar,
})
AddCorner(ThreeDotBtn, 5); AddStroke(ThreeDotBtn, Theme.Border, 1, 0.3)

local SplitArea = Create("Frame", { Position = UDim2.new(0, 8, 0, 44), Size = UDim2.new(1, -16, 1, -52), BackgroundTransparency = 1, Parent = IDEWorkspace })

-- Left: Explorer scaled from 200x300
local ExplorerPane = Create("Frame", { Name = "ExplorerPane", Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(0, 196, 1, 0), BackgroundColor3 = Theme.BgInput, BorderSizePixel = 0, ClipsDescendants = true, Parent = SplitArea })
AddCorner(ExplorerPane, 7); AddStroke(ExplorerPane, Theme.Border, 1, 0.25)

local ExplorerHeader = Create("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = Theme.BgCard, BorderSizePixel = 0, Parent = ExplorerPane })
Create("TextLabel", { Position = UDim2.new(0, 6, 0, 0), Size = UDim2.new(1, -96, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "FILES (200×300)", TextColor3 = Theme.AccentBright, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, Parent = ExplorerHeader })
local NewFileBtn = Create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0), Size = UDim2.new(0, 40, 0, 18), BackgroundColor3 = Theme.AccentDark, Font = Enum.Font.Code, Text = "+File", TextColor3 = Theme.TextPrimary, TextSize = 9, AutoButtonColor = false, Parent = ExplorerHeader })
AddCorner(NewFileBtn, 4)
local NewFolderBtn = Create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.new(0, 38, 0, 18), BackgroundColor3 = Theme.BgSecondary, Font = Enum.Font.Code, Text = "+Dir", TextColor3 = Theme.TextTerminal, TextSize = 9, AutoButtonColor = false, Parent = ExplorerHeader })
AddCorner(NewFolderBtn, 4); AddStroke(NewFolderBtn, Theme.Border, 1, 0.35)

local FileListScroll = Create("ScrollingFrame", { Position = UDim2.new(0, 4, 0, 28), Size = UDim2.new(1, -8, 1, -32), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = ExplorerPane })
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3), Parent = FileListScroll })

-- Right: Code Editor fills ALL remaining width
local EditorPane = Create("Frame", { Name = "EditorPane", Position = UDim2.new(0, 202, 0, 0), Size = UDim2.new(1, -202, 1, 0), BackgroundColor3 = Theme.BgEditor, BorderSizePixel = 0, ClipsDescendants = true, Parent = SplitArea })
AddCorner(EditorPane, 7); local EditorPaneStroke = AddStroke(EditorPane, Theme.Border, 1, 0.25)

local EditorScroll = Create("ScrollingFrame", { Position = UDim2.new(0, 6, 0, 6), Size = UDim2.new(1, -12, 1, -56), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = EditorPane })
local CodeInput = Create("TextBox", { Size = UDim2.new(1, -6, 0, 220), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = Enum.Font.Code, MultiLine = true, ClearTextOnFocus = false, Text = "", PlaceholderText = "เขียนหรือวางโค้ด Lua / Luau / TXT / JSON ที่นี่...", PlaceholderColor3 = Theme.TextMuted, TextColor3 = Theme.TextPrimary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = false, Parent = EditorScroll })

local SuggestBar = Create("ScrollingFrame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -24), Size = UDim2.new(1, -12, 0, 22), BackgroundColor3 = Theme.BgSecondary, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, Parent = EditorPane })
AddCorner(SuggestBar, 5); Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = SuggestBar }); AddPadding(SuggestBar, 2, 2, 4, 4)

local SensorBar = Create("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = Color3.fromRGB(16, 42, 28), BorderSizePixel = 0, Parent = EditorPane })
local SensorDot = Create("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.new(0, 8, 0, 8), BackgroundColor3 = Theme.Success, BorderSizePixel = 0, Parent = SensorBar }); AddCorner(SensorDot, 99)
local SensorLabel = Create("TextLabel", { Position = UDim2.new(0, 20, 0, 0), Size = UDim2.new(1, -26, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "SYNTAX OK ✓", TextColor3 = Theme.Success, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = SensorBar })

local ThreeDotMenu = Create("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 40), Size = UDim2.new(0, 178, 0, 178), BackgroundColor3 = Theme.BgSecondary, BorderSizePixel = 0, Visible = false, ZIndex = 80, Parent = IDEWorkspace })
AddCorner(ThreeDotMenu, 8); AddStroke(ThreeDotMenu, Theme.Accent, 1.2, 0.15); AddPadding(ThreeDotMenu, 6, 6, 6, 6)
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = ThreeDotMenu })

local function ApplySplitRatio(ratio)
    State.SplitRatio = (ratio == "2:3") and "2:3" or "3:2"
    RatioBtn.Text = State.SplitRatio
    local splitH = (SplitArea.AbsoluteSize.Y > 0) and SplitArea.AbsoluteSize.Y or 308
    local splitW = (SplitArea.AbsoluteSize.X > 0) and SplitArea.AbsoluteSize.X or 540
    local scaledW = math.floor(splitH * (200 / 300))
    local leftW = (State.SplitRatio == "3:2")
        and Clamp(scaledW, 140, math.min(200, math.floor(splitW * 0.40)))
        or Clamp(math.floor(splitW * 0.45), 160, math.floor(splitW * 0.52))
    ExplorerPane.Position = UDim2.new(0, 0, 0, 0); ExplorerPane.Size = UDim2.new(0, leftW, 1, 0)
    EditorPane.Position = UDim2.new(0, leftW + 6, 0, 0); EditorPane.Size = UDim2.new(1, -(leftW + 6), 1, 0)
end
TrackConnection(SplitArea:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if not Destroyed then ApplySplitRatio(State.SplitRatio) end end))

local function RefreshAutoSaveBadge()
    SaveBadge.Text = State.AutoSave and "AUTO:ON" or "AUTO:OFF"
    SaveBadge.TextColor3 = State.AutoSave and Theme.Success or Theme.Warning
end

local function SaveCurrentFile(silent)
    local item = FindVFSItemById(VFS.ActiveFileId)
    if not item or item.kind ~= "file" then return false end
    local newName = tostring(FileNameInput.Text or ""):match("^%s*(.-)%s*$")
    if newName ~= "" then
        if not newName:find("%.") then newName = newName .. ".lua"; FileNameInput.Text = newName end
        item.name = newName
    end
    item.content = CodeInput.Text
    local wroteDisk = SaveFileToDisk(item)
    SaveBadge.Text = wroteDisk and "SAVED✓" or "MEM✓"
    SaveBadge.TextColor3 = Theme.Success
    task.delay(1.1, function() if not Destroyed then RefreshAutoSaveBadge() end end)
    RefreshExplorer()
    if not silent then Notify("Saved", item.name, 2, "success") end
    return true
end

local function AddMenuItem(order, text, callback, color)
    local b = Create("TextButton", { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 23), BackgroundColor3 = Theme.BgCard, Font = Enum.Font.Code, Text = "  " .. text, TextColor3 = color or Theme.TextPrimary, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, ZIndex = 81, Parent = ThreeDotMenu })
    AddCorner(b, 5)
    TrackConnection(b.MouseButton1Click:Connect(function() ThreeDotMenu.Visible = false; if type(callback) == "function" then pcall(callback) end end))
    return b
end

local AutoSaveMenuBtn
AutoSaveMenuBtn = AddMenuItem(1, "✓ Auto-Save: ON", function()
    State.AutoSave = not State.AutoSave
    AutoSaveMenuBtn.Text = State.AutoSave and "  ✓ Auto-Save: ON" or "  ○ Auto-Save: OFF"
    AutoSaveMenuBtn.TextColor3 = State.AutoSave and Theme.Success or Theme.Warning
    RefreshAutoSaveBadge()
end, Theme.Success)
AddMenuItem(2, "Save Now (บันทึกเลย)", function() SaveCurrentFile(false) end)
AddMenuItem(3, "Run Active File (start)", function()
    SaveCurrentFile(true)
    local it = FindVFSItemById(VFS.ActiveFileId)
    if it and it.kind == "file" then RunLuaCodeSafely(CodeInput.Text, it.name) end
end, Theme.Success)
AddMenuItem(4, "Check Syntax Now", function() RefreshSensorAndAutocomplete() end)
AddMenuItem(5, "Switch Layout (3:2 / 2:3)", function() ApplySplitRatio(State.SplitRatio == "3:2" and "2:3" or "3:2") end)
AddMenuItem(6, "Clear Editor", function() CodeInput.Text = ""; RefreshSensorAndAutocomplete() end, Theme.Danger)

local SuppressAutoSave, AutoSaveToken = false, 0

RefreshSensorAndAutocomplete = function()
    local item = FindVFSItemById(VFS.ActiveFileId)
    local ok, msg = CheckSyntax(CodeInput.Text, (item and item.name) or "main.lua")
    if ok then
        SensorBar.BackgroundColor3 = Color3.fromRGB(16, 42, 28)
        SensorDot.BackgroundColor3 = Theme.Success; SensorLabel.TextColor3 = Theme.Success
        SensorLabel.Text = msg; EditorPaneStroke.Color = Color3.fromRGB(50, 140, 88)
    else
        SensorBar.BackgroundColor3 = Color3.fromRGB(56, 18, 28)
        SensorDot.BackgroundColor3 = Theme.Danger; SensorLabel.TextColor3 = Theme.Danger
        SensorLabel.Text = msg; EditorPaneStroke.Color = Theme.Danger
    end
    for _, ch in ipairs(SuggestBar:GetChildren()) do if ch:IsA("TextButton") then ch:Destroy() end end
    local src = CodeInput.Text
    local probe = (CodeInput.CursorPosition and CodeInput.CursorPosition > 1 and CodeInput.CursorPosition <= #src + 1) and src:sub(1, CodeInput.CursorPosition - 1) or src
    local token = probe:match("([%a_][%w_%.]*)$") or ""
    for idx, word in ipairs(BuildAutocompleteMatches(token, src)) do
        local chip = Create("TextButton", { LayoutOrder = idx, Size = UDim2.new(0, 0, 1, -2), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.BgCard, Font = Enum.Font.Code, Text = " " .. word .. " ", TextColor3 = Theme.TextTerminal, TextSize = 10, AutoButtonColor = false, Parent = SuggestBar })
        AddCorner(chip, 4); AddStroke(chip, Theme.Border, 1, 0.35)
        TrackConnection(chip.MouseButton1Click:Connect(function()
            local t = CodeInput.Text
            local cp = CodeInput.CursorPosition
            if cp and cp > 1 and cp <= #t + 1 then
                local before = t:sub(1, cp - 1):gsub("[%a_][%w_%.]*$", word)
                CodeInput.Text = before .. t:sub(cp)
                CodeInput.CursorPosition = #before + 1
            else
                CodeInput.Text = t:gsub("[%a_][%w_%.]*$", word)
            end
        end))
    end
end

SelectFileById = function(id)
    local item = FindVFSItemById(id)
    if not item then return end
    VFS.ActiveFileId = item.id
    if item.kind == "file" then
        SuppressAutoSave = true
        FileNameInput.Text = item.name; CodeInput.Text = item.content or ""
        SuppressAutoSave = false; RefreshSensorAndAutocomplete()
    end
    RefreshExplorer()
end

RefreshExplorer = function()
    for _, ch in ipairs(FileListScroll:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
    table.sort(VFS.Items, function(a, b) return (a.order or 0) < (b.order or 0) end)
    for idx, item in ipairs(VFS.Items) do
        local sel = (item.id == VFS.ActiveFileId)
        local row = Create("Frame", { LayoutOrder = idx, Size = UDim2.new(1, -2, 0, 24), BackgroundColor3 = sel and Theme.AccentDark or Theme.BgCard, BackgroundTransparency = sel and 0.1 or 0.3, BorderSizePixel = 0, Parent = FileListScroll })
        AddCorner(row, 5); AddStroke(row, sel and Theme.AccentBright or Theme.Border, 1, sel and 0.1 or 0.45)
        local nameTxt = ((item.folder and item.folder ~= "") and (item.folder .. "/" .. item.name) or item.name)
        if VFS.Installed[string.lower(item.name)] and item.kind == "file" then nameTxt = nameTxt .. " [npm]" end
        local selBtn = Create("TextButton", { Position = UDim2.new(0, 4, 0, 0), Size = UDim2.new(1, -46, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = (item.kind == "folder" and "📁 " or "📄 ") .. nameTxt, TextColor3 = sel and Theme.TextPrimary or Theme.TextTerminal, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
        local moveBtn = Create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -22, 0.5, 0), Size = UDim2.new(0, 18, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "⇅", TextColor3 = Theme.TextMuted, TextSize = 10, Parent = row })
        local delBtn = Create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.new(0, 18, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "×", TextColor3 = Theme.Danger, TextSize = 11, Parent = row })
        TrackConnection(selBtn.MouseButton1Click:Connect(function() SelectFileById(item.id) end))
        TrackConnection(moveBtn.MouseButton1Click:Connect(function()
            if idx > 1 then local p = VFS.Items[idx - 1]; p.order, item.order = item.order, p.order; RefreshExplorer() end
        end))
        TrackConnection(delBtn.MouseButton1Click:Connect(function()
            if #VFS.Items <= 1 then return end
            for i, it in ipairs(VFS.Items) do if it.id == item.id then table.remove(VFS.Items, i); break end end
            if VFS.ActiveFileId == item.id then SelectFileById(VFS.Items[1].id) else RefreshExplorer() end
        end))
    end
end

TrackConnection(RatioBtn.MouseButton1Click:Connect(function() ApplySplitRatio(State.SplitRatio == "3:2" and "2:3" or "3:2") end))
TrackConnection(ThreeDotBtn.MouseButton1Click:Connect(function() ThreeDotMenu.Visible = not ThreeDotMenu.Visible end))
TrackConnection(RunIDEBtn.MouseButton1Click:Connect(function()
    SaveCurrentFile(true)
    local it = FindVFSItemById(VFS.ActiveFileId)
    if it and it.kind == "file" then RunLuaCodeSafely(CodeInput.Text, it.name) end
end))
TrackConnection(NewFileBtn.MouseButton1Click:Connect(function()
    local it = AddVFSItem("script_" .. VFS.NextId .. ".lua", "file", "-- New Lua file\nprint(\"Termux:game v5.0\")\n", "")
    SelectFileById(it.id)
end))
TrackConnection(NewFolderBtn.MouseButton1Click:Connect(function()
    AddVFSItem("folder_" .. VFS.NextId, "folder", "", ""); RefreshExplorer()
end))
TrackConnection(CodeInput:GetPropertyChangedSignal("Text"):Connect(function()
    RefreshSensorAndAutocomplete()
    if State.AutoSave and not SuppressAutoSave then
        AutoSaveToken += 1
        local tok = AutoSaveToken
        task.delay(0.8, function() if not Destroyed and tok == AutoSaveToken then SaveCurrentFile(true) end end)
    end
end))
TrackConnection(FileNameInput.FocusLost:Connect(function() if State.AutoSave then SaveCurrentFile(true) end end))

--// TAB 5: SETTINGS
SettingsTab:AddSection("Interface & Watermark")
SettingsTab:AddSlider("UI Scale", 0.7, 1.2, State.UIScale, 2, "x", function(v) State.UIScale = v; UpdateResponsiveScale() end)
SettingsTab:AddSlider("Window Transparency", 0, 0.45, State.Transparency, 2, "", function(v) State.Transparency = v; if State.WindowOpen then MainWindow.BackgroundTransparency = v end end)
SettingsTab:AddToggle("Show Circular Watermark", "แสดง/ซ่อนวงกลมลายน้ำมุมซ้ายบน", State.WatermarkVisible, function(v) State.WatermarkVisible = v; WatermarkBtn.Visible = v end)
SettingsTab:AddToggle("Show Watermark FPS Tag", "แสดงแถบ FPS ข้างวงกลมลายน้ำ", State.WatermarkTagVisible, function(v) State.WatermarkTagVisible = v; WatermarkTag.Visible = v end)

SettingsTab:AddSection("Dark-Purple Palette Presets")
SettingsTab:AddButtonRow({
    { Text = "Purple", Callback = function() State.ActiveAccent = "purple"; ApplyAccentPreset("purple") end },
    { Text = "Violet", Callback = function() State.ActiveAccent = "violet"; ApplyAccentPreset("violet") end },
    { Text = "Cyber", Callback = function() State.ActiveAccent = "cyber"; ApplyAccentPreset("cyber") end },
})
SettingsTab:AddButtonRow({
    { Text = "Midnight", Callback = function() State.ActiveAccent = "midnight"; ApplyAccentPreset("midnight") end },
    { Text = "Amethyst", Callback = function() State.ActiveAccent = "amethyst"; ApplyAccentPreset("amethyst") end },
})

SettingsTab:AddSection("Config & Cleanup")
SettingsTab:AddButtonRow({
    { Text = "Save JSON", Callback = function() local ok, m = SaveConfig(); Notify("Config", m, 2.2, ok and "success" or "warn") end },
    { Text = "Load JSON", Callback = function()
        local ok, m = LoadConfig(); Notify("Config", m, 2.2, ok and "success" or "warn")
        if ok then ApplyAccentPreset(State.ActiveAccent); ApplyPreviewDesign(); UpdateResponsiveScale() end
    end },
    { Text = "Del JSON", Callback = function() local ok, m = DeleteConfig(); Notify("Config", m, 2.2, ok and "success" or "warn") end },
})
SettingsTab:AddButton("Unload & Clean Up Termux:game", function() CleanupAll() end, "danger")

--// SelectTab Logic
SelectTab = function(name)
    ActiveTabName = name
    local isVS = (name == "code-the-vscode")
    RatioBtn.Visible = isVS
    HamburgerStroke.Color = isVS and Theme.AccentBright or Theme.Border
    if not isVS then ThreeDotMenu.Visible = false end
    if name ~= "Finder" then FinderActionMenu.Visible = false end
    if name == "Finder" and RefreshFinder then RefreshFinder() end
    if name == "Design" and RefreshDesignGallery then RefreshDesignGallery() end
    for tabName, info in pairs(Tabs) do
        local active = (tabName == name)
        info.Page.Visible = active
        Tween(info.Button, { BackgroundColor3 = active and Theme.AccentDark or Theme.BgCard, BackgroundTransparency = active and 0.08 or 0.45 }, 0.14)
        Tween(info.Indicator, { BackgroundTransparency = active and 0 or 1 }, 0.14)
        info.Label.TextColor3 = active and Theme.TextPrimary or Theme.TextMuted
    end
end

--// Window Toggle & Drag
local function SetWindowOpen(open)
    State.WindowOpen = open
    if open then
        MainWindow.Visible = true; MainWindow.BackgroundTransparency = 0.4; UpdateResponsiveScale()
        Tween(MainWindow, { BackgroundTransparency = State.Transparency }, 0.18)
        WatermarkDot.BackgroundColor3 = Theme.Success
    else
        Tween(MainWindow, { BackgroundTransparency = 1 }, 0.16)
        WatermarkDot.BackgroundColor3 = Theme.AccentBright
        task.delay(0.17, function() if not State.WindowOpen and MainWindow then MainWindow.Visible = false end end)
    end
end

MakeDraggable(TitleBar, MainWindow)
MakeDraggable(WatermarkBtn, WatermarkBtn, function() SetWindowOpen(not State.WindowOpen) end)
TrackConnection(HamburgerBtn.MouseButton1Click:Connect(function()
    SelectTab(ActiveTabName == "code-the-vscode" and "Visual" or "code-the-vscode")
end))
TrackConnection(MinBtn.MouseButton1Click:Connect(function() SetWindowOpen(false) end))
TrackConnection(CloseBtn.MouseButton1Click:Connect(function() CleanupAll() end))
TrackConnection(UserInputService.InputBegan:Connect(function(inp, gp)
    if not gp and (inp.KeyCode == Enum.KeyCode.RightShift or inp.KeyCode == Enum.KeyCode.Insert) then SetWindowOpen(not State.WindowOpen) end
end))

--// Throttled Telemetry Monitor (0.5s)
local FrameCount, LastSample, CursorBlink = 0, os.clock(), false
TrackConnection(RunService.Heartbeat:Connect(function()
    FrameCount += 1
    local now = os.clock()
    local elapsed = now - LastSample
    if elapsed >= 0.5 then
        LatestFPS = math.floor((FrameCount / elapsed) + 0.5)
        FrameCount = 0; LastSample = now
        local pingVal = 0
        pcall(function()
            local dp = Stats:FindFirstChild("Network") and Stats.Network:FindFirstChild("ServerStatsItem") and Stats.Network.ServerStatsItem:FindFirstChild("Data Ping")
            if dp then pingVal = math.floor(dp:GetValue() + 0.5) end
        end)
        LatestPing = pingVal
        pcall(function() LatestMemMB = Round(Stats:GetTotalMemoryUsageMb(), 1) end)
        local s = math.floor(now - StartClock)
        InfoPlayers:Set(tostring(#Players:GetPlayers()))
        InfoFPS:Set(tostring(LatestFPS) .. " FPS")
        InfoPing:Set(tostring(LatestPing) .. " ms")
        InfoMem:Set(tostring(LatestMemMB) .. " MB")
        InfoUptime:Set(string.format("%02d:%02d", math.floor(s / 60), s % 60))
        WatermarkTagText.Text = CustomTagPrefix .. " | " .. tostring(LatestFPS) .. " FPS"
        CursorBlink = not CursorBlink
        TitleText.Text = CursorBlink and "Termux:game v6 ~$ _" or "Termux:game v6 ~$  "
    end
end))

--// Cleanup
CleanupAll = function()
    if Destroyed then return end
    Destroyed = true
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    table.clear(Connections)
    for _, cb in ipairs(CleanupCallbacks) do pcall(cb) end
    table.clear(CleanupCallbacks)
    if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end
    local env = (type(getgenv) == "function" and getgenv()) or _G
    if env.__TERMUX_GAME_CLEANUP == CleanupAll then env.__TERMUX_GAME_CLEANUP = nil end
end
do
    local env = (type(getgenv) == "function" and getgenv()) or _G
    env.__TERMUX_GAME_CLEANUP = CleanupAll
end

--// Boot
ApplyPreviewDesign()
ApplySplitRatio("3:2")
SelectFileById(VFS.ActiveFileId)
SelectTab("Visual")
RefreshFinder()
RefreshDesignGallery()
Notify("Termux:game v6.0", "เพิ่มแท็บ Finder (เมนู ⋮) และ Design (☁↑ ส่งสำเนาเข้า Finder) ครบ 7 แท็บแล้ว!", 3.5, "success")
