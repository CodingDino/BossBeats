
local addon = LibStub("AceAddon-3.0"):GetAddon("BossBeats")


-- Logging defines
----
addon.LOGLEVEL = {
    NONE = 0,
    ERROR = 1,
    WARNING = 2,
    DEBUG = 3,
}
addon.LOGCOLOR = {
    [addon.LOGLEVEL.NONE] = "FFFFFF",
    [addon.LOGLEVEL.ERROR] = "FF4444",
    [addon.LOGLEVEL.WARNING] = "FFAA00",
    [addon.LOGLEVEL.DEBUG] = "808080",
}


---
function addon:Print(...)
    local text = strjoin(" ", tostringall(...))
    DEFAULT_CHAT_FRAME:AddMessage("|c"..addon.color.."Boss Beats:|r " .. text)
end


-- Error --
---- displays error in chat
function addon:Error(message)
	self:Debug(message, addon.LOGLEVEL.ERROR)
end
----


-- Error --
---- displays error in chat
function addon:Warning(message)
	self:Debug(message, addon.LOGLEVEL.WARNING)
end
----


-- Debug --
---- If high enough debug level enabled, 
function addon:Debug(message,level)
	if self.db == nil then return end
	if message ~= nil then
		level = level or self.LOGLEVEL.DEBUG
		if self.db.profile.debugLevel >= level then
			local color = self.LOGCOLOR[level]
			local msg = "|cff"..color.."DEBUG|r-"..message
			self:Print( msg )
		end
	end
end
----