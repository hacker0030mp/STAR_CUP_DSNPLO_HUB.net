--[[
    STAR CUP DSNPLO HUB ☯ - Remote Script Fetcher & Runner (Https/script_https.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub or {}

local ScriptHttps = {
    Cache = {}
}

function ScriptHttps.Fetch(relativePath, bypassCache)
    if not bypassCache and ScriptHttps.Cache[relativePath] then
        return true, ScriptHttps.Cache[relativePath]
    end

    local Https = Hub.Https
    if not Https or not Https.Config or not Https.Client then
        return false, "Https subsystem not initialized"
    end

    local url = Https.Config.BuildUrl(relativePath)
    if not url then
        return false, "BaseURL is not configured"
    end

    local retries = Https.Config.RetryCount or 1
    local lastErr = "Unknown error"
    for _ = 1, retries do
        local ok, body = Https.Client.Get(url)
        if ok then
            ScriptHttps.Cache[relativePath] = body
            return true, body
        end
        lastErr = body
        task.wait(0.25)
    end

    return false, lastErr
end

function ScriptHttps.RunUrl(url)
    local Https = Hub.Https
    if not Https or not Https.Client then
        return false, "Https client missing"
    end
    local ok, code = Https.Client.Get(url)
    if not ok then
        return false, code
    end
    local fn, compileErr = loadstring(code, "@" .. tostring(url))
    if not fn then
        return false, compileErr
    end
    return pcall(fn)
end

return ScriptHttps
