--[[
    =========================================================================
      STAR CUP DSNPLO HUB ☯ - Master Bootstrapper (main.lua)
      Compatible with Delta Executor (Android / iOS / PC)
    =========================================================================
    วิธีใช้งานบน Delta Executor:
      1) นำโฟลเดอร์ "Star_Cup_dsnplo☯hub" ไปวางในโฟลเดอร์ workspace ของ Delta
         แล้วรัน: loadstring(readfile("Star_Cup_dsnplo☯hub/main.lua"))()
      2) หรืออัปโหลดขึ้น GitHub แล้วกำหนด:
         getgenv().StarCupBaseURL = "https://raw.githubusercontent.com/hacker0030mp/STAR_CUP_DSNPLO_HUB.net/refs/heads/main/Star_Cup_dsnplo%E2%98%AFhub/main.lua?token=GHSAT0AAAAAAESYGVOVV5HBEXV6KZOWJOJE2YZN4JA"))()
]]

local env = (type(getgenv) == "function" and getgenv()) or _G

-- ป้องกันการรันซ้ำซ้อน (Clean Re-execution)
if env.StarCupHub and env.StarCupHub.End and type(env.StarCupHub.End.Shutdown) == "function" then
    pcall(env.StarCupHub.End.Shutdown)
    task.wait(0.1)
end

local Hub = {
    Name = "STAR CUP DSNPLO HUB ☯",
    Version = "1.0.0",
    BaseFolder = env.StarCupBaseFolder or "Star_Cup_dsnplo☯hub",
    BaseURL = env.StarCupBaseURL or "",
    Active = true,
    Modules = {},
    Connections = {}
}

env.StarCupHub = Hub

local function readLocalModule(relativePath)
    if type(isfile) == "function" and type(readfile) == "function" then
        local fullPath = Hub.BaseFolder .. "/" .. relativePath
        if isfile(fullPath) then
            local ok, content = pcall(readfile, fullPath)
            if ok and type(content) == "string" and #content > 0 then
                return content
            end
        end
    end
    return nil
end

local function readRemoteModule(relativePath)
    if Hub.Https and Hub.Https.FetchModule then
        local ok, content = Hub.Https.FetchModule(relativePath)
        if ok and type(content) == "string" and #content > 0 then
            return content
        end
    elseif type(Hub.BaseURL) == "string" and Hub.BaseURL ~= "" then
        local base = Hub.BaseURL:gsub("/+$", "")
        local rel = relativePath:gsub("^/+", "")
        local ok, content = pcall(function()
            return game:HttpGet(base .. "/" .. rel, true)
        end)
        if ok and type(content) == "string" and #content > 0 then
            return content
        end
    end
    return nil
end

function Hub.LoadModule(relativePath)
    if Hub.Modules[relativePath] ~= nil then
        return Hub.Modules[relativePath]
    end

    local source = readLocalModule(relativePath) or readRemoteModule(relativePath)
    if not source then
        warn("[STAR CUP ☯] Cannot locate module: " .. tostring(relativePath))
        return nil
    end

    local fn, compileErr = loadstring(source, "@" .. relativePath)
    if not fn then
        warn("[STAR CUP ☯] Compile error in " .. relativePath .. ": " .. tostring(compileErr))
        return nil
    end

    local ok, result = pcall(fn)
    if not ok then
        warn("[STAR CUP ☯] Runtime error in " .. relativePath .. ": " .. tostring(result))
        return nil
    end

    Hub.Modules[relativePath] = result or true
    return Hub.Modules[relativePath]
end

-- ลำดับการเชื่อมต่อระบบทั้งหมด (Systematic Boot Sequence)
Hub.LoadModule("potex.lua")
Hub.LoadModule("Https/main.lua")
Hub.LoadModule("System operation/public/svc/main.lua")
Hub.LoadModule("System operation/public/load/main.lua")
Hub.LoadModule("System operation/prevent/main.lua")
Hub.LoadModule("System operation/message/main.lua")
Hub.LoadModule("System operation/sound/main.lua")
Hub.LoadModule("System operation/song/main.lua")
Hub.LoadModule("System operation/Function/main.lua")
Hub.LoadModule("System operation/control/main.lua")
Hub.LoadModule("System operation/backyard/svc/main.lua")
Hub.LoadModule("System operation/backyard/load/main.lua")
Hub.LoadModule("System operation/backyard/ad/main.lua")
Hub.LoadModule("end.lua")

if Hub.Message and Hub.Message.Notify then
    local exec = (Hub.Potex and Hub.Potex.GetExecutor()) or "Delta"
    local mode = (Hub.Control and Hub.Control.Platform) or "Auto"
    Hub.Message.Notify("STAR CUP HUB ☯", "พร้อมใช้งานบน " .. exec .. " (" .. mode .. ")", "success", 4)
end

return Hub
