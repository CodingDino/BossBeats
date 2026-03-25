-----------------------
--   BossBeats.lua   --
-----------------------

----
local addon = LibStub("AceAddon-3.0"):NewAddon("BossBeats", "AceConsole-3.0", "AceEvent-3.0",  "AceTimer-3.0")
ACR = LibStub("AceConfigRegistry-3.0")
---BossBeats.Version = GetAddOnMetadata("BossBeats", "Version")
----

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

----
addon.defaults = {
    profile =  {
		enabled = true,
		musicFolder = "Interface/Music/",
		musicDB = {},
		musicOrder = {},
        useEncounterVolume = false,  -- TOGGLE ON/OFF
        encounterVolume = 0.5,       -- default volume 50%
        previousVolume = nil,        -- to store volume before encounter
		fadeOutDuration = 3
    },
}


function addon:BuildTrackList()
	local trackList = {}

    -- Temporary lookup table to prevent duplicates
    local seen = {}

    for _, track in pairs(self.db.profile.musicDB) do
        if track ~= "" and not seen[track] then
            table.insert(trackList, track)
            seen[track] = true
        end
    end

	return trackList
end


function addon:BuildOptionsTable()


	self.options = {
		name = "BossBeats",
		handler = addon,
		type = "group",
		args = {

			enableButton = {
				name = "Enable Addon",
				order = 1,
				type = "toggle",
				desc = "Turn the addon on or off.",
				get = function(info) return self.db.profile.enabled end,
				set = function(info,val) 
					self.db.profile.enabled = val
					if self.db.profile.enabled == true then
						self:Enable()
					else
						self:Disable()
					end
				end
			},
			musicFolderInput = {
				type = "input",
				name = "Music Folder",
				order = 2,
				desc = "Where your music is stored. Must be in the Interface folder. Defaults to Interface/Music/",
				usage = "Usage: Interface/PATH/",
				get = function(info) return self.db.profile.musicFolder end,
				set = function(info,val) 
					self.db.profile.musicFolder = val
				end,
			},
			volumeSettings = {
				type = "group",
				inline = true,
				name = "",
				order = 3,
				args = {
					useEncounterVolume = {
						type = "toggle",
						name = "Use Encounter Volume",
						order = 1,
						desc = "Enable setting music volume specifically for boss encounters.",
						get = function(info) return self.db.profile.useEncounterVolume end,
						set = function(info, val)
							self.db.profile.useEncounterVolume = val
						end
					},
					encounterVolumeSlider = {
						type = "range",
						name = "Encounter Volume",
						order = 2,
						desc = "Set the music volume for encounters (0 = silent, 1 = full).",
						min = 0,
						max = 1,
						step = 0.01,
						isPercent = true,
						get = function(info) return self.db.profile.encounterVolume end,
						set = function(info, val)
							self.db.profile.encounterVolume = val
						end,
						disabled = function() return not self.db.profile.useEncounterVolume end
					},
					fadeOutDurationSlider = {
						type = "range",
						name = "Fade Out Duration",
						order = 3,
						desc = "Set how long the music should take to fade out when an encounter ends, in seconds (0 = instant/no fade).",
						min = 0,
						max = 5,
						step = 0.01,
						isPercent = false,
						get = function(info) return self.db.profile.fadeOutDuration end,
						set = function(info, val)
							self.db.profile.fadeOutDuration = val
						end,
					},
				}
			},
			encounters = {
				type = "group",
				inline = true,
				name = "Encounters",
				order = 4,
				args = {

					add = {
						type = "execute",
						name = "Add New Mapping",
						order = 1,
						func = function()

							local base = "New Encounter"
							local name = base
							local i = 1

							while self.db.profile.musicDB[name] do
								name = base .. " " .. i
								i = i + 1
							end

							self.db.profile.musicDB[name] = ""
							table.insert(self.db.profile.musicOrder, 1, name)

							self:FullRebuild()
						end
					}
				}
			},
		},
	}

	local bossArgs = self:BuildBossTrackMapping(2)

	-- Merge bossArgs into options
	for k, v in pairs(bossArgs) do
		self.options.args["encounters"].args[k] = v
	end

	return self.options
end


function addon:BuildBossTrackMapping(startOrder)
    local args = {}
    local order = startOrder
	local trackList = self:BuildTrackList()


    --for encounter, track in pairs(self.db.profile.musicDB) do
	for _, encounter in ipairs(self.db.profile.musicOrder) do
		local track = self.db.profile.musicDB[encounter]
        local key = encounter -- capture for closure

        -- Row group, inline
        args["row_" .. key] = {
            type = "group",
            inline = true,
            name = "",
            order = order,
            args = {
                bossName = {
                    type = "input",
                    name = "",
                    width = 1.0,
					order = 1,
                    get = function() return key end,
                    set = function(_, newName)
                        if newName == "" or newName == key then return end
                        local currentTrack = self.db.profile.musicDB[key]
						for i, v in ipairs(self.db.profile.musicOrder) do
							if v == key then
								self.db.profile.musicOrder[i] = newName
								break
							end
						end
                        self.db.profile.musicDB[key] = nil
                        self.db.profile.musicDB[newName] = currentTrack
                        self:FullRebuild()
                    end
                },
                trackInput = {
                    type = "input",
                    name = "",
                    width = 1.0,
					order = 2,
                    get = function() return self.db.profile.musicDB[key] end,
                    set = function(_, val)
                        self.db.profile.musicDB[key] = val
                    end
                },
                trackSelect = {
                    type = "select",
                    name = "",
                    width = 0.8,
					order = 3,
                    values = function()
                        -- list all files in music folder
                        local t = {}
                        -- for simplicity, assume you have a table BossBeats.MusicFiles prebuilt
                        for _, file in ipairs(trackList or {}) do
                            t[file] = file
                        end
                        return t
                    end,
                    set = function(_, val)
                        self.db.profile.musicDB[key] = val
                    end
                },
                deleteButton = {
                    type = "execute",
                    name = "X",
                    width = 0.3,
					order = 4,
                    func = function()
                        self.db.profile.musicDB[key] = nil
						for i, v in ipairs(self.db.profile.musicOrder) do
							if v == key then
								table.remove(self.db.profile.musicOrder, i)
								break
							end
						end
                        self:FullRebuild()
                    end
                }
            }
        }

        order = order + 1
    end

	return args
end



----
function addon:RefreshOptions()

    self:BuildOptionsTable()
	ACR:NotifyChange("BossBeats")
	
end
----

----
function addon:FullRebuild()

    self:BuildOptionsTable()
	LibStub("AceConfig-3.0"):RegisterOptionsTable("BossBeats", self.options, {"bossbeats", "bb"})
    self:RegisterChatCommand("bb", "OpenOptions")
	ACR:NotifyChange("BossBeats")
	
end
----


-- OnInitialize --
---- Called before all addons have loaded, but after saved variables have loaded. --
function addon:OnInitialize()	
	self:Debug("OnInitialize()");

	-- Load settings --
	self.db = LibStub("AceDB-3.0"):New("BossBeatsData", self.defaults, true) -- Creates DB object to use with Ace
	
	-- TEMP - once this has been run for all older versions it could be removed
	if #self.db.profile.musicOrder == 0 then
		for k in pairs(self.db.profile.musicDB) do
			table.insert(self.db.profile.musicOrder, k)
		end
	end

	-- Options Setup --
	self:BuildOptionsTable()
	LibStub("AceConfig-3.0"):RegisterOptionsTable("BossBeats", self.options, {"bossbeats", "bb"})
	LibStub("AceConfigDialog-3.0"):AddToBlizOptions("BossBeats", "Boss Beats")
	self:RegisterChatCommand("bb", "OpenOptions")

	self:RegisterEvents( {
		"ENCOUNTER_START", "ENCOUNTER_END"
	})
end
----


----
function addon:OpenOptions()
    LibStub("AceConfigDialog-3.0"):Open("BossBeats")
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
	if self.db.profile.musicDB[encounterName] ~= nil then
		-- if music found, play it, and set music to playing
		local trackPath = self.db.profile.musicFolder..self.db.profile.musicDB[encounterName]
		self.musicPlaying = PlayMusic(trackPath)
		self:Debug("STARTED ENCOUNTER: "..encounterName..". Playing track "..trackPath)
	else
		self:Debug("STARTED ENCOUNTER: "..encounterName..". No track found.")
		-- TODO: Play fallback track if present?
		-- TODO: Ask player if they want to add the track - button? In chat log? use WoW's hyperlink system and SetItemRef I guess?
	end

	-- TODO: prevent music playing when one is already playing?

	
end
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