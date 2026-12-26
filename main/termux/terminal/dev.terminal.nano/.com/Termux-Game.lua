--[[
    ====================================================================
    Termux:game v7.0 — Mockup-Accurate Studio & Mobile Edition
    Filename : Termux-Game.lua.txt
    Language : Luau (Roblox / Studio / Delta Executor Compatible)
    Theme    : Obsidian Black & Neon Purple (Exact Mockup Design)
    Layout   :
      • Top-left draggable glowing circular $_ watermark + FPS pill
      • Sleek 78px Icon-on-Top vertical sidebar (7 Tabs):
          1. Home            (2-col System Telemetry Grid + Quick Jump)
          2. Visual          (Centered Live Preview Card + 2-col Sliders)
          3. Finder          (Search + File Rows + Dynamic ⋮ 6-Action Menu)
          4. Design          (UI/GUI Cards + Green ☁↑ Finder Clone)
          5. Termux          (Dedicated Shell: npm C://, cat, start)
          6. code-the-vscode (Left FILES 200x300 + Right RichText Editor)
          7. Settings        (Scale, Alpha, 5 Palettes, JSON, Unload)
      • Live Luau RichText Syntax Highlighting Overlay in Editor
      • Zero-Leak Connection & Cleanup Manager
    ====================================================================
]]

-- Clean up previous instance on re-execute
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

--// Connection & Cleanup Manager
local Connections = {}
local CleanupCallbacks = {}
local Destroyed = false
local StartClock = os.clock()

local function TrackConnection(conn)
    if conn then table.insert(Connections, conn) end
    return conn
end

local function SafeParentGui(gui)
    if type(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and typeof(res) == "Instance" then
            gui.Parent = res
            return
        end
    end
    local okCore, core = pcall(function() return game:GetService("CoreGui") end)
    if okCore and core then
        local okAssign = pcall(function() gui.Parent = core end)
        if okAssign then return end
    end
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local function Clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function Round(v, dec)
    local f = 10 ^ (dec or 0)
    return math.floor(v * f + 0.5) / f
end

local function SafeCopy(text)
    if type(setclipboard) == "function" then
        return pcall(setclipboard, tostring(text))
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

--// Exact Mockup Obsidian Black & Neon Purple Palette
local Theme = {
    BgOuter       = Color3.fromRGB(14, 10, 24),
    BgHeader      = Color3.fromRGB(22, 16, 36),
    BgSidebar     = Color3.fromRGB(16, 11, 28),
    BgPanel       = Color3.fromRGB(18, 13, 30),
    BgCard        = Color3.fromRGB(26, 20, 42),
    BgCardActive  = Color3.fromRGB(48, 28, 78),
    BgInput       = Color3.fromRGB(13, 9, 22),
    Accent        = Color3.fromRGB(168, 85, 247),
    AccentBright  = Color3.fromRGB(192, 132, 252),
    AccentDark    = Color3.fromRGB(91, 33, 182),
    Border        = Color3.fromRGB(64, 43, 102),
    BorderSubtle  = Color3.fromRGB(46, 34, 72),
    TextPrimary   = Color3.fromRGB(246, 242, 255),
    TextMuted     = Color3.fromRGB(158, 146, 186),
    TextCode      = Color3.fromRGB(226, 214, 255),
    Success       = Color3.fromRGB(74, 222, 128),
    SuccessBg     = Color3.fromRGB(16, 48, 32),
    Warning       = Color3.fromRGB(250, 204, 21),
    Danger        = Color3.fromRGB(248, 113, 113),
    DangerBg      = Color3.fromRGB(64, 22, 34),
}

local AccentPresets = {
    purple = {
        Accent = Color3.fromRGB(168, 85, 247),
        AccentBright = Color3.fromRGB(192, 132, 252),
        AccentDark = Color3.fromRGB(91, 33, 182),
        Border = Color3.fromRGB(64, 43, 102),
    },
    violet = {
        Accent = Color3.fromRGB(139, 92, 246),
        AccentBright = Color3.fromRGB(167, 139, 250),
        AccentDark = Color3.fromRGB(76, 29, 149),
        Border = Color3.fromRGB(60, 44, 114),
    },
    cyber = {
        Accent = Color3.fromRGB(217, 70, 239),
        AccentBright = Color3.fromRGB(232, 121, 249),
        AccentDark = Color3.fromRGB(134, 25, 143),
        Border = Color3.fromRGB(92, 36, 104),
    },
    midnight = {
        Accent = Color3.fromRGB(129, 140, 248),
        AccentBright = Color3.fromRGB(165, 180, 252),
        AccentDark = Color3.fromRGB(55, 48, 163),
        Border = Color3.fromRGB(52, 50, 108),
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
    local p = AccentPresets[string.lower(tostring(name or ""))]
    if not p then return false end
    Theme.Accent = p.Accent
    Theme.AccentBright = p.AccentBright
    Theme.AccentDark = p.AccentDark
    Theme.Border = p.Border
    for _, fn in ipairs(AccentBinders) do pcall(fn) end
    return true
end

--// State
local State = {
    WindowOpen = true,
    SplitRatio = "3:2",
    AutoSave = true,
    UIScale = 1.0,
    Transparency = 0.04,
    WatermarkVisible = true,
    WatermarkTagVisible = true,
    ActiveAccent = "purple",
}

local PreviewState = {
    Title = "Termux:game Card",
    Subtitle = "UI Customizer Preview",
    ButtonText = "Action Button",
    CornerRadius = 12,
    StrokeThickness = 1.5,
    CardTransparency = 0.08,
    TitleSize = 15,
    ShowGlow = true,
    ShowBadge = true,
}

local CustomTagPrefix = "Termux:game"
local LatestFPS, LatestPing, LatestMemMB = 0, 0, 0
local CommandHistory, MAX_HISTORY = {}, 50

--// Virtual File System
local VFS = { Installed = {}, ActiveFileId = nil, NextId = 1, Items = {} }
local VFSFolderDisk = "TermuxGame_VFS"

local function SaveFileToDisk(item)
    if not item or item.kind ~= "file" then return false end
    if type(writefile) ~= "function" then return false end
    if type(isfolder) == "function" and type(makefolder) == "function" then
        pcall(function() if not isfolder(VFSFolderDisk) then makefolder(VFSFolderDisk) end end)
    end
    local safeName = tostring(item.name):gsub("[^%w%._%-]", "_")
    if safeName == "" then return false end
    return pcall(function() writefile(VFSFolderDisk .. "/" .. safeName, tostring(item.content or "")) end)
end

local function FindVFSItemById(id)
    for _, it in ipairs(VFS.Items) do if it.id == id then return it end end
    return nil
end

local function FindVFSItemByName(name)
    local target = string.lower(NormalizeFilePath(name))
    for _, it in ipairs(VFS.Items) do
        if string.lower(it.name) == target then return it end
        local full = (it.folder and it.folder ~= "" and (it.folder .. "/" .. it.name)) or it.name
        if string.lower(full) == target then return it end
    end
    return nil
end

local function AddVFSItem(name, kind, content, folder)
    local clean = tostring(name or ""):match("^%s*(.-)%s*$")
    if clean == "" then
        clean = (kind == "folder") and ("folder_" .. VFS.NextId) or ("script_" .. VFS.NextId .. ".lua")
    end
    if kind == "file" and not clean:find("%.") then clean = clean .. ".lua" end
    local existing = FindVFSItemByName(clean)
    if existing and existing.kind == kind then
        if content ~= nil then existing.content = tostring(content) end
        return existing
    end
    local it = {
        id = VFS.NextId, name = clean, kind = kind or "file",
        content = tostring(content or ""), folder = folder or "", order = #VFS.Items + 1,
    }
    VFS.NextId += 1
    table.insert(VFS.Items, it)
    return it
end

do
    local mainItem = AddVFSItem(
        "main.lua",
        "file",
        "local Players = game:GetService(\"Players\")\nlocal LocalPlayer = Players.LocalPlayer\n\nlocal character = LocalPlayer.Character or\n    LocalPlayer.CharacterAdded:Wait()\n\nprint(\"Termux:game v7.0 initialized\")\n\ntask.wait(1)\n",
        ""
    )
    AddVFSItem("scripts", "folder", "", "")
    AddVFSItem("notes.txt", "file", "Termux:game v7.0 Notes\n  npm C://main.lua\n  cat main.lua\n  npm main.lua start\n", "")
    AddVFSItem("config.json", "file", "{\n  \"project\": \"Termux:game\",\n  \"version\": \"7.0\",\n  \"theme\": \"dark-purple\"\n}\n", "scripts")
    VFS.ActiveFileId = mainItem.id
    VFS.Installed[string.lower(mainItem.name)] = true
end

--// Live Luau RichText Syntax Highlighter (Matches the Mockup Editor Colors!)
local function EscapeRichText(s)
    return tostring(s or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
end

local HighlightKeywords = {
    ["local"]=true, ["function"]=true, ["end"]=true, ["if"]=true, ["then"]=true,
    ["elseif"]=true, ["else"]=true, ["for"]=true, ["in"]=true, ["do"]=true,
    ["while"]=true, ["repeat"]=true, ["until"]=true, ["return"]=true, ["and"]=true,
    ["or"]=true, ["not"]=true, ["true"]=true, ["false"]=true, ["nil"]=true, ["break"]=true,
}

local function HighlightLuau(src)
    local out = {}
    local i, n = 1, #src
    while i <= n do
        local c2 = src:sub(i, i + 1)
        local ch = src:sub(i, i)
        if c2 == "--" then
            local j = src:find("\n", i, true) or (n + 1)
            out[#out + 1] = '&lt;font color=&quot;#7b6f94&quot;&gt;' .. EscapeRichText(src:sub(i, j - 1)) .. "&lt;/font&gt;"
            i = j
        elseif ch == "\"" or ch == "'" then
            local j = i + 1
            while j <= n do
                local cj = src:sub(j, j)
                if cj == "\\" then j = j + 2
                elseif cj == ch then j = j + 1; break
                else j = j + 1 end
            end
            out[#out + 1] = '&lt;font color=&quot;#fcd34d&quot;&gt;' .. EscapeRichText(src:sub(i, j - 1)) .. "&lt;/font&gt;"
            i = j
        elseif ch:match("%d") then
            local s, e = src:find("^%d+%.?%d*", i)
            out[#out + 1] = '&lt;font color=&quot;#67e8f9&quot;&gt;' .. EscapeRichText(src:sub(s, e)) .. "&lt;/font&gt;"
            i = e + 1
        elseif ch:match("[%a_]") then
            local s, e = src:find("^[%a_][%w_]*", i)
            local w = src:sub(s, e)
            if HighlightKeywords[w] then
                out[#out + 1] = '&lt;font color=&quot;#c084fc&quot;&gt;' .. w .. "&lt;/font&gt;"
            elseif w == "game" or w == "workspace" or w == "task" or w == "print" or w == "warn" or w == "pcall" then
                out[#out + 1] = '&lt;font color=&quot;#7dd3fc&quot;&gt;' .. w .. "&lt;/font&gt;"
            else
                out[#out + 1] = EscapeRichText(w)
            end
            i = e + 1
        else
            out[#out + 1] = EscapeRichText(ch)
            i = i + 1
        end
    end
    return table.concat(out)
end

--// Syntax & Deprecated-API Sensor
local DeprecatedRules = {
    { pattern = "%f[%w_]wait%s*%(",        msg = "wait() เลิกแนะนำ — ใช้ task.wait()" },
    { pattern = "%f[%w_]spawn%s*%(",       msg = "spawn() เลิกแนะนำ — ใช้ task.spawn()" },
    { pattern = "%f[%w_]delay%s*%(",       msg = "delay() เลิกแนะนำ — ใช้ task.delay()" },
    { pattern = "%f[%w_]ypcall%s*%(",      msg = "ypcall() เลิกใช้งาน — ใช้ pcall()" },
    { pattern = ":Remove%s*%(",            msg = ":Remove() เลิกใช้งาน — ใช้ :Destroy()" },
}

local function StripCommentsAndStrings(src)
    local out, i, n = {}, 1, #src
    while i <= n do
        if src:sub(i, i + 3) == "--[[" then
            local j = src:find("]]", i + 4, true)
            if not j then return nil, "Unclosed block comment '--[['" end
            out[#out + 1] = src:sub(i, j + 1):gsub("[^\n]", " ")
            i = j + 2
        elseif src:sub(i, i + 1) == "--" then
            local j = src:find("\n", i, true)
            if not j then break end
            out[#out + 1] = string.rep(" ", j - i)
            i = j
        elseif src:sub(i, i) == "\"" or src:sub(i, i) == "'" then
            local q = src:sub(i, i)
            local j, closed = i + 1, false
            while j <= n do
                local cj = src:sub(j, j)
                if cj == "\\" then j = j + 2
                elseif cj == q then closed = true; j = j + 1; break
                else j = j + 1 end
            end
            if not closed then return nil, "Unclosed string (" .. q .. ")" end
            out[#out + 1] = src:sub(i, j - 1):gsub("[^\n]", " ")
            i = j
        else
            out[#out + 1] = src:sub(i, i)
            i = i + 1
        end
    end
    return table.concat(out), nil
end

local function CheckSyntax(src, filename)
    local ext = string.lower(GetExtension(filename or "main.lua"))
    if ext == "txt" then return true, "TEXT OK" end
    if ext == "json" then
        local ok = pcall(function() return HttpService:JSONDecode(src) end)
        return ok, ok and "JSON VALID" or "JSON ERROR"
    end
    local cleaned, err = StripCommentsAndStrings(tostring(src or ""))
    if err then return false, "SYNTAX ERROR: " .. err end

    local bstack, match, line = {}, { [")"] = "(", ["}"] = "{", ["]"] = "[" }, 1
    for i = 1, #cleaned do
        local ch = cleaned:sub(i, i)
        if ch == "\n" then line += 1
        elseif ch == "(" or ch == "{" or ch == "[" then table.insert(bstack, { ch = ch, line = line })
        elseif ch == ")" or ch == "}" or ch == "]" then
            if #bstack == 0 or bstack[#bstack].ch ~= match[ch] then
                return false, string.format("SYNTAX ERROR: '%s' line %d", ch, line)
            end
            table.remove(bstack)
        end
    end
    if #bstack > 0 then
        return false, string.format("SYNTAX ERROR: unclosed '%s' line %d", bstack[#bstack].ch, bstack[#bstack].line)
    end

    local kstack, kline, pos, len = {}, 1, 1, #cleaned
    while pos <= len do
        local ch = cleaned:sub(pos, pos)
        if ch == "\n" then kline += 1; pos += 1
        elseif ch:match("[%a_]") then
            local s, e = cleaned:find("^[%a_][%w_]*", pos)
            local w = cleaned:sub(s, e)
            if w == "function" or w == "if" or w == "for" or w == "while" or w == "repeat" then
                table.insert(kstack, { w = w, l = kline })
            elseif w == "do" then
                local top = kstack[#kstack]
                if not (top and (top.w == "for" or top.w == "while")) then table.insert(kstack, { w = "do", l = kline }) end
            elseif w == "end" then
                if #kstack == 0 or kstack[#kstack].w == "repeat" then return false, "SYNTAX ERROR: extra 'end' line " .. kline end
                table.remove(kstack)
            elseif w == "until" then
                if #kstack == 0 or kstack[#kstack].w ~= "repeat" then return false, "SYNTAX ERROR: extra 'until' line " .. kline end
                table.remove(kstack)
            end
            pos = e + 1
        else pos += 1 end
    end
    if #kstack > 0 then return false, "SYNTAX ERROR: unclosed '" .. kstack[#kstack].w .. "' line " .. kstack[#kstack].l end

    if type(loadstring) == "function" then
        local fn, ce = loadstring(src)
        if not fn then return false, "LUA ERROR: " .. tostring(ce):sub(1, 70) end
    end
    for _, r in ipairs(DeprecatedRules) do
        if cleaned:find(r.pattern) then return false, "DEPRECATED: " .. r.msg end
    end
    return true, "SYNTAX OK"
end

--// Autocomplete
local BaseSuggestions = {
    "task.wait", "task.spawn", "task.delay", "Players", "LocalPlayer", "Character",
    "GetService", "FindFirstChild", "WaitForChild", "Instance.new", "Color3.fromRGB",
    "UDim2.new", "Vector3.new", "TweenService", "RunService", "UserInputService",
    "print", "warn", "pcall", "pairs", "ipairs", "table.insert", "string.format",
    "local", "function", "return", "elseif", "then", "end",
}

local function BuildAutocompleteMatches(query, codeText)
    local q = string.lower(tostring(query or ""))
    if q == "" then return { "task.wait", "Players", "LocalPlayer", "Character" } end
    local seen, pre, suf, mid = {}, {}, {}, {}
    local function add(w)
        if #w < 2 then return end
        local lw = string.lower(w)
        if seen[lw] then return end
        if lw:sub(1, #q) == q then seen[lw] = true; table.insert(pre, w)
        elseif lw:sub(-#q) == q then seen[lw] = true; table.insert(suf, w)
        elseif lw:find(q, 1, true) then seen[lw] = true; table.insert(mid, w) end
    end
    if codeText then for w in codeText:gmatch("[%a_][%w_%.]*") do add(w) end end
    for _, w in ipairs(BaseSuggestions) do add(w) end
    local res = {}
    for _, l in ipairs({ pre, suf, mid }) do
        for _, w in ipairs(l) do
            table.insert(res, w)
            if #res >= 7 then return res end
        end
    end
    return res
end

--// Config Persistence
local ConfigFile = "TermuxGame_Config.json"
local function SaveConfig()
    if type(writefile) ~= "function" then return false, "writefile ไม่รองรับ" end
    local ok = pcall(function()
        writefile(ConfigFile, HttpService:JSONEncode({ State = State, PreviewState = PreviewState, CustomTagPrefix = CustomTagPrefix }))
    end)
    return ok, ok and ("บันทึก " .. ConfigFile .. " แล้ว") or "บันทึกไม่สำเร็จ"
end
local function LoadConfig()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return false, "readfile ไม่รองรับ" end
    local ex = false; pcall(function() ex = isfile(ConfigFile) end)
    if not ex then return false, "ไม่พบไฟล์ " .. ConfigFile end
    local ok, raw = pcall(readfile, ConfigFile)
    if not ok then return false, "อ่านไฟล์ไม่ได้" end
    local dok, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not dok or type(data) ~= "table" then return false, "JSON ผิดพลาด" end
    if type(data.State) == "table" then for k, v in pairs(data.State) do if State[k] ~= nil and type(v) == type(State[k]) then State[k] = v end end end
    if type(data.PreviewState) == "table" then for k, v in pairs(data.PreviewState) do if PreviewState[k] ~= nil and type(v) == type(PreviewState[k]) then PreviewState[k] = v end end end
    if type(data.CustomTagPrefix) == "string" and data.CustomTagPrefix ~= "" then CustomTagPrefix = data.CustomTagPrefix end
    return true, "โหลดการตั้งค่าสำเร็จ"
end
local function DeleteConfig()
    if type(delfile) ~= "function" or type(isfile) ~= "function" then return false, "delfile ไม่รองรับ" end
    local ex = false; pcall(function() ex = isfile(ConfigFile) end)
    if not ex then return false, "ไม่พบไฟล์ให้ลบ" end
    local ok = pcall(delfile, ConfigFile)
    return ok, ok and "ลบไฟล์แล้ว" or "ลบไม่สำเร็จ"
end

--// UI Helpers
local function Create(cls, props)
    local o = Instance.new(cls)
    if props then for k, v in pairs(props) do o[k] = v end end
    return o
end
local function Corner(p, r) return Create("UICorner", { CornerRadius = UDim.new(0, r or 8), Parent = p }) end
local function Stroke(p, c, t, tr) return Create("UIStroke", { Color = c or Theme.Border, Thickness = t or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = p }) end
local function Pad(p, t, b, l, r) return Create("UIPadding", { PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or t or 0), PaddingLeft = UDim.new(0, l or t or 0), PaddingRight = UDim.new(0, r or l or t or 0), Parent = p }) end
local function Tween(i, props, dur)
    if not i or not i.Parent then return end
    TweenService:Create(i, TweenInfo.new(dur or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function MakeDraggable(handle, target, onClick)
    local dragging, moved, dInput, dStart, sPos = false, false, nil, nil, nil
    TrackConnection(handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true; moved = false; dStart = inp.Position; sPos = target.Position; dInput = inp
            local ec
            ec = inp.Changed:Connect(function()
                if inp.UserInputState == Enum.UserInputState.End then
                    dragging = false; if ec then ec:Disconnect() end
                    if not moved and type(onClick) == "function" then onClick() end
                end
            end)
            TrackConnection(ec)
        end
    end))
    TrackConnection(handle.InputChanged:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then dInput = inp end
    end))
    TrackConnection(UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp == dInput then
            local delta = inp.Position - dStart
            if delta.Magnitude > 6 then moved = true end
            if moved then
                local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
                local sz = target.AbsoluteSize
                target.Position = UDim2.new(
                    sPos.X.Scale, Clamp(sPos.X.Offset + delta.X, 4, math.max(4, vp.X - sz.X - 4)),
                    sPos.Y.Scale, Clamp(sPos.Y.Offset + delta.Y, 4, math.max(4, vp.Y - sz.Y - 4))
                )
            end
        end
    end))
end

--// Root ScreenGui
local ScreenGui = Create("ScreenGui", {
    Name = "TermuxGame_v7_UI", ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, DisplayOrder = 999,
})
SafeParentGui(ScreenGui)

--// Toast Notifications
local ToastHolder = Create("Frame", {
    AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16),
    Size = UDim2.new(0, 280, 0, 200), BackgroundTransparency = 1, Parent = ScreenGui,
})
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 6), Parent = ToastHolder })

local function Notify(title, msg, dur, kind)
    if Destroyed then return end
    local col = (kind == "success" and Theme.Success) or (kind == "warn" and Theme.Warning) or (kind == "error" and Theme.Danger) or Theme.Accent
    local t = Create("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = Theme.BgCard, BackgroundTransparency = 0.06, BorderSizePixel = 0, ClipsDescendants = true, Parent = ToastHolder })
    Corner(t, 9); Stroke(t, col, 1.2, 0.25)
    Create("Frame", { Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = col, BorderSizePixel = 0, Parent = t })
    Create("TextLabel", { Position = UDim2.new(0, 12, 0, 5), Size = UDim2.new(1, -18, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = title, TextColor3 = Theme.TextPrimary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = t })
    Create("TextLabel", { Position = UDim2.new(0, 12, 0, 22), Size = UDim2.new(1, -18, 0, 20), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = msg, TextColor3 = Theme.TextMuted, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = t })
    task.delay(dur or 2.4, function() if t and t.Parent then t:Destroy() end end)
end

--// Top-Left Draggable Glowing Circle Watermark + FPS Pill (Exact Mockup)
local WatermarkBtn = Create("TextButton", {
    Name = "TermuxWatermark", Position = UDim2.new(0, 18, 0, 18),
    Size = UDim2.new(0, 56, 0, 56), BackgroundColor3 = Color3.fromRGB(20, 12, 36),
    Text = "", AutoButtonColor = false, ZIndex = 60, Parent = ScreenGui,
})
Corner(WatermarkBtn, 999)
local WatermarkGlow = Stroke(WatermarkBtn, Theme.AccentBright, 2.2, 0.02)
Create("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(58, 24, 102)), ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 10, 28)) }), Rotation = 45, Parent = WatermarkBtn })
local WmSym = Create("TextLabel", { Position = UDim2.new(0, 0, 0, 8), Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "$_", TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 20, ZIndex = 61, Parent = WatermarkBtn })
Create("TextLabel", { Position = UDim2.new(0, 0, 0, 32), Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "TERMUX", TextColor3 = Theme.TextPrimary, TextSize = 8, ZIndex = 61, Parent = WatermarkBtn })

local WatermarkTag = Create("Frame", {
    AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(1, 8, 0.5, 0),
    Size = UDim2.new(0, 168, 0, 28), BackgroundColor3 = Color3.fromRGB(30, 24, 44),
    BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 59, Parent = WatermarkBtn,
})
Corner(WatermarkTag, 8); Stroke(WatermarkTag, Theme.Border, 1, 0.35)
local WatermarkTagText = Create("TextLabel", {
    Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 10, 0, 0),
    BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = "Termux:game | -- FPS",
    TextColor3 = Theme.TextPrimary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 60, Parent = WatermarkTag,
})

--// MAIN WINDOW (Exact Mockup Proportions: 780 x 445 with Glowing Outer Frame)
local WIN_W, WIN_H = 780, 445
local MainWindow = Create("Frame", {
    Name = "TermuxMainWindow", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 16), Size = UDim2.new(0, WIN_W, 0, WIN_H),
    BackgroundColor3 = Theme.BgOuter, BackgroundTransparency = State.Transparency,
    BorderSizePixel = 0, ClipsDescendants = true, Parent = ScreenGui,
})
Corner(MainWindow, 12)
local MainStroke = Stroke(MainWindow, Theme.Accent, 1.8, 0.08)
local MainScale = Create("UIScale", { Scale = 1, Parent = MainWindow })

local function UpdateResponsiveScale()
    local cam = workspace.CurrentCamera
    if not cam then MainScale.Scale = State.UIScale; return end
    local vp = cam.ViewportSize
    local auto = Clamp(math.min((vp.X - 28) / WIN_W, (vp.Y - 90) / WIN_H, 1.0), 0.52, 1.0)
    MainScale.Scale = Clamp(auto * State.UIScale, 0.48, 1.25)
end
UpdateResponsiveScale()
if workspace.CurrentCamera then
    TrackConnection(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateResponsiveScale))
end

BindAccent(function()
    MainStroke.Color = Theme.Accent
    WatermarkGlow.Color = Theme.AccentBright
end)

-- Top Header Bar
local Header = Create("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = Theme.BgHeader, BorderSizePixel = 0, Parent = MainWindow })
Create("Frame", { Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Theme.BorderSubtle, BorderSizePixel = 0, Parent = Header })

local HamburgerBtn = Create("TextButton", {
    Position = UDim2.new(0, 14, 0.5, -13), Size = UDim2.new(0, 28, 0, 26),
    BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "≡",
    TextColor3 = Theme.TextPrimary, TextSize = 22, AutoButtonColor = false, Parent = Header,
})

local TitleLbl = Create("TextLabel", {
    Position = UDim2.new(0, 48, 0, 0), Size = UDim2.new(0, 260, 1, 0),
    BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "Termux:game v7 ~$ _",
    TextColor3 = Theme.TextPrimary, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, Parent = Header,
})

local ReadyPill = Create("Frame", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -142, 0.5, 0),
    Size = UDim2.new(0, 68, 0, 22), BackgroundColor3 = Theme.SuccessBg, BorderSizePixel = 0, Parent = Header,
})
Corner(ReadyPill, 999); Stroke(ReadyPill, Theme.Success, 1, 0.55)
Create("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "● READY", TextColor3 = Theme.Success, TextSize = 10, Parent = ReadyPill })

local RatioBtn = Create("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -92, 0.5, 0),
    Size = UDim2.new(0, 42, 0, 22), BackgroundColor3 = Theme.BgCard,
    Font = Enum.Font.Code, Text = "3:2", TextColor3 = Theme.TextPrimary, TextSize = 11, AutoButtonColor = false, Parent = Header,
})
Corner(RatioBtn, 6); Stroke(RatioBtn, Theme.Border, 1, 0.35)

local MinBtn = Create("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -50, 0.5, 0),
    Size = UDim2.new(0, 28, 0, 26), BackgroundTransparency = 1,
    Font = Enum.Font.Gotham, Text = "—", TextColor3 = Theme.TextPrimary, TextSize = 15, AutoButtonColor = false, Parent = Header,
})
local CloseBtn = Create("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
    Size = UDim2.new(0, 28, 0, 26), BackgroundTransparency = 1,
    Font = Enum.Font.Gotham, Text = "×", TextColor3 = Theme.TextPrimary, TextSize = 20, AutoButtonColor = false, Parent = Header,
})

--// LEFT ICON-ON-TOP SIDEBAR (Exact 78px Rail from Mockup!)
local RAIL_W = 78
local Sidebar = Create("Frame", {
    Position = UDim2.new(0, 0, 0, 44), Size = UDim2.new(0, RAIL_W, 1, -44),
    BackgroundColor3 = Theme.BgSidebar, BorderSizePixel = 0, Parent = MainWindow,
})
Create("Frame", { Position = UDim2.new(1, -1, 0, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = Theme.BorderSubtle, BorderSizePixel = 0, Parent = Sidebar })
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0), Parent = Sidebar })

local Body = Create("Frame", {
    Position = UDim2.new(0, RAIL_W, 0, 44), Size = UDim2.new(1, -RAIL_W, 1, -44),
    BackgroundColor3 = Theme.BgPanel, BackgroundTransparency = 0.06, BorderSizePixel = 0, ClipsDescendants = true, Parent = MainWindow,
})

-- Inner Panel Border matching mockup inset card
local TabPages = {}
local TabButtons = {}
local ActiveTab = nil
local SelectTab, RefreshFinder, RefreshDesign, RefreshExplorer, SelectFileById, RefreshEditorUI, TermuxPrint, ExecuteTermux, CleanupAll

local function CreateRailTab(name, icon, shortLabel, order)
    local btn = Create("TextButton", {
        Name = "Rail_" .. name, LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 57), BackgroundColor3 = Theme.BgCardActive,
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = Sidebar,
    })
    local bar = Create("Frame", {
        Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = Theme.AccentBright,
        BackgroundTransparency = 1, BorderSizePixel = 0, Parent = btn,
    })
    local ico = Create("TextLabel", {
        Position = UDim2.new(0, 0, 0, 8), Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = icon,
        TextColor3 = Theme.TextMuted, TextSize = 16, Parent = btn,
    })
    local lbl = Create("TextLabel", {
        Position = UDim2.new(0, 2, 0, 31), Size = UDim2.new(1, -4, 0, 22),
        BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = shortLabel,
        TextColor3 = Theme.TextMuted, TextSize = 9, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = btn,
    })

    local page = Create("Frame", {
        Name = "Page_" .. name, Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1, Visible = false, Parent = Body,
    })
    Pad(page, 14, 14, 16, 16)

    TabButtons[name] = { btn = btn, bar = bar, ico = ico, lbl = lbl }
    TabPages[name] = page

    TrackConnection(btn.MouseButton1Click:Connect(function() SelectTab(name) end))
    return page
end

local function SectionTitle(parent, text)
    return Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1,
        Font = Enum.Font.Code, Text = "// " .. string.upper(text),
        TextColor3 = Theme.AccentBright, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = parent,
    })
end

-- Create All 7 Exact Mockup Tabs
local HomePage     = CreateRailTab("Home", "⌂", "Home", 1)
local VisualPage   = CreateRailTab("Visual", "◉", "Visual", 2)
local FinderPage   = CreateRailTab("Finder", "⌕", "Finder", 3)
local DesignPage   = CreateRailTab("Design", "✦", "Design", 4)
local TermuxPage   = CreateRailTab("Termux", ">_", "Termux", 5)
local VSCodePage   = CreateRailTab("code-the-vscode", "</>", "code-the-\nvscode", 6)
local SettingsPage = CreateRailTab("Settings", "⚙", "Settings", 7)

--// ============================================================
--// TAB 1: HOME (Exact 2-Column SYSTEM TELEMETRY Grid!)
--// ============================================================
SectionTitle(HomePage, "SYSTEM TELEMETRY")

local HomeGrid = Create("Frame", {
    Position = UDim2.new(0, 0, 0, 30), Size = UDim2.new(1, 0, 0, 286),
    BackgroundTransparency = 1, Parent = HomePage,
})
Create("UIGridLayout", {
    CellSize = UDim2.new(0.5, -6, 0, 62), CellPadding = UDim2.new(0, 12, 0, 10),
    SortOrder = Enum.SortOrder.LayoutOrder, Parent = HomeGrid,
})

local function MakeStatCard(order, label, value, valColor)
    local c = Create("Frame", { LayoutOrder = order, BackgroundColor3 = Theme.BgCard, BorderSizePixel = 0, Parent = HomeGrid })
    Corner(c, 9); local st = Stroke(c, Theme.Border, 1, 0.35)
    BindAccent(function() st.Color = Theme.Border end)
    Create("TextLabel", { Position = UDim2.new(0, 14, 0, 10), Size = UDim2.new(1, -28, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = label, TextColor3 = Theme.TextMuted, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = c })
    local v = Create("TextLabel", { Position = UDim2.new(0, 14, 0, 28), Size = UDim2.new(1, -28, 0, 24), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = value, TextColor3 = valColor or Theme.TextPrimary, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = c })
    return v
end

MakeStatCard(1, "User", LocalPlayer.Name .. " (@" .. LocalPlayer.DisplayName .. ")")
MakeStatCard(2, "Environment", GetExecutorName())
MakeStatCard(3, "Place ID", tostring(game.PlaceId))
local ValPlayers = MakeStatCard(4, "Players", tostring(#Players:GetPlayers()))
local ValFPS     = MakeStatCard(5, "Performance", "-- FPS", Theme.Success)
local ValPing    = MakeStatCard(6, "Network Ping", "-- ms")
local ValMem     = MakeStatCard(7, "Memory Usage", "-- MB")
local ValUptime  = MakeStatCard(8, "Session Uptime", "00:00")

Create("TextLabel", { Position = UDim2.new(0, 0, 1, -56), Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = "Quick Jump", TextColor3 = Theme.TextMuted, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = HomePage })
local QuickRow = Create("Frame", { Position = UDim2.new(0, 0, 1, -34), Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Parent = HomePage })
Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), Parent = QuickRow })
for _, info in ipairs({ { "Visual Designer", "Visual" }, { "Termux Shell", "Termux" }, { "code-the-vscode", "code-the-vscode" } }) do
    local b = Create("TextButton", { Size = UDim2.new(1/3, -7, 1, 0), BackgroundColor3 = Theme.BgCard, Font = Enum.Font.GothamMedium, Text = info[1], TextColor3 = Theme.TextPrimary, TextSize = 12, AutoButtonColor = false, Parent = QuickRow })
    Corner(b, 8); Stroke(b, Theme.Border, 1, 0.25)
    TrackConnection(b.MouseButton1Click:Connect(function() SelectTab(info[2]) end))
end

--// ============================================================
--// TAB 2: VISUAL (Centered Glowing Preview Card + 2-Col Sliders!)
--// ============================================================
SectionTitle(VisualPage, "LIVE UI DESIGN PREVIEW")

local PreviewCard = Create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 40),
    Size = UDim2.new(0, 310, 0, 128), BackgroundColor3 = Theme.BgCard,
    BackgroundTransparency = PreviewState.CardTransparency, BorderSizePixel = 0, Parent = VisualPage,
})
local PvCorner = Corner(PreviewCard, PreviewState.CornerRadius)
local PvStroke = Stroke(PreviewCard, Theme.AccentBright, PreviewState.StrokeThickness, 0.08)
local PvGrad = Create("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 26, 92)), ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 14, 38)) }), Rotation = 35, Parent = PreviewCard })

local PvBadge = Create("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14), Size = UDim2.new(0, 62, 0, 20), BackgroundColor3 = Theme.SuccessBg, BorderSizePixel = 0, Parent = PreviewCard })
Corner(PvBadge, 999); Stroke(PvBadge, Theme.Success, 1, 0.5)
Create("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "PREVIEW", TextColor3 = Theme.Success, TextSize = 9, Parent = PvBadge })

local PvTitle = Create("TextLabel", { Position = UDim2.new(0, 16, 0, 14), Size = UDim2.new(1, -96, 0, 22), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = PreviewState.Title, TextColor3 = Theme.TextPrimary, TextSize = PreviewState.TitleSize, TextXAlignment = Enum.TextXAlignment.Left, Parent = PreviewCard })
local PvSub = Create("TextLabel", { Position = UDim2.new(0, 16, 0, 38), Size = UDim2.new(1, -32, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = PreviewState.Subtitle, TextColor3 = Theme.TextMuted, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = PreviewCard })
Create("Frame", { Position = UDim2.new(0, 16, 0, 64), Size = UDim2.new(1, -32, 0, 1), BackgroundColor3 = Theme.Border, BackgroundTransparency = 0.4, BorderSizePixel = 0, Parent = PreviewCard })
local PvBtn = Create("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14), Size = UDim2.new(0, 108, 0, 28), BackgroundColor3 = Theme.Accent, Font = Enum.Font.GothamSemibold, Text = PreviewState.ButtonText, TextColor3 = Theme.TextPrimary, TextSize = 11, AutoButtonColor = false, Parent = PreviewCard })
local PvBtnCorner = Corner(PvBtn, 7)

local function ApplyPreview()
    PvCorner.CornerRadius = UDim.new(0, PreviewState.CornerRadius)
    PvBtnCorner.CornerRadius = UDim.new(0, math.max(4, math.floor(PreviewState.CornerRadius * 0.6)))
    PvStroke.Thickness = PreviewState.StrokeThickness
    PvStroke.Enabled = PreviewState.ShowGlow
    PvStroke.Color = Theme.AccentBright
    PreviewCard.BackgroundTransparency = PreviewState.CardTransparency
    PvGrad.Enabled = PreviewState.ShowGlow
    PvTitle.TextSize = PreviewState.TitleSize
    PvBtn.BackgroundColor3 = Theme.Accent
end
BindAccent(ApplyPreview)

local function GeneratePreviewLuau()
    local c = Theme.Accent
    return string.format([[-- Termux:game v7.0 Visual Designer Export
local Card = Instance.new("Frame")
Card.Size = UDim2.new(0, 310, 0, 128)
Card.BackgroundColor3 = Color3.fromRGB(26, 20, 42)
Card.BackgroundTransparency = %.2f

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, %d)
Corner.Parent = Card

local Stroke = Instance.new("UIStroke")
Stroke.Thickness = %.1f
Stroke.Color = Color3.fromRGB(%d, %d, %d)
Stroke.Parent = Card
]], PreviewState.CardTransparency, PreviewState.CornerRadius, PreviewState.StrokeThickness,
        math.floor(c.R*255+0.5), math.floor(c.G*255+0.5), math.floor(c.B*255+0.5))
end

local function MakeInlineSlider(parent, pos, size, label, minV, maxV, defV, dec, suf, cb)
    local cur = Clamp(defV, minV, maxV)
    local box = Create("Frame", { Position = pos, Size = size, BackgroundTransparency = 1, Parent = parent })
    local lbl = Create("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = label .. ": " .. tostring(Round(cur, dec)) .. suf, TextColor3 = Theme.TextPrimary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = box })
    local track = Create("Frame", { Position = UDim2.new(0, 0, 0, 22), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = Color3.fromRGB(48, 36, 72), BorderSizePixel = 0, Parent = box }); Corner(track, 99)
    local fill = Create("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = track }); Corner(fill, 99)
    local knob = Create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(0, 14, 0, 14), BackgroundColor3 = Theme.AccentBright, BorderSizePixel = 0, ZIndex = 3, Parent = track }); Corner(knob, 99)
    BindAccent(function() fill.BackgroundColor3 = Theme.Accent; knob.BackgroundColor3 = Theme.AccentBright end)
    local function setVal(v, fire)
        cur = Clamp(Round(v, dec), minV, maxV)
        local r = (maxV > minV) and ((cur - minV) / (maxV - minV)) or 0
        fill.Size = UDim2.new(r, 0, 1, 0); knob.Position = UDim2.new(r, 0, 0.5, 0)
        lbl.Text = label .. ": " .. tostring(cur) .. suf
        if fire and cb then pcall(cb, cur) end
    end
    local dragging = false
    local hit = Create("TextButton", { Position = UDim2.new(0, -4, 0, -8), Size = UDim2.new(1, 8, 1, 16), BackgroundTransparency = 1, Text = "", ZIndex = 4, Parent = track })
    local function upd(inp) setVal(minV + (maxV - minV) * Clamp((inp.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1), true) end
    TrackConnection(hit.InputBegan:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = true; upd(inp) end end))
    TrackConnection(UserInputService.InputChanged:Connect(function(inp) if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then upd(inp) end end))
    TrackConnection(UserInputService.InputEnded:Connect(function(inp) if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then dragging = false end end))
    setVal(cur, false)
    return { Set = setVal }
end

local function MakeInlineToggle(parent, pos, label, defV, cb)
    local val = defV == true
    local row = Create("TextButton", { Position = pos, Size = UDim2.new(0, 160, 0, 24), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = parent })
    Create("TextLabel", { Size = UDim2.new(1, -46, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = label, TextColor3 = Theme.TextPrimary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = row })
    local sw = Create("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, 38, 0, 18), BackgroundColor3 = val and Theme.Accent or Color3.fromRGB(48, 36, 72), BorderSizePixel = 0, Parent = row }); Corner(sw, 99)
    local kb = Create("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = val and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0), Size = UDim2.new(0, 14, 0, 14), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = sw }); Corner(kb, 99)
    BindAccent(function() if val then sw.BackgroundColor3 = Theme.Accent end end)
    TrackConnection(row.MouseButton1Click:Connect(function()
        val = not val
        Tween(sw, { BackgroundColor3 = val and Theme.Accent or Color3.fromRGB(48, 36, 72) })
        Tween(kb, { Position = val and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) })
        if cb then pcall(cb, val) end
    end))
end

MakeInlineSlider(VisualPage, UDim2.new(0, 0, 0, 200), UDim2.new(0.47, 0, 0, 38), "Corner Radius", 0, 24, PreviewState.CornerRadius, 0, " px", function(v) PreviewState.CornerRadius = v; ApplyPreview() end)
MakeInlineSlider(VisualPage, UDim2.new(0.53, 0, 0, 200), UDim2.new(0.47, 0, 0, 38), "Border Thickness", 0, 4, PreviewState.StrokeThickness, 1, " px", function(v) PreviewState.StrokeThickness = v; ApplyPreview() end)
MakeInlineSlider(VisualPage, UDim2.new(0, 0, 0, 250), UDim2.new(0.47, 0, 0, 38), "Card Transparency", 0, 0.8, PreviewState.CardTransparency, 2, "", function(v) PreviewState.CardTransparency = v; ApplyPreview() end)
MakeInlineSlider(VisualPage, UDim2.new(0.53, 0, 0, 250), UDim2.new(0.32, 0, 0, 38), "Title Font Size", 10, 22, PreviewState.TitleSize, 0, " px", function(v) PreviewState.TitleSize = v; ApplyPreview() end)
MakeInlineToggle(VisualPage, UDim2.new(0, 0, 0, 312), "Show Glow", PreviewState.ShowGlow, function(v) PreviewState.ShowGlow = v; ApplyPreview() end)

local PvCopyBtn = Create("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -182, 1, -2), Size = UDim2.new(0, 128, 0, 30), BackgroundColor3 = Theme.BgCard, Font = Enum.Font.GothamMedium, Text = "Copy Luau Code", TextColor3 = Theme.TextPrimary, TextSize = 11, AutoButtonColor = false, Parent = VisualPage })
Corner(PvCopyBtn, 7); Stroke(PvCopyBtn, Theme.Border, 1, 0.2)
local PvSendBtn = Create("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, -2), Size = UDim2.new(0, 172, 0, 30), BackgroundColor3 = Theme.BgCard, Font = Enum.Font.GothamMedium, Text = "Send to code-the-vscode", TextColor3 = Theme.TextPrimary, TextSize = 11, AutoButtonColor = false, Parent = VisualPage })
Corner(PvSendBtn, 7); Stroke(PvSendBtn, Theme.Border, 1, 0.2)
TrackConnection(PvCopyBtn.MouseButton1Click:Connect(function() SafeCopy(GeneratePreviewLuau()); Notify("Visual", "คัดลอกโค้ด Luau แล้ว", 2, "success") end))
TrackConnection(PvSendBtn.MouseButton1Click:Connect(function() local it = AddVFSItem("ui_preview.lua", "file", GeneratePreviewLuau(), ""); SelectFileById(it.id); SelectTab("code-the-vscode"); Notify("Exported", "ส่งไปยัง ui_preview.lua แล้ว", 2, "success") end))

--// ============================================================
--// TAB 3: FINDER (Search + Rows + Dynamic Floating ⋮ Menu!)
--// ============================================================
SectionTitle(FinderPage, "FINDER — FILE MANAGER")

local FinderFilter = ""
local FinderSearch = Create("TextBox", {
    AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -220, 0, -2),
    Size = UDim2.new(0, 148, 0, 26), BackgroundColor3 = Theme.BgInput, Font = Enum.Font.Gotham,
    PlaceholderText = "Search files...", PlaceholderColor3 = Theme.TextMuted, Text = "",
    TextColor3 = Theme.TextPrimary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = FinderPage,
})
Corner(FinderSearch, 6); Stroke(FinderSearch, Theme.Border, 1, 0.3); Pad(FinderSearch, 0, 0, 8, 8)

local function FinderTopBtn(offX, w, txt, cb)
    local b = Create("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, offX, 0, -2), Size = UDim2.new(0, w, 0, 26), BackgroundColor3 = Theme.BgCard, Font = Enum.Font.GothamMedium, Text = txt, TextColor3 = Theme.TextPrimary, TextSize = 10, AutoButtonColor = false, Parent = FinderPage })
    Corner(b, 6); Stroke(b, Theme.Border, 1, 0.3)
    TrackConnection(b.MouseButton1Click:Connect(cb))
end
FinderTopBtn(-138, 74, "+ New File", function() local it = AddVFSItem("script_" .. VFS.NextId .. ".lua", "file", "-- New file\nprint(\"Hello!\")\n", ""); RefreshFinder(); RefreshExplorer(); Notify("Finder", "สร้าง " .. it.name, 2, "success") end)
FinderTopBtn(-56, 76, "+ New Folder", function() local it = AddVFSItem("folder_" .. VFS.NextId, "folder", "", ""); RefreshFinder(); RefreshExplorer(); Notify("Finder", "สร้างโฟลเดอร์ " .. it.name, 2, "success") end)
FinderTopBtn(0, 50, "↻", function() RefreshFinder() end)

local FinderRenameBar = Create("Frame", { Position = UDim2.new(0, 0, 0, 32), Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Theme.BgCard, Visible = false, ZIndex = 40, Parent = FinderPage })
Corner(FinderRenameBar, 7); Stroke(FinderRenameBar, Theme.AccentBright, 1, 0.15)
local FinderRenameBox = Create("TextBox", { Position = UDim2.new(0, 8, 0.5, -10), Size = UDim2.new(1, -76, 0, 20), BackgroundColor3 = Theme.BgInput, Font = Enum.Font.Code, Text = "", TextColor3 = Theme.TextPrimary, TextSize = 11, ClearTextOnFocus = false, Parent = FinderRenameBar })
Corner(FinderRenameBox, 5); Pad(FinderRenameBox, 0, 0, 6, 6)
local FinderRenameSave = Create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.new(0, 58, 0, 20), BackgroundColor3 = Theme.AccentDark, Font = Enum.Font.GothamBold, Text = "บันทึก", TextColor3 = Theme.Success, TextSize = 10, Parent = FinderRenameBar })
Corner(FinderRenameSave, 5)

local FinderScroll = Create("ScrollingFrame", {
    Position = UDim2.new(0, 0, 0, 36), Size = UDim2.new(1, 0, 1, -36),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Accent, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = FinderPage,
})
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = FinderScroll })

-- Dynamic Floating ⋮ Menu (positioned right next to clicked button!)
local FinderMenu = Create("Frame", {
    Size = UDim2.new(0, 166, 0, 174), BackgroundColor3 = Theme.BgHeader,
    BorderSizePixel = 0, Visible = false, ZIndex = 120, Parent = FinderPage,
})
Corner(FinderMenu, 9); Stroke(FinderMenu, Theme.Accent, 1.2, 0.15); Pad(FinderMenu, 6, 6, 6, 6)
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3), Parent = FinderMenu })
local FinderTargetId, RenameTargetId = nil, nil

local function FMenuBtn(order, label, col, cb)
    local b = Create("TextButton", { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = Theme.BgCard, BackgroundTransparency = 0.25, Font = Enum.Font.GothamMedium, Text = "  " .. label, TextColor3 = col or Theme.TextPrimary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, ZIndex = 121, Parent = FinderMenu })
    Corner(b, 5)
    TrackConnection(b.MouseButton1Click:Connect(function()
        FinderMenu.Visible = false
        local t = FindVFSItemById(FinderTargetId)
        if t then cb(t) end
    end))
end
FMenuBtn(1, "เปิดใช้งาน (Open)", Theme.AccentBright, function(it) SelectFileById(it.id); SelectTab("code-the-vscode") end)
FMenuBtn(2, "ลบ (Delete)", Theme.Danger, function(it)
    if #VFS.Items <= 1 then return end
    for i, v in ipairs(VFS.Items) do if v.id == it.id then table.remove(VFS.Items, i); break end end
    if VFS.ActiveFileId == it.id then SelectFileById(VFS.Items[1].id) else RefreshExplorer() end
    RefreshFinder(); Notify("Finder", "ลบ " .. it.name, 2, "warn")
end)
FMenuBtn(3, "คัดลอก (Copy)", Theme.TextPrimary, function(it)
    if it.kind == "file" then
        local base = it.name:gsub("%.([%w_]+)$", ""); local ext = GetExtension(it.name)
        AddVFSItem(base .. "_copy." .. (ext ~= "" and ext or "lua"), "file", it.content, it.folder)
        SafeCopy(it.content); RefreshFinder(); RefreshExplorer(); Notify("Finder", "คัดลอกไฟล์แล้ว", 2, "success")
    end
end)
FMenuBtn(4, "เปลี่ยนชื่อ (Rename)", Theme.TextPrimary, function(it)
    RenameTargetId = it.id; FinderRenameBox.Text = it.name; FinderRenameBar.Visible = true; FinderRenameBox:CaptureFocus()
end)
FMenuBtn(5, "แชร์ (Share)", Theme.AccentBright, function(it)
    SafeCopy("-- " .. it.name .. "\n" .. tostring(it.content or ""))
    Notify("Share", "คัดลอกโค้ดสำหรับแชร์ " .. it.name, 2.2, "success")
end)
FMenuBtn(6, "ย้าย (Move)", Theme.TextPrimary, function(it)
    if it.kind ~= "file" then return end
    local folders = { "" }; for _, v in ipairs(VFS.Items) do if v.kind == "folder" then table.insert(folders, v.name) end end
    local ci = 1; for i, f in ipairs(folders) do if f == (it.folder or "") then ci = i; break end end
    it.folder = folders[(ci % #folders) + 1]; RefreshFinder(); RefreshExplorer()
    Notify("Move", it.name .. " → " .. (it.folder ~= "" and it.folder .. "/" or "root/"), 2, "success")
end)

TrackConnection(FinderRenameSave.MouseButton1Click:Connect(function()
    local t = FindVFSItemById(RenameTargetId)
    local nn = FinderRenameBox.Text:match("^%s*(.-)%s*$")
    if t and nn ~= "" then
        if t.kind == "file" and not nn:find("%.") then nn = nn .. ".lua" end
        t.name = nn; SaveFileToDisk(t); RefreshFinder(); RefreshExplorer()
    end
    FinderRenameBar.Visible = false
end))
TrackConnection(FinderSearch:GetPropertyChangedSignal("Text"):Connect(function() FinderFilter = string.lower(FinderSearch.Text or ""); RefreshFinder() end))

RefreshFinder = function()
    for _, ch in ipairs(FinderScroll:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
    for idx, it in ipairs(VFS.Items) do
        local full = (it.folder and it.folder ~= "" and (it.folder .. "/" .. it.name)) or it.name
        if FinderFilter == "" or string.lower(full):find(FinderFilter, 1, true) then
            local sel = (it.id == VFS.ActiveFileId)
            local row = Create("Frame", { LayoutOrder = idx, Size = UDim2.new(1, -4, 0, 50), BackgroundColor3 = sel and Theme.BgCardActive or Theme.BgCard, BorderSizePixel = 0, Parent = FinderScroll })
            Corner(row, 9); Stroke(row, sel and Theme.AccentBright or Theme.Border, 1, sel and 0.15 or 0.35)
            local iconTxt = (it.kind == "folder") and "📁" or "📄"
            local sub = (it.kind == "folder") and "(FOLDER)" or ("(" .. #tostring(it.content or "") .. " B" .. (VFS.Installed[string.lower(it.name)] and " • npm" or "") .. ")")
            local openBtn = Create("TextButton", { Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(1, -60, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = iconTxt .. "  " .. full .. "  " .. sub, TextColor3 = Theme.TextPrimary, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
            local dotBtn = Create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 30, 0, 30), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "⋮", TextColor3 = Theme.TextPrimary, TextSize = 18, AutoButtonColor = false, Parent = row })
            TrackConnection(openBtn.MouseButton1Click:Connect(function() SelectFileById(it.id); if it.kind == "file" then SelectTab("code-the-vscode") end end))
            TrackConnection(dotBtn.MouseButton1Click:Connect(function()
                FinderTargetId = it.id
                local yPos = Clamp(44 + (idx - 1) * 58, 36, math.max(36, FinderPage.AbsoluteSize.Y - 190))
                FinderMenu.Position = UDim2.new(1, -178, 0, yPos)
                FinderMenu.Visible = not FinderMenu.Visible
            end))
        end
    end
end

--// ============================================================
--// TAB 4: DESIGN (UI/GUI Template Cards + Green ☁↑ Finder!)
--// ============================================================
SectionTitle(DesignPage, "DESIGN — UI & GUI LIBRARY")

local DesignTemplates = {
    { id = 1, name = "GUI — Dark Purple Window",     file = "dark_purple_window.lua",  code = "-- Dark Purple Window\nlocal f = Instance.new(\"Frame\")\nf.BackgroundColor3 = Color3.fromRGB(16, 11, 27)\n" },
    { id = 2, name = "UI — Floating Circle Watermark", file = "floating_watermark.lua", code = "-- Floating Circle Watermark\nlocal b = Instance.new(\"TextButton\")\nb.Text = \"$_\"\n" },
    { id = 3, name = "UI — Toast Notification Card",  file = "toast_card.lua",          code = "-- Toast Notification Card\nlocal t = Instance.new(\"Frame\")\nt.Size = UDim2.new(0, 260, 0, 48)\n" },
    { id = 4, name = "HUD — Top Status HUD Bar",      file = "status_hud_bar.lua",      code = "-- Status HUD Bar\nlocal h = Instance.new(\"TextLabel\")\nh.Text = \"Termux:game | 144 FPS\"\n" },
    { id = 5, name = "Component — Modern Action Card", file = "action_card.lua",        code = GeneratePreviewLuau() },
}
local NextDesignId = 6

local dBtn1 = Create("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -124, 0, -2), Size = UDim2.new(0, 120, 0, 26), BackgroundColor3 = Theme.BgCard, Font = Enum.Font.GothamMedium, Text = "+ Add From Visual", TextColor3 = Theme.TextPrimary, TextSize = 10, Parent = DesignPage }); Corner(dBtn1, 6); Stroke(dBtn1, Theme.Border, 1, 0.3)
local dBtn2 = Create("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, -2), Size = UDim2.new(0, 116, 0, 26), BackgroundColor3 = Theme.BgCard, Font = Enum.Font.GothamMedium, Text = "+ Add From Editor", TextColor3 = Theme.TextPrimary, TextSize = 10, Parent = DesignPage }); Corner(dBtn2, 6); Stroke(dBtn2, Theme.Border, 1, 0.3)
TrackConnection(dBtn1.MouseButton1Click:Connect(function() table.insert(DesignTemplates, { id = NextDesignId, name = "UI — " .. PreviewState.Title, file = "design_" .. NextDesignId .. ".lua", code = GeneratePreviewLuau() }); NextDesignId += 1; RefreshDesign() end))
TrackConnection(dBtn2.MouseButton1Click:Connect(function() local a = FindVFSItemById(VFS.ActiveFileId); if a and a.kind == "file" then table.insert(DesignTemplates, { id = NextDesignId, name = "Custom — " .. a.name, file = a.name, code = a.content }); NextDesignId += 1; RefreshDesign() end end))

local DesignScroll = Create("ScrollingFrame", { Position = UDim2.new(0, 0, 0, 36), Size = UDim2.new(1, 0, 1, -36), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = DesignPage })
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = DesignScroll })

RefreshDesign = function()
    for _, ch in ipairs(DesignScroll:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
    for idx, tpl in ipairs(DesignTemplates) do
        local row = Create("Frame", { LayoutOrder = idx, Size = UDim2.new(1, -4, 0, 52), BackgroundColor3 = Theme.BgCard, BorderSizePixel = 0, Parent = DesignScroll })
        Corner(row, 9); Stroke(row, Theme.Border, 1, 0.35)
        Create("TextLabel", { Position = UDim2.new(0, 16, 0, 0), Size = UDim2.new(1, -160, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = "▭   " .. tpl.name, TextColor3 = Theme.TextPrimary, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
        local upBtn = Create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0), Size = UDim2.new(0, 84, 0, 28), BackgroundColor3 = Theme.SuccessBg, Font = Enum.Font.GothamBold, Text = "☁↑ Finder", TextColor3 = Theme.Success, TextSize = 11, AutoButtonColor = false, Parent = row })
        Corner(upBtn, 6); Stroke(upBtn, Theme.Success, 1, 0.4)
        local delBtn = Create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 28, 0, 28), BackgroundColor3 = Theme.BgInput, Font = Enum.Font.GothamBold, Text = "×", TextColor3 = Theme.TextMuted, TextSize = 14, AutoButtonColor = false, Parent = row })
        Corner(delBtn, 6); Stroke(delBtn, Theme.Border, 1, 0.35)
        TrackConnection(upBtn.MouseButton1Click:Connect(function()
            local c = AddVFSItem(tpl.file, "file", tpl.code, "")
            SaveFileToDisk(c); SelectFileById(c.id); RefreshFinder()
            Notify("Design → Finder", "โคลน " .. c.name .. " แล้ว (ต้นฉบับไม่เปลี่ยน)", 2.4, "success")
            SelectTab("code-the-vscode")
        end))
        TrackConnection(delBtn.MouseButton1Click:Connect(function()
            for i, d in ipairs(DesignTemplates) do if d.id == tpl.id then table.remove(DesignTemplates, i); break end end
            RefreshDesign()
        end))
    end
end

--// ============================================================
--// TAB 5: TERMUX (Dedicated Terminal Shell)
--// ============================================================
SectionTitle(TermuxPage, "TERMUX:GAME SHELL V7.0")

local TermScroll = Create("ScrollingFrame", {
    Position = UDim2.new(0, 0, 0, 30), Size = UDim2.new(1, 0, 1, -112),
    BackgroundColor3 = Theme.BgInput, BorderSizePixel = 0, ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Accent, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = TermuxPage,
})
Corner(TermScroll, 8); Stroke(TermScroll, Theme.BorderSubtle, 1, 0.2); Pad(TermScroll, 10, 10, 12, 12)
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3), Parent = TermScroll })

local tLineCount = 0
TermuxPrint = function(txt, col)
    tLineCount += 1
    Create("TextLabel", { LayoutOrder = tLineCount, Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = Enum.Font.Code, Text = tostring(txt), TextColor3 = col or Theme.TextCode, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Parent = TermScroll })
    task.defer(function() if TermScroll.Parent then TermScroll.CanvasPosition = Vector2.new(0, TermScroll.AbsoluteCanvasSize.Y) end end)
end

local function RunLuaSafely(src, fname)
    local ok, msg = CheckSyntax(src, fname)
    if not ok and msg:sub(1, 6) ~= "DEPREC" then TermuxPrint("[ERROR] " .. msg, Theme.Danger); return end
    if type(loadstring) ~= "function" then TermuxPrint("[WARN] loadstring() ไม่รองรับ", Theme.Warning); return end
    local chunk, ce = loadstring(src)
    if not chunk then TermuxPrint("[COMPILE ERR] " .. tostring(ce), Theme.Danger); return end
    if type(setfenv) == "function" then
        local env = setmetatable({
            print = function(...) local p = {}; for i = 1, select("#", ...) do p[i] = tostring(select(i, ...)) end; TermuxPrint(table.concat(p, " "), Theme.TextPrimary) end,
            warn  = function(...) local p = {}; for i = 1, select("#", ...) do p[i] = tostring(select(i, ...)) end; TermuxPrint("[WARN] " .. table.concat(p, " "), Theme.Warning) end,
        }, { __index = getfenv(0) })
        pcall(setfenv, chunk, env)
    end
    local rok, re = pcall(chunk)
    if rok then TermuxPrint("[OK] Executed " .. fname .. " successfully.", Theme.Success)
    else TermuxPrint("[RUNTIME ERR] " .. tostring(re), Theme.Danger) end
end

ExecuteTermux = function(raw)
    local tr = tostring(raw or ""):match("^%s*(.-)%s*$")
    if tr == "" then return end
    if tr == "!!" then if #CommandHistory > 0 then tr = CommandHistory[#CommandHistory] else return end end
    table.insert(CommandHistory, tr); if #CommandHistory > MAX_HISTORY then table.remove(CommandHistory, 1) end
    TermuxPrint("~/termux-game $ " .. tr, Theme.TextPrimary)
    local parts = {}; for tok in tr:gmatch("%S+") do table.insert(parts, tok) end
    local cmd, a1, a2, a3 = string.lower(parts[1] or ""), parts[2], parts[3], parts[4]
    if cmd == "npm" and a1 then
        if a2 and string.lower(a2) == "start" then
            local it = FindVFSItemByName(a1)
            if not it then TermuxPrint("npm ERR! 404 Not Found: " .. a1, Theme.Danger); return end
            SelectFileById(it.id); RunLuaSafely(it.content, it.name)
        else
            local fp = NormalizeFilePath(a1):match("[^/]+$") or "main.lua"
            if not fp:find("%.") then fp = fp .. ".lua" end
            local it = FindVFSItemByName(fp) or AddVFSItem(fp, "file", "-- Installed " .. fp .. "\nprint(\"" .. fp .. " started!\")\n", "")
            VFS.Installed[string.lower(it.name)] = true; SaveFileToDisk(it); SelectFileById(it.id)
            TermuxPrint("added 1 package (" .. it.name .. ") in 0.42s", Theme.Success)
        end
    elseif cmd == "cat" and a1 then
        local it = FindVFSItemByName(a1)
        if not it then TermuxPrint("cat: " .. a1 .. ": No such file", Theme.Danger); return end
        SelectFileById(it.id)
        TermuxPrint("--- " .. it.name .. " (loaded into code-the-vscode) ---", Theme.AccentBright)
        for line in (it.content .. "\n"):gmatch("([^\n]*)\n") do TermuxPrint(line, Theme.TextCode) end
    elseif cmd == "clear" or cmd == "cls" then
        for _, c in ipairs(TermScroll:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
    elseif cmd == "ls" then
        local l = {}; for _, it in ipairs(VFS.Items) do table.insert(l, it.kind == "folder" and it.name .. "/" or it.name) end
        TermuxPrint(table.concat(l, "  "), Theme.TextPrimary)
    elseif cmd == "touch" and a1 then local it = AddVFSItem(a1, "file", "-- " .. a1 .. "\n", ""); RefreshFinder(); RefreshExplorer(); TermuxPrint("created " .. it.name, Theme.Success)
    elseif cmd == "mkdir" and a1 then local it = AddVFSItem(a1, "folder", "", ""); RefreshFinder(); RefreshExplorer(); TermuxPrint("mkdir " .. it.name, Theme.Success)
    elseif cmd == "rm" and a1 then local it = FindVFSItemByName(a1); if it then for i, v in ipairs(VFS.Items) do if v.id == it.id then table.remove(VFS.Items, i); break end end; RefreshFinder(); RefreshExplorer(); TermuxPrint("removed " .. it.name, Theme.Warning) end
    elseif cmd == "help" then TermuxPrint("npm C://main.lua | cat main.lua | npm main.lua start | ls | touch | mkdir | rm | neofetch | fps | ping | calc | clear | exit", Theme.Success)
    elseif cmd == "neofetch" then TermuxPrint("Termux:game v7.0 | FPS: " .. LatestFPS .. " | Ping: " .. LatestPing .. " ms | Mem: " .. LatestMemMB .. " MB", Theme.AccentBright)
    elseif cmd == "fps" then TermuxPrint("FPS: " .. LatestFPS, Theme.Success)
    elseif cmd == "ping" then TermuxPrint("Ping: " .. LatestPing .. " ms", Theme.Success)
    elseif cmd == "calc" and tonumber(a1) and a2 and tonumber(a3) then
        local a, b = tonumber(a1), tonumber(a3)
        local r = (a2=="+" and a+b) or (a2=="-" and a-b) or (a2=="*" and a*b) or (a2=="/" and b~=0 and a/b) or "ERR"
        TermuxPrint("= " .. tostring(r), Theme.Success)
    elseif cmd == "exit" then CleanupAll()
    else TermuxPrint("bash: " .. cmd .. ": command not found (type 'help')", Theme.Danger) end
end

local TermInput = Create("TextBox", {
    Position = UDim2.new(0, 0, 1, -72), Size = UDim2.new(1, 0, 0, 32),
    BackgroundColor3 = Theme.BgInput, Font = Enum.Font.Code,
    PlaceholderText = "~/termux-game $ _", PlaceholderColor3 = Theme.TextMuted,
    Text = "", TextColor3 = Theme.TextPrimary, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = TermuxPage,
})
Corner(TermInput, 7); Stroke(TermInput, Theme.Border, 1, 0.3); Pad(TermInput, 0, 0, 10, 10)
TrackConnection(TermInput.FocusLost:Connect(function(enter) if enter and TermInput.Text ~= "" then ExecuteTermux(TermInput.Text); TermInput.Text = "" end end))

local TQuick = Create("Frame", { Position = UDim2.new(0, 0, 1, -32), Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Parent = TermuxPage })
Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), Parent = TQuick })
for _, q in ipairs({ { "npm install", "npm C://main.lua" }, { "cat main", "cat main.lua" }, { "npm start", "npm main.lua start" }, { "clear", "clear" } }) do
    local b = Create("TextButton", { Size = UDim2.new(0, 96, 1, 0), BackgroundColor3 = Theme.BgCard, Font = Enum.Font.Code, Text = q[1], TextColor3 = Theme.TextPrimary, TextSize = 11, AutoButtonColor = false, Parent = TQuick })
    Corner(b, 6); Stroke(b, Theme.Border, 1, 0.3)
    TrackConnection(b.MouseButton1Click:Connect(function() ExecuteTermux(q[2]) end))
end
TermuxPrint("~/termux-game $ npm C://main.lua", Theme.TextPrimary)
TermuxPrint("added 1 package (main.lua) in 0.42s", Theme.Success)
TermuxPrint("Type 'help' or tap quick buttons below.", Theme.TextMuted)

--// ============================================================
--// TAB 6: code-the-vscode (Left FILES 200x300 + Right RichText Editor!)
--// ============================================================
local SplitArea = Create("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Parent = VSCodePage })

local ExplorerPane = Create("Frame", { Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(0, 200, 1, 0), BackgroundColor3 = Theme.BgInput, BorderSizePixel = 0, ClipsDescendants = true, Parent = SplitArea })
Corner(ExplorerPane, 9); Stroke(ExplorerPane, Theme.Border, 1, 0.3)
local ExHdr = Create("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Theme.BgCard, BorderSizePixel = 0, Parent = ExplorerPane })
Create("TextLabel", { Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -96, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "FILES (200×300)", TextColor3 = Theme.TextPrimary, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, Parent = ExHdr })
local ExNewF = Create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0), Size = UDim2.new(0, 38, 0, 20), BackgroundColor3 = Theme.BgInput, Font = Enum.Font.Code, Text = "+File", TextColor3 = Theme.TextPrimary, TextSize = 9, Parent = ExHdr }); Corner(ExNewF, 4); Stroke(ExNewF, Theme.Border, 1, 0.35)
local ExNewD = Create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.new(0, 36, 0, 20), BackgroundColor3 = Theme.BgInput, Font = Enum.Font.Code, Text = "+Dir", TextColor3 = Theme.TextPrimary, TextSize = 9, Parent = ExHdr }); Corner(ExNewD, 4); Stroke(ExNewD, Theme.Border, 1, 0.35)

local ExScroll = Create("ScrollingFrame", { Position = UDim2.new(0, 6, 0, 40), Size = UDim2.new(1, -12, 1, -46), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = Theme.Accent, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = ExplorerPane })
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = ExScroll })

local EditorPane = Create("Frame", { Position = UDim2.new(0, 210, 0, 0), Size = UDim2.new(1, -210, 1, 0), BackgroundColor3 = Theme.BgInput, BorderSizePixel = 0, ClipsDescendants = true, Parent = SplitArea })
Corner(EditorPane, 9); local EdStroke = Stroke(EditorPane, Theme.Border, 1, 0.3)

local EdBar = Create("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Theme.BgCard, BorderSizePixel = 0, Parent = EditorPane })
local FileNameBox = Create("TextBox", { Position = UDim2.new(0, 10, 0.5, -11), Size = UDim2.new(1, -166, 0, 22), BackgroundColor3 = Theme.BgInput, Font = Enum.Font.Code, Text = "main.lua", TextColor3 = Theme.TextPrimary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = EdBar })
Corner(FileNameBox, 5); Stroke(FileNameBox, Theme.Border, 1, 0.3); Pad(FileNameBox, 0, 0, 8, 8)
local AutoBadge = Create("TextLabel", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -78, 0.5, 0), Size = UDim2.new(0, 68, 0, 20), BackgroundColor3 = Theme.SuccessBg, Font = Enum.Font.Code, Text = "AUTO:ON", TextColor3 = Theme.Success, TextSize = 9, Parent = EdBar }); Corner(AutoBadge, 999); Stroke(AutoBadge, Theme.Success, 1, 0.5)
local EdRunBtn = Create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -40, 0.5, 0), Size = UDim2.new(0, 30, 0, 22), BackgroundColor3 = Theme.AccentDark, Font = Enum.Font.GothamBold, Text = "▶", TextColor3 = Theme.TextPrimary, TextSize = 11, Parent = EdBar }); Corner(EdRunBtn, 5)
local EdDotBtn = Create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0, 24, 0, 22), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "⋯", TextColor3 = Theme.TextPrimary, TextSize = 16, Parent = EdBar })

-- RichText Syntax Highlighted Code Editor!
local CodeScroll = Create("ScrollingFrame", { Position = UDim2.new(0, 10, 0, 44), Size = UDim2.new(1, -20, 1, -108), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = EditorPane })
local HighlightLbl = Create("TextLabel", {
    Size = UDim2.new(1, -4, 0, 220), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1, Font = Enum.Font.Code, RichText = true,
    Text = "", TextColor3 = Theme.TextPrimary, TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = false, ZIndex = 1, Parent = CodeScroll,
})
local CodeBox = Create("TextBox", {
    Size = UDim2.new(1, -4, 0, 220), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1, Font = Enum.Font.Code, MultiLine = true, ClearTextOnFocus = false,
    Text = "", TextTransparency = 1, TextColor3 = Theme.TextPrimary, TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = false, ZIndex = 2, Parent = CodeScroll,
})

local SuggestBar = Create("ScrollingFrame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -30), Size = UDim2.new(1, -20, 0, 24), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, Parent = EditorPane })
Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), Parent = SuggestBar })

local SensorBar = Create("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = Theme.SuccessBg, BorderSizePixel = 0, Parent = EditorPane })
local SensorDot = Create("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.new(0, 8, 0, 8), BackgroundColor3 = Theme.Success, BorderSizePixel = 0, Parent = SensorBar }); Corner(SensorDot, 99)
local SensorLbl = Create("TextLabel", { Position = UDim2.new(0, 24, 0, 0), Size = UDim2.new(1, -30, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "SYNTAX OK", TextColor3 = Theme.Success, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, Parent = SensorBar })

local EdMenu = Create("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 40), Size = UDim2.new(0, 174, 0, 148), BackgroundColor3 = Theme.BgHeader, Visible = false, ZIndex = 90, Parent = EditorPane })
Corner(EdMenu, 8); Stroke(EdMenu, Theme.Accent, 1.2, 0.15); Pad(EdMenu, 6, 6, 6, 6)
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = EdMenu })

local function ApplySplit(r)
    State.SplitRatio = (r == "2:3") and "2:3" or "3:2"
    RatioBtn.Text = State.SplitRatio
    local h = (SplitArea.AbsoluteSize.Y > 0) and SplitArea.AbsoluteSize.Y or 370
    local w = (SplitArea.AbsoluteSize.X > 0) and SplitArea.AbsoluteSize.X or 670
    local leftW = (State.SplitRatio == "3:2") and Clamp(math.floor(h * (200/300)), 165, 200) or Clamp(math.floor(w * 0.40), 200, 290)
    ExplorerPane.Size = UDim2.new(0, leftW, 1, 0)
    EditorPane.Position = UDim2.new(0, leftW + 10, 0, 0)
    EditorPane.Size = UDim2.new(1, -(leftW + 10), 1, 0)
end
TrackConnection(SplitArea:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if not Destroyed then ApplySplit(State.SplitRatio) end end))

local function SaveCurrent(silent)
    local it = FindVFSItemById(VFS.ActiveFileId)
    if not it or it.kind ~= "file" then return end
    local nn = FileNameBox.Text:match("^%s*(.-)%s*$")
    if nn ~= "" then if not nn:find("%.") then nn = nn .. ".lua"; FileNameBox.Text = nn end; it.name = nn end
    it.content = CodeBox.Text
    local wrote = SaveFileToDisk(it)
    AutoBadge.Text = wrote and "SAVED✓" or "MEM✓"
    task.delay(1, function() if not Destroyed then AutoBadge.Text = State.AutoSave and "AUTO:ON" or "AUTO:OFF" end end)
    RefreshExplorer(); RefreshFinder()
    if not silent then Notify("Saved", it.name, 2, "success") end
end

local function AddEdMenu(order, txt, cb, col)
    local b = Create("TextButton", { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 23), BackgroundColor3 = Theme.BgCard, Font = Enum.Font.GothamMedium, Text = "  " .. txt, TextColor3 = col or Theme.TextPrimary, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 91, Parent = EdMenu })
    Corner(b, 5)
    TrackConnection(b.MouseButton1Click:Connect(function() EdMenu.Visible = false; cb() end))
    return b
end
local AutoMenuBtn
AutoMenuBtn = AddEdMenu(1, "✓ Auto-Save: ON", function() State.AutoSave = not State.AutoSave; AutoMenuBtn.Text = State.AutoSave and "  ✓ Auto-Save: ON" or "  ○ Auto-Save: OFF"; AutoBadge.Text = State.AutoSave and "AUTO:ON" or "AUTO:OFF" end, Theme.Success)
AddEdMenu(2, "Save Now (บันทึกเลย)", function() SaveCurrent(false) end)
AddEdMenu(3, "Run File (start)", function() SaveCurrent(true); RunLuaSafely(CodeBox.Text, FileNameBox.Text) end, Theme.Success)
AddEdMenu(4, "Switch Split (3:2 / 2:3)", function() ApplySplit(State.SplitRatio == "3:2" and "2:3" or "3:2") end)
AddEdMenu(5, "Clear Editor", function() CodeBox.Text = ""; RefreshEditorUI() end, Theme.Danger)

RefreshEditorUI = function()
    local src = CodeBox.Text
    HighlightLbl.Text = HighlightLuau(src)
    local it = FindVFSItemById(VFS.ActiveFileId)
    local ok, msg = CheckSyntax(src, (it and it.name) or "main.lua")
    if ok then
        SensorBar.BackgroundColor3 = Theme.SuccessBg; SensorDot.BackgroundColor3 = Theme.Success; SensorLbl.TextColor3 = Theme.Success; EdStroke.Color = Theme.Success
    else
        SensorBar.BackgroundColor3 = Theme.DangerBg; SensorDot.BackgroundColor3 = Theme.Danger; SensorLbl.TextColor3 = Theme.Danger; EdStroke.Color = Theme.Danger
    end
    SensorLbl.Text = msg
    for _, c in ipairs(SuggestBar:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
    local cp = CodeBox.CursorPosition
    local probe = (cp and cp > 1 and cp <= #src + 1) and src:sub(1, cp - 1) or src
    local tok = probe:match("([%a_][%w_%.]*)$") or ""
    for i, w in ipairs(BuildAutocompleteMatches(tok, src)) do
        local ch = Create("TextButton", { LayoutOrder = i, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.BgCard, Font = Enum.Font.Code, Text = "  " .. w .. "  ", TextColor3 = Theme.TextCode, TextSize = 10, AutoButtonColor = false, Parent = SuggestBar })
        Corner(ch, 5); Stroke(ch, Theme.Border, 1, 0.35)
        TrackConnection(ch.MouseButton1Click:Connect(function()
            local t = CodeBox.Text; local cpos = CodeBox.CursorPosition
            if cpos and cpos > 1 and cpos <= #t + 1 then
                local before = t:sub(1, cpos - 1):gsub("[%a_][%w_%.]*$", w)
                CodeBox.Text = before .. t:sub(cpos); CodeBox.CursorPosition = #before + 1
            else CodeBox.Text = t:gsub("[%a_][%w_%.]*$", w) end
        end))
    end
end

SelectFileById = function(id)
    local it = FindVFSItemById(id); if not it then return end
    VFS.ActiveFileId = it.id
    if it.kind == "file" then FileNameBox.Text = it.name; CodeBox.Text = it.content or ""; RefreshEditorUI() end
    RefreshExplorer()
end

RefreshExplorer = function()
    for _, c in ipairs(ExScroll:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
    table.sort(VFS.Items, function(a, b) return (a.order or 0) < (b.order or 0) end)
    for idx, it in ipairs(VFS.Items) do
        local sel = (it.id == VFS.ActiveFileId)
        local r = Create("Frame", { LayoutOrder = idx, Size = UDim2.new(1, -2, 0, 26), BackgroundColor3 = sel and Theme.BgCardActive or Theme.BgCard, BackgroundTransparency = sel and 0 or 0.35, BorderSizePixel = 0, Parent = ExScroll })
        Corner(r, 5); Stroke(r, sel and Theme.AccentBright or Theme.BorderSubtle, 1, sel and 0.2 or 0.6)
        local nm = (it.folder and it.folder ~= "" and (it.folder .. "/" .. it.name)) or it.name
        if VFS.Installed[string.lower(it.name)] and it.kind == "file" then nm = nm .. " [npm]" end
        local b = Create("TextButton", { Position = UDim2.new(0, 6, 0, 0), Size = UDim2.new(1, -28, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = (it.kind == "folder" and "▸ 📁 " or "📄 ") .. nm, TextColor3 = Theme.TextPrimary, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
        local mv = Create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.new(0, 18, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "↕", TextColor3 = Theme.TextMuted, TextSize = 11, Parent = r })
        TrackConnection(b.MouseButton1Click:Connect(function() SelectFileById(it.id) end))
        TrackConnection(mv.MouseButton1Click:Connect(function() if idx > 1 then local p = VFS.Items[idx - 1]; p.order, it.order = it.order, p.order; RefreshExplorer() end end))
    end
end

TrackConnection(CodeBox:GetPropertyChangedSignal("Text"):Connect(function()
    RefreshEditorUI()
    if State.AutoSave then SaveCurrent(true) end
end))
TrackConnection(EdRunBtn.MouseButton1Click:Connect(function() SaveCurrent(true); RunLuaSafely(CodeBox.Text, FileNameBox.Text) end))
TrackConnection(EdDotBtn.MouseButton1Click:Connect(function() EdMenu.Visible = not EdMenu.Visible end))
TrackConnection(ExNewF.MouseButton1Click:Connect(function() local it = AddVFSItem("script_" .. VFS.NextId .. ".lua", "file", "-- New Lua file\nprint(\"Hello!\")\n", ""); SelectFileById(it.id); RefreshFinder() end))
TrackConnection(ExNewD.MouseButton1Click:Connect(function() AddVFSItem("folder_" .. VFS.NextId, "folder", "", ""); RefreshExplorer(); RefreshFinder() end))

--// ============================================================
--// TAB 7: SETTINGS (Exact Mockup!)
--// ============================================================
SectionTitle(SettingsPage, "INTERFACE & WATERMARK")
MakeInlineSlider(SettingsPage, UDim2.new(0, 0, 0, 34), UDim2.new(1, 0, 0, 38), "UI Scale", 0.7, 1.2, State.UIScale, 2, "x", function(v) State.UIScale = v; UpdateResponsiveScale() end)
MakeInlineSlider(SettingsPage, UDim2.new(0, 0, 0, 78), UDim2.new(1, 0, 0, 38), "Window Transparency", 0, 0.45, State.Transparency, 2, "", function(v) State.Transparency = v; MainWindow.BackgroundTransparency = v end)
MakeInlineToggle(SettingsPage, UDim2.new(0, 0, 0, 126), "Show Circular Watermark", State.WatermarkVisible, function(v) State.WatermarkVisible = v; WatermarkBtn.Visible = v end)
MakeInlineToggle(SettingsPage, UDim2.new(0.45, 0, 0, 126), "Show Watermark FPS Tag", State.WatermarkTagVisible, function(v) State.WatermarkTagVisible = v; WatermarkTag.Visible = v end)

local pHdr = SectionTitle(SettingsPage, "DARK-PURPLE PALETTE PRESETS")
pHdr.Position = UDim2.new(0, 0, 0, 166)
local PalRow = Create("Frame", { Position = UDim2.new(0, 0, 0, 196), Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Parent = SettingsPage })
Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), Parent = PalRow })
for _, nm in ipairs({ "Purple", "Violet", "Cyber", "Midnight", "Amethyst" }) do
    local b = Create("TextButton", { Size = UDim2.new(0, 86, 1, 0), BackgroundColor3 = Theme.BgCard, Font = Enum.Font.GothamMedium, Text = nm, TextColor3 = Theme.TextPrimary, TextSize = 11, AutoButtonColor = false, Parent = PalRow })
    Corner(b, 7); Stroke(b, Theme.Border, 1, 0.2)
    TrackConnection(b.MouseButton1Click:Connect(function() State.ActiveAccent = string.lower(nm); ApplyAccentPreset(nm); Notify("Theme", "เปลี่ยนสีเป็น " .. nm, 1.8, "success") end))
end

local cHdr = SectionTitle(SettingsPage, "CONFIG & CLEANUP")
cHdr.Position = UDim2.new(0, 0, 0, 246)
local CfgRow = Create("Frame", { Position = UDim2.new(0, 0, 0, 276), Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Parent = SettingsPage })
Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), Parent = CfgRow })
for _, info in ipairs({ { "Save JSON", SaveConfig }, { "Load JSON", LoadConfig }, { "Del JSON", DeleteConfig } }) do
    local b = Create("TextButton", { Size = UDim2.new(0, 96, 1, 0), BackgroundColor3 = Theme.BgCard, Font = Enum.Font.GothamMedium, Text = info[1], TextColor3 = Theme.TextPrimary, TextSize = 11, AutoButtonColor = false, Parent = CfgRow })
    Corner(b, 7); Stroke(b, Theme.Border, 1, 0.25)
    TrackConnection(b.MouseButton1Click:Connect(function() local ok, m = info[2](); Notify("Config", m, 2.2, ok and "success" or "warn") end))
end

local UnloadBtn = Create("TextButton", { Position = UDim2.new(0, 0, 0, 320), Size = UDim2.new(0, 232, 0, 34), BackgroundColor3 = Theme.DangerBg, Font = Enum.Font.GothamBold, Text = "Unload & Clean Up Termux:game", TextColor3 = Theme.Danger, TextSize = 12, AutoButtonColor = false, Parent = SettingsPage })
Corner(UnloadBtn, 8); Stroke(UnloadBtn, Theme.Danger, 1, 0.45)
TrackConnection(UnloadBtn.MouseButton1Click:Connect(function() CleanupAll() end))

--// Tab Switching
SelectTab = function(name)
    ActiveTab = name
    for k, pg in pairs(TabPages) do pg.Visible = (k == name) end
    for k, ui in pairs(TabButtons) do
        local on = (k == name)
        ui.btn.BackgroundTransparency = on and 0.12 or 1
        ui.btn.BackgroundColor3 = Theme.BgCardActive
        ui.bar.BackgroundTransparency = on and 0 or 1
        ui.bar.BackgroundColor3 = Theme.AccentBright
        ui.ico.TextColor3 = on and Theme.TextPrimary or Theme.TextMuted
        ui.lbl.TextColor3 = on and Theme.TextPrimary or Theme.TextMuted
    end
    FinderMenu.Visible = false
    EdMenu.Visible = false
    if name == "Finder" then RefreshFinder() end
    if name == "Design" then RefreshDesign() end
end

--// Drag & Controls
MakeDraggable(Header, MainWindow)
MakeDraggable(WatermarkBtn, WatermarkBtn, function() State.WindowOpen = not State.WindowOpen; MainWindow.Visible = State.WindowOpen end)
TrackConnection(RatioBtn.MouseButton1Click:Connect(function() ApplySplit(State.SplitRatio == "3:2" and "2:3" or "3:2") end))
TrackConnection(HamburgerBtn.MouseButton1Click:Connect(function() SelectTab(ActiveTab == "code-the-vscode" and "Home" or "code-the-vscode") end))
TrackConnection(MinBtn.MouseButton1Click:Connect(function() State.WindowOpen = false; MainWindow.Visible = false end))
TrackConnection(CloseBtn.MouseButton1Click:Connect(function() CleanupAll() end))

--// Telemetry Loop (0.5s)
local fc, lastT = 0, os.clock()
TrackConnection(RunService.Heartbeat:Connect(function()
    fc += 1
    local now = os.clock()
    if now - lastT >= 0.5 then
        LatestFPS = math.floor(fc / (now - lastT) + 0.5); fc = 0; lastT = now
        pcall(function() local dp = Stats.Network.ServerStatsItem["Data Ping"]; if dp then LatestPing = math.floor(dp:GetValue() + 0.5) end end)
        pcall(function() LatestMemMB = Round(Stats:GetTotalMemoryUsageMb(), 1) end)
        local s = math.floor(now - StartClock)
        ValPlayers.Text = tostring(#Players:GetPlayers())
        ValFPS.Text = tostring(LatestFPS) .. " FPS"
        ValPing.Text = tostring(LatestPing) .. " ms"
        ValMem.Text = tostring(LatestMemMB) .. " MB"
        ValUptime.Text = string.format("%02d:%02d", math.floor(s / 60), s % 60)
        WatermarkTagText.Text = CustomTagPrefix .. " | " .. tostring(LatestFPS) .. " FPS"
    end
end))

--// Cleanup
CleanupAll = function()
    if Destroyed then return end; Destroyed = true
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    table.clear(Connections)
    if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end
    local env = (type(getgenv) == "function" and getgenv()) or _G
    if env.__TERMUX_GAME_CLEANUP == CleanupAll then env.__TERMUX_GAME_CLEANUP = nil end
end
do local env = (type(getgenv) == "function" and getgenv()) or _G; env.__TERMUX_GAME_CLEANUP = CleanupAll end

--// Boot
ApplyPreview()
ApplySplit("3:2")
SelectFileById(VFS.ActiveFileId)
RefreshFinder()
RefreshDesign()
SelectTab("Home")
Notify("Termux:game v7.0", "โหลดหน้าตาแบบใหม่ตรงตามภาพตัวอย่างทั้ง 7 แท็บเรียบร้อย!", 3, "success")
