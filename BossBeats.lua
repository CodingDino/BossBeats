-----------------------
--   BossBeats.lua   --
-----------------------

----
local addon = LibStub("AceAddon-3.0"):NewAddon("BossBeats", "AceConsole-3.0", "AceEvent-3.0",  "AceTimer-3.0")
addon.color = "ffff80ff"
ACR = LibStub("AceConfigRegistry-3.0")
---BossBeats.Version = GetAddOnMetadata("BossBeats", "Version")
----


----
addon.defaults = {
    profile =  {
		enabled = true,
		musicFolder = "Interface/Music/",
		mapping = {},
		customMappingOrder = {},
        useEncounterVolume = false,  -- TOGGLE ON/OFF
        encounterVolume = 0.5,       -- default volume 50%
        previousVolume = nil,        -- to store volume before encounter
		fadeOutDuration = 3
    },
}
----


-- OnInitialize --
---- Called before all addons have loaded, but after saved variables have loaded. --
function addon:OnInitialize()	
	self:Debug("OnInitialize()");

	-- Load settings --
	self.db = LibStub("AceDB-3.0"):New("BossBeatsData", self.defaults, true) -- Creates DB object to use with Ace
	
	self:RegisterEvents( {
		"ENCOUNTER_START", "ENCOUNTER_END", "PLAYER_LOGIN"
	})
end
----


-- OnEnable --
---- Called when the addon is enabled, and on log-in and /reload, after all addons have loaded
function addon:OnEnable()
	self:Debug("Enabled.")
end	
----


-- OnDisable --
---- Called when the addon is disabled
function addon:OnDisable()
	self:Debug("Disabled.")
end
----


-- RegisterEvents --
---- Iterates through the supplied table of events, and registers each event to the guide frame.
function addon:RegisterEvents(eventtable)
	for _, event in ipairs(eventtable) do
		self:RegisterEvent(event)
	end
end
----


-- RegistChatCommands --
---- Registers chat commands using AceConsole
function addon:RegisterChatCommands()
	self:RegisterChatCommand("bb", "ChatCommand")
	self:RegisterChatCommand("bossbeats", "ChatCommand")
	self:RegisterChatCommand("BossBeats", "ChatCommand")
end
----




-- ChatCommand --
---- Handles chat commands
function addon:ChatCommand(input)
    if not input or input:trim() == "" then
		LibStub("AceConfigDialog-3.0"):Open("BossBeats")
    else
        LibStub("AceConfigCmd-3.0"):HandleCommand("bb", "BossBeats", input)
    end
end
----


-- ENCOUNTER_START event --
---- Handles ENCOUNTER_START event
function addon:ENCOUNTER_START(eventName, encounterID, encounterName, difficultyID, groupSize)

	self:Debug("ENCOUNTER_START("..encounterID..", "..encounterName..", "..difficultyID..", "..groupSize..")")

	-- Save current music volume
	self.db.profile.previousVolume = tonumber(GetCVar("Sound_MusicVolume"))
	self:Debug("Recorded volume as:"..self.db.profile.previousVolume)

    -- Only change volume if the toggle is enabled
    if self.db.profile.useEncounterVolume then
        -- Set to encounter volume
        SetCVar("Sound_MusicVolume", self.db.profile.encounterVolume)
    end

	-- Look up encounterName in music table
	local lookupResult = self.db.profile.mapping[encounterID] or self.db.profile.mapping[encounterName]
	if lookupResult ~= nil then
		-- if music found, play it, and set music to playing
		local trackPath = self.db.profile.musicFolder..lookupResult
		self.musicPlaying = PlayMusic(trackPath)
		self:Debug("STARTED ENCOUNTER: "..encounterName..". Playing track "..trackPath)
		-- TODO: prevent music playing when one is already playing?
	else
		self:Debug("STARTED ENCOUNTER: "..encounterName..". No track found.")
		-- TODO: Play fallback track if present?
		local message = "No custom music assigned for "..encounterName.." encounter. |Hbossbeats:map:" .. encounterID .. "|h|c"..addon.color.."[Click here to assign music]|r|h"

		self:Print(message)
	end


	
end
----


----
hooksecurefunc("SetItemRef", function(link, text, button, chatFrame)

    local linkType, action, encounterID = strsplit(":", link)

    if linkType ~= "bossbeats" then
        return
    end

    if action == "map" then
        addon:OpenEncounterMapping(tonumber(encounterID))
    end
end)
----



-- ENCOUNTER_END event --
---- Handles ENCOUNTER_END event
function addon:ENCOUNTER_END(eventName, encounterID, encounterName, difficultyID, groupSize, success)
    self:Debug("ENCOUNTER_END("..encounterID..", "..encounterName..", "..difficultyID..", "..groupSize..", "..success..")")
	if self.musicPlaying and not self.fadeTimer then
		--- fade out!
		self:StartVolumeFade(0, self.db.profile.fadeOutDuration);
	end
end
----


-- PLAYER_LOGIN event --
---- Handles PLAYER_LOGIN event
function addon:PLAYER_LOGIN()
    self:Debug("PLAYER_LOGIN()")

	-- Encounter Journal should now be available
	self:BuildEncounterDatabase()

	-- Database is now populated, so build the UI
	self:FullOptionsRebuild()

	self:UnregisterEvent("PLAYER_LOGIN")
end
----


----
function addon:StartVolumeFade(targetVolume, duration)

    local startVolume = tonumber(GetCVar("Sound_MusicVolume")) or 0
    local elapsed = 0
    local stepTime = 0.05

    self:Debug("Starting volume fade from "..startVolume.." to "..targetVolume)

    self.fadeTimer = self:ScheduleRepeatingTimer(function()
        elapsed = elapsed + stepTime

        local t = elapsed / duration
        if t >= 1 then
            SetCVar("Sound_MusicVolume", targetVolume)

            -- Stop timer
            self:CancelTimer(self.fadeTimer)
            self.fadeTimer = nil

            self:Debug("Fade complete")

			if self.musicPlaying and not self.fadeTimer then
				StopMusic()
				self.musicPlaying = nil
			end

    		self:Debug("Setting volume back to "..self.db.profile.previousVolume)

			-- Restore previous volume
			SetCVar("Sound_MusicVolume", self.db.profile.previousVolume)
			-- 

            return
		else
			-- Linear interpolation
			local newVolume = startVolume + (targetVolume - startVolume) * t
			SetCVar("Sound_MusicVolume", newVolume)
        end

    end, stepTime)
end
----





