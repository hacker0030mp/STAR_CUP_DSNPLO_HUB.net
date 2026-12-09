--[[
    STAR CUP DSNPLO HUB ☯ - HTTP Client Wrapper (Https/https.lua)
]]

local HttpService = game:GetService("HttpService")
local env = (type(getgenv) == "function" and getgenv()) or _G
local Hub = env.StarCupHub or {}

local HttpsClient = {}

function HttpsClient.Get(url, headers)
    if type(url) ~= "string" or url == "" then
        return false, "Invalid URL"
    end

    local reqFn = Hub.Potex and Hub.Potex.GetRequest()
    if reqFn then
        local ok, resp = pcall(reqFn, {
            Url = url,
            Method = "GET",
            Headers = headers or { ["User-Agent"] = "StarCupHub/1.0" }
        })
        if ok and type(resp) == "table" then
            local status = tonumber(resp.StatusCode or resp.Status or 200)
            if status >= 200 and status < 300 and resp.Body then
                return true, resp.Body
            end
        end
    end

    local ok, body = pcall(function()
        return game:HttpGet(url, true)
    end)
    if ok and type(body) == "string" and #body > 0 then
        return true, body
    end

    return false, tostring(body)
end

function HttpsClient.Post(url, dataTable, headers)
    local reqFn = Hub.Potex and Hub.Potex.GetRequest()
    if not reqFn then
        return false, "Executor does not support HTTP request()"
    end

    local encoded = type(dataTable) == "table" and HttpService:JSONEncode(dataTable) or tostring(dataTable or "")
    local hdrs = headers or {}
    hdrs["Content-Type"] = hdrs["Content-Type"] or "application/json"

    local ok, resp = pcall(reqFn, {
        Url = url,
        Method = "POST",
        Headers = hdrs,
        Body = encoded
    })
    if ok and type(resp) == "table" then
        return true, resp.Body, resp.StatusCode
    end
    return false, tostring(resp)
end

function HttpsClient.JsonDecode(str)
    local ok, res = pcall(function()
        return HttpService:JSONDecode(str)
    end)
    return ok and res or nil
end

function HttpsClient.JsonEncode(tbl)
    local ok, res = pcall(function()
        return HttpService:JSONEncode(tbl)
    end)
    return ok and res or "{}"
end

return HttpsClient
