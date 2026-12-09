--[[
    STAR CUP DSNPLO HUB ☯ - PC Layout Helper (System operation/control/PC/script.lua)
]]

local PCScript = {}

function PCScript.ApplyDesktopStyle(mainFrame)
    if not mainFrame then return end
    mainFrame.Size = UDim2.new(0, 520, 0, 360)
end

return PCScript
