-- Ai Nano Hub : Connected with Nano Studio.EZ.TH (Nano ai = offline, Nano Gemini = Google Gemini API)
local DEFAULT_API_KEY = "AQ.Ab8RN6KCDClJVXEyf1Tnb_kYkq6WRP9vhUhnoYOWPxQpY-Dp-g"
local GEMINI_MODEL = "gemini-flash-latest"
local WEB_URL = "https://github.com/hacker0030mp/STAR_CUP_DSNPLO_HUB.net/blob/main/All/Scripts/dev/Docs/main/Raw/Windows/Pin/Scrop/Docs/Download/info/Definitely/main-ai-nano-hub.lua"

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local Http = game:GetService("HttpService")
local LP = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
if env.AiNanoHubCleanup then pcall(env.AiNanoHubCleanup) end

local DIR = "AiNanoHub"
pcall(function() if not isfolder(DIR) then makefolder(DIR) end end)
local function read(n) local ok, d = pcall(readfile, DIR .. "/" .. n) return ok and d or nil end
local function write(n, d) pcall(writefile, DIR .. "/" .. n, d) end
local function load(n, default)
    local raw = read(n)
    if not raw or raw == "" then return default end
    local ok, d = pcall(function() return Http:JSONDecode(raw) end)
    return (ok and type(d) == "table") and d or default
end

local cfg = load("chat_config.json", {})
cfg.lang = cfg.lang or "TH"
cfg.model = cfg.model or "Nano Gemini"
cfg.scale = cfg.scale or 1
cfg.speed = cfg.speed or 2.2
local history = load("chat_history.json", {})
local learned = load("learned.json", {})

local savedKey = read("gemini_key.txt")
local apiKey = (savedKey and savedKey:gsub("%s", "") ~= "") and savedKey:gsub("%s", "") or DEFAULT_API_KEY

local function save() write("chat_config.json", Http:JSONEncode(cfg)) end

local L = {
    TH = {
        chat = "แชท AI", set = "ตั้งค่า", hint = "พิมพ์ข้อความ...", send = "ส่ง", copy = "คัดลอก", copied = "คัดลอกแล้ว",
        clear = "ล้างแชท", lang = "ภาษา: ไทย", model = "โมเดล: ", size = "ขนาดหน้าต่าง", speed = "ความเร็วพิมพ์ (ตัว/วินาที)",
        key = "วาง Gemini API key แล้วกด Enter", keyok = "มีคีย์พร้อมใช้ (วางใหม่เพื่อเปลี่ยน)", keydel = "ลบคีย์กำหนดเอง",
        keyreset = "คืนค่าคีย์เริ่มต้น", nokey = "ยังไม่ได้ใส่ API key ให้ไปที่แท็บตั้งค่า",
        hello = "สวัสดีครับ ผมคือ Ai Nano (เชื่อมกับ Nano Studio.EZ.TH) พิมพ์ถามได้เลย",
        time = "ตอนนี้เวลา ", teach = "จำแล้วครับ: ",
        nomic = "แมพนี้หรือบัญชีนี้ใช้ไมค์ในสคริปต์ไม่ได้ ให้กดไมค์บนคีย์บอร์ดมือถือในช่องข้อความแทน",
        listen = "กำลังฟัง... กดปุ่มหยุดเพื่อส่ง",
        unknown = "ผมยังไม่รู้เรื่องนี้ สอนได้โดยพิมพ์ สอน: คำถาม = คำตอบ หรือเปลี่ยนเป็น Nano Gemini",
        fail = "เชื่อมต่อ Gemini ไม่สำเร็จ: ",
        nohttp = "Executor นี้ไม่รองรับคำสั่ง HTTP request",
        syncExp = "คัดลอกข้อมูลไปเว็บ (Export Sync JSON)",
        syncExpOk = "คัดลอก Sync JSON แล้ว นำไปวางในเว็บ Nano Studio.EZ.TH ได้เลย",
        syncImpHint = "วาง Sync JSON จากเว็บ แล้วกด Enter เพื่อนำเข้า",
        syncImpOk = "นำเข้าข้อมูลจากเว็บสำเร็จแล้ว!",
        syncImpBad = "รูปแบบ Sync JSON ไม่ถูกต้อง",
        openWeb = "คัดลอกลิงก์ Nano Studio.EZ.TH",
    },
    EN = {
        chat = "AI Chat", set = "Settings", hint = "Type a message...", send = "Send", copy = "Copy", copied = "Copied",
        clear = "Clear chat", lang = "Language: English", model = "Model: ", size = "Window size", speed = "Typing speed (chars/s)",
        key = "Paste Gemini API key, press Enter", keyok = "Key ready (paste to replace)", keydel = "Delete custom key",
        keyreset = "Restore default key", nokey = "No API key yet. Open Settings.",
        hello = "Hello, I am Ai Nano (linked with Nano Studio.EZ.TH). Ask me anything.",
        time = "The time is ", teach = "Learned: ",
        nomic = "The in-script mic does not work in this map or account. Use your phone keyboard's mic in the text box.",
        listen = "Listening... press stop to send",
        unknown = "I don't know that yet. Teach me with teach: question = answer, or switch to Nano Gemini.",
        fail = "Gemini request failed: ",
        nohttp = "This executor does not support HTTP requests.",
        syncExp = "Copy Sync JSON for Website",
        syncExpOk = "Sync JSON copied. Paste it into Nano Studio.EZ.TH.",
        syncImpHint = "Paste Sync JSON from website, press Enter",
        syncImpOk = "Imported sync data from website!",
        syncImpBad = "Invalid Sync JSON format",
        openWeb = "Copy Nano Studio.EZ.TH URL",
    },
}
local function T(k) return L[cfg.lang][k] end

local BG, CARD = Color3.fromRGB(16, 10, 30), Color3.fromRGB(38, 24, 66)
local PURPLE, GLOW, WHITE = Color3.fromRGB(124, 58, 237), Color3.fromRGB(196, 150, 255), Color3.fromRGB(245, 240, 255)
local conns, running = {}, true
local function on(sig, fn) table.insert(conns, sig:Connect(fn)) end

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local function round(o, r) new("UICorner", { CornerRadius = UDim.new(0, r or 10) }, o) end
local function box(class, props, parent)
    props.BorderSizePixel = 0
    props.BackgroundColor3 = props.BackgroundColor3 or CARD
    if class ~= "Frame" and class ~= "ImageLabel" and class ~= "ImageButton" and class ~= "ScrollingFrame" then
        props.Font = props.Font or Enum.Font.Gotham
        props.TextSize = props.TextSize or 13
        props.TextColor3 = props.TextColor3 or WHITE
        props.TextWrapped = true
    end
    local o = new(class, props, parent)
    round(o)
    return o
end
local function asset(id) return "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420" end

local gui = new("ScreenGui", { Name = "AiNanoChat", ResetOnSpawn = false, DisplayOrder = 999 },
    (gethui and gethui()) or game:GetService("CoreGui"))
env.AiNanoHubCleanup = function()
    running = false
    if env.AiNanoStopMic then env.AiNanoStopMic() end
    for _, c in ipairs(conns) do c:Disconnect() end
    gui:Destroy()
end

local main = box("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(520, 330), BackgroundColor3 = BG, Image = asset(105894133337220),
    ImageTransparency = 0.75, ScaleType = Enum.ScaleType.Crop, Visible = false }, gui)
new("UIStroke", { Color = PURPLE, Thickness = 2 }, main)
local scale = new("UIScale", {}, main)
local function fit()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    scale.Scale = math.min(cfg.scale, (vp.X - 20) / 520, (vp.Y - 20) / 330)
end
fit()
if workspace.CurrentCamera then on(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fit) end

local texts = {}
local function bind(o, prop, fn) texts[#texts + 1] = { o, prop, fn } o[prop] = fn() end
local function refresh() for _, t in ipairs(texts) do t[1][t[2]] = t[3]() end end
local function key(k) return function() return T(k) end end

local chatPage = box("Frame", { Position = UDim2.fromOffset(8, 44), Size = UDim2.new(1, -16, 1, -52), BackgroundTransparency = 1 }, main)
local setPage = box("ScrollingFrame", { Position = chatPage.Position, Size = chatPage.Size, BackgroundTransparency = 1,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollBarThickness = 3, Visible = false }, main)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, setPage)

local function button(parent, pos, size, label, fn)
    local b = box("TextButton", { Position = pos, Size = size, BackgroundColor3 = PURPLE, Font = Enum.Font.GothamBold }, parent)
    bind(b, "Text", label)
    on(b.Activated, function() fn(b) end)
    return b
end
local function tab(x, name, page)
    button(main, UDim2.fromOffset(x, 8), UDim2.fromOffset(110, 30), key(name), function()
        chatPage.Visible, setPage.Visible = page == chatPage, page == setPage
        page.Position = UDim2.fromOffset(30, 44)
        TS:Create(page, TweenInfo.new(0.2), { Position = UDim2.fromOffset(8, 44) }):Play()
    end)
end
tab(8, "chat", chatPage)
tab(124, "set", setPage)

local scroll = box("ScrollingFrame", { Size = UDim2.new(1, 0, 1, -40), BackgroundTransparency = 1,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollBarThickness = 3 }, chatPage)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
local input = box("TextBox", { Position = UDim2.new(0, 90, 1, -34), Size = UDim2.new(1, -230, 0, 34), Text = "", ClearTextOnFocus = false }, chatPage)
bind(input, "PlaceholderText", key("hint"))

local count = 0
local function bottom() task.defer(function() scroll.CanvasPosition = Vector2.new(0, 1e7) end) end
local function bubble(role, text, animate)
    count += 1
    local row = box("Frame", { Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = role == "user" and PURPLE or CARD, LayoutOrder = count }, scroll)
    new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, row)
    local msg = box("TextLabel", { Size = UDim2.new(1, role == "ai" and -64 or 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Text = text }, row)
    if role == "ai" then
        button(row, UDim2.new(1, -58, 0, 0), UDim2.fromOffset(58, 22), key("copy"), function()
            if setclipboard then setclipboard(text) end
        end).TextSize = 11
    end
    if animate then
        task.spawn(function()
            local total, shown = utf8.len(text) or 0, 0
            while running and msg.Parent and shown < total do
                shown = math.min(total, shown + 10 ^ cfg.speed * task.wait())
                msg.Text = text:sub(1, (utf8.offset(text, math.floor(shown) + 1) or #text + 1) - 1)
                bottom()
            end
            msg.Text = text
        end)
    end
    bottom()
end

local function rebuildChat()
    for _, c in ipairs(scroll:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    count = 0
    if #history == 0 then
        bubble("ai", T("hello"))
    else
        for _, h in ipairs(history) do bubble(h.role, h.text) end
    end
end

local function typing()
    count += 1
    local row = box("Frame", { Size = UDim2.fromOffset(110, 34), LayoutOrder = count }, scroll)
    local parts = {}
    for i, ch in ipairs({ "(", "•", "•", "•", ")" }) do
        parts[i] = box("TextLabel", { Size = UDim2.fromOffset(18, 34), Text = ch, TextSize = 20, TextColor3 = GLOW, BackgroundTransparency = 1 }, row)
    end
    task.spawn(function()
        while running and row.Parent do
            for i, p in ipairs(parts) do
                local w = math.sin(os.clock() * 8 - i)
                p.Position = UDim2.fromOffset(i * 18 - 8, -w * 5)
                p.TextColor3 = w > 0 and WHITE or GLOW
            end
            task.wait()
        end
    end)
    bottom()
    return function() row:Destroy() end
end

-- offline calculator: + - * / ^ and brackets
local function calc(s)
    s = s:gsub("%s", "")
    local i = 1
    local function eat(c) if s:sub(i, i) == c then i += 1 return true end end
    local expr, unary
    local function atom()
        if eat("(") then local v = expr() assert(eat(")")) return v end
        local n = assert(s:match("^%d+%.?%d*", i))
        i += #n
        return tonumber(n)
    end
    local function power() local v = atom() if eat("^") then v = v ^ unary() end return v end
    function unary() if eat("-") then return -unary() end return power() end
    local function term()
        local v = unary()
        while true do
            if eat("*") then v *= unary() elseif eat("/") then v /= unary() else return v end
        end
    end
    function expr()
        local v = term()
        while true do
            if eat("+") then v += term() elseif eat("-") then v -= term() else return v end
        end
    end
    local v = expr()
    assert(i > #s)
    return v
end

local function offline(q)
    local low = q:lower()
    local rest = q:match("^สอน:%s*(.+)") or q:match("^[Tt]each:%s*(.+)")
    if rest then
        local a, b = rest:match("^(.-)%s*=%s*(.+)$")
        if a and a ~= "" and b and b ~= "" then
            learned[a:lower()] = b
            write("learned.json", Http:JSONEncode(learned))
            return T("teach") .. a .. " = " .. b
        end
    end
    if learned[low] then return learned[low] end
    if q:find("%d%s*[%+%-%*/%^]") then
        local ok, v = pcall(calc, q)
        if ok then return q .. " = " .. tostring(v) end
    end
    if low:find("สวัสดี") or low:find("hello") or low == "hi" then return T("hello") end
    if low:find("เวลา") or low:find("time") then return T("time") .. os.date("%H:%M") end
    return T("unknown")
end

local function buildLearnedPrompt()
    local list, n = {}, 0
    for k, v in pairs(learned) do
        n += 1
        if n <= 30 then
            list[#list + 1] = tostring(k) .. " => " .. tostring(v)
        end
    end
    if #list == 0 then return "" end
    return "\nUser-taught facts (use when relevant): " .. table.concat(list, "; ")
end

local function gemini(q)
    if q:match("^สอน:") or q:match("^[Tt]each:") then return offline(q) end
    if apiKey == "" then return T("nokey") end
    local sendFn = request or http_request or (syn and syn.request)
    if not sendFn then return T("nohttp") end

    local contents = {}
    for i = math.max(1, #history - 8), #history do
        local h = history[i]
        if #contents > 0 or h.role == "user" then
            contents[#contents + 1] = { role = h.role == "ai" and "model" or "user", parts = { { text = h.text } } }
        end
    end
    if #contents == 0 then
        contents[1] = { role = "user", parts = { { text = q } } }
    end

    local ok, out = pcall(function()
        local res = sendFn({
            Url = "https://generativelanguage.googleapis.com/v1beta/models/" .. GEMINI_MODEL .. ":generateContent",
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json", ["x-goog-api-key"] = apiKey },
            Body = Http:JSONEncode({
                system_instruction = { parts = { { text = "You are Nano Gemini, the assistant in Ai Nano Hub (connected to Nano Studio.EZ.TH). Reply in " ..
                    (cfg.lang == "TH" and "Thai." or "English.") .. buildLearnedPrompt() } } },
                contents = contents,
            }),
        })
        if not res or not res.Body then error("Empty HTTP response", 0) end
        local data = Http:JSONDecode(res.Body)
        if data.error then error(tostring(res.StatusCode or "") .. " " .. tostring(data.error.message or "error"), 0) end
        if not data.candidates or not data.candidates[1] or not data.candidates[1].content then
            error("No candidate response", 0)
        end
        local answer = ""
        for _, p in ipairs(data.candidates[1].content.parts or {}) do answer ..= p.text or "" end
        return answer ~= "" and answer or "Empty answer"
    end)
    return ok and out or (T("fail") .. tostring(out))
end

local busy = false
local speakNext = false
local function speak(text)
    pcall(function()
        local tts = new("AudioTextToSpeech", { Text = text:sub(1, 300) }, gui)
        local out = new("AudioDeviceOutput", {}, gui)
        new("Wire", { SourceInstance = tts, TargetInstance = out }, tts)
        tts:LoadAsync()
        tts:Play()
        tts.Ended:Once(function() tts:Destroy() out:Destroy() end)
    end)
end
local function remember(role, text)
    table.insert(history, { role = role, text = text })
    while #history > 40 do table.remove(history, 1) end
    write("chat_history.json", Http:JSONEncode(history))
end
local function send()
    local q = input.Text:match("^%s*(.-)%s*$")
    if busy or q == "" then return end
    busy, input.Text = true, ""
    bubble("user", q)
    remember("user", q)
    local stop = typing()
    task.spawn(function()
        local answer
        if cfg.model == "Nano Gemini" then answer = gemini(q) else task.wait(0.6) answer = offline(q) end
        busy = false
        if not running then return end
        stop()
        bubble("ai", answer, true)
        remember("ai", answer)
        if speakNext and cfg.lang == "EN" then speak(answer) end
        speakNext = false
    end)
end
button(chatPage, UDim2.new(1, -60, 1, -34), UDim2.fromOffset(60, 34), key("send"), send)
button(chatPage, UDim2.new(1, -136, 1, -34), UDim2.fromOffset(30, 34), function() return "✕" end, function() input.Text = "" end)
local modelBtn = button(chatPage, UDim2.new(0, 0, 1, -34), UDim2.fromOffset(84, 34), function() return cfg.model end, function()
    cfg.model = cfg.model == "Nano ai" and "Nano Gemini" or "Nano ai"
    save()
    refresh()
end)
modelBtn.TextSize = 11

-- voice input: Roblox AudioSpeechToText (needs voice chat enabled for this account and map)
local stt, wire
local function stopMic()
    if wire then wire:Destroy() wire = nil end
    if stt then stt:Destroy() stt = nil end
end
button(chatPage, UDim2.new(1, -102, 1, -34), UDim2.fromOffset(38, 34), function() return stt and "🎤" or "📞" end, function()
    if stt then
        stopMic()
        refresh()
        speakNext = input.Text ~= "" and not busy
        send()
        return
    end
    local mic = LP:FindFirstChildOfClass("AudioDeviceInput")
    local ok = mic and pcall(function()
        stt = new("AudioSpeechToText", { Enabled = true }, gui)
        wire = new("Wire", { SourceInstance = mic, TargetInstance = stt }, stt)
        local current = stt
        on(current:GetPropertyChangedSignal("Text"), function() input.Text = current.Text end)
    end)
    if ok then
        input.Text = ""
        bubble("ai", T("listen"))
    else
        stopMic()
        bubble("ai", T("nomic"))
    end
    refresh()
end)

env.AiNanoStopMic = stopMic

-- scroll buttons at the top of the window
local function jump(dir)
    scroll.CanvasPosition = Vector2.new(0, math.max(0, scroll.CanvasPosition.Y + dir * scroll.AbsoluteWindowSize.Y * 0.8))
end
button(main, UDim2.new(1, -84, 0, 8), UDim2.fromOffset(36, 30), function() return "▲" end, function() jump(-1) end)
button(main, UDim2.new(1, -44, 0, 8), UDim2.fromOffset(36, 30), function() return "▼" end, function() jump(1) end)
on(input.FocusLost, function(enter) if enter then send() end end)

local order = 0
local function item(o) order += 1 o.LayoutOrder = order return o end
local full = UDim2.new(1, -8, 0, 34)
item(button(setPage, UDim2.new(), full, key("lang"), function() cfg.lang = cfg.lang == "TH" and "EN" or "TH" save() refresh() end))
item(button(setPage, UDim2.new(), full, function() return T("model") .. cfg.model end, function()
    cfg.model = cfg.model == "Nano ai" and "Nano Gemini" or "Nano ai" save() refresh()
end))

-- Sync with Nano Studio.EZ.TH website
item(button(setPage, UDim2.new(), full, key("syncExp"), function()
    local payload = Http:JSONEncode({
        source = "Ai Nano Hub (Roblox)",
        version = 1,
        cfg = { lang = cfg.lang, model = cfg.model },
        learned = learned,
        history = history,
    })
    if setclipboard then setclipboard(payload) end
    bubble("ai", T("syncExpOk"))
end))

local syncBox = item(box("TextBox", { Size = full, Text = "", ClearTextOnFocus = false }, setPage))
bind(syncBox, "PlaceholderText", key("syncImpHint"))
on(syncBox.FocusLost, function(enter)
    if not enter then return end
    local raw = syncBox.Text:match("^%s*(.-)%s*$")
    syncBox.Text = ""
    if raw == "" then return end
    local ok, data = pcall(function() return Http:JSONDecode(raw) end)
    if not ok or type(data) ~= "table" then
        bubble("ai", T("syncImpBad"))
        return
    end
    if type(data.learned) == "table" then
        for k, v in pairs(data.learned) do
            if type(k) == "string" and type(v) == "string" then
                learned[k:lower()] = v
            end
        end
        write("learned.json", Http:JSONEncode(learned))
    end
    if type(data.history) == "table" then
        local clean = {}
        for _, h in ipairs(data.history) do
            if type(h) == "table" and (h.role == "user" or h.role == "ai") and type(h.text) == "string" then
                table.insert(clean, { role = h.role, text = h.text })
            end
        end
        while #clean > 40 do table.remove(clean, 1) end
        if #clean > 0 then
            history = clean
            write("chat_history.json", Http:JSONEncode(history))
        end
    end
    if type(data.cfg) == "table" then
        if data.cfg.lang == "TH" or data.cfg.lang == "EN" then cfg.lang = data.cfg.lang end
        if data.cfg.model == "Nano ai" or data.cfg.model == "Nano Gemini" then cfg.model = data.cfg.model end
        save()
    end
    refresh()
    rebuildChat()
    bubble("ai", T("syncImpOk"))
end)

item(button(setPage, UDim2.new(), full, key("openWeb"), function()
    if setclipboard then setclipboard(WEB_URL) end
    bubble("ai", T("copied") .. ": " .. WEB_URL)
end))

local keyBox = item(box("TextBox", { Size = full, Text = "" }, setPage))
bind(keyBox, "PlaceholderText", function() return T(apiKey == "" and "key" or "keyok") end)
on(keyBox.FocusLost, function()
    local k = keyBox.Text:gsub("%s", "")
    keyBox.Text = ""
    if k ~= "" then apiKey = k write("gemini_key.txt", k) refresh() end
end)

item(button(setPage, UDim2.new(), full, key("keyreset"), function()
    apiKey = DEFAULT_API_KEY
    write("gemini_key.txt", DEFAULT_API_KEY)
    refresh()
end))

item(button(setPage, UDim2.new(), full, key("keydel"), function()
    apiKey = ""
    write("gemini_key.txt", "")
    pcall(delfile, DIR .. "/gemini_key.txt")
    refresh()
end))

local function slider(label, min, max, field, show)
    local card = item(box("Frame", { Size = UDim2.new(1, -8, 0, 52) }, setPage))
    local title = box("TextLabel", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1 }, card)
    local track = box("Frame", { Position = UDim2.new(0, 14, 0, 32), Size = UDim2.new(1, -28, 0, 10), BackgroundColor3 = BG, Active = true }, card)
    local fill = box("Frame", { BackgroundColor3 = GLOW }, track)
    local function text() return T(label) .. " : " .. show(cfg[field]) end
    local function draw() fill.Size = UDim2.fromScale(math.clamp((cfg[field] - min) / (max - min), 0, 1), 1) title.Text = text() end
    bind(title, "Text", text)
    draw()
    local drag = false
    local function set(x)
        cfg[field] = min + (max - min) * math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        draw()
    end
    local function press(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
    on(track.InputBegan, function(i) if press(i) then drag = true setPage.ScrollingEnabled = false set(i.Position.X) end end)
    on(UIS.InputChanged, function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then set(i.Position.X) end
    end)
    on(UIS.InputEnded, function(i)
        if drag and press(i) then drag = false setPage.ScrollingEnabled = true if field == "scale" then fit() end save() end
    end)
end
slider("size", 0.7, 1.3, "scale", function(v) return string.format("%.2fx", v) end)
slider("speed", 1, math.log10(9000000), "speed", function(v) return tostring(math.floor(10 ^ v + 0.5)) end)

item(button(setPage, UDim2.new(), full, key("clear"), function()
    if busy then return end
    table.clear(history)
    write("chat_history.json", "[]")
    rebuildChat()
end))

-- draggable round watermark: tap to open or close
local mark = box("ImageButton", { Position = UDim2.fromOffset(18, 90), Size = UDim2.fromOffset(56, 56),
    BackgroundColor3 = BG, Image = "", Visible = false, ZIndex = 5 }, gui)
mark.Image = asset(84510410737410)
mark:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
new("UIStroke", { Color = GLOW, Thickness = 2.5 }, mark)
local start, origin, moved
on(mark.InputBegan, function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        start, origin, moved = i.Position, mark.Position, false
    end
end)
on(UIS.InputChanged, function(i)
    if start and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
        local d = i.Position - start
        if d.Magnitude > 6 then moved = true end
        if moved then mark.Position = origin + UDim2.fromOffset(d.X, d.Y) end
    end
end)
on(UIS.InputEnded, function(i)
    if start and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1) then
        start = nil
        if not moved then main.Visible = not main.Visible end
    end
end)

rebuildChat()

local splash = box("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(220, 220), BackgroundColor3 = BG, Image = asset(132921533410003) }, gui)
task.delay(1.5, function()
    if not running then return end
    splash:Destroy()
    main.Visible, mark.Visible = true, true
end)
