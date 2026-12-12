
local addon = LibStub("AceAddon-3.0"):GetAddon("BossBeats")
ACR = LibStub("AceConfigRegistry-3.0")
local currentlyTesting = nil

----
StaticPopupDialogs["BOSSBEATS_DELETE_TRACK"] = {
    text = "This track is assigned to %d encounters.\n\nDeleting it will remove the music from those encounters.\n\nAre you sure you want to continue?",
    button1 = YES,
    button2 = NO,

    OnShow = function(self)
        self:SetFrameStrata("TOOLTIP")
    end,
    OnAccept = function(self, data)
        addon:DeleteTrack(data)
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
}
----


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
    if self.db.profile.trackList and not rebuild then
        return self.db.profile.trackList
    end

    self.db.profile.trackList = {}

    -- Temporary lookup table to prevent duplicates
    local seen = {}

    for _, track in pairs(self.db.profile.mapping) do
        if track ~= "" and not seen[track] then
            table.insert(self.db.profile.trackList, track)
            seen[track] = true
        end
    end

    table.sort(self.db.profile.trackList, function(a, b)
        return a:lower() < b:lower()
    end)

	return self.db.profile.trackList
end
----


----
function addon:BuildOptionsTable()

    self.options = {
		name = "BossBeats",
		handler = addon,
		type = "group",
        childGroups = "tab",
		args =  {


            encounters = {
                type = "group",
                name = "Encounters",
                order = 1,
                args = self:BuildBossTrackMapping(),
            },

            trackListUI = {
                type = "group",
                name = "Track List",
                order = 1,
                childGroups = "tab",
                args = self:BuildTrackListUI(),
            },

            settings = {
                type = "group",
                name = "Settings",
                order = 2,
                args = self:BuildSettingsSubtable(),
            },

        }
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
function addon:BuildBossTrackMapping()

    self:Debug("BuildBossTrackMapping called")
    self:Debug("encounter count:", self.encounterData and #self.encounterData or "NIL")

    local expansionCount = 1
    local typeCount = {}
    local instanceCount = {}
    local encounterCount = {}

    local args = {
        newTrackInput = {
            type = "input",
            name = "New Track",
            desc = "Enter the name or path of a music track and press Enter to add it.",
            order = 4,
            width = 1.5,

            get = function()
                return ""
            end,

            set = function(_, value)
                self:AddTrack(value)
            end,
        },
    }
    
    local groupByExpansion = false -- FOREVER = false, RETAIL = true!

    if not groupByExpansion then
        local expansionKey = "ALL"
        typeCount[expansionKey] = 0
        instanceCount[expansionKey] = {}
        encounterCount[expansionKey] = {}
    end

    for _, encounter in ipairs(self.encounterData) do

        local expansionName = encounter.expansion
        local instanceType = encounter.instanceType
        local instanceName = encounter.instance

        local expansionKey = "expansion_" .. expansionName
        if not groupByExpansion then
            expansionKey = "ALL"
        end
        local typeKey = "type_" .. instanceType
        local instanceKey = "instance_" .. instanceName
        local encounterKey = "encounter_" .. encounter.id


        local parentGroup = args
        local parentKey = ""
        
        -- Create Expansion group if required and it doesn't exist
        if groupByExpansion and not args[expansionKey] then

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

        local expansionGroup = args

        if groupByExpansion then
            expansionGroup = args[expansionKey].args
        end

        -- Create Instance Type group if it doesn't exist
        if not expansionGroup[typeKey] then

            typeCount[expansionKey] = typeCount[expansionKey] + 1

            expansionGroup[typeKey] = {
                type = "group",
                name = instanceType,
                order = typeCount[expansionKey],
                args = {},
            }

            instanceCount[expansionKey][typeKey] = 0
            encounterCount[expansionKey][typeKey] = {}
        end

        local typeGroup = expansionGroup[typeKey].args

        -- Create Instance group if it doesn't exist
        if not typeGroup[instanceKey] then

            instanceCount[expansionKey][typeKey] = instanceCount[expansionKey][typeKey] + 1

            typeGroup[instanceKey] = {
                type = "group",
                name = instanceName,
                order = instanceCount[expansionKey][typeKey],
                args = {},
            }
            encounterCount[expansionKey][typeKey][instanceKey] = 0
        end

        local instanceGroup = typeGroup[instanceKey].args

        encounterCount[expansionKey][typeKey][instanceKey] = encounterCount[expansionKey][typeKey][instanceKey] + 1

        -- Add the encounter itself
        instanceGroup[encounterKey] = {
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
function addon:BuildTrackListUI()
    -- TODO: Warn user if they are deleting a track that is assigned to an encounter

    local args = {}

    args.newTrackInput = {
        type = "input",
        name = "New Track",
        desc = "Enter the name or path of a music track and press Enter to add it.",
        order = 1,
        width = 1.5,

        get = function()
            return ""
        end,

        set = function(_, value)
            self:AddTrack(value)
        end,
    }

    -- =========================================================
    -- Build alphabet sections
    -- =========================================================

    local letterGroup
    local letterTrackCounts = {}

    for _, trackName in ipairs(self.db.profile.trackList) do
        local firstLetter = trackName:sub(1, 1):upper()

        -- Start a new alphabet section when necessary.
        if not args[firstLetter] then

            args[firstLetter] = {
                type = "group",
                name = firstLetter,
                order = string.byte(firstLetter),
                args = {},
            }

            letterTrackCounts[firstLetter] = 0
            letterGroup = args[firstLetter]
        end

        letterTrackCounts[firstLetter] = letterTrackCounts[firstLetter] + 1
        
        local trackOrder = letterTrackCounts[firstLetter]

        letterGroup.args["track_" .. trackOrder] = {
            type = "description",
            name = trackName,
            fontSize = "medium",
            width = 0.9,
            order = trackOrder * 4 - 3,
        }

        letterGroup.args["test_" .. trackOrder] = {
            type = "execute",
            name = function()
                if currentlyTesting == trackName then
                    return "Stop"
                end
                return "Test"
            end,
            desc = "Test " .. trackName,
            width = 0.4,
            order = trackOrder * 4 - 2,

            func = function()
                if currentlyTesting == trackName then
                    StopMusic()
                    currentlyTesting = nil
                else
                    StopMusic()
                    PlayMusic(self.db.profile.musicFolder .. trackName)
                    currentlyTesting = trackName
                end

                ACR:NotifyChange("BossBeats")
            end,
        }

        letterGroup.args["delete_" .. trackOrder] = {
            type = "execute",
            name = "X",
            desc = "Delete " .. trackName,
            width = 0.24,
            order = trackOrder * 4 -1,
            func = function()
                local mappingCount = 0

                for _, mappedTrack in pairs(self.db.profile.mapping) do
                    if mappedTrack == trackName then
                        mappingCount = mappingCount + 1
                    end
                end

                if mappingCount > 0 then
                    StaticPopup_Show(
                        "BOSSBEATS_DELETE_TRACK",
                        mappingCount,
                        nil,
                        trackName
                    )
                else
                    self:DeleteTrack(trackName)
                end
            end,
        }

        letterGroup.args["spacer_" .. trackOrder] = {
            type = "description",
            name = "",
            width = 0.05,
            fontSize = "medium",
            order = trackOrder * 4,
        }
    end

    return args
end
----


----
function addon:AddTrack(track)

    if not track or track == "" then
        return
    end

    -- Prevent duplicate tracks
    for _, existingTrack in ipairs(self.db.profile.trackList) do
        if existingTrack == track then
            return
        end
    end

    table.insert(self.db.profile.trackList, track)
    
    table.sort(self.db.profile.trackList, function(a, b)
        return a:lower() < b:lower()
    end)

    UIErrorsFrame:AddMessage("Track added!")

    self:FullOptionsRebuild()
end
----


----
function addon:DeleteTrack(trackName)
    -- Remove the track from any encounter mappings.
    for encounterID, mappedTrack in pairs(self.db.profile.mapping) do
        if mappedTrack == trackName then
            self.db.profile.mapping[encounterID] = nil
        end
    end

    -- Remove the track from the track list.
    for index, existingTrack in ipairs(self.db.profile.trackList) do
        if existingTrack == trackName then
            table.remove(self.db.profile.trackList, index)
            break
        end
    end

    -- stop testing if active
    if currentlyTesting == trackName then
        StopMusic()
        currentlyTesting = nil
    end

    UIErrorsFrame:AddMessage("Track removed!")

    self:FullOptionsRebuild()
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
            width = 1.3,
            order = 2,

            values = function()
                local values = {}

                for _, file in ipairs(self.db.profile.trackList) do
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

        trackSpacer = {
            type = "description",
            name = "",
            width = 0.05,
            order = 3,
        },

        clearButton = {
            type = "execute",
            name = "X",
            width = 0.24,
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