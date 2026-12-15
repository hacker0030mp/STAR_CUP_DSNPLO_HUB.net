-- [[ ☯DSNPLO HUB☯ - Delta Executor Loader & Key System ]] --

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- การตั้งค่าหลัก
local CONFIG = {
    BrandName = "☯DSNPLO HUB☯",
    Subtitle = "Delta Executor Script Loader",
    CorrectKey = "dsnplo☯hub",
    LogoUrl = "101092168567041",
    DiscordLink = "https://discord.gg/XPQePu42kH",
    TargetScriptUrl = "https://raw.githubusercontent.com/hacker0030mp/STAR_CUP_DSNPLO_HUB.net/refs/heads/main/All/Scripts/dev/Docs/main/Raw/Windows/Pin/Scrop/Docs/Download/info/Definitely/DSNPLO_VORTEX_HUB.lua",
    GuiName = "DSNPLO_HUB_Delta_Loader"
}

-- ลบ UI เก่าหากมีการรันซ้ำ ป้องกัน GUI ซ้อนหรือค้าง
local function removeExistingGui()
    local existingInCore = CoreGui:FindFirstChild(CONFIG.GuiName)
    if existingInCore then
        existingInCore:Destroy()
    end

    local playerGui = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
    if playerGui then
        local existingInPlayer = playerGui:FindFirstChild(CONFIG.GuiName)
        if existingInPlayer then
            existingInPlayer:Destroy()
        end
    end
end

-- เลือก Parent ที่รองรับทั้ง Delta และโหมดทั่วไป
local function getSafeGuiParent()
    local success, result = pcall(function()
        if gethui then
            return gethui()
        end
        return CoreGui
    end)
    if success and result then
        return result
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- คัดลอกข้อความลง Clipboard แบบปลอดภัย
local function copyToClipboard(text)
    local setter = setclipboard or toclipboard or (set_clipboard)
    if type(setter) == "function" then
        local ok = pcall(setter, text)
        return ok
    end
    return false
end

-- โหลดและรันสคริปต์ปลายทางอย่างปลอดภัย
local function executeTargetScript(statusLabel, onSuccess)
    statusLabel.Text = "กำลังโหลดสคริปต์จากเซิร์ฟเวอร์..."
    statusLabel.TextColor3 = Color3.fromRGB(140, 210, 255)

    task.spawn(function()
        local fetchOk, rawCode = pcall(function()
            return game:HttpGet(CONFIG.TargetScriptUrl, true)
        end)

        if not fetchOk or type(rawCode) ~= "string" or #rawCode == 0 then
            statusLabel.Text = "โหลดสคริปต์ไม่สำเร็จ กรุณาตรวจสอบอินเทอร์เน็ตหรือลิงก์"
            statusLabel.TextColor3 = Color3.fromRGB(255, 95, 95)
            return
        end

        local compileFn, compileErr = loadstring(rawCode)
        if type(compileFn) ~= "function" then
            statusLabel.Text = "โค้ดสคริปต์ปลายทางมีข้อผิดพลาด: " .. tostring(compileErr)
            statusLabel.TextColor3 = Color3.fromRGB(255, 95, 95)
            return
        end

        statusLabel.Text = "รหัสผ่านถูกต้อง! กำลังเปิดใช้งาน ☯DSNPLO HUB☯..."
        statusLabel.TextColor3 = Color3.fromRGB(95, 245, 145)
        task.wait(0.35)

        if type(onSuccess) == "function" then
            pcall(onSuccess)
        end

        local runOk, runErr = pcall(compileFn)
        if not runOk then
            warn("[☯DSNPLO HUB☯] Runtime Error: " .. tostring(runErr))
        end
    end)
end

-- สร้างหน้าต่าง UI
local function createLoaderUi()
    removeExistingGui()

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = CONFIG.GuiName
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = getSafeGuiParent()

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 360, 0, 255)
    mainFrame.Position = UDim2.new(0.5, -180, 0.5, -127)
    mainFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.Draggable = true
    mainFrame.Parent = screenGui

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 14)
    mainCorner.Parent = mainFrame

    local mainStroke = Instance.new("UIStroke")
    mainStroke.Color = Color3.fromRGB(0, 210, 255)
    mainStroke.Thickness = 1.5
    mainStroke.Transparency = 0.25
    mainStroke.Parent = mainFrame

    -- แถบด้านบน
    local headerFrame = Instance.new("Frame")
    headerFrame.Name = "Header"
    headerFrame.Size = UDim2.new(1, 0, 0, 62)
    headerFrame.BackgroundColor3 = Color3.fromRGB(28, 31, 42)
    headerFrame.BorderSizePixel = 0
    headerFrame.Parent = mainFrame

    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 14)
    headerCorner.Parent = headerFrame

    local headerFix = Instance.new("Frame")
    headerFix.Size = UDim2.new(1, 0, 0, 14)
    headerFix.Position = UDim2.new(0, 0, 1, -14)
    headerFix.BackgroundColor3 = Color3.fromRGB(28, 31, 42)
    headerFix.BorderSizePixel = 0
    headerFix.Parent = headerFrame

    local logoImage = Instance.new("ImageLabel")
    logoImage.Name = "Logo"
    logoImage.Size = UDim2.new(0, 44, 0, 44)
    logoImage.Position = UDim2.new(0, 12, 0.5, -22)
    logoImage.BackgroundColor3 = Color3.fromRGB(15, 17, 24)
    logoImage.BorderSizePixel = 0
    logoImage.Image = CONFIG.LogoUrl
    logoImage.ScaleType = Enum.ScaleType.Fit
    logoImage.Parent = headerFrame

    local logoCorner = Instance.new("UICorner")
    logoCorner.CornerRadius = UDim.new(0, 10)
    logoCorner.Parent = logoImage

    local logoStroke = Instance.new("UIStroke")
    logoStroke.Color = Color3.fromRGB(0, 210, 255)
    logoStroke.Thickness = 1
    logoStroke.Parent = logoImage

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Size = UDim2.new(1, -105, 0, 24)
    titleLabel.Position = UDim2.new(0, 64, 0, 9)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = CONFIG.BrandName
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.TextSize = 17
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = headerFrame

    local subtitleLabel = Instance.new("TextLabel")
    subtitleLabel.Name = "Subtitle"
    subtitleLabel.Size = UDim2.new(1, -105, 0, 18)
    subtitleLabel.Position = UDim2.new(0, 64, 0, 33)
    subtitleLabel.BackgroundTransparency = 1
    subtitleLabel.Text = CONFIG.Subtitle
    subtitleLabel.TextColor3 = Color3.fromRGB(155, 165, 190)
    subtitleLabel.TextSize = 12
    subtitleLabel.Font = Enum.Font.Gotham
    subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    subtitleLabel.Parent = headerFrame

    local closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Size = UDim2.new(0, 30, 0, 30)
    closeButton.Position = UDim2.new(1, -40, 0.5, -15)
    closeButton.BackgroundColor3 = Color3.fromRGB(45, 32, 38)
    closeButton.Text = "X"
    closeButton.TextColor3 = Color3.fromRGB(255, 110, 110)
    closeButton.TextSize = 14
    closeButton.Font = Enum.Font.GothamBold
    closeButton.Parent = headerFrame

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 8)
    closeCorner.Parent = closeButton

    closeButton.MouseButton1Click:Connect(function()
        screenGui:Destroy()
    end)

    -- ช่องกรอกรหัสผ่าน
    local keyBox = Instance.new("TextBox")
    keyBox.Name = "KeyInput"
    keyBox.Size = UDim2.new(1, -32, 0, 42)
    keyBox.Position = UDim2.new(0, 16, 0, 78)
    keyBox.BackgroundColor3 = Color3.fromRGB(30, 34, 46)
    keyBox.BorderSizePixel = 0
    keyBox.PlaceholderText = "กรอกรหัสผ่านเพื่อปลดล็อกสคริปต์..."
    keyBox.PlaceholderColor3 = Color3.fromRGB(130, 140, 165)
    keyBox.Text = ""
    keyBox.ClearTextOnFocus = false
    keyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    keyBox.TextSize = 14
    keyBox.Font = Enum.Font.Gotham
    keyBox.Parent = mainFrame

    local keyCorner = Instance.new("UICorner")
    keyCorner.CornerRadius = UDim.new(0, 10)
    keyCorner.Parent = keyBox

    local keyStroke = Instance.new("UIStroke")
    keyStroke.Color = Color3.fromRGB(65, 75, 100)
    keyStroke.Thickness = 1
    keyStroke.Parent = keyBox

    -- ปุ่มยืนยันรหัสผ่านและโหลดสคริปต์
    local submitButton = Instance.new("TextButton")
    submitButton.Name = "SubmitButton"
    submitButton.Size = UDim2.new(1, -32, 0, 40)
    submitButton.Position = UDim2.new(0, 16, 0, 130)
    submitButton.BackgroundColor3 = Color3.fromRGB(0, 165, 225)
    submitButton.Text = "ยืนยันรหัสผ่านและโหลดสคริปต์"
    submitButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    submitButton.TextSize = 14
    submitButton.Font = Enum.Font.GothamBold
    submitButton.Parent = mainFrame

    local submitCorner = Instance.new("UICorner")
    submitCorner.CornerRadius = UDim.new(0, 10)
    submitCorner.Parent = submitButton

    -- ปุ่มคัดลอกลิงก์ Discord
    local discordButton = Instance.new("TextButton")
    discordButton.Name = "DiscordButton"
    discordButton.Size = UDim2.new(1, -32, 0, 34)
    discordButton.Position = UDim2.new(0, 16, 0, 178)
    discordButton.BackgroundColor3 = Color3.fromRGB(55, 65, 125)
    discordButton.Text = "ติดตามช่องทางดิสคอร์ด (คัดลอกลิงก์)"
    discordButton.TextColor3 = Color3.fromRGB(235, 240, 255)
    discordButton.TextSize = 13
    discordButton.Font = Enum.Font.GothamSemibold
    discordButton.Parent = mainFrame

    local discordCorner = Instance.new("UICorner")
    discordCorner.CornerRadius = UDim.new(0, 10)
    discordCorner.Parent = discordButton

    -- แถบสถานะด้านล่าง
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "StatusLabel"
    statusLabel.Size = UDim2.new(1, -24, 0, 24)
    statusLabel.Position = UDim2.new(0, 12, 1, -30)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "รหัสผ่าน: " .. CONFIG.CorrectKey .. " | พร้อมใช้งาน"
    statusLabel.TextColor3 = Color3.fromRGB(165, 175, 200)
    statusLabel.TextSize = 11
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
    statusLabel.Parent = mainFrame

    local isBusy = false

    submitButton.MouseButton1Click:Connect(function()
        if isBusy then
            return
        end

        local enteredKey = keyBox.Text
        if enteredKey == CONFIG.CorrectKey then
            isBusy = true
            submitButton.BackgroundColor3 = Color3.fromRGB(40, 175, 105)
            keyStroke.Color = Color3.fromRGB(40, 175, 105)
            executeTargetScript(statusLabel, function()
                local fadeOut = TweenService:Create(mainFrame, TweenInfo.new(0.25), {
                    Position = UDim2.new(0.5, -180, 0.5, -100)
                })
                fadeOut:Play()
                fadeOut.Completed:Wait()
                screenGui:Destroy()
            end)
        else
            keyStroke.Color = Color3.fromRGB(255, 85, 85)
            statusLabel.Text = "รหัสผ่านไม่ถูกต้อง ลองใหม่อีกครั้ง"
            statusLabel.TextColor3 = Color3.fromRGB(255, 95, 95)
        end
    end)

    discordButton.MouseButton1Click:Connect(function()
        local copied = copyToClipboard(CONFIG.DiscordLink)
        if copied then
            statusLabel.Text = "คัดลอกลิงก์ Discord แล้ว: " .. CONFIG.DiscordLink
            statusLabel.TextColor3 = Color3.fromRGB(125, 225, 255)
        else
            statusLabel.Text = "Discord: " .. CONFIG.DiscordLink
            statusLabel.TextColor3 = Color3.fromRGB(255, 210, 110)
        end
    end)
end

createLoaderUi()
