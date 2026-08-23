
local addon = LibStub("AceAddon-3.0"):GetAddon("BossBeats")
ACR = LibStub("AceConfigRegistry-3.0")




----
function addon:OpenOptions()
    LibStub("AceConfigDialog-3.0"):Open("BossBeats")
end
----



----
local addedOptions = false
function addon:FullOptionsRebuild()

    self:BuildTrackList()

	-- Options Setup --
	self:BuildOptionsTable()
	LibStub("AceConfig-3.0"):RegisterOptionsTable("BossBeats", self.options, {"bossbeats", "bb"})
	if not addedOptions then
        LibStub("AceConfigDialog-3.0"):AddToBlizOptions("BossBeats", "Boss Beats")
        addedOptions = true
    end
    self:RegisterChatCommand("bb", "OpenOptions")
	ACR:NotifyChange("BossBeats")
	
end
----


----
function addon:BuildTrackList(rebuild)
    if self.trackList and not rebuild then
        return self.trackList
    end

    self.trackList = {}

    -- Temporary lookup table to prevent duplicates
    local seen = {}

    for _, track in pairs(self.db.profile.mapping) do
        if track ~= "" and not seen[track] then
            table.insert(self.trackList, track)
            seen[track] = true
        end
    end

    table.sort(self.trackList, function(a, b)
        return a:lower() < b:lower()
    end)

	return self.trackList
end
----


----
function addon:BuildOptionsTable()
    local args = {
        optionsHeader = {
            type = "header",
            name = "Settings",
            order = 1,
        },

        settings = {
            type = "group",
            name = "",
            order = 2,
            inline = true,
            args = self:BuildSettingsSubtable()
        },

        encountersHeader = {
            type = "header",
            name = "Encounters",
            order = 3,
        },

        newTrackInput = {
            type = "input",
            name = "New Track",
            desc = "Enter the name or path of a music track to add to the available track list.",
            order = 4,
            width = 1.5,

            get = function()
                return self.newTrackInput or ""
            end,

            set = function(_, value)
                self.newTrackInput = value
            end,
        },

        addTrackButton = {
            type = "execute",
            name = "Add Track",
            desc = "Add the entered track to the available track list.",
            order = 5,
            width = 1.0,

            func = function()
                local track = self.newTrackInput

                if not track or track == "" then
                    return
                end

                -- Prevent duplicate tracks
                for _, existingTrack in ipairs(self.trackList) do
                    if existingTrack == track then
                        self.newTrackInput = ""
                        ACR:NotifyChange("BossBeats")
                        return
                    end
                end

                table.insert(self.trackList, track)
                
                table.sort(self.trackList, function(a, b)
                    return a:lower() < b:lower()
                end)

                self.newTrackInput = ""

                ACR:NotifyChange("BossBeats")
            end,
        },
    }

    args = self:BuildBossTrackMapping(4, args)

    self.options = {
		name = "BossBeats",
		handler = addon,
		type = "group",
		args = args
    }

	return self.options
end
----

----
function addon:BuildSettingsSubtable()

    local args = {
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
        }
    return args
end
----

----
function addon:BuildBossTrackMapping(startOrder, args)

    print("BuildBossTrackMapping called")
    print("encounter count:", self.encounterData and #self.encounterData or "NIL")

    --local args = {}
    local expansionCount = startOrder
    local typeCount = {}
    local instanceCount = {}
    local encounterCount = {}

    for _, encounter in ipairs(self.encounterData) do

        local expansionName = encounter.expansion
        local instanceType = encounter.instanceType
        local instanceName = encounter.instance

        local expansionKey = "expansion_" .. expansionName
        local typeKey = "type_" .. instanceType
        local instanceKey = "instance_" .. instanceName
        local encounterKey = "encounter_" .. encounter.id

        -- Create Expansion group if it doesn't exist
        if not args[expansionKey] then

            expansionCount = expansionCount + 1

            args[expansionKey] = {
                type = "group",
                name = expansionName,
                order = expansionCount,
                args = {},
            }

            typeCount[expansionKey] = 0
            instanceCount[expansionKey] = {}
            encounterCount[expansionKey] = {}

        end

        local expansionGroup = args[expansionKey]

        -- Create Instance Type group if it doesn't exist
        if not expansionGroup.args[typeKey] then
            
            typeCount[expansionKey] = typeCount[expansionKey] + 1

            expansionGroup.args[typeKey] = {
                type = "group",
                name = instanceType,
                order = typeCount[expansionKey],
                args = {},
            }

            instanceCount[expansionKey][typeKey] = 0
            encounterCount[expansionKey][typeKey] = {}
        end

        local typeGroup = expansionGroup.args[typeKey]

        -- Create Instance group if it doesn't exist
        if not typeGroup.args[instanceKey] then

            instanceCount[expansionKey][typeKey] = instanceCount[expansionKey][typeKey] + 1

            typeGroup.args[instanceKey] = {
                type = "group",
                name = instanceName,
                order = instanceCount[expansionKey][typeKey],
                args = {},
            }
            encounterCount[expansionKey][typeKey][instanceKey] = 0
        end

        local instanceGroup = typeGroup.args[instanceKey]

        encounterCount[expansionKey][typeKey][instanceKey] = encounterCount[expansionKey][typeKey][instanceKey] + 1

        -- Add the encounter itself
        instanceGroup.args[encounterKey] = {
            type = "group",
            inline = true,
            name = "",
            order = encounterCount[expansionKey][typeKey][instanceKey],
            args = self:BuildEncounterRow(encounter),
        }
    end

    return args
end
----


----
function addon:BuildEncounterRow(encounter)

    local id = encounter.id

    return {
        bossName = {
            type = "description",
            name = encounter.name,
            width = 1.0,
            order = 1,
        },

        trackSelect = {
            type = "select",
            name = "",
            width = 0.8,
            order = 3,

            values = function()
                local values = {}

                for _, file in ipairs(self.trackList) do
                    values[file] = file
                end

                return values
            end,

            get = function()
                return self.db.profile.mapping[id]
            end,

            set = function(_, value)
                self.db.profile.mapping[id] = value
            end,
        },

        clearButton = {
            type = "execute",
            name = "X",
            width = 0.3,
            order = 4,

            func = function()
                self.db.profile.mapping[id] = nil
                ACR:NotifyChange("BossBeats")
            end,
        },
    }
end
----


----
function addon:RefreshOptions()

    self:BuildOptionsTable()
	ACR:NotifyChange("BossBeats")
	
end
----