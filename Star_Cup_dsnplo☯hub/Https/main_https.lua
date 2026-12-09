--[[
    STAR CUP DSNPLO HUB ☯ - Remote Endpoint Config (Https/main_https.lua)
]]

local env = (type(getgenv) == "function" and getgenv()) or _G

local MainHttps = {
    BaseURL = env.StarCupBaseURL or "",
    VersionEndpoint = "version.lua",
    Timeout = 10,
    RetryCount = 2
}

function MainHttps.BuildUrl(relativePath)
    if MainHttps.BaseURL == "" then
        return nil
    end
    local base = MainHttps.BaseURL:gsub("/+$", "")
    local rel = relativePath:gsub("^/+", "")
    return base .. "/" .. rel
end

function MainHttps.SetBaseURL(url)
    if type(url) == "string" then
        MainHttps.BaseURL = url
        env.StarCupBaseURL = url
    end
end

return MainHttps
