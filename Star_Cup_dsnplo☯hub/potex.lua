--[[
    STAR CUP DSNPLO HUB ☯ - Executor Compatibility & Protection (potex.lua)
    รองรับ Delta Executor (Android / iOS / PC) และ Executor มาตรฐาน
]]

local Potex = {}

function Potex.GetEnv()
    if type(getgenv) == "function" then
        local ok, env = pcall(getgenv)
        if ok and type(env) == "table" then
            return env
        end
    end
    return _G
end

function Potex.GetExecutor()
    if type(identifyexecutor) == "function" then
        local ok, name, ver = pcall(identifyexecutor)
        if ok and name then
            return tostring(name) .. (ver and (" " .. tostring(ver)) or "")
        end
    elseif type(getexecutorname) == "function" then
        local ok, name = pcall(getexecutorname)
        if ok and name then
            return tostring(name)
        end
    end
    return "Delta / Luau"
end

function Potex.IsDelta()
    local execName = string.lower(Potex.GetExecutor())
    return string.find(execName, "delta", 1, true) ~= nil
end

function Potex.GetHui()
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then
            return hui
        end
    end
    local CoreGui = game:GetService("CoreGui")
    local ok = pcall(function() return CoreGui.Name end)
    if ok then
        return CoreGui
    end
    local Players = game:GetService("Players")
    local lp = Players.LocalPlayer
    return lp and lp:FindFirstChildOfClass("PlayerGui")
end

function Potex.HasFileAPI()
    return type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"
end

function Potex.SafeCall(fn, ...)
    local ok, res = pcall(fn, ...)
    if not ok then
        warn("[STAR CUP ☯][Potex] Error: " .. tostring(res))
    end
    return ok, res
end

function Potex.GetRequest()
    if type(request) == "function" then return request end
    if type(http_request) == "function" then return http_request end
    if type(syn) == "table" and type(syn.request) == "function" then return syn.request end
    if type(http) == "table" and type(http.request) == "function" then return http.request end
    return nil
end

local env = Potex.GetEnv()
if env.StarCupHub then
    env.StarCupHub.Potex = Potex
end

return Potex
