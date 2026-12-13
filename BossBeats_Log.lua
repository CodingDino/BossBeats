
local addon = LibStub("AceAddon-3.0"):GetAddon("BossBeats")


-- Logging defines
----
addon.LOGLEVEL = {};
addon.LOGLEVEL.NONE = 0;
addon.LOGLEVEL.ERROR = 1;
addon.LOGLEVEL.WARNING = 2;
addon.LOGLEVEL.DEBUG = 3;
addon.DebugLevel = addon.LOGLEVEL.DEBUG
addon.LogSerial = 0
addon.Log = {}
----
---
function addon:Print(...)
    local text = strjoin(" ", tostringall(...))
    DEFAULT_CHAT_FRAME:AddMessage("|c"..addon.color.."Boss Beats:|r " .. text)
end

-- Error --
---- displays error in chat
function addon:Error(message)
	if message ~= nil then
		local msg = "|cffcc0000ERROR|r-"..message
		self:Print( msg )
		self:AddLog(msg)
	end
end
----



-- Debug --
---- If high enough debug level enabled, 
function addon:Debug(message,level)
	if message ~= nil then
		level = level or self.LOGLEVEL.DEBUG
		if self.DebugLevel >= level then
			local msg = "|cffcc0000DEBUG|r-"..message
			self:Print( msg )
		end
	end
end
----