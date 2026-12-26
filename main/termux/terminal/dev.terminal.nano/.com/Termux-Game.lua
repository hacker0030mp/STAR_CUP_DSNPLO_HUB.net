--[[
    ====================================================================
    Termux:game v11.4 — Precision Balanced Enterprise Edition
    Size Tier: Fast Mobile-Optimized Standalone Suite (Clean & Instant Load)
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
    ClickSound = true,
    ClickSoundId = "rbxassetid://100809160609628",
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
local VFS = {
    Installed = {}, ActiveFileId = nil, NextId = 1, Items = {}, Collapsed = {},
    AssetsDiskRoot = "termux/assets",
    SongDiskRoot = "termux/assets/song",
    AutoSaveAssets = true,
    PipelineStep = 0,
    Icons = {
        MenuSheet = "rbxassetid://116366711197957", -- 4x2 icon pack (1024x576 scaled by Roblox: 256x288 per cell)
        DotsV     = "rbxassetid://113598810134055", -- Vertical 3 dots (⋮)
        DotsH     = "rbxassetid://87019797237800",  -- Horizontal 3 dots (⋯)
        CellW = 256,
        CellH = 288,
        -- Set MenuSheet coords (col, row) for each icon
        Coords = {
            Home            = { 1, 1 },
            Visual          = { 2, 1 },
            Finder          = { 3, 1 },
            Design          = { 4, 1 },
            Termux          = { 1, 2 },
            ["code-the-vscode"] = { 2, 2 },
            Settings        = { 3, 2 },
            Hamburger       = { 4, 2 },
        },
    },
}
local VFSFolderDisk = "TermuxGame_VFS"

local function SaveFileToDisk(item)
    if not item or item.kind ~= "file" then return false end
    if type(writefile) ~= "function" then return false end
    if type(isfolder) == "function" and type(makefolder) == "function" then
        pcall(function() if not isfolder(VFSFolderDisk) then makefolder(VFSFolderDisk) end end)
    end
    local safeName = tostring(item.name):gsub("[^%w%._%-]", "_")
    if safeName == "" then return false end
    if type(isfolder) == "function" and type(makefolder) == "function" then
        pcall(function() if not isfolder("termux") then makefolder("termux") end end)
        pcall(function() if not isfolder(VFS.AssetsDiskRoot) then makefolder(VFS.AssetsDiskRoot) end end)
        pcall(function() if not isfolder(VFS.SongDiskRoot) then makefolder(VFS.SongDiskRoot) end end)
    end
    local ok1 = pcall(function() writefile(VFSFolderDisk .. "/" .. safeName, tostring(item.content or "")) end)
    if VFS.AutoSaveAssets then
        pcall(function() writefile(VFS.AssetsDiskRoot .. "/" .. safeName, tostring(item.content or "")) end)
    end
    return ok1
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
        "local Players = game:GetService(\"Players\")\nlocal LocalPlayer = Players.LocalPlayer\n\nlocal character = LocalPlayer.Character or\n    LocalPlayer.CharacterAdded:Wait()\n\nprint(\"Termux:game v11.4 initialized\")\n\ntask.wait(1)\n",
        ""
    )
    -- Nested Nano-Studio.EZ/ starter project tree (Hold & Drag to reorder or nest!)
    AddVFSItem("Nano-Studio.EZ", "folder", "", "")
    AddVFSItem("frontend", "folder", "", "Nano-Studio.EZ")
    AddVFSItem("HTML", "folder", "", "Nano-Studio.EZ/frontend")
    AddVFSItem("CSS", "folder", "", "Nano-Studio.EZ/frontend")
    AddVFSItem("JavaScript", "folder", "", "Nano-Studio.EZ/frontend")
    AddVFSItem("Next.js", "folder", "", "Nano-Studio.EZ/frontend")
    AddVFSItem("backend", "folder", "", "Nano-Studio.EZ")
    AddVFSItem("Node.js", "folder", "", "Nano-Studio.EZ/backend")
    AddVFSItem("Python", "folder", "", "Nano-Studio.EZ/backend")
    AddVFSItem("PHP", "folder", "", "Nano-Studio.EZ/backend")
    AddVFSItem("Ruby", "folder", "", "Nano-Studio.EZ/backend")
    AddVFSItem("engines", "folder", "", "Nano-Studio.EZ")
    AddVFSItem("C", "folder", "", "Nano-Studio.EZ/engines")
    AddVFSItem("C++", "folder", "", "Nano-Studio.EZ/engines")
    AddVFSItem("Rust", "folder", "", "Nano-Studio.EZ/engines")
    AddVFSItem("CSharp", "folder", "", "Nano-Studio.EZ/engines")
    AddVFSItem("scripting", "folder", "", "Nano-Studio.EZ")
    AddVFSItem("Lua", "folder", "", "Nano-Studio.EZ/scripting")
    AddVFSItem("Luau", "folder", "", "Nano-Studio.EZ/scripting")
    AddVFSItem("projects", "folder", "", "Nano-Studio.EZ")
    AddVFSItem("JSON", "folder", "", "Nano-Studio.EZ/projects")
    AddVFSItem("script.json", "file", "{\n  \"project\": \"Nano-Studio.EZ\",\n  \"version\": \"11.0\",\n  \"engine\": \"Termux:game\"\n}\n", "Nano-Studio.EZ/projects/JSON")
    -- Collapse deeper starter branches by default so root view stays clean & scannable
    VFS.Collapsed["Nano-Studio.EZ/frontend"] = true
    VFS.Collapsed["Nano-Studio.EZ/backend"] = true
    VFS.Collapsed["Nano-Studio.EZ/engines"] = true
    VFS.Collapsed["Nano-Studio.EZ/scripting"] = true
    AddVFSItem("notes.txt", "file", "Termux:game v11.4 Notes\n  npm C://main.lua\n  cat main.lua\n  npm main.lua start\n", "")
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


--// ============================================================
--// PREDICTIVE TELEMETRY & STATISTICAL FORECASTING ENGINE
--// (Ring Buffers + SMA + EMA + OLS Linear Regression + R^2)
--// ============================================================
local TermuxForecast = {
    MaxSamples = 240, -- 2 minutes at 0.5s sample interval
    SampleInterval = 0.5,
    MemoryThresholdMB = 2048,
    FPS = {},
    Ping = {},
    Mem = {},
    FrameMs = {},
    Timestamps = {},
    LastReport = nil,
}

local function PushRing(arr, val, maxN)
    table.insert(arr, val)
    if #arr > maxN then
        table.remove(arr, 1)
    end
end

function TermuxForecast:Median(arr)
    local n = #arr
    if n == 0 then return 0 end
    local copy = table.create(n)
    for i = 1, n do copy[i] = arr[i] end
    table.sort(copy)
    local mid = math.floor(n / 2)
    if n % 2 == 1 then return copy[mid + 1] end
    return (copy[mid] + copy[mid + 1]) * 0.5
end

function TermuxForecast:Push(fps, ping, memMB, frameMs)
    local t = os.clock() - StartClock
    PushRing(self.FPS, tonumber(fps) or 0, self.MaxSamples)
    PushRing(self.Ping, tonumber(ping) or 0, self.MaxSamples)
    PushRing(self.Mem, tonumber(memMB) or 0, self.MaxSamples)
    PushRing(self.FrameMs, tonumber(frameMs) or 0, self.MaxSamples)
    PushRing(self.Timestamps, t, self.MaxSamples)
end

function TermuxForecast:Stats(arr)
    local n = #arr
    if n == 0 then
        return { n = 0, mean = 0, std = 0, min = 0, max = 0, p95 = 0, p99 = 0, ema = 0 }
    end
    local sum, minV, maxV = 0, arr[1], arr[1]
    local sorted = table.create(n)
    local alpha = 2 / (math.min(n, 20) + 1)
    local ema = arr[1]
    for i = 1, n do
        local v = arr[i]
        sum += v
        if v < minV then minV = v end
        if v > maxV then maxV = v end
        sorted[i] = v
        ema = alpha * v + (1 - alpha) * ema
    end
    local mean = sum / n
    local varSum = 0
    for i = 1, n do
        local d = arr[i] - mean
        varSum += d * d
    end
    local std = (n > 1) and math.sqrt(varSum / (n - 1)) or 0
    table.sort(sorted)
    local function pct(p)
        local idx = math.clamp(math.ceil(p * n), 1, n)
        return sorted[idx]
    end
    return {
        n = n,
        mean = mean,
        std = std,
        min = minV,
        max = maxV,
        p95 = pct(0.95),
        p99 = pct(0.99),
        ema = ema,
    }
end

-- Ordinary Least Squares linear regression y = slope*x + intercept, returns slope, intercept, r2
function TermuxForecast:OLS(xs, ys)
    local n = math.min(#xs, #ys)
    if n < 3 then
        local lastY = (n > 0) and ys[n] or 0
        return 0, lastY, 0
    end
    local sx, sy, sxx, sxy = 0, 0, 0, 0
    local x0 = xs[1]
    for i = 1, n do
        local x = xs[i] - x0
        local y = ys[i]
        sx += x; sy += y; sxx += x * x; sxy += x * y
    end
    local denom = (n * sxx - sx * sx)
    if math.abs(denom) < 1e-9 then
        return 0, sy / n, 0
    end
    local slope = (n * sxy - sx * sy) / denom
    local intercept = (sy - slope * sx) / n
    local meanY = sy / n
    local ssTot, ssRes = 0, 0
    for i = 1, n do
        local x = xs[i] - x0
        local pred = slope * x + intercept
        ssRes += (ys[i] - pred) ^ 2
        ssTot += (ys[i] - meanY) ^ 2
    end
    local r2 = (ssTot > 1e-9) and math.clamp(1 - ssRes / ssTot, 0, 1) or 0
    return slope, intercept, r2
end

function TermuxForecast:Compute()
    local xs = self.Timestamps
    local n = #xs
    local fpsS = self:Stats(self.FPS)
    local pingS = self:Stats(self.Ping)
    local memS = self:Stats(self.Mem)
    local ftS = self:Stats(self.FrameMs)

    local tSpan = (n >= 2) and (xs[n] - xs[1]) or 0
    local fpsSlope, fpsInt, fpsR2 = self:OLS(xs, self.FPS)
    local pingSlope, pingInt, pingR2 = self:OLS(xs, self.Ping)
    local memSlope, memInt, memR2 = self:OLS(xs, self.Mem)

    local fps1m = math.clamp(fpsInt + fpsSlope * (tSpan + 60), 1, 240)
    local fps5m = math.clamp(fpsInt + fpsSlope * (tSpan + 300), 1, 240)
    local ping1m = math.max(0, pingInt + pingSlope * (tSpan + 60))
    local ping5m = math.max(0, pingInt + pingSlope * (tSpan + 300))
    local mem1m = math.max(0, memInt + memSlope * (tSpan + 60))
    local mem5m = math.max(0, memInt + memSlope * (tSpan + 300))
    local memRatePerMin = memSlope * 60

    local etaMin = nil
    if memRatePerMin > 0.25 and memS.ema < self.MemoryThresholdMB then
        etaMin = (self.MemoryThresholdMB - memS.ema) / memRatePerMin
    end

    -- Weighted stability score (0..100)
    local fpsCv = (fpsS.mean > 0) and (fpsS.std / fpsS.mean) or 0
    local pingPenalty = math.clamp((pingS.ema - 40) * 0.22, 0, 32)
    local fpsPenalty = math.clamp((60 - fpsS.ema) * 0.85, 0, 38)
    local jitterPenalty = math.clamp(fpsCv * 60 + (pingS.std / 12), 0, 22)
    local memPenalty = math.clamp((memRatePerMin > 5) and (memRatePerMin * 0.4) or 0, 0, 12)
    local stability = math.clamp(math.floor(100 - pingPenalty - fpsPenalty - jitterPenalty - memPenalty + 0.5), 0, 100)

    local risk = "LOW"
    if stability < 45 or fps1m < 24 or ping1m > 280 then
        risk = "CRITICAL"
    elseif stability < 65 or fps1m < 38 or ping1m > 180 then
        risk = "HIGH"
    elseif stability < 82 or fps1m < 50 or ping1m > 110 then
        risk = "MODERATE"
    end

    local grade = "A+"
    if stability < 45 then grade = "F"
    elseif stability < 58 then grade = "D"
    elseif stability < 70 then grade = "C"
    elseif stability < 80 then grade = "B"
    elseif stability < 90 then grade = "A"
    end

    local confidence = math.clamp(math.floor(((math.min(n, 40) / 40) * 0.65 + ((fpsR2 + pingR2 + memR2) / 3) * 0.35) * 100 + 0.5), 5, 99)

    local report = {
        samples = n,
        confidence = confidence,
        stability = stability,
        grade = grade,
        risk = risk,
        fps = fpsS,
        ping = pingS,
        mem = memS,
        frameMs = ftS,
        fpsSlopePerMin = Round(fpsSlope * 60, 2),
        pingSlopePerMin = Round(pingSlope * 60, 2),
        memRatePerMin = Round(memRatePerMin, 2),
        fps1m = math.floor(fps1m + 0.5),
        fps5m = math.floor(fps5m + 0.5),
        ping1m = math.floor(ping1m + 0.5),
        ping5m = math.floor(ping5m + 0.5),
        mem1m = Round(mem1m, 1),
        mem5m = Round(mem5m, 1),
        etaToThresholdMin = etaMin and Round(etaMin, 1) or nil,
        r2 = {
            fps = Round(fpsR2, 3),
            ping = Round(pingR2, 3),
            mem = Round(memR2, 3),
        },
    }
    self.LastReport = report
    return report
end

function TermuxForecast:FormatSummary(r)
    r = r or self:Compute()
    local etaStr = r.etaToThresholdMin and (tostring(r.etaToThresholdMin) .. "m") or "Stable"
    return string.format("Grade %s (%d/100) | Risk: %s | 1m Pred: %d FPS / %dms / %.0f MB | Conf: %d%% | Mem ETA: %s",
        r.grade, r.stability, r.risk, r.fps1m, r.ping1m, r.mem1m, r.confidence, etaStr)
end


--// ============================================================
--// COMPREHENSIVE LUAU & ROBLOX API REFERENCE DATABASE
--// (Real Services, Datatypes, UI Classes, Enums & Deprecations)
--// ============================================================
local LuauAPIReference = {
    { key = "Instance.new", cat = "Instance", kind = "function", sig = "Instance.new(className: string, parent: Instance?)", ret = "Instance", dep = false, repl = "", doc = "Constructs a new Roblox Instance of the specified class name." },
    { key = "Instance.fromExisting", cat = "Instance", kind = "function", sig = "Instance.fromExisting(existing: Instance)", ret = "Instance", dep = false, repl = "", doc = "Creates a shallow copy of an existing Instance." },
    { key = "Instance.Clone", cat = "Instance", kind = "method", sig = "instance:Clone()", ret = "Instance", dep = false, repl = "", doc = "Creates a deep copy of the Instance and its archivable descendants." },
    { key = "Instance.Destroy", cat = "Instance", kind = "method", sig = "instance:Destroy()", ret = "()", dep = false, repl = "", doc = "Locks Parent to nil, disconnects events, and clears descendants." },
    { key = "Instance.FindFirstChild", cat = "Instance", kind = "method", sig = "instance:FindFirstChild(name: string, recursive: boolean?)", ret = "Instance?", dep = false, repl = "", doc = "Returns the first child matching the given name, or nil." },
    { key = "Instance.FindFirstChildOfClass", cat = "Instance", kind = "method", sig = "instance:FindFirstChildOfClass(className: string)", ret = "Instance?", dep = false, repl = "", doc = "Returns the first child whose ClassName matches exactly." },
    { key = "Instance.FindFirstChildWhichIsA", cat = "Instance", kind = "method", sig = "instance:FindFirstChildWhichIsA(className: string, recursive: boolean?)", ret = "Instance?", dep = false, repl = "", doc = "Returns the first child or descendant passing IsA(className)." },
    { key = "Instance.FindFirstAncestor", cat = "Instance", kind = "method", sig = "instance:FindFirstAncestor(name: string)", ret = "Instance?", dep = false, repl = "", doc = "Walks up Parent links to find an ancestor with the given name." },
    { key = "Instance.FindFirstAncestorOfClass", cat = "Instance", kind = "method", sig = "instance:FindFirstAncestorOfClass(className: string)", ret = "Instance?", dep = false, repl = "", doc = "Walks up Parent links to find an ancestor with exact ClassName." },
    { key = "Instance.FindFirstAncestorWhichIsA", cat = "Instance", kind = "method", sig = "instance:FindFirstAncestorWhichIsA(className: string)", ret = "Instance?", dep = false, repl = "", doc = "Walks up Parent links to find an ancestor matching IsA." },
    { key = "Instance.WaitForChild", cat = "Instance", kind = "method", sig = "instance:WaitForChild(name: string, timeout: number?)", ret = "Instance?", dep = false, repl = "", doc = "Yields until a child with the given name exists or timeout expires." },
    { key = "Instance.GetChildren", cat = "Instance", kind = "method", sig = "instance:GetChildren()", ret = "{Instance}", dep = false, repl = "", doc = "Returns an array of direct children of the Instance." },
    { key = "Instance.GetDescendants", cat = "Instance", kind = "method", sig = "instance:GetDescendants()", ret = "{Instance}", dep = false, repl = "", doc = "Returns an array of all descendants recursively." },
    { key = "Instance.GetAttribute", cat = "Instance", kind = "method", sig = "instance:GetAttribute(attribute: string)", ret = "any", dep = false, repl = "", doc = "Reads the value stored on the named custom attribute." },
    { key = "Instance.SetAttribute", cat = "Instance", kind = "method", sig = "instance:SetAttribute(attribute: string, value: any)", ret = "()", dep = false, repl = "", doc = "Sets or deletes (when nil) a custom attribute on the Instance." },
    { key = "Instance.GetAttributes", cat = "Instance", kind = "method", sig = "instance:GetAttributes()", ret = "{[string]: any}", dep = false, repl = "", doc = "Returns a dictionary of all attributes on the Instance." },
    { key = "Instance.GetAttributeChangedSignal", cat = "Instance", kind = "method", sig = "instance:GetAttributeChangedSignal(attribute: string)", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires whenever the specified attribute changes value." },
    { key = "Instance.GetPropertyChangedSignal", cat = "Instance", kind = "method", sig = "instance:GetPropertyChangedSignal(property: string)", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires whenever the specified property changes value." },
    { key = "Instance.GetFullName", cat = "Instance", kind = "method", sig = "instance:GetFullName()", ret = "string", dep = false, repl = "", doc = "Returns a dot-separated hierarchy path from DataModel." },
    { key = "Instance.GetTags", cat = "Instance", kind = "method", sig = "instance:GetTags()", ret = "{string}", dep = false, repl = "", doc = "Returns all CollectionService tags applied to the Instance." },
    { key = "Instance.AddTag", cat = "Instance", kind = "method", sig = "instance:AddTag(tag: string)", ret = "()", dep = false, repl = "", doc = "Applies a CollectionService tag directly to the Instance." },
    { key = "Instance.RemoveTag", cat = "Instance", kind = "method", sig = "instance:RemoveTag(tag: string)", ret = "()", dep = false, repl = "", doc = "Removes a CollectionService tag from the Instance." },
    { key = "Instance.HasTag", cat = "Instance", kind = "method", sig = "instance:HasTag(tag: string)", ret = "boolean", dep = false, repl = "", doc = "Returns true if the Instance currently has the given tag." },
    { key = "Instance.IsA", cat = "Instance", kind = "method", sig = "instance:IsA(className: string)", ret = "boolean", dep = false, repl = "", doc = "Checks whether the Instance inherits from the given class." },
    { key = "Instance.IsAncestorOf", cat = "Instance", kind = "method", sig = "instance:IsAncestorOf(descendant: Instance)", ret = "boolean", dep = false, repl = "", doc = "Returns true if this Instance is an ancestor of descendant." },
    { key = "Instance.IsDescendantOf", cat = "Instance", kind = "method", sig = "instance:IsDescendantOf(ancestor: Instance)", ret = "boolean", dep = false, repl = "", doc = "Returns true if this Instance is a descendant of ancestor." },
    { key = "Instance.ClearAllChildren", cat = "Instance", kind = "method", sig = "instance:ClearAllChildren()", ret = "()", dep = false, repl = "", doc = "Destroys every direct child of the Instance." },
    { key = "Instance.Remove", cat = "Instance", kind = "method", sig = "instance:Remove()", ret = "()", dep = true, repl = "instance:Destroy()", doc = "Legacy method that sets Parent to nil without disconnecting events." },
    { key = "TweenService.Create", cat = "TweenService", kind = "method", sig = "TweenService:Create(instance: Instance, info: TweenInfo, goal: {[string]: any})", ret = "Tween", dep = false, repl = "", doc = "Creates a Tween that interpolates properties toward goal." },
    { key = "TweenService.GetValue", cat = "TweenService", kind = "method", sig = "TweenService:GetValue(alpha: number, style: EasingStyle, direction: EasingDirection)", ret = "number", dep = false, repl = "", doc = "Computes an eased alpha value between 0 and 1." },
    { key = "TweenService.SmoothDamp", cat = "TweenService", kind = "method", sig = "TweenService:SmoothDamp(current: any, target: any, velocity: any, smoothTime: number, maxSpeed: number?, dt: number?)", ret = "any", dep = false, repl = "", doc = "Smoothly damps a value toward a target using critically damped spring." },
    { key = "TweenInfo.new", cat = "TweenInfo", kind = "constructor", sig = "TweenInfo.new(time: number?, style: EasingStyle?, direction: EasingDirection?, repeatCount: number?, reverses: boolean?, delayTime: number?)", ret = "TweenInfo", dep = false, repl = "", doc = "Constructs an immutable TweenInfo configuration object." },
    { key = "RunService.Heartbeat", cat = "RunService", kind = "event", sig = "RunService.Heartbeat:Connect(fn: (deltaTime: number) -> ())", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires every frame after physics simulation completes." },
    { key = "RunService.RenderStepped", cat = "RunService", kind = "event", sig = "RunService.RenderStepped:Connect(fn: (deltaTime: number) -> ())", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires every frame on the client prior to rendering." },
    { key = "RunService.PreRender", cat = "RunService", kind = "event", sig = "RunService.PreRender:Connect(fn: (deltaTimeRender: number) -> ())", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires every frame prior to rendering (modern replacement for RenderStepped)." },
    { key = "RunService.PreAnimation", cat = "RunService", kind = "event", sig = "RunService.PreAnimation:Connect(fn: (deltaTimeSim: number) -> ())", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires every frame before animation evaluation." },
    { key = "RunService.PreSimulation", cat = "RunService", kind = "event", sig = "RunService.PreSimulation:Connect(fn: (deltaTimeSim: number) -> ())", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires every frame before physics simulation." },
    { key = "RunService.PostSimulation", cat = "RunService", kind = "event", sig = "RunService.PostSimulation:Connect(fn: (deltaTimeSim: number) -> ())", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires every frame after physics simulation." },
    { key = "RunService.Stepped", cat = "RunService", kind = "event", sig = "RunService.Stepped:Connect(fn: (time: number, deltaTime: number) -> ())", ret = "RBXScriptSignal", dep = true, repl = "RunService.PreSimulation", doc = "Legacy frame step event fired before physics." },
    { key = "RunService.BindToRenderStep", cat = "RunService", kind = "method", sig = "RunService:BindToRenderStep(name: string, priority: number, fn: (dt: number) -> ())", ret = "()", dep = false, repl = "", doc = "Binds a callback to run at a deterministic render priority." },
    { key = "RunService.UnbindFromRenderStep", cat = "RunService", kind = "method", sig = "RunService:UnbindFromRenderStep(name: string)", ret = "()", dep = false, repl = "", doc = "Removes a callback bound with BindToRenderStep." },
    { key = "RunService.IsClient", cat = "RunService", kind = "method", sig = "RunService:IsClient()", ret = "boolean", dep = false, repl = "", doc = "Returns true when executed in a client context." },
    { key = "RunService.IsServer", cat = "RunService", kind = "method", sig = "RunService:IsServer()", ret = "boolean", dep = false, repl = "", doc = "Returns true when executed in a server context." },
    { key = "RunService.IsStudio", cat = "RunService", kind = "method", sig = "RunService:IsStudio()", ret = "boolean", dep = false, repl = "", doc = "Returns true when running inside Roblox Studio." },
    { key = "RunService.IsRunning", cat = "RunService", kind = "method", sig = "RunService:IsRunning()", ret = "boolean", dep = false, repl = "", doc = "Returns true when the game simulation is currently running." },
    { key = "UserInputService.InputBegan", cat = "UserInputService", kind = "event", sig = "UserInputService.InputBegan:Connect(fn: (input: InputObject, gameProcessed: boolean) -> ())", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires when a user begins a keyboard, mouse, touch, or gamepad input." },
    { key = "UserInputService.InputChanged", cat = "UserInputService", kind = "event", sig = "UserInputService.InputChanged:Connect(fn: (input: InputObject, gameProcessed: boolean) -> ())", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires when an active input changes position, delta, or axis value." },
    { key = "UserInputService.InputEnded", cat = "UserInputService", kind = "event", sig = "UserInputService.InputEnded:Connect(fn: (input: InputObject, gameProcessed: boolean) -> ())", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires when a user stops pressing or touching an input." },
    { key = "UserInputService.GetMouseLocation", cat = "UserInputService", kind = "method", sig = "UserInputService:GetMouseLocation()", ret = "Vector2", dep = false, repl = "", doc = "Returns current screen position of the mouse cursor in pixels." },
    { key = "UserInputService.GetFocusedTextBox", cat = "UserInputService", kind = "method", sig = "UserInputService:GetFocusedTextBox()", ret = "TextBox?", dep = false, repl = "", doc = "Returns the currently focused TextBox or nil." },
    { key = "UserInputService.IsKeyDown", cat = "UserInputService", kind = "method", sig = "UserInputService:IsKeyDown(keyCode: Enum.KeyCode)", ret = "boolean", dep = false, repl = "", doc = "Returns true while the specified keyboard key is held down." },
    { key = "UserInputService.IsMouseButtonPressed", cat = "UserInputService", kind = "method", sig = "UserInputService:IsMouseButtonPressed(button: Enum.UserInputType)", ret = "boolean", dep = false, repl = "", doc = "Returns true while the specified mouse button is pressed." },
    { key = "UserInputService.GetKeysPressed", cat = "UserInputService", kind = "method", sig = "UserInputService:GetKeysPressed()", ret = "{InputObject}", dep = false, repl = "", doc = "Returns all keyboard keys currently pressed." },
    { key = "UserInputService.GetLastInputType", cat = "UserInputService", kind = "method", sig = "UserInputService:GetLastInputType()", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Returns the most recent input device type used by the player." },
    { key = "UserInputService.TouchEnabled", cat = "UserInputService", kind = "property", sig = "UserInputService.TouchEnabled", ret = "boolean", dep = false, repl = "", doc = "True when the device supports touch screen input." },
    { key = "UserInputService.KeyboardEnabled", cat = "UserInputService", kind = "property", sig = "UserInputService.KeyboardEnabled", ret = "boolean", dep = false, repl = "", doc = "True when the device has an attached keyboard." },
    { key = "UserInputService.MouseEnabled", cat = "UserInputService", kind = "property", sig = "UserInputService.MouseEnabled", ret = "boolean", dep = false, repl = "", doc = "True when the device has a mouse pointer." },
    { key = "Players.GetPlayers", cat = "Players", kind = "method", sig = "Players:GetPlayers()", ret = "{Player}", dep = false, repl = "", doc = "Returns an array of all connected Player instances." },
    { key = "Players.GetPlayerByUserId", cat = "Players", kind = "method", sig = "Players:GetPlayerByUserId(userId: number)", ret = "Player?", dep = false, repl = "", doc = "Finds a currently connected player by numeric UserId." },
    { key = "Players.GetPlayerFromCharacter", cat = "Players", kind = "method", sig = "Players:GetPlayerFromCharacter(character: Model)", ret = "Player?", dep = false, repl = "", doc = "Returns the Player owning the given character Model." },
    { key = "Players.GetUserIdFromNameAsync", cat = "Players", kind = "method", sig = "Players:GetUserIdFromNameAsync(userName: string)", ret = "number", dep = false, repl = "", doc = "Yields to look up a Roblox UserId from a username." },
    { key = "Players.GetNameFromUserIdAsync", cat = "Players", kind = "method", sig = "Players:GetNameFromUserIdAsync(userId: number)", ret = "string", dep = false, repl = "", doc = "Yields to look up a Roblox username from a UserId." },
    { key = "Players.GetUserThumbnailAsync", cat = "Players", kind = "method", sig = "Players:GetUserThumbnailAsync(userId: number, type: Enum.ThumbnailType, size: Enum.ThumbnailSize)", ret = "(string, boolean)", dep = false, repl = "", doc = "Returns a content URL for the player's avatar thumbnail." },
    { key = "Players.PlayerAdded", cat = "Players", kind = "event", sig = "Players.PlayerAdded:Connect(fn: (player: Player) -> ())", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires whenever a new player joins the server." },
    { key = "Players.PlayerRemoving", cat = "Players", kind = "event", sig = "Players.PlayerRemoving:Connect(fn: (player: Player) -> ())", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires right before a player disconnects from the server." },
    { key = "Players.LocalPlayer", cat = "Players", kind = "property", sig = "Players.LocalPlayer", ret = "Player", dep = false, repl = "", doc = "Client-only reference to the local user's Player instance." },
    { key = "task.wait", cat = "task", kind = "function", sig = "task.wait(duration: number?)", ret = "number", dep = false, repl = "", doc = "Yields the current thread for at least duration seconds on Heartbeat." },
    { key = "task.spawn", cat = "task", kind = "function", sig = "task.spawn(fnOrThread: function | thread, ...: any)", ret = "thread", dep = false, repl = "", doc = "Immediately resumes a function or thread using the engine scheduler." },
    { key = "task.defer", cat = "task", kind = "function", sig = "task.defer(fnOrThread: function | thread, ...: any)", ret = "thread", dep = false, repl = "", doc = "Schedules a function to run on the next resumption cycle." },
    { key = "task.delay", cat = "task", kind = "function", sig = "task.delay(duration: number, fnOrThread: function | thread, ...: any)", ret = "thread", dep = false, repl = "", doc = "Schedules a function to run after duration seconds." },
    { key = "task.cancel", cat = "task", kind = "function", sig = "task.cancel(thread: thread)", ret = "()", dep = false, repl = "", doc = "Cancels a thread previously scheduled by spawn, defer, or delay." },
    { key = "task.desynchronize", cat = "task", kind = "function", sig = "task.desynchronize()", ret = "()", dep = false, repl = "", doc = "Moves execution to parallel worker phase inside an Actor." },
    { key = "task.synchronize", cat = "task", kind = "function", sig = "task.synchronize()", ret = "()", dep = false, repl = "", doc = "Returns execution to serial phase inside an Actor." },
    { key = "table.insert", cat = "table", kind = "function", sig = "table.insert(list: {T}, posOrValue: number | T, value: T?)", ret = "()", dep = false, repl = "", doc = "Inserts an element at pos or appends to the end of list." },
    { key = "table.remove", cat = "table", kind = "function", sig = "table.remove(list: {T}, pos: number?)", ret = "T?", dep = false, repl = "", doc = "Removes and returns the element at pos (defaults to #list)." },
    { key = "table.sort", cat = "table", kind = "function", sig = "table.sort(list: {T}, comp: ((T, T) -> boolean)?)", ret = "()", dep = false, repl = "", doc = "Sorts an array table in place using an optional comparator." },
    { key = "table.find", cat = "table", kind = "function", sig = "table.find(haystack: {T}, needle: T, init: number?)", ret = "number?", dep = false, repl = "", doc = "Linearly searches haystack for needle and returns its index." },
    { key = "table.clear", cat = "table", kind = "function", sig = "table.clear(t: table)", ret = "()", dep = false, repl = "", doc = "Removes all keys and values while preserving allocated capacity." },
    { key = "table.clone", cat = "table", kind = "function", sig = "table.clone(t: table)", ret = "table", dep = false, repl = "", doc = "Returns a shallow copy of the provided table." },
    { key = "table.create", cat = "table", kind = "function", sig = "table.create(count: number, value: any?)", ret = "{any}", dep = false, repl = "", doc = "Pre-allocates an array table of size count." },
    { key = "table.concat", cat = "table", kind = "function", sig = "table.concat(list: {string}, sep: string?, i: number?, j: number?)", ret = "string", dep = false, repl = "", doc = "Concatenates string elements into a single string with separator." },
    { key = "table.freeze", cat = "table", kind = "function", sig = "table.freeze(t: table)", ret = "table", dep = false, repl = "", doc = "Makes a table shallowly immutable." },
    { key = "table.isfrozen", cat = "table", kind = "function", sig = "table.isfrozen(t: table)", ret = "boolean", dep = false, repl = "", doc = "Returns true if table.freeze was called on t." },
    { key = "table.move", cat = "table", kind = "function", sig = "table.move(a1: {any}, f: number, e: number, t: number, a2: {any}?)", ret = "{any}", dep = false, repl = "", doc = "Copies a range of elements from a1 into a2 starting at t." },
    { key = "table.pack", cat = "table", kind = "function", sig = "table.pack(...: any)", ret = "{[number]: any, n: number}", dep = false, repl = "", doc = "Packs variadic arguments into a table with count field n." },
    { key = "table.unpack", cat = "table", kind = "function", sig = "table.unpack(list: {any}, i: number?, j: number?)", ret = "...any", dep = false, repl = "", doc = "Returns elements from list[i] through list[j]." },
    { key = "string.format", cat = "string", kind = "function", sig = "string.format(fmt: string, ...: any)", ret = "string", dep = false, repl = "", doc = "Formats values according to printf-style specifiers." },
    { key = "string.sub", cat = "string", kind = "function", sig = "string.sub(s: string, i: number, j: number?)", ret = "string", dep = false, repl = "", doc = "Returns substring from index i to j (inclusive)." },
    { key = "string.find", cat = "string", kind = "function", sig = "string.find(s: string, pattern: string, init: number?, plain: boolean?)", ret = "(number?, number?, ...)", dep = false, repl = "", doc = "Finds first match of pattern in s starting at init." },
    { key = "string.match", cat = "string", kind = "function", sig = "string.match(s: string, pattern: string, init: number?)", ret = "...string", dep = false, repl = "", doc = "Extracts captures from the first match of pattern in s." },
    { key = "string.gmatch", cat = "string", kind = "function", sig = "string.gmatch(s: string, pattern: string)", ret = "() -> ...string", dep = false, repl = "", doc = "Returns an iterator yielding captures for every pattern match." },
    { key = "string.gsub", cat = "string", kind = "function", sig = "string.gsub(s: string, pattern: string, repl: any, n: number?)", ret = "(string, number)", dep = false, repl = "", doc = "Replaces up to n occurrences of pattern using repl." },
    { key = "string.split", cat = "string", kind = "function", sig = "string.split(s: string, separator: string?)", ret = "{string}", dep = false, repl = "", doc = "Splits s by exact separator string into an array." },
    { key = "string.lower", cat = "string", kind = "function", sig = "string.lower(s: string)", ret = "string", dep = false, repl = "", doc = "Converts ASCII uppercase letters to lowercase." },
    { key = "string.upper", cat = "string", kind = "function", sig = "string.upper(s: string)", ret = "string", dep = false, repl = "", doc = "Converts ASCII lowercase letters to uppercase." },
    { key = "string.rep", cat = "string", kind = "function", sig = "string.rep(s: string, n: number)", ret = "string", dep = false, repl = "", doc = "Repeats s exactly n times." },
    { key = "string.reverse", cat = "string", kind = "function", sig = "string.reverse(s: string)", ret = "string", dep = false, repl = "", doc = "Reverses the byte sequence of s." },
    { key = "string.byte", cat = "string", kind = "function", sig = "string.byte(s: string, i: number?, j: number?)", ret = "...number", dep = false, repl = "", doc = "Returns numeric byte codes of characters i..j." },
    { key = "string.char", cat = "string", kind = "function", sig = "string.char(...: number)", ret = "string", dep = false, repl = "", doc = "Converts numeric byte codes into a string." },
    { key = "string.len", cat = "string", kind = "function", sig = "string.len(s: string)", ret = "number", dep = false, repl = "", doc = "Returns length of string in bytes." },
    { key = "math.clamp", cat = "math", kind = "function", sig = "math.clamp(x: number, min: number, max: number)", ret = "number", dep = false, repl = "", doc = "Constrains x to lie within [min, max]." },
    { key = "math.floor", cat = "math", kind = "function", sig = "math.floor(x: number)", ret = "number", dep = false, repl = "", doc = "Rounds x downward to the nearest integer." },
    { key = "math.ceil", cat = "math", kind = "function", sig = "math.ceil(x: number)", ret = "number", dep = false, repl = "", doc = "Rounds x upward to the nearest integer." },
    { key = "math.round", cat = "math", kind = "function", sig = "math.round(x: number)", ret = "number", dep = false, repl = "", doc = "Rounds x to the nearest integer (half away from zero)." },
    { key = "math.abs", cat = "math", kind = "function", sig = "math.abs(x: number)", ret = "number", dep = false, repl = "", doc = "Returns absolute magnitude of x." },
    { key = "math.sqrt", cat = "math", kind = "function", sig = "math.sqrt(x: number)", ret = "number", dep = false, repl = "", doc = "Returns non-negative square root of x." },
    { key = "math.pow", cat = "math", kind = "function", sig = "math.pow(x: number, y: number)", ret = "number", dep = false, repl = "", doc = "Returns x raised to the power y." },
    { key = "math.sin", cat = "math", kind = "function", sig = "math.sin(x: number)", ret = "number", dep = false, repl = "", doc = "Returns sine of x (radians)." },
    { key = "math.cos", cat = "math", kind = "function", sig = "math.cos(x: number)", ret = "number", dep = false, repl = "", doc = "Returns cosine of x (radians)." },
    { key = "math.tan", cat = "math", kind = "function", sig = "math.tan(x: number)", ret = "number", dep = false, repl = "", doc = "Returns tangent of x (radians)." },
    { key = "math.atan2", cat = "math", kind = "function", sig = "math.atan2(y: number, x: number)", ret = "number", dep = false, repl = "", doc = "Returns quadrant-aware arctangent of y/x in radians." },
    { key = "math.rad", cat = "math", kind = "function", sig = "math.rad(deg: number)", ret = "number", dep = false, repl = "", doc = "Converts degrees to radians." },
    { key = "math.deg", cat = "math", kind = "function", sig = "math.deg(rad: number)", ret = "number", dep = false, repl = "", doc = "Converts radians to degrees." },
    { key = "math.min", cat = "math", kind = "function", sig = "math.min(...: number)", ret = "number", dep = false, repl = "", doc = "Returns the smallest numeric argument." },
    { key = "math.max", cat = "math", kind = "function", sig = "math.max(...: number)", ret = "number", dep = false, repl = "", doc = "Returns the largest numeric argument." },
    { key = "math.lerp", cat = "math", kind = "function", sig = "math.lerp(a: number, b: number, t: number)", ret = "number", dep = false, repl = "", doc = "Linearly interpolates between a and b by factor t." },
    { key = "math.noise", cat = "math", kind = "function", sig = "math.noise(x: number, y: number?, z: number?)", ret = "number", dep = false, repl = "", doc = "Computes deterministic 3D Perlin noise." },
    { key = "math.random", cat = "math", kind = "function", sig = "math.random(m: number?, n: number?)", ret = "number", dep = false, repl = "", doc = "Generates a pseudo-random number." },
    { key = "math.sign", cat = "math", kind = "function", sig = "math.sign(x: number)", ret = "number", dep = false, repl = "", doc = "Returns -1, 0, or 1 indicating the sign of x." },
    { key = "math.map", cat = "math", kind = "function", sig = "math.map(x: number, inMin: number, inMax: number, outMin: number, outMax: number)", ret = "number", dep = false, repl = "", doc = "Remaps x from input range to output range." },
    { key = "buffer.create", cat = "buffer", kind = "function", sig = "buffer.create(size: number)", ret = "buffer", dep = false, repl = "", doc = "Allocates a zero-initialized mutable byte buffer." },
    { key = "buffer.fromstring", cat = "buffer", kind = "function", sig = "buffer.fromstring(s: string)", ret = "buffer", dep = false, repl = "", doc = "Creates a buffer initialized with bytes from string s." },
    { key = "buffer.tostring", cat = "buffer", kind = "function", sig = "buffer.tostring(b: buffer)", ret = "string", dep = false, repl = "", doc = "Copies all bytes from buffer into an immutable string." },
    { key = "buffer.len", cat = "buffer", kind = "function", sig = "buffer.len(b: buffer)", ret = "number", dep = false, repl = "", doc = "Returns total allocated size of buffer in bytes." },
    { key = "buffer.readi8", cat = "buffer", kind = "function", sig = "buffer.readi8(b: buffer, offset: number)", ret = "number", dep = false, repl = "", doc = "Reads signed 8-bit integer at offset." },
    { key = "buffer.writei8", cat = "buffer", kind = "function", sig = "buffer.writei8(b: buffer, offset: number, value: number)", ret = "()", dep = false, repl = "", doc = "Writes signed 8-bit integer at offset." },
    { key = "buffer.readu8", cat = "buffer", kind = "function", sig = "buffer.readu8(b: buffer, offset: number)", ret = "number", dep = false, repl = "", doc = "Reads unsigned 8-bit integer at offset." },
    { key = "buffer.writeu8", cat = "buffer", kind = "function", sig = "buffer.writeu8(b: buffer, offset: number, value: number)", ret = "()", dep = false, repl = "", doc = "Writes unsigned 8-bit integer at offset." },
    { key = "buffer.readu16", cat = "buffer", kind = "function", sig = "buffer.readu16(b: buffer, offset: number)", ret = "number", dep = false, repl = "", doc = "Reads unsigned 16-bit little-endian integer at offset." },
    { key = "buffer.writeu16", cat = "buffer", kind = "function", sig = "buffer.writeu16(b: buffer, offset: number, value: number)", ret = "()", dep = false, repl = "", doc = "Writes unsigned 16-bit little-endian integer at offset." },
    { key = "buffer.readi32", cat = "buffer", kind = "function", sig = "buffer.readi32(b: buffer, offset: number)", ret = "number", dep = false, repl = "", doc = "Reads signed 32-bit little-endian integer at offset." },
    { key = "buffer.writei32", cat = "buffer", kind = "function", sig = "buffer.writei32(b: buffer, offset: number, value: number)", ret = "()", dep = false, repl = "", doc = "Writes signed 32-bit little-endian integer at offset." },
    { key = "buffer.readf32", cat = "buffer", kind = "function", sig = "buffer.readf32(b: buffer, offset: number)", ret = "number", dep = false, repl = "", doc = "Reads 32-bit IEEE 754 float at offset." },
    { key = "buffer.writef32", cat = "buffer", kind = "function", sig = "buffer.writef32(b: buffer, offset: number, value: number)", ret = "()", dep = false, repl = "", doc = "Writes 32-bit IEEE 754 float at offset." },
    { key = "buffer.readf64", cat = "buffer", kind = "function", sig = "buffer.readf64(b: buffer, offset: number)", ret = "number", dep = false, repl = "", doc = "Reads 64-bit IEEE 754 double at offset." },
    { key = "buffer.writef64", cat = "buffer", kind = "function", sig = "buffer.writef64(b: buffer, offset: number, value: number)", ret = "()", dep = false, repl = "", doc = "Writes 64-bit IEEE 754 double at offset." },
    { key = "buffer.copy", cat = "buffer", kind = "function", sig = "buffer.copy(target: buffer, targetOffset: number, source: buffer, sourceOffset: number?, count: number?)", ret = "()", dep = false, repl = "", doc = "Copies bytes between buffers safely (handles overlap)." },
    { key = "buffer.fill", cat = "buffer", kind = "function", sig = "buffer.fill(b: buffer, offset: number, value: number, count: number?)", ret = "()", dep = false, repl = "", doc = "Fills a byte slice with the specified byte value." },
    { key = "Vector3.new", cat = "Vector3", kind = "constructor", sig = "Vector3.new(x: number?, y: number?, z: number?)", ret = "Vector3", dep = false, repl = "", doc = "Constructs an immutable 3D vector." },
    { key = "Vector3.zero", cat = "Vector3", kind = "property", sig = "Vector3.zero", ret = "Vector3", dep = false, repl = "", doc = "Constant vector (0, 0, 0)." },
    { key = "Vector3.one", cat = "Vector3", kind = "property", sig = "Vector3.one", ret = "Vector3", dep = false, repl = "", doc = "Constant vector (1, 1, 1)." },
    { key = "Vector3.xAxis", cat = "Vector3", kind = "property", sig = "Vector3.xAxis", ret = "Vector3", dep = false, repl = "", doc = "Unit vector (1, 0, 0)." },
    { key = "Vector3.yAxis", cat = "Vector3", kind = "property", sig = "Vector3.yAxis", ret = "Vector3", dep = false, repl = "", doc = "Unit vector (0, 1, 0)." },
    { key = "Vector3.zAxis", cat = "Vector3", kind = "property", sig = "Vector3.zAxis", ret = "Vector3", dep = false, repl = "", doc = "Unit vector (0, 0, 1)." },
    { key = "Vector3.Lerp", cat = "Vector3", kind = "method", sig = "v:Lerp(goal: Vector3, alpha: number)", ret = "Vector3", dep = false, repl = "", doc = "Linearly interpolates between v and goal." },
    { key = "Vector3.Dot", cat = "Vector3", kind = "method", sig = "v:Dot(other: Vector3)", ret = "number", dep = false, repl = "", doc = "Returns scalar dot product of two vectors." },
    { key = "Vector3.Cross", cat = "Vector3", kind = "method", sig = "v:Cross(other: Vector3)", ret = "Vector3", dep = false, repl = "", doc = "Returns perpendicular cross product vector." },
    { key = "Vector3.FuzzyEq", cat = "Vector3", kind = "method", sig = "v:FuzzyEq(other: Vector3, epsilon: number?)", ret = "boolean", dep = false, repl = "", doc = "Compares two vectors within floating-point epsilon." },
    { key = "Vector3.Angle", cat = "Vector3", kind = "method", sig = "v:Angle(other: Vector3, axis: Vector3?)", ret = "number", dep = false, repl = "", doc = "Returns angle between two vectors in radians." },
    { key = "CFrame.new", cat = "CFrame", kind = "constructor", sig = "CFrame.new(x: number?, y: number?, z: number?)", ret = "CFrame", dep = false, repl = "", doc = "Constructs an immutable 3D coordinate frame." },
    { key = "CFrame.identity", cat = "CFrame", kind = "property", sig = "CFrame.identity", ret = "CFrame", dep = false, repl = "", doc = "Identity CFrame at origin with zero rotation." },
    { key = "CFrame.lookAt", cat = "CFrame", kind = "constructor", sig = "CFrame.lookAt(at: Vector3, lookAt: Vector3, up: Vector3?)", ret = "CFrame", dep = false, repl = "", doc = "Builds a CFrame at position `at` facing `lookAt`." },
    { key = "CFrame.Angles", cat = "CFrame", kind = "constructor", sig = "CFrame.Angles(rx: number, ry: number, rz: number)", ret = "CFrame", dep = false, repl = "", doc = "Builds a rotated CFrame using Euler XYZ radians." },
    { key = "CFrame.fromEulerAnglesYXZ", cat = "CFrame", kind = "constructor", sig = "CFrame.fromEulerAnglesYXZ(rx: number, ry: number, rz: number)", ret = "CFrame", dep = false, repl = "", doc = "Builds a rotated CFrame using YXZ order." },
    { key = "CFrame.fromOrientation", cat = "CFrame", kind = "constructor", sig = "CFrame.fromOrientation(rx: number, ry: number, rz: number)", ret = "CFrame", dep = false, repl = "", doc = "Constructs a CFrame matching Roblox Orientation order." },
    { key = "CFrame.Lerp", cat = "CFrame", kind = "method", sig = "cf:Lerp(goal: CFrame, alpha: number)", ret = "CFrame", dep = false, repl = "", doc = "Interpolates position and rotation toward goal." },
    { key = "CFrame.Inverse", cat = "CFrame", kind = "method", sig = "cf:Inverse()", ret = "CFrame", dep = false, repl = "", doc = "Returns the inverse transformation matrix." },
    { key = "CFrame.ToWorldSpace", cat = "CFrame", kind = "method", sig = "cf:ToWorldSpace(localCF: CFrame)", ret = "CFrame", dep = false, repl = "", doc = "Transforms a local CFrame into world space." },
    { key = "CFrame.ToObjectSpace", cat = "CFrame", kind = "method", sig = "cf:ToObjectSpace(worldCF: CFrame)", ret = "CFrame", dep = false, repl = "", doc = "Transforms a world CFrame into local space." },
    { key = "Color3.new", cat = "Color3", kind = "constructor", sig = "Color3.new(r: number?, g: number?, b: number?)", ret = "Color3", dep = false, repl = "", doc = "Constructs a color using normalized 0..1 RGB channels." },
    { key = "Color3.fromRGB", cat = "Color3", kind = "constructor", sig = "Color3.fromRGB(r: number, g: number, b: number)", ret = "Color3", dep = false, repl = "", doc = "Constructs a color using 0..255 RGB integers." },
    { key = "Color3.fromHSV", cat = "Color3", kind = "constructor", sig = "Color3.fromHSV(h: number, s: number, v: number)", ret = "Color3", dep = false, repl = "", doc = "Constructs a color from normalized HSV components." },
    { key = "Color3.fromHex", cat = "Color3", kind = "constructor", sig = "Color3.fromHex(hex: string)", ret = "Color3", dep = false, repl = "", doc = "Parses a #RRGGBB hex string into a Color3." },
    { key = "Color3.ToHex", cat = "Color3", kind = "method", sig = "color:ToHex()", ret = "string", dep = false, repl = "", doc = "Formats the Color3 as a lowercase 6-digit hex string." },
    { key = "Color3.ToHSV", cat = "Color3", kind = "method", sig = "color:ToHSV()", ret = "(number, number, number)", dep = false, repl = "", doc = "Returns hue, saturation, and value in 0..1." },
    { key = "Color3.Lerp", cat = "Color3", kind = "method", sig = "color:Lerp(goal: Color3, alpha: number)", ret = "Color3", dep = false, repl = "", doc = "Linearly interpolates RGB color toward goal." },
    { key = "UDim2.new", cat = "UDim2", kind = "constructor", sig = "UDim2.new(xScale: number, xOffset: number, yScale: number, yOffset: number)", ret = "UDim2", dep = false, repl = "", doc = "Constructs a 2D UI size/position coordinate." },
    { key = "UDim2.fromScale", cat = "UDim2", kind = "constructor", sig = "UDim2.fromScale(xScale: number, yScale: number)", ret = "UDim2", dep = false, repl = "", doc = "Constructs a UDim2 using only scale components." },
    { key = "UDim2.fromOffset", cat = "UDim2", kind = "constructor", sig = "UDim2.fromOffset(xOffset: number, yOffset: number)", ret = "UDim2", dep = false, repl = "", doc = "Constructs a UDim2 using only pixel offset components." },
    { key = "UDim2.Lerp", cat = "UDim2", kind = "method", sig = "u:Lerp(goal: UDim2, alpha: number)", ret = "UDim2", dep = false, repl = "", doc = "Interpolates scale and offset toward goal." },
    { key = "HttpService.JSONEncode", cat = "HttpService", kind = "method", sig = "HttpService:JSONEncode(input: any)", ret = "string", dep = false, repl = "", doc = "Serializes a Luau table or value into a JSON string." },
    { key = "HttpService.JSONDecode", cat = "HttpService", kind = "method", sig = "HttpService:JSONDecode(input: string)", ret = "any", dep = false, repl = "", doc = "Deserializes a JSON string into Luau values." },
    { key = "HttpService.GenerateGUID", cat = "HttpService", kind = "method", sig = "HttpService:GenerateGUID(wrapInCurlyBraces: boolean?)", ret = "string", dep = false, repl = "", doc = "Generates a random RFC 4122 UUID string." },
    { key = "HttpService.UrlEncode", cat = "HttpService", kind = "method", sig = "HttpService:UrlEncode(input: string)", ret = "string", dep = false, repl = "", doc = "Percent-encodes a string for safe inclusion in URLs." },
    { key = "CollectionService.AddTag", cat = "CollectionService", kind = "method", sig = "CollectionService:AddTag(instance: Instance, tag: string)", ret = "()", dep = false, repl = "", doc = "Tags an Instance with a string label." },
    { key = "CollectionService.RemoveTag", cat = "CollectionService", kind = "method", sig = "CollectionService:RemoveTag(instance: Instance, tag: string)", ret = "()", dep = false, repl = "", doc = "Removes a tag from an Instance." },
    { key = "CollectionService.HasTag", cat = "CollectionService", kind = "method", sig = "CollectionService:HasTag(instance: Instance, tag: string)", ret = "boolean", dep = false, repl = "", doc = "Checks whether an Instance has the given tag." },
    { key = "CollectionService.GetTagged", cat = "CollectionService", kind = "method", sig = "CollectionService:GetTagged(tag: string)", ret = "{Instance}", dep = false, repl = "", doc = "Returns all Instances currently carrying the tag." },
    { key = "CollectionService.GetInstanceAddedSignal", cat = "CollectionService", kind = "method", sig = "CollectionService:GetInstanceAddedSignal(tag: string)", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires when an Instance receives the specified tag." },
    { key = "CollectionService.GetInstanceRemovedSignal", cat = "CollectionService", kind = "method", sig = "CollectionService:GetInstanceRemovedSignal(tag: string)", ret = "RBXScriptSignal", dep = false, repl = "", doc = "Fires when an Instance loses the specified tag." },
    { key = "wait", cat = "Globals", kind = "function", sig = "wait(seconds: number?)", ret = "number", dep = true, repl = "task.wait()", doc = "Legacy yield function throttled to 30Hz." },
    { key = "spawn", cat = "Globals", kind = "function", sig = "spawn(fn: function)", ret = "()", dep = true, repl = "task.spawn()", doc = "Legacy thread spawner with resume delay." },
    { key = "delay", cat = "Globals", kind = "function", sig = "delay(seconds: number, fn: function)", ret = "()", dep = true, repl = "task.delay()", doc = "Legacy delayed execution function." },
    { key = "print", cat = "Globals", kind = "function", sig = "print(...: any)", ret = "()", dep = false, repl = "", doc = "Prints formatted values to the Developer Console output." },
    { key = "warn", cat = "Globals", kind = "function", sig = "warn(...: any)", ret = "()", dep = false, repl = "", doc = "Emits a yellow warning message to the output console." },
    { key = "error", cat = "Globals", kind = "function", sig = "error(message: any, level: number?)", ret = "never", dep = false, repl = "", doc = "Raises a runtime error and unwinds the call stack." },
    { key = "assert", cat = "Globals", kind = "function", sig = "assert(value: any, message: string?)", ret = "...any", dep = false, repl = "", doc = "Errors with message if value is false or nil." },
    { key = "pcall", cat = "Globals", kind = "function", sig = "pcall(fn: function, ...: any)", ret = "(boolean, ...any)", dep = false, repl = "", doc = "Calls fn in protected mode, catching runtime errors." },
    { key = "xpcall", cat = "Globals", kind = "function", sig = "xpcall(fn: function, errHandler: function, ...: any)", ret = "(boolean, ...any)", dep = false, repl = "", doc = "Calls fn in protected mode with a custom stack handler." },
    { key = "pairs", cat = "Globals", kind = "function", sig = "pairs(t: table)", ret = "iterator", dep = false, repl = "", doc = "Iterates over all key-value pairs of a table." },
    { key = "ipairs", cat = "Globals", kind = "function", sig = "ipairs(t: {T})", ret = "iterator", dep = false, repl = "", doc = "Iterates over sequential integer keys starting at 1." },
    { key = "next", cat = "Globals", kind = "function", sig = "next(t: table, key: any?)", ret = "(any, any)", dep = false, repl = "", doc = "Returns the next key-value pair after key." },
    { key = "typeof", cat = "Globals", kind = "function", sig = "typeof(v: any)", ret = "string", dep = false, repl = "", doc = "Returns Roblox-aware type name (Vector3, Instance, etc.)." },
    { key = "type", cat = "Globals", kind = "function", sig = "type(v: any)", ret = "string", dep = false, repl = "", doc = "Returns primitive Luau type name." },
    { key = "tonumber", cat = "Globals", kind = "function", sig = "tonumber(v: any, base: number?)", ret = "number?", dep = false, repl = "", doc = "Converts a value or base-N string into a number." },
    { key = "tostring", cat = "Globals", kind = "function", sig = "tostring(v: any)", ret = "string", dep = false, repl = "", doc = "Converts any value into its string representation." },
    { key = "Enum.KeyCode.A", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.A", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value A belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.B", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.B", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value B belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.C", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.C", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value C belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.D", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.D", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value D belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.E", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.E", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value E belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.F", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.F", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value F belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.G", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.G", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value G belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.H", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.H", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value H belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.I", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.I", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value I belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.J", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.J", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value J belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.K", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.K", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value K belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.L", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.L", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value L belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.M", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.M", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value M belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.N", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.N", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value N belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.O", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.O", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value O belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.P", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.P", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value P belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Q", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Q", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Q belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.R", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.R", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value R belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.S", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.S", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value S belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.T", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.T", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value T belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.U", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.U", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value U belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.V", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.V", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value V belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.W", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.W", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value W belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.X", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.X", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value X belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Y", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Y", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Y belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Z", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Z", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Z belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Zero", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Zero", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Zero belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.One", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.One", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value One belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Two", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Two", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Two belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Three", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Three", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Three belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Four", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Four", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Four belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Five", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Five", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Five belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Six", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Six", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Six belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Seven", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Seven", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Seven belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Eight", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Eight", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Eight belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Nine", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Nine", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Nine belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Space", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Space", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Space belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Return", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Return", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Return belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Backspace", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Backspace", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Backspace belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Tab", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Tab", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Tab belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Escape", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Escape", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Escape belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.LeftShift", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.LeftShift", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value LeftShift belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.RightShift", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.RightShift", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value RightShift belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.LeftControl", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.LeftControl", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value LeftControl belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.RightControl", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.RightControl", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value RightControl belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.LeftAlt", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.LeftAlt", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value LeftAlt belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.RightAlt", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.RightAlt", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value RightAlt belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Up", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Up", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Up belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Down", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Down", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Down belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Left", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Left", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Left belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Right", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Right", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Right belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.F1", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.F1", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value F1 belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.F2", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.F2", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value F2 belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.F3", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.F3", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value F3 belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.F4", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.F4", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value F4 belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.F5", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.F5", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value F5 belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.F6", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.F6", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value F6 belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.F7", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.F7", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value F7 belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.F8", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.F8", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value F8 belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.F9", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.F9", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value F9 belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.F10", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.F10", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value F10 belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.F11", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.F11", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value F11 belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.F12", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.F12", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value F12 belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Slash", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Slash", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Slash belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.BackSlash", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.BackSlash", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value BackSlash belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Minus", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Minus", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Minus belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Equals", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Equals", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Equals belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.LeftBracket", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.LeftBracket", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value LeftBracket belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.RightBracket", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.RightBracket", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value RightBracket belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Semicolon", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Semicolon", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Semicolon belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Quote", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Quote", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Quote belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Comma", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Comma", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Comma belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Period", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Period", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Period belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Insert", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Insert", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Insert belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Delete", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Delete", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Delete belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.Home", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.Home", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value Home belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.End", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.End", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value End belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.PageUp", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.PageUp", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value PageUp belonging to Enum.KeyCode." },
    { key = "Enum.KeyCode.PageDown", cat = "Enum.KeyCode", kind = "enum", sig = "Enum.KeyCode.PageDown", ret = "Enum.KeyCode", dep = false, repl = "", doc = "Official Roblox enumeration value PageDown belonging to Enum.KeyCode." },
    { key = "Enum.Font.Legacy", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Legacy", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Legacy belonging to Enum.Font." },
    { key = "Enum.Font.Arial", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Arial", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Arial belonging to Enum.Font." },
    { key = "Enum.Font.ArialBold", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.ArialBold", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value ArialBold belonging to Enum.Font." },
    { key = "Enum.Font.SourceSans", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.SourceSans", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value SourceSans belonging to Enum.Font." },
    { key = "Enum.Font.SourceSansBold", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.SourceSansBold", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value SourceSansBold belonging to Enum.Font." },
    { key = "Enum.Font.SourceSansSemibold", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.SourceSansSemibold", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value SourceSansSemibold belonging to Enum.Font." },
    { key = "Enum.Font.SourceSansLight", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.SourceSansLight", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value SourceSansLight belonging to Enum.Font." },
    { key = "Enum.Font.SourceSansItalic", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.SourceSansItalic", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value SourceSansItalic belonging to Enum.Font." },
    { key = "Enum.Font.Bodoni", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Bodoni", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Bodoni belonging to Enum.Font." },
    { key = "Enum.Font.Garamond", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Garamond", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Garamond belonging to Enum.Font." },
    { key = "Enum.Font.Cartoon", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Cartoon", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Cartoon belonging to Enum.Font." },
    { key = "Enum.Font.Code", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Code", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Code belonging to Enum.Font." },
    { key = "Enum.Font.Highway", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Highway", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Highway belonging to Enum.Font." },
    { key = "Enum.Font.SciFi", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.SciFi", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value SciFi belonging to Enum.Font." },
    { key = "Enum.Font.Arcade", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Arcade", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Arcade belonging to Enum.Font." },
    { key = "Enum.Font.Fantasy", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Fantasy", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Fantasy belonging to Enum.Font." },
    { key = "Enum.Font.Antique", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Antique", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Antique belonging to Enum.Font." },
    { key = "Enum.Font.Gotham", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Gotham", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Gotham belonging to Enum.Font." },
    { key = "Enum.Font.GothamMedium", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.GothamMedium", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value GothamMedium belonging to Enum.Font." },
    { key = "Enum.Font.GothamSemibold", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.GothamSemibold", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value GothamSemibold belonging to Enum.Font." },
    { key = "Enum.Font.GothamBold", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.GothamBold", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value GothamBold belonging to Enum.Font." },
    { key = "Enum.Font.GothamBlack", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.GothamBlack", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value GothamBlack belonging to Enum.Font." },
    { key = "Enum.Font.AmaticSC", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.AmaticSC", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value AmaticSC belonging to Enum.Font." },
    { key = "Enum.Font.Bangers", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Bangers", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Bangers belonging to Enum.Font." },
    { key = "Enum.Font.Creepster", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Creepster", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Creepster belonging to Enum.Font." },
    { key = "Enum.Font.DenkOne", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.DenkOne", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value DenkOne belonging to Enum.Font." },
    { key = "Enum.Font.Fondamento", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Fondamento", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Fondamento belonging to Enum.Font." },
    { key = "Enum.Font.FredokaOne", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.FredokaOne", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value FredokaOne belonging to Enum.Font." },
    { key = "Enum.Font.GrenzeGotisch", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.GrenzeGotisch", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value GrenzeGotisch belonging to Enum.Font." },
    { key = "Enum.Font.IndieFlower", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.IndieFlower", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value IndieFlower belonging to Enum.Font." },
    { key = "Enum.Font.JosefinSans", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.JosefinSans", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value JosefinSans belonging to Enum.Font." },
    { key = "Enum.Font.Jura", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Jura", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Jura belonging to Enum.Font." },
    { key = "Enum.Font.Kalam", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Kalam", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Kalam belonging to Enum.Font." },
    { key = "Enum.Font.LuckiestGuy", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.LuckiestGuy", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value LuckiestGuy belonging to Enum.Font." },
    { key = "Enum.Font.Merriweather", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Merriweather", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Merriweather belonging to Enum.Font." },
    { key = "Enum.Font.Michroma", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Michroma", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Michroma belonging to Enum.Font." },
    { key = "Enum.Font.Nunito", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Nunito", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Nunito belonging to Enum.Font." },
    { key = "Enum.Font.Oswald", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Oswald", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Oswald belonging to Enum.Font." },
    { key = "Enum.Font.PatrickHand", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.PatrickHand", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value PatrickHand belonging to Enum.Font." },
    { key = "Enum.Font.PermanentMarker", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.PermanentMarker", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value PermanentMarker belonging to Enum.Font." },
    { key = "Enum.Font.Roboto", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Roboto", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Roboto belonging to Enum.Font." },
    { key = "Enum.Font.RobotoCondensed", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.RobotoCondensed", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value RobotoCondensed belonging to Enum.Font." },
    { key = "Enum.Font.RobotoMono", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.RobotoMono", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value RobotoMono belonging to Enum.Font." },
    { key = "Enum.Font.Sarpanch", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Sarpanch", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Sarpanch belonging to Enum.Font." },
    { key = "Enum.Font.SpecialElite", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.SpecialElite", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value SpecialElite belonging to Enum.Font." },
    { key = "Enum.Font.TitilliumWeb", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.TitilliumWeb", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value TitilliumWeb belonging to Enum.Font." },
    { key = "Enum.Font.Ubuntu", cat = "Enum.Font", kind = "enum", sig = "Enum.Font.Ubuntu", ret = "Enum.Font", dep = false, repl = "", doc = "Official Roblox enumeration value Ubuntu belonging to Enum.Font." },
    { key = "Enum.EasingStyle.Linear", cat = "Enum.EasingStyle", kind = "enum", sig = "Enum.EasingStyle.Linear", ret = "Enum.EasingStyle", dep = false, repl = "", doc = "Official Roblox enumeration value Linear belonging to Enum.EasingStyle." },
    { key = "Enum.EasingStyle.Sine", cat = "Enum.EasingStyle", kind = "enum", sig = "Enum.EasingStyle.Sine", ret = "Enum.EasingStyle", dep = false, repl = "", doc = "Official Roblox enumeration value Sine belonging to Enum.EasingStyle." },
    { key = "Enum.EasingStyle.Back", cat = "Enum.EasingStyle", kind = "enum", sig = "Enum.EasingStyle.Back", ret = "Enum.EasingStyle", dep = false, repl = "", doc = "Official Roblox enumeration value Back belonging to Enum.EasingStyle." },
    { key = "Enum.EasingStyle.Quad", cat = "Enum.EasingStyle", kind = "enum", sig = "Enum.EasingStyle.Quad", ret = "Enum.EasingStyle", dep = false, repl = "", doc = "Official Roblox enumeration value Quad belonging to Enum.EasingStyle." },
    { key = "Enum.EasingStyle.Quart", cat = "Enum.EasingStyle", kind = "enum", sig = "Enum.EasingStyle.Quart", ret = "Enum.EasingStyle", dep = false, repl = "", doc = "Official Roblox enumeration value Quart belonging to Enum.EasingStyle." },
    { key = "Enum.EasingStyle.Quint", cat = "Enum.EasingStyle", kind = "enum", sig = "Enum.EasingStyle.Quint", ret = "Enum.EasingStyle", dep = false, repl = "", doc = "Official Roblox enumeration value Quint belonging to Enum.EasingStyle." },
    { key = "Enum.EasingStyle.Bounce", cat = "Enum.EasingStyle", kind = "enum", sig = "Enum.EasingStyle.Bounce", ret = "Enum.EasingStyle", dep = false, repl = "", doc = "Official Roblox enumeration value Bounce belonging to Enum.EasingStyle." },
    { key = "Enum.EasingStyle.Elastic", cat = "Enum.EasingStyle", kind = "enum", sig = "Enum.EasingStyle.Elastic", ret = "Enum.EasingStyle", dep = false, repl = "", doc = "Official Roblox enumeration value Elastic belonging to Enum.EasingStyle." },
    { key = "Enum.EasingStyle.Exponential", cat = "Enum.EasingStyle", kind = "enum", sig = "Enum.EasingStyle.Exponential", ret = "Enum.EasingStyle", dep = false, repl = "", doc = "Official Roblox enumeration value Exponential belonging to Enum.EasingStyle." },
    { key = "Enum.EasingStyle.Circular", cat = "Enum.EasingStyle", kind = "enum", sig = "Enum.EasingStyle.Circular", ret = "Enum.EasingStyle", dep = false, repl = "", doc = "Official Roblox enumeration value Circular belonging to Enum.EasingStyle." },
    { key = "Enum.EasingStyle.Cubic", cat = "Enum.EasingStyle", kind = "enum", sig = "Enum.EasingStyle.Cubic", ret = "Enum.EasingStyle", dep = false, repl = "", doc = "Official Roblox enumeration value Cubic belonging to Enum.EasingStyle." },
    { key = "Enum.EasingDirection.In", cat = "Enum.EasingDirection", kind = "enum", sig = "Enum.EasingDirection.In", ret = "Enum.EasingDirection", dep = false, repl = "", doc = "Official Roblox enumeration value In belonging to Enum.EasingDirection." },
    { key = "Enum.EasingDirection.Out", cat = "Enum.EasingDirection", kind = "enum", sig = "Enum.EasingDirection.Out", ret = "Enum.EasingDirection", dep = false, repl = "", doc = "Official Roblox enumeration value Out belonging to Enum.EasingDirection." },
    { key = "Enum.EasingDirection.InOut", cat = "Enum.EasingDirection", kind = "enum", sig = "Enum.EasingDirection.InOut", ret = "Enum.EasingDirection", dep = false, repl = "", doc = "Official Roblox enumeration value InOut belonging to Enum.EasingDirection." },
    { key = "Enum.UserInputType.MouseButton1", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.MouseButton1", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value MouseButton1 belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.MouseButton2", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.MouseButton2", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value MouseButton2 belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.MouseButton3", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.MouseButton3", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value MouseButton3 belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.MouseWheel", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.MouseWheel", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value MouseWheel belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.MouseMovement", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.MouseMovement", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value MouseMovement belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.Touch", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.Touch", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value Touch belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.Keyboard", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.Keyboard", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value Keyboard belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.Focus", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.Focus", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value Focus belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.Accelerometer", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.Accelerometer", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value Accelerometer belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.Gyro", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.Gyro", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value Gyro belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.Gamepad1", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.Gamepad1", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value Gamepad1 belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.Gamepad2", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.Gamepad2", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value Gamepad2 belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.Gamepad3", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.Gamepad3", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value Gamepad3 belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.Gamepad4", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.Gamepad4", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value Gamepad4 belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.TextInput", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.TextInput", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value TextInput belonging to Enum.UserInputType." },
    { key = "Enum.UserInputType.None", cat = "Enum.UserInputType", kind = "enum", sig = "Enum.UserInputType.None", ret = "Enum.UserInputType", dep = false, repl = "", doc = "Official Roblox enumeration value None belonging to Enum.UserInputType." },
    { key = "Enum.Material.Plastic", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Plastic", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Plastic belonging to Enum.Material." },
    { key = "Enum.Material.SmoothPlastic", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.SmoothPlastic", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value SmoothPlastic belonging to Enum.Material." },
    { key = "Enum.Material.Neon", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Neon", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Neon belonging to Enum.Material." },
    { key = "Enum.Material.Wood", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Wood", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Wood belonging to Enum.Material." },
    { key = "Enum.Material.WoodPlanks", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.WoodPlanks", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value WoodPlanks belonging to Enum.Material." },
    { key = "Enum.Material.Marble", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Marble", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Marble belonging to Enum.Material." },
    { key = "Enum.Material.Slate", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Slate", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Slate belonging to Enum.Material." },
    { key = "Enum.Material.Concrete", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Concrete", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Concrete belonging to Enum.Material." },
    { key = "Enum.Material.Granite", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Granite", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Granite belonging to Enum.Material." },
    { key = "Enum.Material.Brick", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Brick", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Brick belonging to Enum.Material." },
    { key = "Enum.Material.Pebble", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Pebble", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Pebble belonging to Enum.Material." },
    { key = "Enum.Material.Cobblestone", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Cobblestone", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Cobblestone belonging to Enum.Material." },
    { key = "Enum.Material.CorrodedMetal", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.CorrodedMetal", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value CorrodedMetal belonging to Enum.Material." },
    { key = "Enum.Material.DiamondPlate", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.DiamondPlate", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value DiamondPlate belonging to Enum.Material." },
    { key = "Enum.Material.Foil", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Foil", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Foil belonging to Enum.Material." },
    { key = "Enum.Material.Metal", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Metal", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Metal belonging to Enum.Material." },
    { key = "Enum.Material.Grass", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Grass", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Grass belonging to Enum.Material." },
    { key = "Enum.Material.LeafyGrass", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.LeafyGrass", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value LeafyGrass belonging to Enum.Material." },
    { key = "Enum.Material.Sand", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Sand", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Sand belonging to Enum.Material." },
    { key = "Enum.Material.Fabric", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Fabric", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Fabric belonging to Enum.Material." },
    { key = "Enum.Material.Snow", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Snow", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Snow belonging to Enum.Material." },
    { key = "Enum.Material.Mud", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Mud", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Mud belonging to Enum.Material." },
    { key = "Enum.Material.Ground", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Ground", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Ground belonging to Enum.Material." },
    { key = "Enum.Material.Asphalt", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Asphalt", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Asphalt belonging to Enum.Material." },
    { key = "Enum.Material.Salt", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Salt", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Salt belonging to Enum.Material." },
    { key = "Enum.Material.Ice", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Ice", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Ice belonging to Enum.Material." },
    { key = "Enum.Material.Glacier", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Glacier", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Glacier belonging to Enum.Material." },
    { key = "Enum.Material.Glass", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Glass", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Glass belonging to Enum.Material." },
    { key = "Enum.Material.ForceField", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.ForceField", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value ForceField belonging to Enum.Material." },
    { key = "Enum.Material.CrackedLava", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.CrackedLava", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value CrackedLava belonging to Enum.Material." },
    { key = "Enum.Material.Basalt", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Basalt", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Basalt belonging to Enum.Material." },
    { key = "Enum.Material.Limestone", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Limestone", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Limestone belonging to Enum.Material." },
    { key = "Enum.Material.Pavement", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Pavement", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Pavement belonging to Enum.Material." },
    { key = "Enum.Material.Sandstone", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Sandstone", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Sandstone belonging to Enum.Material." },
    { key = "Enum.Material.Water", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Water", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Water belonging to Enum.Material." },
    { key = "Enum.Material.Air", cat = "Enum.Material", kind = "enum", sig = "Enum.Material.Air", ret = "Enum.Material", dep = false, repl = "", doc = "Official Roblox enumeration value Air belonging to Enum.Material." },
    { key = "Enum.TextXAlignment.Left", cat = "Enum.TextXAlignment", kind = "enum", sig = "Enum.TextXAlignment.Left", ret = "Enum.TextXAlignment", dep = false, repl = "", doc = "Official Roblox enumeration value Left belonging to Enum.TextXAlignment." },
    { key = "Enum.TextXAlignment.Right", cat = "Enum.TextXAlignment", kind = "enum", sig = "Enum.TextXAlignment.Right", ret = "Enum.TextXAlignment", dep = false, repl = "", doc = "Official Roblox enumeration value Right belonging to Enum.TextXAlignment." },
    { key = "Enum.TextXAlignment.Center", cat = "Enum.TextXAlignment", kind = "enum", sig = "Enum.TextXAlignment.Center", ret = "Enum.TextXAlignment", dep = false, repl = "", doc = "Official Roblox enumeration value Center belonging to Enum.TextXAlignment." },
    { key = "Enum.TextYAlignment.Top", cat = "Enum.TextYAlignment", kind = "enum", sig = "Enum.TextYAlignment.Top", ret = "Enum.TextYAlignment", dep = false, repl = "", doc = "Official Roblox enumeration value Top belonging to Enum.TextYAlignment." },
    { key = "Enum.TextYAlignment.Center", cat = "Enum.TextYAlignment", kind = "enum", sig = "Enum.TextYAlignment.Center", ret = "Enum.TextYAlignment", dep = false, repl = "", doc = "Official Roblox enumeration value Center belonging to Enum.TextYAlignment." },
    { key = "Enum.TextYAlignment.Bottom", cat = "Enum.TextYAlignment", kind = "enum", sig = "Enum.TextYAlignment.Bottom", ret = "Enum.TextYAlignment", dep = false, repl = "", doc = "Official Roblox enumeration value Bottom belonging to Enum.TextYAlignment." },
    { key = "Enum.FillDirection.Horizontal", cat = "Enum.FillDirection", kind = "enum", sig = "Enum.FillDirection.Horizontal", ret = "Enum.FillDirection", dep = false, repl = "", doc = "Official Roblox enumeration value Horizontal belonging to Enum.FillDirection." },
    { key = "Enum.FillDirection.Vertical", cat = "Enum.FillDirection", kind = "enum", sig = "Enum.FillDirection.Vertical", ret = "Enum.FillDirection", dep = false, repl = "", doc = "Official Roblox enumeration value Vertical belonging to Enum.FillDirection." },
    { key = "Enum.SortOrder.Name", cat = "Enum.SortOrder", kind = "enum", sig = "Enum.SortOrder.Name", ret = "Enum.SortOrder", dep = false, repl = "", doc = "Official Roblox enumeration value Name belonging to Enum.SortOrder." },
    { key = "Enum.SortOrder.LayoutOrder", cat = "Enum.SortOrder", kind = "enum", sig = "Enum.SortOrder.LayoutOrder", ret = "Enum.SortOrder", dep = false, repl = "", doc = "Official Roblox enumeration value LayoutOrder belonging to Enum.SortOrder." },
    { key = "Enum.AutomaticSize.None", cat = "Enum.AutomaticSize", kind = "enum", sig = "Enum.AutomaticSize.None", ret = "Enum.AutomaticSize", dep = false, repl = "", doc = "Official Roblox enumeration value None belonging to Enum.AutomaticSize." },
    { key = "Enum.AutomaticSize.X", cat = "Enum.AutomaticSize", kind = "enum", sig = "Enum.AutomaticSize.X", ret = "Enum.AutomaticSize", dep = false, repl = "", doc = "Official Roblox enumeration value X belonging to Enum.AutomaticSize." },
    { key = "Enum.AutomaticSize.Y", cat = "Enum.AutomaticSize", kind = "enum", sig = "Enum.AutomaticSize.Y", ret = "Enum.AutomaticSize", dep = false, repl = "", doc = "Official Roblox enumeration value Y belonging to Enum.AutomaticSize." },
    { key = "Enum.AutomaticSize.XY", cat = "Enum.AutomaticSize", kind = "enum", sig = "Enum.AutomaticSize.XY", ret = "Enum.AutomaticSize", dep = false, repl = "", doc = "Official Roblox enumeration value XY belonging to Enum.AutomaticSize." },
    { key = "Enum.ScaleType.Stretch", cat = "Enum.ScaleType", kind = "enum", sig = "Enum.ScaleType.Stretch", ret = "Enum.ScaleType", dep = false, repl = "", doc = "Official Roblox enumeration value Stretch belonging to Enum.ScaleType." },
    { key = "Enum.ScaleType.Slice", cat = "Enum.ScaleType", kind = "enum", sig = "Enum.ScaleType.Slice", ret = "Enum.ScaleType", dep = false, repl = "", doc = "Official Roblox enumeration value Slice belonging to Enum.ScaleType." },
    { key = "Enum.ScaleType.Tile", cat = "Enum.ScaleType", kind = "enum", sig = "Enum.ScaleType.Tile", ret = "Enum.ScaleType", dep = false, repl = "", doc = "Official Roblox enumeration value Tile belonging to Enum.ScaleType." },
    { key = "Enum.ScaleType.Fit", cat = "Enum.ScaleType", kind = "enum", sig = "Enum.ScaleType.Fit", ret = "Enum.ScaleType", dep = false, repl = "", doc = "Official Roblox enumeration value Fit belonging to Enum.ScaleType." },
    { key = "Enum.ScaleType.Crop", cat = "Enum.ScaleType", kind = "enum", sig = "Enum.ScaleType.Crop", ret = "Enum.ScaleType", dep = false, repl = "", doc = "Official Roblox enumeration value Crop belonging to Enum.ScaleType." },
    { key = "Enum.ScrollBarInset.None", cat = "Enum.ScrollBarInset", kind = "enum", sig = "Enum.ScrollBarInset.None", ret = "Enum.ScrollBarInset", dep = false, repl = "", doc = "Official Roblox enumeration value None belonging to Enum.ScrollBarInset." },
    { key = "Enum.ScrollBarInset.ScrollBar", cat = "Enum.ScrollBarInset", kind = "enum", sig = "Enum.ScrollBarInset.ScrollBar", ret = "Enum.ScrollBarInset", dep = false, repl = "", doc = "Official Roblox enumeration value ScrollBar belonging to Enum.ScrollBarInset." },
    { key = "Enum.ScrollBarInset.Always", cat = "Enum.ScrollBarInset", kind = "enum", sig = "Enum.ScrollBarInset.Always", ret = "Enum.ScrollBarInset", dep = false, repl = "", doc = "Official Roblox enumeration value Always belonging to Enum.ScrollBarInset." },
    { key = "Enum.ScrollingDirection.X", cat = "Enum.ScrollingDirection", kind = "enum", sig = "Enum.ScrollingDirection.X", ret = "Enum.ScrollingDirection", dep = false, repl = "", doc = "Official Roblox enumeration value X belonging to Enum.ScrollingDirection." },
    { key = "Enum.ScrollingDirection.Y", cat = "Enum.ScrollingDirection", kind = "enum", sig = "Enum.ScrollingDirection.Y", ret = "Enum.ScrollingDirection", dep = false, repl = "", doc = "Official Roblox enumeration value Y belonging to Enum.ScrollingDirection." },
    { key = "Enum.ScrollingDirection.XY", cat = "Enum.ScrollingDirection", kind = "enum", sig = "Enum.ScrollingDirection.XY", ret = "Enum.ScrollingDirection", dep = false, repl = "", doc = "Official Roblox enumeration value XY belonging to Enum.ScrollingDirection." },
    { key = "Enum.UIStrokeApplyMode.Contextual", cat = "Enum.UIStrokeApplyMode", kind = "enum", sig = "Enum.UIStrokeApplyMode.Contextual", ret = "Enum.UIStrokeApplyMode", dep = false, repl = "", doc = "Official Roblox enumeration value Contextual belonging to Enum.UIStrokeApplyMode." },
    { key = "Enum.UIStrokeApplyMode.Border", cat = "Enum.UIStrokeApplyMode", kind = "enum", sig = "Enum.UIStrokeApplyMode.Border", ret = "Enum.UIStrokeApplyMode", dep = false, repl = "", doc = "Official Roblox enumeration value Border belonging to Enum.UIStrokeApplyMode." },
    { key = "Enum.ZIndexBehavior.Global", cat = "Enum.ZIndexBehavior", kind = "enum", sig = "Enum.ZIndexBehavior.Global", ret = "Enum.ZIndexBehavior", dep = false, repl = "", doc = "Official Roblox enumeration value Global belonging to Enum.ZIndexBehavior." },
    { key = "Enum.ZIndexBehavior.Sibling", cat = "Enum.ZIndexBehavior", kind = "enum", sig = "Enum.ZIndexBehavior.Sibling", ret = "Enum.ZIndexBehavior", dep = false, repl = "", doc = "Official Roblox enumeration value Sibling belonging to Enum.ZIndexBehavior." },
    { key = "Enum.ThumbnailType.HeadShot", cat = "Enum.ThumbnailType", kind = "enum", sig = "Enum.ThumbnailType.HeadShot", ret = "Enum.ThumbnailType", dep = false, repl = "", doc = "Official Roblox enumeration value HeadShot belonging to Enum.ThumbnailType." },
    { key = "Enum.ThumbnailType.AvatarBust", cat = "Enum.ThumbnailType", kind = "enum", sig = "Enum.ThumbnailType.AvatarBust", ret = "Enum.ThumbnailType", dep = false, repl = "", doc = "Official Roblox enumeration value AvatarBust belonging to Enum.ThumbnailType." },
    { key = "Enum.ThumbnailType.AvatarThumbnail", cat = "Enum.ThumbnailType", kind = "enum", sig = "Enum.ThumbnailType.AvatarThumbnail", ret = "Enum.ThumbnailType", dep = false, repl = "", doc = "Official Roblox enumeration value AvatarThumbnail belonging to Enum.ThumbnailType." },
    { key = "Enum.ThumbnailSize.Size48x48", cat = "Enum.ThumbnailSize", kind = "enum", sig = "Enum.ThumbnailSize.Size48x48", ret = "Enum.ThumbnailSize", dep = false, repl = "", doc = "Official Roblox enumeration value Size48x48 belonging to Enum.ThumbnailSize." },
    { key = "Enum.ThumbnailSize.Size60x60", cat = "Enum.ThumbnailSize", kind = "enum", sig = "Enum.ThumbnailSize.Size60x60", ret = "Enum.ThumbnailSize", dep = false, repl = "", doc = "Official Roblox enumeration value Size60x60 belonging to Enum.ThumbnailSize." },
    { key = "Enum.ThumbnailSize.Size100x100", cat = "Enum.ThumbnailSize", kind = "enum", sig = "Enum.ThumbnailSize.Size100x100", ret = "Enum.ThumbnailSize", dep = false, repl = "", doc = "Official Roblox enumeration value Size100x100 belonging to Enum.ThumbnailSize." },
    { key = "Enum.ThumbnailSize.Size150x150", cat = "Enum.ThumbnailSize", kind = "enum", sig = "Enum.ThumbnailSize.Size150x150", ret = "Enum.ThumbnailSize", dep = false, repl = "", doc = "Official Roblox enumeration value Size150x150 belonging to Enum.ThumbnailSize." },
    { key = "Enum.ThumbnailSize.Size180x180", cat = "Enum.ThumbnailSize", kind = "enum", sig = "Enum.ThumbnailSize.Size180x180", ret = "Enum.ThumbnailSize", dep = false, repl = "", doc = "Official Roblox enumeration value Size180x180 belonging to Enum.ThumbnailSize." },
    { key = "Enum.ThumbnailSize.Size352x352", cat = "Enum.ThumbnailSize", kind = "enum", sig = "Enum.ThumbnailSize.Size352x352", ret = "Enum.ThumbnailSize", dep = false, repl = "", doc = "Official Roblox enumeration value Size352x352 belonging to Enum.ThumbnailSize." },
    { key = "Enum.ThumbnailSize.Size420x420", cat = "Enum.ThumbnailSize", kind = "enum", sig = "Enum.ThumbnailSize.Size420x420", ret = "Enum.ThumbnailSize", dep = false, repl = "", doc = "Official Roblox enumeration value Size420x420 belonging to Enum.ThumbnailSize." },
    { key = "Enum.RaycastFilterType.Exclude", cat = "Enum.RaycastFilterType", kind = "enum", sig = "Enum.RaycastFilterType.Exclude", ret = "Enum.RaycastFilterType", dep = false, repl = "", doc = "Official Roblox enumeration value Exclude belonging to Enum.RaycastFilterType." },
    { key = "Enum.RaycastFilterType.Include", cat = "Enum.RaycastFilterType", kind = "enum", sig = "Enum.RaycastFilterType.Include", ret = "Enum.RaycastFilterType", dep = false, repl = "", doc = "Official Roblox enumeration value Include belonging to Enum.RaycastFilterType." },
    { key = "Enum.HighlightDepthMode.AlwaysOnTop", cat = "Enum.HighlightDepthMode", kind = "enum", sig = "Enum.HighlightDepthMode.AlwaysOnTop", ret = "Enum.HighlightDepthMode", dep = false, repl = "", doc = "Official Roblox enumeration value AlwaysOnTop belonging to Enum.HighlightDepthMode." },
    { key = "Enum.HighlightDepthMode.Occluded", cat = "Enum.HighlightDepthMode", kind = "enum", sig = "Enum.HighlightDepthMode.Occluded", ret = "Enum.HighlightDepthMode", dep = false, repl = "", doc = "Official Roblox enumeration value Occluded belonging to Enum.HighlightDepthMode." },
    { key = "Enum.ScreenInsets.None", cat = "Enum.ScreenInsets", kind = "enum", sig = "Enum.ScreenInsets.None", ret = "Enum.ScreenInsets", dep = false, repl = "", doc = "Official Roblox enumeration value None belonging to Enum.ScreenInsets." },
    { key = "Enum.ScreenInsets.DeviceSafeInsets", cat = "Enum.ScreenInsets", kind = "enum", sig = "Enum.ScreenInsets.DeviceSafeInsets", ret = "Enum.ScreenInsets", dep = false, repl = "", doc = "Official Roblox enumeration value DeviceSafeInsets belonging to Enum.ScreenInsets." },
    { key = "Enum.ScreenInsets.CoreUISafeInsets", cat = "Enum.ScreenInsets", kind = "enum", sig = "Enum.ScreenInsets.CoreUISafeInsets", ret = "Enum.ScreenInsets", dep = false, repl = "", doc = "Official Roblox enumeration value CoreUISafeInsets belonging to Enum.ScreenInsets." },
    { key = "Enum.ScreenInsets.TopbarSafeInsets", cat = "Enum.ScreenInsets", kind = "enum", sig = "Enum.ScreenInsets.TopbarSafeInsets", ret = "Enum.ScreenInsets", dep = false, repl = "", doc = "Official Roblox enumeration value TopbarSafeInsets belonging to Enum.ScreenInsets." },
    { key = "Enum.NormalId.Right", cat = "Enum.NormalId", kind = "enum", sig = "Enum.NormalId.Right", ret = "Enum.NormalId", dep = false, repl = "", doc = "Official Roblox enumeration value Right belonging to Enum.NormalId." },
    { key = "Enum.NormalId.Top", cat = "Enum.NormalId", kind = "enum", sig = "Enum.NormalId.Top", ret = "Enum.NormalId", dep = false, repl = "", doc = "Official Roblox enumeration value Top belonging to Enum.NormalId." },
    { key = "Enum.NormalId.Back", cat = "Enum.NormalId", kind = "enum", sig = "Enum.NormalId.Back", ret = "Enum.NormalId", dep = false, repl = "", doc = "Official Roblox enumeration value Back belonging to Enum.NormalId." },
    { key = "Enum.NormalId.Left", cat = "Enum.NormalId", kind = "enum", sig = "Enum.NormalId.Left", ret = "Enum.NormalId", dep = false, repl = "", doc = "Official Roblox enumeration value Left belonging to Enum.NormalId." },
    { key = "Enum.NormalId.Bottom", cat = "Enum.NormalId", kind = "enum", sig = "Enum.NormalId.Bottom", ret = "Enum.NormalId", dep = false, repl = "", doc = "Official Roblox enumeration value Bottom belonging to Enum.NormalId." },
    { key = "Enum.NormalId.Front", cat = "Enum.NormalId", kind = "enum", sig = "Enum.NormalId.Front", ret = "Enum.NormalId", dep = false, repl = "", doc = "Official Roblox enumeration value Front belonging to Enum.NormalId." },
    { key = "Enum.Axis.X", cat = "Enum.Axis", kind = "enum", sig = "Enum.Axis.X", ret = "Enum.Axis", dep = false, repl = "", doc = "Official Roblox enumeration value X belonging to Enum.Axis." },
    { key = "Enum.Axis.Y", cat = "Enum.Axis", kind = "enum", sig = "Enum.Axis.Y", ret = "Enum.Axis", dep = false, repl = "", doc = "Official Roblox enumeration value Y belonging to Enum.Axis." },
    { key = "Enum.Axis.Z", cat = "Enum.Axis", kind = "enum", sig = "Enum.Axis.Z", ret = "Enum.Axis", dep = false, repl = "", doc = "Official Roblox enumeration value Z belonging to Enum.Axis." },
    { key = "Enum.PartType.Ball", cat = "Enum.PartType", kind = "enum", sig = "Enum.PartType.Ball", ret = "Enum.PartType", dep = false, repl = "", doc = "Official Roblox enumeration value Ball belonging to Enum.PartType." },
    { key = "Enum.PartType.Block", cat = "Enum.PartType", kind = "enum", sig = "Enum.PartType.Block", ret = "Enum.PartType", dep = false, repl = "", doc = "Official Roblox enumeration value Block belonging to Enum.PartType." },
    { key = "Enum.PartType.Cylinder", cat = "Enum.PartType", kind = "enum", sig = "Enum.PartType.Cylinder", ret = "Enum.PartType", dep = false, repl = "", doc = "Official Roblox enumeration value Cylinder belonging to Enum.PartType." },
    { key = "Enum.PartType.Wedge", cat = "Enum.PartType", kind = "enum", sig = "Enum.PartType.Wedge", ret = "Enum.PartType", dep = false, repl = "", doc = "Official Roblox enumeration value Wedge belonging to Enum.PartType." },
    { key = "Enum.PartType.CornerWedge", cat = "Enum.PartType", kind = "enum", sig = "Enum.PartType.CornerWedge", ret = "Enum.PartType", dep = false, repl = "", doc = "Official Roblox enumeration value CornerWedge belonging to Enum.PartType." },
    { key = "Enum.RenderPriority.First", cat = "Enum.RenderPriority", kind = "enum", sig = "Enum.RenderPriority.First", ret = "Enum.RenderPriority", dep = false, repl = "", doc = "Official Roblox enumeration value First belonging to Enum.RenderPriority." },
    { key = "Enum.RenderPriority.Input", cat = "Enum.RenderPriority", kind = "enum", sig = "Enum.RenderPriority.Input", ret = "Enum.RenderPriority", dep = false, repl = "", doc = "Official Roblox enumeration value Input belonging to Enum.RenderPriority." },
    { key = "Enum.RenderPriority.Camera", cat = "Enum.RenderPriority", kind = "enum", sig = "Enum.RenderPriority.Camera", ret = "Enum.RenderPriority", dep = false, repl = "", doc = "Official Roblox enumeration value Camera belonging to Enum.RenderPriority." },
    { key = "Enum.RenderPriority.Character", cat = "Enum.RenderPriority", kind = "enum", sig = "Enum.RenderPriority.Character", ret = "Enum.RenderPriority", dep = false, repl = "", doc = "Official Roblox enumeration value Character belonging to Enum.RenderPriority." },
    { key = "Enum.RenderPriority.Last", cat = "Enum.RenderPriority", kind = "enum", sig = "Enum.RenderPriority.Last", ret = "Enum.RenderPriority", dep = false, repl = "", doc = "Official Roblox enumeration value Last belonging to Enum.RenderPriority." },
    { key = "Frame.Active", cat = "Frame", kind = "property", sig = "Frame.Active: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox Frame property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "Frame.AnchorPoint", cat = "Frame", kind = "property", sig = "Frame.AnchorPoint: Vector2", ret = "Vector2", dep = false, repl = "", doc = "Roblox Frame property storing a Vector2 value controlling layout, styling, or interaction behavior." },
    { key = "Frame.AutomaticSize", cat = "Frame", kind = "property", sig = "Frame.AutomaticSize: Enum.AutomaticSize", ret = "Enum.AutomaticSize", dep = false, repl = "", doc = "Roblox Frame property storing a Enum.AutomaticSize value controlling layout, styling, or interaction behavior." },
    { key = "Frame.BackgroundColor3", cat = "Frame", kind = "property", sig = "Frame.BackgroundColor3: Color3", ret = "Color3", dep = false, repl = "", doc = "Roblox Frame property storing a Color3 value controlling layout, styling, or interaction behavior." },
    { key = "Frame.BackgroundTransparency", cat = "Frame", kind = "property", sig = "Frame.BackgroundTransparency: number", ret = "number", dep = false, repl = "", doc = "Roblox Frame property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "Frame.BorderColor3", cat = "Frame", kind = "property", sig = "Frame.BorderColor3: Color3", ret = "Color3", dep = false, repl = "", doc = "Roblox Frame property storing a Color3 value controlling layout, styling, or interaction behavior." },
    { key = "Frame.BorderMode", cat = "Frame", kind = "property", sig = "Frame.BorderMode: Enum.BorderMode", ret = "Enum.BorderMode", dep = false, repl = "", doc = "Roblox Frame property storing a Enum.BorderMode value controlling layout, styling, or interaction behavior." },
    { key = "Frame.BorderSizePixel", cat = "Frame", kind = "property", sig = "Frame.BorderSizePixel: number", ret = "number", dep = false, repl = "", doc = "Roblox Frame property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "Frame.ClipsDescendants", cat = "Frame", kind = "property", sig = "Frame.ClipsDescendants: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox Frame property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "Frame.LayoutOrder", cat = "Frame", kind = "property", sig = "Frame.LayoutOrder: number", ret = "number", dep = false, repl = "", doc = "Roblox Frame property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "Frame.Position", cat = "Frame", kind = "property", sig = "Frame.Position: UDim2", ret = "UDim2", dep = false, repl = "", doc = "Roblox Frame property storing a UDim2 value controlling layout, styling, or interaction behavior." },
    { key = "Frame.Rotation", cat = "Frame", kind = "property", sig = "Frame.Rotation: number", ret = "number", dep = false, repl = "", doc = "Roblox Frame property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "Frame.Selectable", cat = "Frame", kind = "property", sig = "Frame.Selectable: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox Frame property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "Frame.Size", cat = "Frame", kind = "property", sig = "Frame.Size: UDim2", ret = "UDim2", dep = false, repl = "", doc = "Roblox Frame property storing a UDim2 value controlling layout, styling, or interaction behavior." },
    { key = "Frame.SizeConstraint", cat = "Frame", kind = "property", sig = "Frame.SizeConstraint: Enum.SizeConstraint", ret = "Enum.SizeConstraint", dep = false, repl = "", doc = "Roblox Frame property storing a Enum.SizeConstraint value controlling layout, styling, or interaction behavior." },
    { key = "Frame.Visible", cat = "Frame", kind = "property", sig = "Frame.Visible: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox Frame property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "Frame.ZIndex", cat = "Frame", kind = "property", sig = "Frame.ZIndex: number", ret = "number", dep = false, repl = "", doc = "Roblox Frame property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.Font", cat = "TextLabel", kind = "property", sig = "TextLabel.Font: Enum.Font", ret = "Enum.Font", dep = false, repl = "", doc = "Roblox TextLabel property storing a Enum.Font value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.FontFace", cat = "TextLabel", kind = "property", sig = "TextLabel.FontFace: Font", ret = "Font", dep = false, repl = "", doc = "Roblox TextLabel property storing a Font value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.LineHeight", cat = "TextLabel", kind = "property", sig = "TextLabel.LineHeight: number", ret = "number", dep = false, repl = "", doc = "Roblox TextLabel property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.MaxVisibleGraphemes", cat = "TextLabel", kind = "property", sig = "TextLabel.MaxVisibleGraphemes: number", ret = "number", dep = false, repl = "", doc = "Roblox TextLabel property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.RichText", cat = "TextLabel", kind = "property", sig = "TextLabel.RichText: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextLabel property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.Text", cat = "TextLabel", kind = "property", sig = "TextLabel.Text: string", ret = "string", dep = false, repl = "", doc = "Roblox TextLabel property storing a string value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.TextColor3", cat = "TextLabel", kind = "property", sig = "TextLabel.TextColor3: Color3", ret = "Color3", dep = false, repl = "", doc = "Roblox TextLabel property storing a Color3 value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.TextScaled", cat = "TextLabel", kind = "property", sig = "TextLabel.TextScaled: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextLabel property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.TextSize", cat = "TextLabel", kind = "property", sig = "TextLabel.TextSize: number", ret = "number", dep = false, repl = "", doc = "Roblox TextLabel property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.TextStrokeColor3", cat = "TextLabel", kind = "property", sig = "TextLabel.TextStrokeColor3: Color3", ret = "Color3", dep = false, repl = "", doc = "Roblox TextLabel property storing a Color3 value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.TextStrokeTransparency", cat = "TextLabel", kind = "property", sig = "TextLabel.TextStrokeTransparency: number", ret = "number", dep = false, repl = "", doc = "Roblox TextLabel property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.TextTransparency", cat = "TextLabel", kind = "property", sig = "TextLabel.TextTransparency: number", ret = "number", dep = false, repl = "", doc = "Roblox TextLabel property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.TextTruncate", cat = "TextLabel", kind = "property", sig = "TextLabel.TextTruncate: Enum.TextTruncate", ret = "Enum.TextTruncate", dep = false, repl = "", doc = "Roblox TextLabel property storing a Enum.TextTruncate value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.TextWrapped", cat = "TextLabel", kind = "property", sig = "TextLabel.TextWrapped: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextLabel property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.TextXAlignment", cat = "TextLabel", kind = "property", sig = "TextLabel.TextXAlignment: Enum.TextXAlignment", ret = "Enum.TextXAlignment", dep = false, repl = "", doc = "Roblox TextLabel property storing a Enum.TextXAlignment value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.TextYAlignment", cat = "TextLabel", kind = "property", sig = "TextLabel.TextYAlignment: Enum.TextYAlignment", ret = "Enum.TextYAlignment", dep = false, repl = "", doc = "Roblox TextLabel property storing a Enum.TextYAlignment value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.AnchorPoint", cat = "TextLabel", kind = "property", sig = "TextLabel.AnchorPoint: Vector2", ret = "Vector2", dep = false, repl = "", doc = "Roblox TextLabel property storing a Vector2 value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.Position", cat = "TextLabel", kind = "property", sig = "TextLabel.Position: UDim2", ret = "UDim2", dep = false, repl = "", doc = "Roblox TextLabel property storing a UDim2 value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.Size", cat = "TextLabel", kind = "property", sig = "TextLabel.Size: UDim2", ret = "UDim2", dep = false, repl = "", doc = "Roblox TextLabel property storing a UDim2 value controlling layout, styling, or interaction behavior." },
    { key = "TextLabel.BackgroundTransparency", cat = "TextLabel", kind = "property", sig = "TextLabel.BackgroundTransparency: number", ret = "number", dep = false, repl = "", doc = "Roblox TextLabel property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.AutoButtonColor", cat = "TextButton", kind = "property", sig = "TextButton.AutoButtonColor: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextButton property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.Font", cat = "TextButton", kind = "property", sig = "TextButton.Font: Enum.Font", ret = "Enum.Font", dep = false, repl = "", doc = "Roblox TextButton property storing a Enum.Font value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.Modal", cat = "TextButton", kind = "property", sig = "TextButton.Modal: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextButton property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.RichText", cat = "TextButton", kind = "property", sig = "TextButton.RichText: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextButton property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.Selected", cat = "TextButton", kind = "property", sig = "TextButton.Selected: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextButton property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.Text", cat = "TextButton", kind = "property", sig = "TextButton.Text: string", ret = "string", dep = false, repl = "", doc = "Roblox TextButton property storing a string value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.TextColor3", cat = "TextButton", kind = "property", sig = "TextButton.TextColor3: Color3", ret = "Color3", dep = false, repl = "", doc = "Roblox TextButton property storing a Color3 value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.TextScaled", cat = "TextButton", kind = "property", sig = "TextButton.TextScaled: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextButton property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.TextSize", cat = "TextButton", kind = "property", sig = "TextButton.TextSize: number", ret = "number", dep = false, repl = "", doc = "Roblox TextButton property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.TextWrapped", cat = "TextButton", kind = "property", sig = "TextButton.TextWrapped: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextButton property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.TextXAlignment", cat = "TextButton", kind = "property", sig = "TextButton.TextXAlignment: Enum.TextXAlignment", ret = "Enum.TextXAlignment", dep = false, repl = "", doc = "Roblox TextButton property storing a Enum.TextXAlignment value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.TextYAlignment", cat = "TextButton", kind = "property", sig = "TextButton.TextYAlignment: Enum.TextYAlignment", ret = "Enum.TextYAlignment", dep = false, repl = "", doc = "Roblox TextButton property storing a Enum.TextYAlignment value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.AnchorPoint", cat = "TextButton", kind = "property", sig = "TextButton.AnchorPoint: Vector2", ret = "Vector2", dep = false, repl = "", doc = "Roblox TextButton property storing a Vector2 value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.BackgroundColor3", cat = "TextButton", kind = "property", sig = "TextButton.BackgroundColor3: Color3", ret = "Color3", dep = false, repl = "", doc = "Roblox TextButton property storing a Color3 value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.BackgroundTransparency", cat = "TextButton", kind = "property", sig = "TextButton.BackgroundTransparency: number", ret = "number", dep = false, repl = "", doc = "Roblox TextButton property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.Position", cat = "TextButton", kind = "property", sig = "TextButton.Position: UDim2", ret = "UDim2", dep = false, repl = "", doc = "Roblox TextButton property storing a UDim2 value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.Size", cat = "TextButton", kind = "property", sig = "TextButton.Size: UDim2", ret = "UDim2", dep = false, repl = "", doc = "Roblox TextButton property storing a UDim2 value controlling layout, styling, or interaction behavior." },
    { key = "TextButton.Visible", cat = "TextButton", kind = "property", sig = "TextButton.Visible: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextButton property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.ClearTextOnFocus", cat = "TextBox", kind = "property", sig = "TextBox.ClearTextOnFocus: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextBox property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.CursorPosition", cat = "TextBox", kind = "property", sig = "TextBox.CursorPosition: number", ret = "number", dep = false, repl = "", doc = "Roblox TextBox property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.Font", cat = "TextBox", kind = "property", sig = "TextBox.Font: Enum.Font", ret = "Enum.Font", dep = false, repl = "", doc = "Roblox TextBox property storing a Enum.Font value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.MultiLine", cat = "TextBox", kind = "property", sig = "TextBox.MultiLine: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextBox property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.PlaceholderColor3", cat = "TextBox", kind = "property", sig = "TextBox.PlaceholderColor3: Color3", ret = "Color3", dep = false, repl = "", doc = "Roblox TextBox property storing a Color3 value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.PlaceholderText", cat = "TextBox", kind = "property", sig = "TextBox.PlaceholderText: string", ret = "string", dep = false, repl = "", doc = "Roblox TextBox property storing a string value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.RichText", cat = "TextBox", kind = "property", sig = "TextBox.RichText: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextBox property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.SelectionStart", cat = "TextBox", kind = "property", sig = "TextBox.SelectionStart: number", ret = "number", dep = false, repl = "", doc = "Roblox TextBox property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.ShowNativeInput", cat = "TextBox", kind = "property", sig = "TextBox.ShowNativeInput: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextBox property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.Text", cat = "TextBox", kind = "property", sig = "TextBox.Text: string", ret = "string", dep = false, repl = "", doc = "Roblox TextBox property storing a string value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.TextColor3", cat = "TextBox", kind = "property", sig = "TextBox.TextColor3: Color3", ret = "Color3", dep = false, repl = "", doc = "Roblox TextBox property storing a Color3 value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.TextEditable", cat = "TextBox", kind = "property", sig = "TextBox.TextEditable: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextBox property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.TextSize", cat = "TextBox", kind = "property", sig = "TextBox.TextSize: number", ret = "number", dep = false, repl = "", doc = "Roblox TextBox property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.TextTruncate", cat = "TextBox", kind = "property", sig = "TextBox.TextTruncate: Enum.TextTruncate", ret = "Enum.TextTruncate", dep = false, repl = "", doc = "Roblox TextBox property storing a Enum.TextTruncate value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.TextWrapped", cat = "TextBox", kind = "property", sig = "TextBox.TextWrapped: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox TextBox property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.TextXAlignment", cat = "TextBox", kind = "property", sig = "TextBox.TextXAlignment: Enum.TextXAlignment", ret = "Enum.TextXAlignment", dep = false, repl = "", doc = "Roblox TextBox property storing a Enum.TextXAlignment value controlling layout, styling, or interaction behavior." },
    { key = "TextBox.TextYAlignment", cat = "TextBox", kind = "property", sig = "TextBox.TextYAlignment: Enum.TextYAlignment", ret = "Enum.TextYAlignment", dep = false, repl = "", doc = "Roblox TextBox property storing a Enum.TextYAlignment value controlling layout, styling, or interaction behavior." },
    { key = "ScrollingFrame.AutomaticCanvasSize", cat = "ScrollingFrame", kind = "property", sig = "ScrollingFrame.AutomaticCanvasSize: Enum.AutomaticSize", ret = "Enum.AutomaticSize", dep = false, repl = "", doc = "Roblox ScrollingFrame property storing a Enum.AutomaticSize value controlling layout, styling, or interaction behavior." },
    { key = "ScrollingFrame.BottomImage", cat = "ScrollingFrame", kind = "property", sig = "ScrollingFrame.BottomImage: string", ret = "string", dep = false, repl = "", doc = "Roblox ScrollingFrame property storing a string value controlling layout, styling, or interaction behavior." },
    { key = "ScrollingFrame.CanvasPosition", cat = "ScrollingFrame", kind = "property", sig = "ScrollingFrame.CanvasPosition: Vector2", ret = "Vector2", dep = false, repl = "", doc = "Roblox ScrollingFrame property storing a Vector2 value controlling layout, styling, or interaction behavior." },
    { key = "ScrollingFrame.CanvasSize", cat = "ScrollingFrame", kind = "property", sig = "ScrollingFrame.CanvasSize: UDim2", ret = "UDim2", dep = false, repl = "", doc = "Roblox ScrollingFrame property storing a UDim2 value controlling layout, styling, or interaction behavior." },
    { key = "ScrollingFrame.ElasticBehavior", cat = "ScrollingFrame", kind = "property", sig = "ScrollingFrame.ElasticBehavior: Enum.ElasticBehavior", ret = "Enum.ElasticBehavior", dep = false, repl = "", doc = "Roblox ScrollingFrame property storing a Enum.ElasticBehavior value controlling layout, styling, or interaction behavior." },
    { key = "ScrollingFrame.HorizontalScrollBarInset", cat = "ScrollingFrame", kind = "property", sig = "ScrollingFrame.HorizontalScrollBarInset: Enum.ScrollBarInset", ret = "Enum.ScrollBarInset", dep = false, repl = "", doc = "Roblox ScrollingFrame property storing a Enum.ScrollBarInset value controlling layout, styling, or interaction behavior." },
    { key = "ScrollingFrame.MidImage", cat = "ScrollingFrame", kind = "property", sig = "ScrollingFrame.MidImage: string", ret = "string", dep = false, repl = "", doc = "Roblox ScrollingFrame property storing a string value controlling layout, styling, or interaction behavior." },
    { key = "ScrollingFrame.ScrollBarImageColor3", cat = "ScrollingFrame", kind = "property", sig = "ScrollingFrame.ScrollBarImageColor3: Color3", ret = "Color3", dep = false, repl = "", doc = "Roblox ScrollingFrame property storing a Color3 value controlling layout, styling, or interaction behavior." },
    { key = "ScrollingFrame.ScrollBarImageTransparency", cat = "ScrollingFrame", kind = "property", sig = "ScrollingFrame.ScrollBarImageTransparency: number", ret = "number", dep = false, repl = "", doc = "Roblox ScrollingFrame property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "ScrollingFrame.ScrollBarThickness", cat = "ScrollingFrame", kind = "property", sig = "ScrollingFrame.ScrollBarThickness: number", ret = "number", dep = false, repl = "", doc = "Roblox ScrollingFrame property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "ScrollingFrame.ScrollingDirection", cat = "ScrollingFrame", kind = "property", sig = "ScrollingFrame.ScrollingDirection: Enum.ScrollingDirection", ret = "Enum.ScrollingDirection", dep = false, repl = "", doc = "Roblox ScrollingFrame property storing a Enum.ScrollingDirection value controlling layout, styling, or interaction behavior." },
    { key = "ScrollingFrame.ScrollingEnabled", cat = "ScrollingFrame", kind = "property", sig = "ScrollingFrame.ScrollingEnabled: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox ScrollingFrame property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "ScrollingFrame.TopImage", cat = "ScrollingFrame", kind = "property", sig = "ScrollingFrame.TopImage: string", ret = "string", dep = false, repl = "", doc = "Roblox ScrollingFrame property storing a string value controlling layout, styling, or interaction behavior." },
    { key = "ScrollingFrame.VerticalScrollBarInset", cat = "ScrollingFrame", kind = "property", sig = "ScrollingFrame.VerticalScrollBarInset: Enum.ScrollBarInset", ret = "Enum.ScrollBarInset", dep = false, repl = "", doc = "Roblox ScrollingFrame property storing a Enum.ScrollBarInset value controlling layout, styling, or interaction behavior." },
    { key = "ImageLabel.Image", cat = "ImageLabel", kind = "property", sig = "ImageLabel.Image: string", ret = "string", dep = false, repl = "", doc = "Roblox ImageLabel property storing a string value controlling layout, styling, or interaction behavior." },
    { key = "ImageLabel.ImageColor3", cat = "ImageLabel", kind = "property", sig = "ImageLabel.ImageColor3: Color3", ret = "Color3", dep = false, repl = "", doc = "Roblox ImageLabel property storing a Color3 value controlling layout, styling, or interaction behavior." },
    { key = "ImageLabel.ImageRectOffset", cat = "ImageLabel", kind = "property", sig = "ImageLabel.ImageRectOffset: Vector2", ret = "Vector2", dep = false, repl = "", doc = "Roblox ImageLabel property storing a Vector2 value controlling layout, styling, or interaction behavior." },
    { key = "ImageLabel.ImageRectSize", cat = "ImageLabel", kind = "property", sig = "ImageLabel.ImageRectSize: Vector2", ret = "Vector2", dep = false, repl = "", doc = "Roblox ImageLabel property storing a Vector2 value controlling layout, styling, or interaction behavior." },
    { key = "ImageLabel.ImageTransparency", cat = "ImageLabel", kind = "property", sig = "ImageLabel.ImageTransparency: number", ret = "number", dep = false, repl = "", doc = "Roblox ImageLabel property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "ImageLabel.ResampleMode", cat = "ImageLabel", kind = "property", sig = "ImageLabel.ResampleMode: Enum.ResamplerMode", ret = "Enum.ResamplerMode", dep = false, repl = "", doc = "Roblox ImageLabel property storing a Enum.ResamplerMode value controlling layout, styling, or interaction behavior." },
    { key = "ImageLabel.ScaleType", cat = "ImageLabel", kind = "property", sig = "ImageLabel.ScaleType: Enum.ScaleType", ret = "Enum.ScaleType", dep = false, repl = "", doc = "Roblox ImageLabel property storing a Enum.ScaleType value controlling layout, styling, or interaction behavior." },
    { key = "ImageLabel.SliceCenter", cat = "ImageLabel", kind = "property", sig = "ImageLabel.SliceCenter: Rect", ret = "Rect", dep = false, repl = "", doc = "Roblox ImageLabel property storing a Rect value controlling layout, styling, or interaction behavior." },
    { key = "ImageLabel.SliceScale", cat = "ImageLabel", kind = "property", sig = "ImageLabel.SliceScale: number", ret = "number", dep = false, repl = "", doc = "Roblox ImageLabel property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "ImageLabel.TileSize", cat = "ImageLabel", kind = "property", sig = "ImageLabel.TileSize: UDim2", ret = "UDim2", dep = false, repl = "", doc = "Roblox ImageLabel property storing a UDim2 value controlling layout, styling, or interaction behavior." },
    { key = "ImageButton.AutoButtonColor", cat = "ImageButton", kind = "property", sig = "ImageButton.AutoButtonColor: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox ImageButton property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "ImageButton.HoverImage", cat = "ImageButton", kind = "property", sig = "ImageButton.HoverImage: string", ret = "string", dep = false, repl = "", doc = "Roblox ImageButton property storing a string value controlling layout, styling, or interaction behavior." },
    { key = "ImageButton.Image", cat = "ImageButton", kind = "property", sig = "ImageButton.Image: string", ret = "string", dep = false, repl = "", doc = "Roblox ImageButton property storing a string value controlling layout, styling, or interaction behavior." },
    { key = "ImageButton.ImageColor3", cat = "ImageButton", kind = "property", sig = "ImageButton.ImageColor3: Color3", ret = "Color3", dep = false, repl = "", doc = "Roblox ImageButton property storing a Color3 value controlling layout, styling, or interaction behavior." },
    { key = "ImageButton.ImageTransparency", cat = "ImageButton", kind = "property", sig = "ImageButton.ImageTransparency: number", ret = "number", dep = false, repl = "", doc = "Roblox ImageButton property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "ImageButton.PressedImage", cat = "ImageButton", kind = "property", sig = "ImageButton.PressedImage: string", ret = "string", dep = false, repl = "", doc = "Roblox ImageButton property storing a string value controlling layout, styling, or interaction behavior." },
    { key = "ImageButton.ScaleType", cat = "ImageButton", kind = "property", sig = "ImageButton.ScaleType: Enum.ScaleType", ret = "Enum.ScaleType", dep = false, repl = "", doc = "Roblox ImageButton property storing a Enum.ScaleType value controlling layout, styling, or interaction behavior." },
    { key = "ImageButton.SliceCenter", cat = "ImageButton", kind = "property", sig = "ImageButton.SliceCenter: Rect", ret = "Rect", dep = false, repl = "", doc = "Roblox ImageButton property storing a Rect value controlling layout, styling, or interaction behavior." },
    { key = "UICorner.CornerRadius", cat = "UICorner", kind = "property", sig = "UICorner.CornerRadius: UDim", ret = "UDim", dep = false, repl = "", doc = "Roblox UICorner property storing a UDim value controlling layout, styling, or interaction behavior." },
    { key = "UIStroke.ApplyStrokeMode", cat = "UIStroke", kind = "property", sig = "UIStroke.ApplyStrokeMode: Enum.ApplyStrokeMode", ret = "Enum.ApplyStrokeMode", dep = false, repl = "", doc = "Roblox UIStroke property storing a Enum.ApplyStrokeMode value controlling layout, styling, or interaction behavior." },
    { key = "UIStroke.Color", cat = "UIStroke", kind = "property", sig = "UIStroke.Color: Color3", ret = "Color3", dep = false, repl = "", doc = "Roblox UIStroke property storing a Color3 value controlling layout, styling, or interaction behavior." },
    { key = "UIStroke.Enabled", cat = "UIStroke", kind = "property", sig = "UIStroke.Enabled: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox UIStroke property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "UIStroke.LineJoinMode", cat = "UIStroke", kind = "property", sig = "UIStroke.LineJoinMode: Enum.LineJoinMode", ret = "Enum.LineJoinMode", dep = false, repl = "", doc = "Roblox UIStroke property storing a Enum.LineJoinMode value controlling layout, styling, or interaction behavior." },
    { key = "UIStroke.Thickness", cat = "UIStroke", kind = "property", sig = "UIStroke.Thickness: number", ret = "number", dep = false, repl = "", doc = "Roblox UIStroke property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "UIStroke.Transparency", cat = "UIStroke", kind = "property", sig = "UIStroke.Transparency: number", ret = "number", dep = false, repl = "", doc = "Roblox UIStroke property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "UIGradient.Color", cat = "UIGradient", kind = "property", sig = "UIGradient.Color: ColorSequence", ret = "ColorSequence", dep = false, repl = "", doc = "Roblox UIGradient property storing a ColorSequence value controlling layout, styling, or interaction behavior." },
    { key = "UIGradient.Enabled", cat = "UIGradient", kind = "property", sig = "UIGradient.Enabled: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox UIGradient property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "UIGradient.Offset", cat = "UIGradient", kind = "property", sig = "UIGradient.Offset: Vector2", ret = "Vector2", dep = false, repl = "", doc = "Roblox UIGradient property storing a Vector2 value controlling layout, styling, or interaction behavior." },
    { key = "UIGradient.Rotation", cat = "UIGradient", kind = "property", sig = "UIGradient.Rotation: number", ret = "number", dep = false, repl = "", doc = "Roblox UIGradient property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "UIGradient.Transparency", cat = "UIGradient", kind = "property", sig = "UIGradient.Transparency: NumberSequence", ret = "NumberSequence", dep = false, repl = "", doc = "Roblox UIGradient property storing a NumberSequence value controlling layout, styling, or interaction behavior." },
    { key = "UIPadding.PaddingBottom", cat = "UIPadding", kind = "property", sig = "UIPadding.PaddingBottom: UDim", ret = "UDim", dep = false, repl = "", doc = "Roblox UIPadding property storing a UDim value controlling layout, styling, or interaction behavior." },
    { key = "UIPadding.PaddingLeft", cat = "UIPadding", kind = "property", sig = "UIPadding.PaddingLeft: UDim", ret = "UDim", dep = false, repl = "", doc = "Roblox UIPadding property storing a UDim value controlling layout, styling, or interaction behavior." },
    { key = "UIPadding.PaddingRight", cat = "UIPadding", kind = "property", sig = "UIPadding.PaddingRight: UDim", ret = "UDim", dep = false, repl = "", doc = "Roblox UIPadding property storing a UDim value controlling layout, styling, or interaction behavior." },
    { key = "UIPadding.PaddingTop", cat = "UIPadding", kind = "property", sig = "UIPadding.PaddingTop: UDim", ret = "UDim", dep = false, repl = "", doc = "Roblox UIPadding property storing a UDim value controlling layout, styling, or interaction behavior." },
    { key = "UIListLayout.FillDirection", cat = "UIListLayout", kind = "property", sig = "UIListLayout.FillDirection: Enum.FillDirection", ret = "Enum.FillDirection", dep = false, repl = "", doc = "Roblox UIListLayout property storing a Enum.FillDirection value controlling layout, styling, or interaction behavior." },
    { key = "UIListLayout.HorizontalAlignment", cat = "UIListLayout", kind = "property", sig = "UIListLayout.HorizontalAlignment: Enum.HorizontalAlignment", ret = "Enum.HorizontalAlignment", dep = false, repl = "", doc = "Roblox UIListLayout property storing a Enum.HorizontalAlignment value controlling layout, styling, or interaction behavior." },
    { key = "UIListLayout.HorizontalFlex", cat = "UIListLayout", kind = "property", sig = "UIListLayout.HorizontalFlex: Enum.UIFlexAlignment", ret = "Enum.UIFlexAlignment", dep = false, repl = "", doc = "Roblox UIListLayout property storing a Enum.UIFlexAlignment value controlling layout, styling, or interaction behavior." },
    { key = "UIListLayout.Padding", cat = "UIListLayout", kind = "property", sig = "UIListLayout.Padding: UDim", ret = "UDim", dep = false, repl = "", doc = "Roblox UIListLayout property storing a UDim value controlling layout, styling, or interaction behavior." },
    { key = "UIListLayout.SortOrder", cat = "UIListLayout", kind = "property", sig = "UIListLayout.SortOrder: Enum.SortOrder", ret = "Enum.SortOrder", dep = false, repl = "", doc = "Roblox UIListLayout property storing a Enum.SortOrder value controlling layout, styling, or interaction behavior." },
    { key = "UIListLayout.VerticalAlignment", cat = "UIListLayout", kind = "property", sig = "UIListLayout.VerticalAlignment: Enum.VerticalAlignment", ret = "Enum.VerticalAlignment", dep = false, repl = "", doc = "Roblox UIListLayout property storing a Enum.VerticalAlignment value controlling layout, styling, or interaction behavior." },
    { key = "UIListLayout.VerticalFlex", cat = "UIListLayout", kind = "property", sig = "UIListLayout.VerticalFlex: Enum.UIFlexAlignment", ret = "Enum.UIFlexAlignment", dep = false, repl = "", doc = "Roblox UIListLayout property storing a Enum.UIFlexAlignment value controlling layout, styling, or interaction behavior." },
    { key = "UIListLayout.Wraps", cat = "UIListLayout", kind = "property", sig = "UIListLayout.Wraps: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox UIListLayout property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "UIGridLayout.CellPadding", cat = "UIGridLayout", kind = "property", sig = "UIGridLayout.CellPadding: UDim2", ret = "UDim2", dep = false, repl = "", doc = "Roblox UIGridLayout property storing a UDim2 value controlling layout, styling, or interaction behavior." },
    { key = "UIGridLayout.CellSize", cat = "UIGridLayout", kind = "property", sig = "UIGridLayout.CellSize: UDim2", ret = "UDim2", dep = false, repl = "", doc = "Roblox UIGridLayout property storing a UDim2 value controlling layout, styling, or interaction behavior." },
    { key = "UIGridLayout.FillDirection", cat = "UIGridLayout", kind = "property", sig = "UIGridLayout.FillDirection: Enum.FillDirection", ret = "Enum.FillDirection", dep = false, repl = "", doc = "Roblox UIGridLayout property storing a Enum.FillDirection value controlling layout, styling, or interaction behavior." },
    { key = "UIGridLayout.FillDirectionMaxCells", cat = "UIGridLayout", kind = "property", sig = "UIGridLayout.FillDirectionMaxCells: number", ret = "number", dep = false, repl = "", doc = "Roblox UIGridLayout property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "UIGridLayout.HorizontalAlignment", cat = "UIGridLayout", kind = "property", sig = "UIGridLayout.HorizontalAlignment: Enum.HorizontalAlignment", ret = "Enum.HorizontalAlignment", dep = false, repl = "", doc = "Roblox UIGridLayout property storing a Enum.HorizontalAlignment value controlling layout, styling, or interaction behavior." },
    { key = "UIGridLayout.SortOrder", cat = "UIGridLayout", kind = "property", sig = "UIGridLayout.SortOrder: Enum.SortOrder", ret = "Enum.SortOrder", dep = false, repl = "", doc = "Roblox UIGridLayout property storing a Enum.SortOrder value controlling layout, styling, or interaction behavior." },
    { key = "UIGridLayout.StartCorner", cat = "UIGridLayout", kind = "property", sig = "UIGridLayout.StartCorner: Enum.StartCorner", ret = "Enum.StartCorner", dep = false, repl = "", doc = "Roblox UIGridLayout property storing a Enum.StartCorner value controlling layout, styling, or interaction behavior." },
    { key = "UIGridLayout.VerticalAlignment", cat = "UIGridLayout", kind = "property", sig = "UIGridLayout.VerticalAlignment: Enum.VerticalAlignment", ret = "Enum.VerticalAlignment", dep = false, repl = "", doc = "Roblox UIGridLayout property storing a Enum.VerticalAlignment value controlling layout, styling, or interaction behavior." },
    { key = "UIScale.Scale", cat = "UIScale", kind = "property", sig = "UIScale.Scale: number", ret = "number", dep = false, repl = "", doc = "Roblox UIScale property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "UIAspectRatioConstraint.AspectRatio", cat = "UIAspectRatioConstraint", kind = "property", sig = "UIAspectRatioConstraint.AspectRatio: number", ret = "number", dep = false, repl = "", doc = "Roblox UIAspectRatioConstraint property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "UIAspectRatioConstraint.AspectType", cat = "UIAspectRatioConstraint", kind = "property", sig = "UIAspectRatioConstraint.AspectType: Enum.AspectType", ret = "Enum.AspectType", dep = false, repl = "", doc = "Roblox UIAspectRatioConstraint property storing a Enum.AspectType value controlling layout, styling, or interaction behavior." },
    { key = "UIAspectRatioConstraint.DominantAxis", cat = "UIAspectRatioConstraint", kind = "property", sig = "UIAspectRatioConstraint.DominantAxis: Enum.DominantAxis", ret = "Enum.DominantAxis", dep = false, repl = "", doc = "Roblox UIAspectRatioConstraint property storing a Enum.DominantAxis value controlling layout, styling, or interaction behavior." },
    { key = "ScreenGui.ClipToDeviceSafeArea", cat = "ScreenGui", kind = "property", sig = "ScreenGui.ClipToDeviceSafeArea: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox ScreenGui property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "ScreenGui.DisplayOrder", cat = "ScreenGui", kind = "property", sig = "ScreenGui.DisplayOrder: number", ret = "number", dep = false, repl = "", doc = "Roblox ScreenGui property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "ScreenGui.Enabled", cat = "ScreenGui", kind = "property", sig = "ScreenGui.Enabled: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox ScreenGui property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "ScreenGui.IgnoreGuiInset", cat = "ScreenGui", kind = "property", sig = "ScreenGui.IgnoreGuiInset: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox ScreenGui property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "ScreenGui.ResetOnSpawn", cat = "ScreenGui", kind = "property", sig = "ScreenGui.ResetOnSpawn: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox ScreenGui property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "ScreenGui.SafeAreaCompatibility", cat = "ScreenGui", kind = "property", sig = "ScreenGui.SafeAreaCompatibility: Enum.SafeAreaCompatibility", ret = "Enum.SafeAreaCompatibility", dep = false, repl = "", doc = "Roblox ScreenGui property storing a Enum.SafeAreaCompatibility value controlling layout, styling, or interaction behavior." },
    { key = "ScreenGui.ScreenInsets", cat = "ScreenGui", kind = "property", sig = "ScreenGui.ScreenInsets: Enum.ScreenInsets", ret = "Enum.ScreenInsets", dep = false, repl = "", doc = "Roblox ScreenGui property storing a Enum.ScreenInsets value controlling layout, styling, or interaction behavior." },
    { key = "ScreenGui.ZIndexBehavior", cat = "ScreenGui", kind = "property", sig = "ScreenGui.ZIndexBehavior: Enum.ZIndexBehavior", ret = "Enum.ZIndexBehavior", dep = false, repl = "", doc = "Roblox ScreenGui property storing a Enum.ZIndexBehavior value controlling layout, styling, or interaction behavior." },
    { key = "CanvasGroup.GroupColor3", cat = "CanvasGroup", kind = "property", sig = "CanvasGroup.GroupColor3: Color3", ret = "Color3", dep = false, repl = "", doc = "Roblox CanvasGroup property storing a Color3 value controlling layout, styling, or interaction behavior." },
    { key = "CanvasGroup.GroupTransparency", cat = "CanvasGroup", kind = "property", sig = "CanvasGroup.GroupTransparency: number", ret = "number", dep = false, repl = "", doc = "Roblox CanvasGroup property storing a number value controlling layout, styling, or interaction behavior." },
    { key = "CanvasGroup.ClipsDescendants", cat = "CanvasGroup", kind = "property", sig = "CanvasGroup.ClipsDescendants: boolean", ret = "boolean", dep = false, repl = "", doc = "Roblox CanvasGroup property storing a boolean value controlling layout, styling, or interaction behavior." },
    { key = "CanvasGroup.BackgroundColor3", cat = "CanvasGroup", kind = "property", sig = "CanvasGroup.BackgroundColor3: Color3", ret = "Color3", dep = false, repl = "", doc = "Roblox CanvasGroup property storing a Color3 value controlling layout, styling, or interaction behavior." },
    { key = "CanvasGroup.Size", cat = "CanvasGroup", kind = "property", sig = "CanvasGroup.Size: UDim2", ret = "UDim2", dep = false, repl = "", doc = "Roblox CanvasGroup property storing a UDim2 value controlling layout, styling, or interaction behavior." },
}

-- Fast search helper for `api <query>` in Termux and code-the-vscode autocomplete
local function SearchLuauAPI(query, maxResults)
    local q = string.lower(tostring(query or ""))
    local limit = maxResults or 10
    local hits = {}
    for _, e in ipairs(LuauAPIReference) do
        if q == "" or string.find(string.lower(e.key), q, 1, true) or string.find(string.lower(e.cat), q, 1, true) or string.find(string.lower(e.doc), q, 1, true) then
            table.insert(hits, e)
            if #hits >= limit then break end
        end
    end
    return hits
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
    for _, e in ipairs(LuauAPIReference) do add(e.key) end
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
    BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = Header,
})
local HamburgerIcon = Create("ImageLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(0, 22, 0, 22), BackgroundTransparency = 1,
    Image = VFS.Icons.MenuSheet, ScaleType = Enum.ScaleType.Fit,
    ImageRectSize = Vector2.new(VFS.Icons.CellW, VFS.Icons.CellH),
    ImageRectOffset = Vector2.new((VFS.Icons.Coords.Hamburger[1] - 1) * VFS.Icons.CellW, (VFS.Icons.Coords.Hamburger[2] - 1) * VFS.Icons.CellH),
    ImageColor3 = Theme.TextPrimary, Parent = HamburgerBtn,
})

local TitleLbl = Create("TextLabel", {
    Position = UDim2.new(0, 48, 0, 0), Size = UDim2.new(0, 260, 1, 0),
    BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "Termux:game v11.4 ~$ _",
    TextColor3 = Theme.TextPrimary, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, Parent = Header,
})

local ReadyPill = Create("Frame", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -142, 0.5, 0),
    Size = UDim2.new(0, 82, 0, 22), BackgroundColor3 = Theme.SuccessBg, BorderSizePixel = 0, Parent = Header,
})
Corner(ReadyPill, 999); Stroke(ReadyPill, Theme.Success, 1, 0.55)
local ReadyPillText = Create("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "● v11 READY", TextColor3 = Theme.Success, TextSize = 9, Parent = ReadyPill })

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
local SidebarOpen = true
local Sidebar = Create("Frame", {
    Name = "Sidebar",
    Position = UDim2.new(0, 0, 0, 44), Size = UDim2.new(0, RAIL_W, 1, -44),
    BackgroundColor3 = Theme.BgSidebar, BorderSizePixel = 0, ClipsDescendants = true, Parent = MainWindow,
})
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0), Parent = Sidebar })
local SidebarDivider = Create("Frame", {
    Name = "SidebarDivider",
    Position = UDim2.new(0, RAIL_W - 1, 0, 44), Size = UDim2.new(0, 1, 1, -44),
    BackgroundColor3 = Theme.BorderSubtle, BorderSizePixel = 0, ZIndex = 5, Parent = MainWindow,
})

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
        Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = Theme.BgCardActive,
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = Sidebar,
    })
    local bar = Create("Frame", {
        Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = Theme.AccentBright,
        BackgroundTransparency = 1, BorderSizePixel = 0, Parent = btn,
    })
    local cPos = VFS.Icons.Coords[name] or { 1, 1 }
    local ico = Create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6),
        Size = UDim2.new(0, 24, 0, 24), BackgroundTransparency = 1,
        Image = VFS.Icons.MenuSheet, ScaleType = Enum.ScaleType.Fit,
        ImageRectSize = Vector2.new(VFS.Icons.CellW, VFS.Icons.CellH),
        ImageRectOffset = Vector2.new((cPos[1] - 1) * VFS.Icons.CellW, (cPos[2] - 1) * VFS.Icons.CellH),
        ImageColor3 = Theme.TextMuted, ImageTransparency = 0.2, Parent = btn,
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
    TrackConnection(btn.MouseEnter:Connect(function()
        if ActiveTab ~= name then
            Tween(btn, { BackgroundTransparency = 0.65 }, 0.12)
            ico.ImageColor3 = Color3.new(1, 1, 1); ico.ImageTransparency = 0
        end
    end))
    TrackConnection(btn.MouseLeave:Connect(function()
        if ActiveTab ~= name then
            Tween(btn, { BackgroundTransparency = 1 }, 0.12)
            ico.ImageColor3 = Theme.TextMuted; ico.ImageTransparency = 0.2
        end
    end))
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
    Position = UDim2.new(0, 0, 0, 28), Size = UDim2.new(1, 0, 0, 262),
    BackgroundTransparency = 1, Parent = HomePage,
})
Create("UIGridLayout", {
    CellSize = UDim2.new(0.5, -6, 0, 56), CellPadding = UDim2.new(0, 12, 0, 8),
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

local ForecastStrip = Create("Frame", { Position = UDim2.new(0, 0, 1, -86), Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = Theme.BgCard, BorderSizePixel = 0, Parent = HomePage })
Corner(ForecastStrip, 7); local fcStroke = Stroke(ForecastStrip, Theme.Accent, 1, 0.38)
BindAccent(function() fcStroke.Color = Theme.Accent end)
local ValForecast = Create("TextLabel", { Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -20, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "Forecast: collecting telemetry samples...", TextColor3 = Theme.AccentBright, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = ForecastStrip })

Create("TextLabel", { Position = UDim2.new(0, 0, 1, -54), Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = "Quick Jump", TextColor3 = Theme.TextMuted, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = HomePage })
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
    return string.format([[-- Termux:game v11.4 Visual Designer Export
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
--// TAB 3: FINDER (Nested Tree + Hold-to-Drag + Delta/Studio Export!)
--// ============================================================
SectionTitle(FinderPage, "FINDER — TREE & DRAG-DROP")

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
FinderTopBtn(-138, 74, "+ New File", function()
    local it = AddVFSItem("script_" .. VFS.NextId .. ".lua", "file", "-- New file\nprint(\"Hello from Termux:game v11.4!\")\n", "")
    RefreshFinder(); RefreshExplorer(); Notify("Finder", "สร้าง " .. it.name, 2, "success")
end)
FinderTopBtn(-56, 76, "+ New Folder", function()
    local it = AddVFSItem("folder_" .. VFS.NextId, "folder", "", "")
    RefreshFinder(); RefreshExplorer(); Notify("Finder", "สร้างโฟลเดอร์ " .. it.name, 2, "success")
end)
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
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5), Parent = FinderScroll })

-- Floating Drag Ghost Pill & Menu (grouped in VFS table to conserve Luau top-level locals!)
VFS._FinderState = {
    TargetId = nil,
    RenameId = nil,
    DragItem = nil,
    DragStart = Vector2.new(),
    HoverTarget = nil, -- { mode = "folder"|"reorder"|"root", item = it, row = Frame }
    RowRefs = {},
}

local FinderMenu = Create("Frame", {
    Size = UDim2.new(0, 196, 0, 228), BackgroundColor3 = Theme.BgHeader,
    BorderSizePixel = 0, Visible = false, ZIndex = 120, Parent = FinderPage,
})
Corner(FinderMenu, 9); Stroke(FinderMenu, Theme.Accent, 1.2, 0.15); Pad(FinderMenu, 6, 6, 6, 6)
Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3), Parent = FinderMenu })

local function FullVFSPath(it)
    if it.folder and it.folder ~= "" then return it.folder .. "/" .. it.name end
    return it.name
end

local function ExportToExecutor(it)
    local safeName = tostring(it.name):gsub("[^%w%._%-]", "_")
    if safeName == "" then safeName = "termux_export.lua" end
    local payload = "-- Exported by Termux:game v11.4\n-- File: " .. FullVFSPath(it) .. "\n" .. tostring(it.content or "")
    local savedPath = nil
    if type(writefile) == "function" then
        if type(makefolder) == "function" and type(isfolder) == "function" then
            pcall(function() if not isfolder("TermuxGame_Export") then makefolder("TermuxGame_Export") end end)
        end
        if type(makefolder) == "function" and type(isfolder) == "function" then
            pcall(function() if not isfolder("termux") then makefolder("termux") end end)
            pcall(function() if not isfolder(VFS.AssetsDiskRoot) then makefolder(VFS.AssetsDiskRoot) end end)
            pcall(function() if not isfolder(VFS.SongDiskRoot) then makefolder(VFS.SongDiskRoot) end end)
        end
        local ok = pcall(function() writefile("TermuxGame_Export/" .. safeName, payload) end)
        local okA = pcall(function() writefile(VFS.AssetsDiskRoot .. "/" .. safeName, payload) end)
        if okA then savedPath = VFS.AssetsDiskRoot .. "/" .. safeName
        elseif ok then savedPath = "TermuxGame_Export/" .. safeName end
        -- Also write to autoexecute/ if executor supports it and user keeps runnable Lua
        if string.lower(GetExtension(safeName)) == "lua" and type(isfolder) == "function" and isfolder("autoexecute") then
            pcall(function() writefile("autoexecute/" .. safeName, payload) end)
            savedPath = (savedPath or "") .. " + autoexecute/" .. safeName
        end
    end
    SafeCopy(payload)
    if savedPath then
        Notify("Exported to Executor", savedPath .. " (คัดลอกลงคลิปบอร์ดแล้ว)", 3, "success")
    else
        Notify("Copied for Executor", "ไม่พบ writefile() — คัดลอก " .. safeName .. " ลงคลิปบอร์ดแล้ว", 3, "warn")
    end
end

local function CopyStudioRunnable(it)
    local wrapped = "--[[ Roblox Studio / Executor Runnable Script\n"
        .. "     Source: " .. FullVFSPath(it) .. "\n"
        .. "     Generated by Termux:game v11.4 ]]\n"
        .. "local ok, err = pcall(function()\n"
        .. tostring(it.content or "") .. "\n"
        .. "end)\n"
        .. "if not ok then warn(\"[Termux:game Runner]\", err) end\n"
    SafeCopy(wrapped)
    Notify("Studio Runnable", "คัดลอกโค้ดแบบตัวรันของ " .. it.name .. " แล้ว", 2.5, "success")
end

local function FMenuBtn(order, label, col, cb)
    local b = Create("TextButton", { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = Theme.BgCard, BackgroundTransparency = 0.25, Font = Enum.Font.GothamMedium, Text = "  " .. label, TextColor3 = col or Theme.TextPrimary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, ZIndex = 121, Parent = FinderMenu })
    Corner(b, 5)
    TrackConnection(b.MouseButton1Click:Connect(function()
        FinderMenu.Visible = false
        local t = FindVFSItemById(VFS._FinderState.TargetId)
        if t then cb(t) end
    end))
end
FMenuBtn(1, "เปิดใช้งาน (Open)", Theme.AccentBright, function(it) SelectFileById(it.id); SelectTab("code-the-vscode") end)
FMenuBtn(2, "ลบ (Delete)", Theme.Danger, function(it)
    if #VFS.Items <= 1 then return end
    local delPath = FullVFSPath(it)
    for i = #VFS.Items, 1, -1 do
        local v = VFS.Items[i]
        if v.id == it.id or (it.kind == "folder" and v.folder and (v.folder == delPath or v.folder:sub(1, #delPath + 1) == delPath .. "/")) then
            table.remove(VFS.Items, i)
        end
    end
    if #VFS.Items == 0 then AddVFSItem("main.lua", "file", "", "") end
    if not FindVFSItemById(VFS.ActiveFileId) then SelectFileById(VFS.Items[1].id) else RefreshExplorer() end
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
    VFS._FinderState.RenameId = it.id; FinderRenameBox.Text = it.name; FinderRenameBar.Visible = true; FinderRenameBox:CaptureFocus()
end)
FMenuBtn(5, "แชร์ (Share)", Theme.AccentBright, function(it)
    SafeCopy("-- " .. FullVFSPath(it) .. "\n" .. tostring(it.content or ""))
    Notify("Share", "คัดลอกโค้ดสำหรับแชร์ " .. it.name, 2.2, "success")
end)
FMenuBtn(6, "ย้าย (Move Root/Cycle)", Theme.TextPrimary, function(it)
    local folders = { "" }
    local ownPath = (it.kind == "folder") and FullVFSPath(it) or nil
    for _, v in ipairs(VFS.Items) do
        if v.kind == "folder" then
            local fp = FullVFSPath(v)
            if not ownPath or (fp ~= ownPath and fp:sub(1, #ownPath + 1) ~= ownPath .. "/") then
                table.insert(folders, fp)
            end
        end
    end
    local ci = 1; for i, f in ipairs(folders) do if f == (it.folder or "") then ci = i; break end end
    local newParent = folders[(ci % #folders) + 1]
    if it.kind == "folder" then
        local oldPath = FullVFSPath(it)
        it.folder = newParent
        local newPath = FullVFSPath(it)
        for _, v in ipairs(VFS.Items) do
            if v.folder == oldPath then v.folder = newPath
            elseif v.folder and v.folder:sub(1, #oldPath + 1) == oldPath .. "/" then
                v.folder = newPath .. v.folder:sub(#oldPath + 1)
            end
        end
    else
        it.folder = newParent
    end
    RefreshFinder(); RefreshExplorer()
    Notify("Move", it.name .. " → " .. (newParent ~= "" and newParent .. "/" or "root/"), 2, "success")
end)
FMenuBtn(7, "ส่งออก Delta/Executor", Theme.Success, ExportToExecutor)
FMenuBtn(8, "คัดลอกแบบ Studio Runnable", Theme.Success, CopyStudioRunnable)

TrackConnection(FinderRenameSave.MouseButton1Click:Connect(function()
    local t = FindVFSItemById(VFS._FinderState.RenameId)
    local nn = FinderRenameBox.Text:match("^%s*(.-)%s*$")
    if t and nn ~= "" then
        if t.kind == "file" and not nn:find("%.") then nn = nn .. ".lua" end
        if t.kind == "folder" then
            local oldPath = FullVFSPath(t)
            t.name = nn
            local newPath = FullVFSPath(t)
            for _, v in ipairs(VFS.Items) do
                if v.folder == oldPath then v.folder = newPath
                elseif v.folder and v.folder:sub(1, #oldPath + 1) == oldPath .. "/" then
                    v.folder = newPath .. v.folder:sub(#oldPath + 1)
                end
            end
        else
            t.name = nn; SaveFileToDisk(t)
        end
        RefreshFinder(); RefreshExplorer()
    end
    FinderRenameBar.Visible = false
end))
TrackConnection(FinderSearch:GetPropertyChangedSignal("Text"):Connect(function() FinderFilter = string.lower(FinderSearch.Text or ""); RefreshFinder() end))

-- Helper to move item cleanly (supports nesting folders & rewriting child paths safely)
do
    local DragGhost = Create("Frame", {
        Size = UDim2.new(0, 190, 0, 28), BackgroundColor3 = Theme.BgCardActive,
        BackgroundTransparency = 0.08, Visible = false, ZIndex = 200, Parent = ScreenGui,
    })
    Corner(DragGhost, 7); Stroke(DragGhost, Theme.AccentBright, 1.4, 0.05)
    local DragGhostLbl = Create("TextLabel", { Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "", TextColor3 = Theme.TextPrimary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 201, Parent = DragGhost })

    local function MoveItemIntoFolder(item, targetFolderPath)
        targetFolderPath = targetFolderPath or ""
        if item.kind == "folder" then
            local oldPath = FullVFSPath(item)
            if targetFolderPath == oldPath or targetFolderPath:sub(1, #oldPath + 1) == oldPath .. "/" then
                return false -- prevent nesting a folder into itself
            end
            item.folder = targetFolderPath
            local newPath = FullVFSPath(item)
            for _, v in ipairs(VFS.Items) do
                if v.folder == oldPath then v.folder = newPath
                elseif v.folder and v.folder:sub(1, #oldPath + 1) == oldPath .. "/" then
                    v.folder = newPath .. v.folder:sub(#oldPath + 1)
                end
            end
        else
            item.folder = targetFolderPath
        end
        if targetFolderPath ~= "" then VFS.Collapsed[targetFolderPath] = false end
        return true
    end

    local function ClearDropHighlights()
        for _, rr in ipairs(VFS._FinderState.RowRefs) do
            if rr.stroke and rr.stroke.Parent then
                rr.stroke.Color = rr.baseCol
                rr.stroke.Transparency = rr.baseTr
                rr.stroke.Thickness = 1
            end
        end
    end

    TrackConnection(UserInputService.InputChanged:Connect(function(inp)
        local st = VFS._FinderState
        if not st.DragItem then return end
        if inp.UserInputType ~= Enum.UserInputType.MouseMovement and inp.UserInputType ~= Enum.UserInputType.Touch then return end
        local p = Vector2.new(inp.Position.X, inp.Position.Y)
        if not DragGhost.Visible and (p - st.DragStart).Magnitude > 6 then
            DragGhost.Visible = true
            DragGhostLbl.Text = (st.DragItem.kind == "folder" and "📁 " or "📄 ") .. st.DragItem.name
        end
        if DragGhost.Visible then
            DragGhost.Position = UDim2.new(0, p.X + 12, 0, p.Y - 14)
            ClearDropHighlights()
            st.HoverTarget = nil
            for _, rr in ipairs(st.RowRefs) do
                if rr.item.id ~= st.DragItem.id and rr.row and rr.row.Parent then
                    local ap, sz = rr.row.AbsolutePosition, rr.row.AbsoluteSize
                    if p.X >= ap.X and p.X <= ap.X + sz.X and p.Y >= ap.Y and p.Y <= ap.Y + sz.Y then
                        if rr.item.kind == "folder" then
                            st.HoverTarget = { mode = "folder", item = rr.item }
                            rr.stroke.Color = Theme.Success
                            rr.stroke.Transparency = 0
                            rr.stroke.Thickness = 2
                            DragGhostLbl.Text = "↳ วางใน " .. rr.item.name .. "/"
                        else
                            st.HoverTarget = { mode = "reorder", item = rr.item }
                            rr.stroke.Color = Theme.AccentBright
                            rr.stroke.Transparency = 0
                            rr.stroke.Thickness = 2
                            DragGhostLbl.Text = "↕ จัดลำดับ: " .. st.DragItem.name
                        end
                        break
                    end
                end
            end
            if not st.HoverTarget then
                DragGhostLbl.Text = (st.DragItem.kind == "folder" and "📁 " or "📄 ") .. st.DragItem.name .. " → root/"
            end
        end
    end))

    TrackConnection(UserInputService.InputEnded:Connect(function(inp)
        local st = VFS._FinderState
        if not st.DragItem then return end
        if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
        local dragged = st.DragItem
        local target = st.HoverTarget
        local didDrag = DragGhost.Visible
        st.DragItem = nil
        st.HoverTarget = nil
        DragGhost.Visible = false
        ClearDropHighlights()
        if didDrag then
            if target and target.mode == "folder" then
                local dest = FullVFSPath(target.item)
                if MoveItemIntoFolder(dragged, dest) then
                    Notify("Finder Nested", dragged.name .. " → " .. dest .. "/", 2.2, "success")
                end
            elseif target and target.mode == "reorder" then
                local dIdx, tIdx = nil, nil
                for i, v in ipairs(VFS.Items) do
                    if v.id == dragged.id then dIdx = i end
                    if v.id == target.item.id then tIdx = i end
                end
                if dIdx and tIdx and dIdx ~= tIdx then
                    table.remove(VFS.Items, dIdx)
                    if dIdx < tIdx then tIdx -= 1 end
                    table.insert(VFS.Items, tIdx, dragged)
                    MoveItemIntoFolder(dragged, target.item.folder or "")
                    Notify("Finder Reorder", "จัดลำดับ " .. dragged.name .. " แล้ว", 1.8, "success")
                end
            else
                if (dragged.folder or "") ~= "" then
                    MoveItemIntoFolder(dragged, "")
                    Notify("Finder Root", "ย้าย " .. dragged.name .. " กลับไป root/", 1.8, "success")
                end
            end
            RefreshFinder(); RefreshExplorer()
        end
    end))
end

RefreshFinder = function()
    for _, ch in ipairs(FinderScroll:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
    VFS._FinderState.RowRefs = {}

    -- Build hierarchical tree list (ordered depth-first!)
    local flat = {}
    if FinderFilter ~= "" then
        for _, it in ipairs(VFS.Items) do
            local fp = FullVFSPath(it)
            if string.lower(fp):find(FinderFilter, 1, true) then
                table.insert(flat, { item = it, depth = 0, full = fp })
            end
        end
    else
        local function walk(parentPath, depth)
            for _, it in ipairs(VFS.Items) do
                if (it.folder or "") == parentPath then
                    local fp = FullVFSPath(it)
                    table.insert(flat, { item = it, depth = depth, full = fp })
                    if it.kind == "folder" and not VFS.Collapsed[fp] then
                        walk(fp, depth + 1)
                    end
                end
            end
        end
        walk("", 0)
    end

    for idx, node in ipairs(flat) do
        local it = node.item
        local depth = node.depth
        local fp = node.full
        local sel = (it.id == VFS.ActiveFileId)
        local baseCol = sel and Theme.AccentBright or Theme.Border
        local baseTr = sel and 0.15 or 0.35
        local row = Create("Frame", { LayoutOrder = idx, Size = UDim2.new(1, -4, 0, 38), BackgroundColor3 = sel and Theme.BgCardActive or Theme.BgCard, BorderSizePixel = 0, Parent = FinderScroll })
        Corner(row, 8); local st = Stroke(row, baseCol, 1, baseTr)
        table.insert(VFS._FinderState.RowRefs, { item = it, row = row, stroke = st, baseCol = baseCol, baseTr = baseTr })

        local indent = depth * 18
        local grip = Create("TextButton", { Position = UDim2.new(0, 6 + indent, 0.5, -12), Size = UDim2.new(0, 18, 0, 24), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "⋮⋮", TextColor3 = Theme.TextMuted, TextSize = 11, AutoButtonColor = false, Parent = row })
        local prefix = ""
        if it.kind == "folder" then
            prefix = (VFS.Collapsed[fp] and "▸ 📁 " or "▾ 📁 ")
        else
            prefix = "📄 "
        end
        local sub = (it.kind == "folder") and "/" or ("  (" .. #tostring(it.content or "") .. " B" .. (VFS.Installed[string.lower(it.name)] and " • npm" or "") .. ")")
        local openBtn = Create("TextButton", { Position = UDim2.new(0, 26 + indent, 0, 0), Size = UDim2.new(1, -(66 + indent), 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = prefix .. it.name .. sub, TextColor3 = it.kind == "folder" and Theme.AccentBright or Theme.TextPrimary, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
        local dotBtn = Create("ImageButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.new(0, 24, 0, 24), BackgroundTransparency = 1, Image = VFS.Icons.DotsV, ScaleType = Enum.ScaleType.Fit, ImageColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, Parent = row })

        -- Hold-to-Drag initiation on grip OR row
        local function beginDrag(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                VFS._FinderState.DragItem = it
                VFS._FinderState.DragStart = Vector2.new(inp.Position.X, inp.Position.Y)
            end
        end
        TrackConnection(grip.InputBegan:Connect(beginDrag))
        TrackConnection(openBtn.InputBegan:Connect(beginDrag))

        TrackConnection(openBtn.MouseButton1Click:Connect(function()
            if it.kind == "folder" then
                VFS.Collapsed[fp] = not VFS.Collapsed[fp]
                RefreshFinder()
            else
                SelectFileById(it.id)
                SelectTab("code-the-vscode")
            end
        end))
        TrackConnection(dotBtn.MouseButton1Click:Connect(function()
            VFS._FinderState.TargetId = it.id
            local yPos = Clamp(40 + (idx - 1) * 43, 36, math.max(36, FinderPage.AbsoluteSize.Y - 240))
            FinderMenu.Position = UDim2.new(1, -208, 0, yPos)
            FinderMenu.Visible = not FinderMenu.Visible
        end))
    end
end

--// ============================================================
--// TAB 4: DESIGN (UI/GUI Template Cards + Green ☁↑ Finder!)
--// ============================================================
SectionTitle(DesignPage, "DESIGN — UI & GUI LIBRARY")

local DesignTemplates = {
    { id = 1, name = "GUI — Dark Purple Window", file = "dark_purple_window.lua", code = [==[
-- ============================================================================
-- Component : GUI — Dark Purple Window
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Main frameless studio container with neon border stroke.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "GUIDarkPurpleWindow"
    Root.Size = UDim2.new(0, 320, 0, 160)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(152, 92, 255)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(152, 92, 255)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "GUI — Dark Purple Window"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Main frameless studio container with neon border stroke."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(152, 92, 255)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 2, name = "UI — Floating Circle Watermark", file = "floating_watermark.lua", code = [==[
-- ============================================================================
-- Component : UI — Floating Circle Watermark
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Draggable circular badge with live FPS status pill.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "UIFloatingCircleWatermark"
    Root.Size = UDim2.new(0, 320, 0, 84)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(170, 110, 255)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(170, 110, 255)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "UI — Floating Circle Watermark"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Draggable circular badge with live FPS status pill."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(170, 110, 255)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 3, name = "UI — Toast Notification Card", file = "toast_card.lua", code = [==[
-- ============================================================================
-- Component : UI — Toast Notification Card
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Animated corner alert card with auto-dismiss timer.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "UIToastNotificationCard"
    Root.Size = UDim2.new(0, 320, 0, 92)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(74, 222, 128)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(74, 222, 128)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "UI — Toast Notification Card"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Animated corner alert card with auto-dismiss timer."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(74, 222, 128)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 4, name = "HUD — Top Status HUD Bar", file = "status_hud_bar.lua", code = [==[
-- ============================================================================
-- Component : HUD — Top Status HUD Bar
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Compact horizontal telemetry strip for FPS, Ping, and Memory.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "HUDTopStatusHUDBar"
    Root.Size = UDim2.new(0, 320, 0, 88)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(96, 165, 250)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(96, 165, 250)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "HUD — Top Status HUD Bar"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Compact horizontal telemetry strip for FPS, Ping, and Memory."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(96, 165, 250)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 5, name = "Component — Modern Action Card", file = "action_card.lua", code = [==[
-- ============================================================================
-- Component : Component — Modern Action Card
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Elevated card with title, subtitle, gradient, and CTA button.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "ComponentModernActionCard"
    Root.Size = UDim2.new(0, 320, 0, 128)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(168, 85, 247)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "Component — Modern Action Card"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Elevated card with title, subtitle, gradient, and CTA button."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 6, name = "UI — Command Palette Modal", file = "command_palette.lua", code = [==[
-- ============================================================================
-- Component : UI — Command Palette Modal
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Quick search launcher with keyboard navigation hints.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "UICommandPaletteModal"
    Root.Size = UDim2.new(0, 320, 0, 210)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(192, 132, 252)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(192, 132, 252)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "UI — Command Palette Modal"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Quick search launcher with keyboard navigation hints."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(192, 132, 252)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 7, name = "HUD — KPI Telemetry Stat Tile", file = "kpi_stat_tile.lua", code = [==[
-- ============================================================================
-- Component : HUD — KPI Telemetry Stat Tile
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Numeric readout tile displaying value, unit, and delta trend.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "HUDKPITelemetryStatTile"
    Root.Size = UDim2.new(0, 320, 0, 98)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(56, 189, 248)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "HUD — KPI Telemetry Stat Tile"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Numeric readout tile displaying value, unit, and delta trend."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 8, name = "UI — Modal Confirmation Sheet", file = "confirm_modal.lua", code = [==[
-- ============================================================================
-- Component : UI — Modal Confirmation Sheet
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Dual-button confirmation sheet for safe destructive actions.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "UIModalConfirmationSheet"
    Root.Size = UDim2.new(0, 320, 0, 150)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(248, 113, 113)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(248, 113, 113)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "UI — Modal Confirmation Sheet"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Dual-button confirmation sheet for safe destructive actions."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(248, 113, 113)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 9, name = "UI — Segmented Tab Control", file = "segmented_tabs.lua", code = [==[
-- ============================================================================
-- Component : UI — Segmented Tab Control
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Pill-style horizontal switcher with smooth active indicator.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "UISegmentedTabControl"
    Root.Size = UDim2.new(0, 320, 0, 86)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(168, 85, 247)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "UI — Segmented Tab Control"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Pill-style horizontal switcher with smooth active indicator."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 10, name = "HUD — Gradient Progress Bar", file = "progress_bar.lua", code = [==[
-- ============================================================================
-- Component : HUD — Gradient Progress Bar
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Smoothly tweened linear progress track with percentage readout.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "HUDGradientProgressBar"
    Root.Size = UDim2.new(0, 320, 0, 82)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(52, 211, 153)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "HUD — Gradient Progress Bar"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Smoothly tweened linear progress track with percentage readout."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 11, name = "Component — Precision Slider", file = "precision_slider.lua", code = [==[
-- ============================================================================
-- Component : Component — Precision Slider
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Touch and mouse draggable slider with snapped step display.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "ComponentPrecisionSlider"
    Root.Size = UDim2.new(0, 320, 0, 96)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(139, 92, 246)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(139, 92, 246)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "Component — Precision Slider"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Touch and mouse draggable slider with snapped step display."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(139, 92, 246)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 12, name = "Component — Animated Toggle", file = "animated_toggle.lua", code = [==[
-- ============================================================================
-- Component : Component — Animated Toggle
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : On/off switch pill with sliding thumb and accent glow.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "ComponentAnimatedToggle"
    Root.Size = UDim2.new(0, 320, 0, 80)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(167, 139, 250)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(167, 139, 250)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "Component — Animated Toggle"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "On/off switch pill with sliding thumb and accent glow."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(167, 139, 250)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 13, name = "UI — Live Filter Search Box", file = "search_box.lua", code = [==[
-- ============================================================================
-- Component : UI — Live Filter Search Box
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Debounced search input with clear icon and placeholder.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "UILiveFilterSearchBox"
    Root.Size = UDim2.new(0, 320, 0, 82)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(129, 140, 248)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(129, 140, 248)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "UI — Live Filter Search Box"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Debounced search input with clear icon and placeholder."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(129, 140, 248)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 14, name = "UI — Context Dropdown Menu", file = "dropdown_menu.lua", code = [==[
-- ============================================================================
-- Component : UI — Context Dropdown Menu
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Anchored popup action menu with rounded hover highlights.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "UIContextDropdownMenu"
    Root.Size = UDim2.new(0, 320, 0, 168)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(168, 85, 247)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "UI — Context Dropdown Menu"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Anchored popup action menu with rounded hover highlights."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 15, name = "UI — Data Table Row Template", file = "data_table_row.lua", code = [==[
-- ============================================================================
-- Component : UI — Data Table Row Template
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Balanced tabular row with status pill and trailing menu button.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "UIDataTableRowTemplate"
    Root.Size = UDim2.new(0, 320, 0, 84)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(96, 165, 250)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(96, 165, 250)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "UI — Data Table Row Template"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Balanced tabular row with status pill and trailing menu button."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(96, 165, 250)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 16, name = "UI — Shimmer Loading Skeleton", file = "loading_skeleton.lua", code = [==[
-- ============================================================================
-- Component : UI — Shimmer Loading Skeleton
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Placeholder shimmer frame displayed during async data fetches.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "UIShimmerLoadingSkeleton"
    Root.Size = UDim2.new(0, 320, 0, 104)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(100, 116, 139)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(100, 116, 139)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "UI — Shimmer Loading Skeleton"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Placeholder shimmer frame displayed during async data fetches."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(100, 116, 139)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 17, name = "UI — Floating Hover Tooltip", file = "hover_tooltip.lua", code = [==[
-- ============================================================================
-- Component : UI — Floating Hover Tooltip
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Compact contextual hint bubble that follows pointer bounds.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "UIFloatingHoverTooltip"
    Root.Size = UDim2.new(0, 320, 0, 78)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(192, 132, 252)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(192, 132, 252)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "UI — Floating Hover Tooltip"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Compact contextual hint bubble that follows pointer bounds."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(192, 132, 252)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 18, name = "HUD — Floating Action Button", file = "fab_button.lua", code = [==[
-- ============================================================================
-- Component : HUD — Floating Action Button
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Circular primary trigger button positioned at bottom-right.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "HUDFloatingActionButton"
    Root.Size = UDim2.new(0, 320, 0, 86)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(168, 85, 247)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "HUD — Floating Action Button"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Circular primary trigger button positioned at bottom-right."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 19, name = "UI — Mini Terminal Console", file = "mini_terminal.lua", code = [==[
-- ============================================================================
-- Component : UI — Mini Terminal Console
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Monospaced scrolling log viewer with command prompt input.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "UIMiniTerminalConsole"
    Root.Size = UDim2.new(0, 320, 0, 180)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(74, 222, 128)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(74, 222, 128)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "UI — Mini Terminal Console"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Monospaced scrolling log viewer with command prompt input."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(74, 222, 128)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 20, name = "GUI — Collapsible Side Rail", file = "side_rail.lua", code = [==[
-- ============================================================================
-- Component : GUI — Collapsible Side Rail
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : 78px icon-on-top vertical navigation rail with active bar.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "GUICollapsibleSideRail"
    Root.Size = UDim2.new(0, 320, 0, 220)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(139, 92, 246)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(139, 92, 246)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "GUI — Collapsible Side Rail"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "78px icon-on-top vertical navigation rail with active bar."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(139, 92, 246)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 21, name = "HUD — Forecast Risk Banner", file = "forecast_banner.lua", code = [==[
-- ============================================================================
-- Component : HUD — Forecast Risk Banner
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Predictive warning strip showing 1-minute FPS and ping trends.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "HUDForecastRiskBanner"
    Root.Size = UDim2.new(0, 320, 0, 92)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(250, 204, 21)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "HUD — Forecast Risk Banner"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Predictive warning strip showing 1-minute FPS and ping trends."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 22, name = "UI — Keybind Hint Badge", file = "keybind_badge.lua", code = [==[
-- ============================================================================
-- Component : UI — Keybind Hint Badge
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Compact keyboard shortcut chip for power-user controls.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "UIKeybindHintBadge"
    Root.Size = UDim2.new(0, 320, 0, 76)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(148, 163, 184)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(148, 163, 184)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "UI — Keybind Hint Badge"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Compact keyboard shortcut chip for power-user controls."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(148, 163, 184)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 23, name = "UI — Profile Identity Card", file = "profile_card.lua", code = [==[
-- ============================================================================
-- Component : UI — Profile Identity Card
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Player card with display name, handle, and session badge.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "UIProfileIdentityCard"
    Root.Size = UDim2.new(0, 320, 0, 116)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(168, 85, 247)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "UI — Profile Identity Card"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Player card with display name, handle, and session badge."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
    { id = 24, name = "UI — Tag Chip Collection", file = "tag_chip_bar.lua", code = [==[
-- ============================================================================
-- Component : UI — Tag Chip Collection
-- Category  : UI/GUI Component
-- Theme     : Termux:game v8.0 Obsidian Black & Neon Purple
-- Desc      : Horizontal wrap container for interactive filter chips.
-- Safe Mode : Pure UI/GUI (No exploits, clean Instance cleanup ready)
-- ============================================================================
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function BuildComponent(parent)
    local Root = Instance.new("Frame")
    Root.Name = "UITagChipCollection"
    Root.Size = UDim2.new(0, 320, 0, 84)
    Root.AnchorPoint = Vector2.new(0.5, 0.5)
    Root.Position = UDim2.new(0.5, 0, 0.5, 0)
    Root.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    Root.BorderSizePixel = 0
    Root.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = Root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(129, 140, 248)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.25
    stroke.Parent = Root

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 22, 54)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 28)),
    })
    grad.Parent = Root

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, -16)
    accentBar.Position = UDim2.new(0, 10, 0, 8)
    accentBar.BackgroundColor3 = Color3.fromRGB(129, 140, 248)
    accentBar.BorderSizePixel = 0
    accentBar.Parent = Root
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = accentBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -36, 0, 22)
    titleLbl.Position = UDim2.new(0, 24, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "UI — Tag Chip Collection"
    titleLbl.TextColor3 = Color3.fromRGB(244, 240, 255)
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = Root

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -36, 0, 32)
    subLbl.Position = UDim2.new(0, 24, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.Text = "Horizontal wrap container for interactive filter chips."
    subLbl.TextColor3 = Color3.fromRGB(168, 152, 200)
    subLbl.TextSize = 11
    subLbl.TextWrapped = true
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = Root

    local actionBtn = Instance.new("TextButton")
    actionBtn.Size = UDim2.new(0, 106, 0, 28)
    actionBtn.AnchorPoint = Vector2.new(1, 1)
    actionBtn.Position = UDim2.new(1, -12, 1, -10)
    actionBtn.BackgroundColor3 = Color3.fromRGB(129, 140, 248)
    actionBtn.Font = Enum.Font.GothamSemibold
    actionBtn.Text = "Trigger Action"
    actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionBtn.TextSize = 11
    actionBtn.AutoButtonColor = false
    actionBtn.Parent = Root
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 7)
    btnCorner.Parent = actionBtn

    local conn = actionBtn.MouseButton1Click:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
        task.delay(0.22, function()
            if stroke and stroke.Parent then
                TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
            end
        end)
    end)

    return {
        Root = Root,
        Destroy = function()
            if conn then conn:Disconnect() end
            if Root and Root.Parent then Root:Destroy() end
        end,
    }
end

return BuildComponent
]==] },
}
local NextDesignId = 25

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
    TermuxForecast._CmdHistory = TermuxForecast._CmdHistory or {}
    local trimmed = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if trimmed == "!!" then
        if #TermuxForecast._CmdHistory > 0 then
            trimmed = TermuxForecast._CmdHistory[#TermuxForecast._CmdHistory]
            raw = trimmed
        end
    elseif trimmed ~= "" and trimmed ~= "history" then
        table.insert(TermuxForecast._CmdHistory, trimmed)
        if #TermuxForecast._CmdHistory > 30 then table.remove(TermuxForecast._CmdHistory, 1) end
    end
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
    elseif cmd == "neofetch" then TermuxPrint("Termux:game v11.4 | FPS: " .. LatestFPS .. " | Ping: " .. LatestPing .. " ms | Mem: " .. LatestMemMB .. " MB", Theme.AccentBright)
    elseif cmd == "fps" then TermuxPrint("FPS: " .. LatestFPS, Theme.Success)
    elseif cmd == "ping" then TermuxPrint("Ping: " .. LatestPing .. " ms", Theme.Success)
    elseif cmd == "calc" and tonumber(a1) and a2 and tonumber(a3) then
        local a, b = tonumber(a1), tonumber(a3)
        local r = (a2=="+" and a+b) or (a2=="-" and a-b) or (a2=="*" and a*b) or (a2=="/" and b~=0 and a/b) or "ERR"
        TermuxPrint("= " .. tostring(r), Theme.Success)
    elseif cmd == "forecast" or cmd == "predict" then
        local r = TermuxForecast:Compute()
        TermuxPrint("=== TELEMETRY FORECAST (" .. tostring(r.samples) .. " samples, conf " .. tostring(r.confidence) .. "%) ===", Theme.AccentBright)
        TermuxPrint(string.format("Health Grade: %s | Stability: %d/100 | Lag Risk: %s", r.grade, r.stability, r.risk), r.risk == "LOW" and Theme.Success or Theme.Danger)
        TermuxPrint(string.format("FPS   -> EMA: %.1f | Std: %.2f | 1m: %d | 5m: %d | R2: %.3f", r.fps.ema, r.fps.std, r.fps1m, r.fps5m, r.r2.fps), Theme.TextPrimary)
        TermuxPrint(string.format("Ping  -> EMA: %.1fms | P95: %.0fms | 1m: %dms | 5m: %dms", r.ping.ema, r.ping.p95, r.ping1m, r.ping5m), Theme.TextPrimary)
        TermuxPrint(string.format("Mem   -> EMA: %.1fMB | Rate: %.2f MB/m | 1m: %.1fMB | 5m: %.1fMB", r.mem.ema, r.memRatePerMin, r.mem1m, r.mem5m), Theme.TextPrimary)
        if r.etaToThresholdMin then
            TermuxPrint("Est. time to " .. tostring(TermuxForecast.MemoryThresholdMB) .. "MB threshold: " .. tostring(r.etaToThresholdMin) .. " min", Color3.fromRGB(251, 191, 36))
        else
            TermuxPrint("Memory trend: Stable (no leak trajectory detected)", Theme.Success)
        end
    elseif cmd == "diag" or cmd == "stats" then
        local r = TermuxForecast:Compute()
        TermuxPrint("Environment: " .. GetExecutorName() .. " | PlaceId: " .. tostring(game.PlaceId), Theme.AccentBright)
        TermuxPrint(string.format("API DB: %d entries | Designs: %d | VFS items: %d", #LuauAPIReference, #DesignTemplates, #VFS.Items), Theme.TextPrimary)
        TermuxPrint(string.format("FrameTime -> Mean: %.2fms | P95: %.2fms | P99: %.2fms", r.frameMs.mean, r.frameMs.p95, r.frameMs.p99), Theme.TextMuted)
    elseif cmd == "bench" then
        local t0 = os.clock()
        local acc = 0
        for i = 1, 200000 do acc += math.sqrt(i) end
        local dtMs = (os.clock() - t0) * 1000
        TermuxPrint(string.format("Luau CPU Bench (200k sqrt ops): %.2f ms (checksum %.1f)", dtMs, acc % 1000), Theme.Success)
    elseif cmd == "api" then
        local q = table.concat({ a1 or "", a2 or "", a3 or "" }, " "):gsub("^%s+", ""):gsub("%s+$", "")
        local hits = SearchLuauAPI(q, 8)
        if #hits == 0 then
            TermuxPrint("No API entries matched '" .. q .. "'", Theme.Danger)
        else
            for _, e in ipairs(hits) do
                local tag = e.dep and (" [DEPRECATED -> " .. e.repl .. "]") or ""
                TermuxPrint(e.sig .. " -> " .. e.ret .. tag, e.dep and Color3.fromRGB(251, 191, 36) or Theme.Success)
                TermuxPrint("  " .. e.doc, Theme.TextMuted)
            end
        end
    elseif cmd == "wc" then
        local fItem = a1 and FindVFSItemByName(a1) or FindVFSItemById(VFS.ActiveFileId)
        if fItem and fItem.kind == "file" then
            local _, nl = string.gsub(fItem.content, "\n", "")
            local words = 0; for _ in string.gmatch(fItem.content, "%S+") do words += 1 end
            TermuxPrint(string.format("  %d lines  %d words  %d bytes  %s", nl + 1, words, #fItem.content, fItem.name), Theme.TextPrimary)
        else TermuxPrint("wc: file not found", Theme.Danger) end
    elseif cmd == "pwd" then TermuxPrint("/termux-game/vfs", Theme.TextPrimary)
    elseif cmd == "whoami" then TermuxPrint(LocalPlayer.Name .. " (" .. GetExecutorName() .. ")", Theme.TextPrimary)
    elseif cmd == "uname" then TermuxPrint("Termux:game v11.4 Precision Balanced Luau Runtime", Theme.AccentBright)
    elseif cmd == "about" then
        TermuxPrint("Termux:game v11.4 — Precision Balanced Enterprise Edition", Theme.AccentBright)
        TermuxPrint("Author : DSNPLO HUB X Nano hub by Yinyanghub_Olivia", Theme.TextPrimary)
        TermuxPrint("Source : https://raw.githubusercontent.com/hacker0030mp/STAR_CUP_DSNPLO_HUB.net/refs/heads/main/main/termux/terminal/dev.terminal.nano/.com/main.lua", Theme.TextMuted)
        TermuxPrint(string.format("Modules: %d API Entries | %d Designs | %d VFS Items | Grade %s", #LuauAPIReference, #DesignTemplates, #VFS.Items, TermuxForecast.LastReport and TermuxForecast.LastReport.grade or "N/A"), Theme.Success)
    elseif cmd == "history" then
        local h = TermuxForecast._CmdHistory or {}
        if #h == 0 then
            TermuxPrint("(history empty)", Theme.TextMuted)
        else
            for i, line in ipairs(h) do
                TermuxPrint(string.format("%2d  %s", i, line), Theme.TextMuted)
            end
        end
    elseif cmd == "echo" then TermuxPrint(raw:sub(6), Theme.TextPrimary)
    elseif raw:lower():match("^pkg%s+upgrade%s+%-y$") then
        VFS.PipelineStep = 1
        TermuxPrint("[1/8] pkg upgrade -y :: Upgrading Termux:game runtime packages...", Theme.AccentBright)
        TermuxPrint("All core packages updated cleanly (Luau + VFS + Telemetry).", Theme.Success)
    elseif raw:lower():match("^pkg%s+install%s+%-y$") then
        if VFS.PipelineStep < 1 then
            TermuxPrint("[ORDER] Run step 1 first: pkg upgrade -y", Color3.fromRGB(251, 191, 36))
        else
            VFS.PipelineStep = 2
            TermuxPrint("[2/8] pkg install -y :: Installing lua-runtime, vfs-sync, audio-bridge...", Theme.AccentBright)
            TermuxPrint("Installed 3 modules successfully.", Theme.Success)
        end
    elseif raw:lower():match("^npm%s+upgrade$") then
        if VFS.PipelineStep < 2 then
            TermuxPrint("[ORDER] Run step 2 first: pkg install -y", Color3.fromRGB(251, 191, 36))
        else
            VFS.PipelineStep = 3
            TermuxPrint("[3/8] npm upgrade :: Package manager upgraded to v11.3-lts.", Theme.Success)
        end
    elseif raw:lower():match("^npm%s+song$") then
        if VFS.PipelineStep < 3 then
            TermuxPrint("[ORDER] Run step 3 first: npm upgrade", Color3.fromRGB(251, 191, 36))
        else
            VFS.PipelineStep = 4
            local songSrc = "-- Termux:game Song Asset Config\nreturn {\n  ClickSFX = \"" .. State.ClickSoundId .. "\",\n  Enabled = true,\n  Path = \"c://Delta/Workspace/termux/assets/song\"\n}\n"
            local sIt = AddVFSItem("song.lua", "file", songSrc, "Nano-Studio.EZ/scripting/Luau")
            SaveFileToDisk(sIt)
            RefreshFinder(); RefreshExplorer()
            TermuxPrint("[4/8] npm song :: Registered song.lua & audio asset manifest.", Theme.Success)
        end
    elseif raw:lower():match("^npm%s+song%s+start$") then
        if VFS.PipelineStep < 4 then
            TermuxPrint("[ORDER] Run step 4 first: npm song", Color3.fromRGB(251, 191, 36))
        else
            VFS.PipelineStep = 5
            State.ClickSound = true
            TermuxPrint("[5/8] npm song start :: Audio bridge active (" .. State.ClickSoundId .. ").", Theme.Success)
        end
    elseif raw:lower():match("^cat%s+song$") then
        if VFS.PipelineStep < 5 then
            TermuxPrint("[ORDER] Run step 5 first: npm song start", Color3.fromRGB(251, 191, 36))
        else
            VFS.PipelineStep = 6
            TermuxPrint("[6/8] cat song ::", Theme.AccentBright)
            TermuxPrint("  SoundId : " .. State.ClickSoundId, Theme.TextPrimary)
            TermuxPrint("  Status  : " .. (State.ClickSound and "ACTIVE" or "MUTED"), Theme.Success)
            TermuxPrint("  Target  : c://Delta/Workspace/termux/assets/song", Theme.TextMuted)
        end
    elseif raw:lower():match("^npm%s+start$") then
        if VFS.PipelineStep < 6 then
            TermuxPrint("[ORDER] Run step 6 first: cat song", Color3.fromRGB(251, 191, 36))
        else
            VFS.PipelineStep = 7
            TermuxPrint("[7/8] npm start :: Termux:game v11.4 receiver & exporter ONLINE.", Theme.Success)
        end
    elseif raw:lower():match("^npm%s+c://delta/workspace/termux/assets/song$") then
        if VFS.PipelineStep < 7 then
            TermuxPrint("[ORDER] Run step 7 first: npm start", Color3.fromRGB(251, 191, 36))
        else
            VFS.PipelineStep = 8
            local wrote = false
            if type(makefolder) == "function" and type(isfolder) == "function" then
                pcall(function() if not isfolder("termux") then makefolder("termux") end end)
                pcall(function() if not isfolder(VFS.AssetsDiskRoot) then makefolder(VFS.AssetsDiskRoot) end end)
                pcall(function() if not isfolder(VFS.SongDiskRoot) then makefolder(VFS.SongDiskRoot) end end)
            end
            if type(writefile) == "function" then
                local cfg = "{\n  \"project\": \"Termux:game\",\n  \"version\": \"11.3\",\n  \"soundId\": \"" .. State.ClickSoundId .. "\",\n  \"assets\": \"c://Delta/Workspace/termux/assets/song\"\n}\n"
                wrote = pcall(function()
                    writefile(VFS.SongDiskRoot .. "/song.json", cfg)
                    writefile(VFS.AssetsDiskRoot .. "/song.lua", "-- Auto-saved by Termux:game v11.4\nreturn { ClickSFX = \"" .. State.ClickSoundId .. "\" }\n")
                end)
            end
            if wrote then
                TermuxPrint("[8/8] SAVED -> c://Delta/Workspace/termux/assets/song (song.json + song.lua)", Theme.Success)
                Notify("Auto-Saved", "สร้างและเซฟลง termux/assets/song เรียบร้อย!", 3, "success")
            else
                TermuxPrint("[8/8] Disk writefile() unavailable (Studio) — synced in VFS memory.", Color3.fromRGB(251, 191, 36))
            end
        end
    elseif cmd == "recv" or cmd == "import" then
        local url = raw:match("^%S+%s+(%S+)")
        if not url or url == "" then
            TermuxPrint("Usage: recv <raw_url>  (or: import <raw_url>)", Theme.TextMuted)
        else
            local ok, body = pcall(function() return game:HttpGet(url, true) end)
            if ok and type(body) == "string" and #body > 0 then
                local fname = url:match("([^/%?]+)%??") or ("imported_" .. VFS.NextId .. ".lua")
                local it = AddVFSItem(fname, "file", body, "Nano-Studio.EZ/scripting/Luau")
                SaveFileToDisk(it); SelectFileById(it.id); RefreshFinder(); RefreshExplorer()
                TermuxPrint("Received & saved " .. it.name .. " (" .. #body .. " B) -> termux/assets/", Theme.Success)
                Notify("Receiver", "รับไฟล์ " .. it.name .. " สำเร็จ!", 2.5, "success")
            else
                VFS.EnsureAssetsPath(true)
                local fname = url:match("([^/%?]+)%??") or ("missing_" .. VFS.NextId .. ".lua")
                local stub = "-- Auto-created fallback (URL unreachable)\n-- Source: " .. url .. "\nprint(\"Termux:game v11.4 fallback file ready\")\n"
                local it = AddVFSItem(fname, "file", stub, "Nano-Studio.EZ/scripting/Luau")
                SaveFileToDisk(it); SelectFileById(it.id); RefreshFinder(); RefreshExplorer()
                TermuxPrint("[AUTO-CREATE] URL unreachable -> created " .. it.name .. " at termux/assets/", Color3.fromRGB(251, 191, 36))
            end
        end
    elseif cmd == "saveassets" then
        VFS.EnsureAssetsPath(false)
        local count = 0
        for _, it in ipairs(VFS.Items) do
            if it.kind == "file" and SaveFileToDisk(it) then count += 1 end
        end
        TermuxPrint("Synced " .. tostring(count) .. " files -> c://Delta/Workspace/termux/assets/", Theme.Success)
    elseif cmd == "sound" then
        local mode = string.lower(tostring(a1 or ""))
        if mode == "on" then State.ClickSound = true
        elseif mode == "off" then State.ClickSound = false
        else State.ClickSound = not State.ClickSound end
        TermuxPrint("Click SFX: " .. (State.ClickSound and "ON" or "OFF") .. " (" .. State.ClickSoundId .. ")", State.ClickSound and Theme.Success or Theme.TextMuted)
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
local EdDotBtn = Create("ImageButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0, 22, 0, 22), BackgroundTransparency = 1, Image = VFS.Icons.DotsH, ScaleType = Enum.ScaleType.Fit, ImageColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, Parent = EdBar })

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

do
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
end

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
        ui.ico.ImageColor3 = on and Color3.new(1, 1, 1) or Theme.TextMuted
        ui.ico.ImageTransparency = on and 0 or 0.22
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
local function SetSidebarOpen(open, instant)
    SidebarOpen = open
    Sidebar.Visible = true
    SidebarDivider.Visible = open
    HamburgerIcon.ImageColor3 = open and Color3.new(1, 1, 1) or Theme.AccentBright
    local targetSideSize = open and UDim2.new(0, RAIL_W, 1, -44) or UDim2.new(0, 0, 1, -44)
    local targetBodyPos = open and UDim2.new(0, RAIL_W, 0, 44) or UDim2.new(0, 0, 0, 44)
    local targetBodySize = open and UDim2.new(1, -RAIL_W, 1, -44) or UDim2.new(1, 0, 1, -44)
    if instant then
        Sidebar.Size = targetSideSize
        Body.Position = targetBodyPos
        Body.Size = targetBodySize
        Sidebar.Visible = open
    else
        Tween(Sidebar, { Size = targetSideSize }, 0.18)
        Tween(Body, { Position = targetBodyPos, Size = targetBodySize }, 0.18)
        task.delay(0.19, function()
            if not SidebarOpen and Sidebar and Sidebar.Parent then
                Sidebar.Visible = false
            end
        end)
    end
end
TrackConnection(HamburgerBtn.MouseButton1Click:Connect(function()
    SetSidebarOpen(not SidebarOpen, false)
end))
TrackConnection(HamburgerBtn.MouseEnter:Connect(function() HamburgerIcon.ImageColor3 = Theme.AccentBright end))
TrackConnection(HamburgerBtn.MouseLeave:Connect(function() HamburgerIcon.ImageColor3 = SidebarOpen and Color3.new(1, 1, 1) or Theme.AccentBright end))
TrackConnection(MinBtn.MouseButton1Click:Connect(function() State.WindowOpen = false; MainWindow.Visible = false end))
TrackConnection(CloseBtn.MouseButton1Click:Connect(function() CleanupAll() end))

--// Telemetry Loop (0.5s)
do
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
        local frameMs = (LatestFPS > 0) and (1000 / LatestFPS) or 16.67
        TermuxForecast:Push(LatestFPS, LatestPing, LatestMemMB, frameMs)
        if #TermuxForecast.FPS >= 3 then
            local rep = TermuxForecast:Compute()
            ValForecast.Text = TermuxForecast:FormatSummary(rep)
            ValForecast.TextColor3 = (rep.risk == "CRITICAL" and Theme.Danger) or (rep.risk == "HIGH" and Color3.fromRGB(251, 191, 36)) or Theme.AccentBright
            local medFps = math.floor(TermuxForecast:Median(TermuxForecast.FPS) + 0.5)
            ReadyPillText.Text = string.format("● %s %d", rep.grade, rep.stability)
            ReadyPillText.TextColor3 = (rep.risk == "LOW" and Theme.Success) or (rep.risk == "CRITICAL" and Theme.Danger) or Color3.fromRGB(251, 191, 36)
            if medFps > 0 then
                WatermarkTagText.Text = CustomTagPrefix .. " | " .. tostring(medFps) .. " FPS"
            end
        end
    end
end))
end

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



--// v10.0 Global Keyboard Shortcuts (VS Code-style, safe when typing in TextBox)
do
    TrackConnection(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed or UserInputService:GetFocusedTextBox() then return end
        local kc = input.KeyCode
        local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
        local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
        if kc == Enum.KeyCode.RightShift or kc == Enum.KeyCode.F8 then
            State.WindowOpen = not State.WindowOpen
            MainWindow.Visible = State.WindowOpen
        elseif ctrl and kc == Enum.KeyCode.B then
            SetSidebarOpen(not SidebarOpen, false)
        elseif ctrl and shift and kc == Enum.KeyCode.T then
            State.WindowOpen = true; MainWindow.Visible = true
            SelectTab("Termux")
        elseif ctrl and shift and kc == Enum.KeyCode.E then
            State.WindowOpen = true; MainWindow.Visible = true
            SelectTab("code-the-vscode")
        end
    end))
end


--// v11.2 Global Click Sound Effect (Auto-binds all current & dynamic buttons!)
do
    local clickSfx = Create("Sound", {
        Name = "TermuxClickSFX",
        SoundId = State.ClickSoundId,
        Volume = 0.45,
        Parent = ScreenGui,
    })
    local boundBtns = setmetatable({}, { __mode = "k" })
    local function playClick()
        if State.ClickSound and not Destroyed and clickSfx and clickSfx.Parent then
            pcall(function()
                clickSfx.TimePosition = 0
                clickSfx:Play()
            end)
        end
    end
    local function bindButton(obj)
        if not obj or boundBtns[obj] then return end
        if obj:IsA("TextButton") or obj:IsA("ImageButton") then
            boundBtns[obj] = true
            TrackConnection(obj.MouseButton1Click:Connect(playClick))
        end
    end
    for _, d in ipairs(ScreenGui:GetDescendants()) do
        bindButton(d)
    end
    TrackConnection(ScreenGui.DescendantAdded:Connect(bindButton))
end


--// v11.4 Auto-Create & Auto-Heal Missing Folders/Files at Exact Target Path
--   (c://Delta/Workspace/termux/assets/ and termux/assets/song/)
VFS.EnsureAssetsPath = function(silent)
    local created = {}
    local hasFolderAPI = (type(isfolder) == "function" and type(makefolder) == "function")
    local hasFileAPI = (type(writefile) == "function")
    local hasIsFile = (type(isfile) == "function")

    if hasFolderAPI then
        for _, dir in ipairs({ "termux", VFS.AssetsDiskRoot, VFS.SongDiskRoot }) do
            local exists = false
            pcall(function() exists = isfolder(dir) end)
            if not exists then
                local ok = pcall(function() makefolder(dir) end)
                if ok then table.insert(created, dir .. "/") end
            end
        end
    end

    if hasFileAPI then
        local songJsonPath = VFS.SongDiskRoot .. "/song.json"
        local songLuaPath  = VFS.AssetsDiskRoot .. "/song.lua"
        local mainLuaPath  = VFS.AssetsDiskRoot .. "/main.lua"

        local function ensureFile(fpath, content)
            local okRead = false
            if hasIsFile then
                pcall(function() okRead = isfile(fpath) end)
            end
            if not okRead then
                local ok = pcall(function() writefile(fpath, content) end)
                if ok then table.insert(created, fpath) end
            end
        end

        ensureFile(songJsonPath, "{\n  \"project\": \"Termux:game\",\n  \"version\": \"11.4\",\n  \"soundId\": \"" .. State.ClickSoundId .. "\",\n  \"assets\": \"c://Delta/Workspace/termux/assets/song\"\n}\n")
        ensureFile(songLuaPath, "-- Auto-created by Termux:game v11.4\nreturn { ClickSFX = \"" .. State.ClickSoundId .. "\", Enabled = true }\n")
        local mainItem = FindVFSItemByName("main.lua")
        if mainItem then
            ensureFile(mainLuaPath, tostring(mainItem.content or ""))
        end
    end

    -- Also ensure matching VFS entry exists so Finder/Editor never miss it
    if not FindVFSItemByName("song.lua") then
        AddVFSItem("song.lua", "file", "-- Auto-created by Termux:game v11.4\nreturn { ClickSFX = \"" .. State.ClickSoundId .. "\", Enabled = true }\n", "Nano-Studio.EZ/scripting/Luau")
    end

    if not silent and #created > 0 then
        Notify("Auto-Created", "สร้างไฟล์/โฟลเดอร์ที่ขาดอัตโนมัติ: " .. tostring(#created) .. " รายการ", 2.8, "success")
    end
    return created
end
pcall(function() VFS.EnsureAssetsPath(true) end)

--// Boot
ApplyPreview()
ApplySplit("3:2")
SelectFileById(VFS.ActiveFileId)
RefreshFinder()
RefreshDesign()
SelectTab("Home")
Notify("Termux:game v11.4", "โหลดหน้าตาแบบใหม่ตรงตามภาพตัวอย่างทั้ง 7 แท็บเรียบร้อย!", 3, "success")
