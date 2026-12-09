--[[
    STAR CUP DSNPLO HUB ☯ - Mobile Layout Helper (System operation/control/Mobile/script.lua)
]]

local MobileScript = {}

function MobileScript.ApplyMobileStyle(mainFrame)
    if not mainFrame then return end
    mainFrame.Size = UDim2.new(0, 440, 0, 310)
end

return MobileScript
