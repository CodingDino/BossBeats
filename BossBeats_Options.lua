
local addon = LibStub("AceAddon-3.0"):GetAddon("BossBeats")
ACR = LibStub("AceConfigRegistry-3.0")
local currentlyTesting = nil
local iconButtonWidth = 0.27

----
StaticPopupDialogs["BOSSBEATS_DELETE_TRACK"] = {
    text = "This music track is assigned to %d encounters.\n\nDeleting it will remove the music from those encounters.\n\nNOTE: This will not remove the music file from your computer - it will only remove the track from the list within this addon.\n\nAre you sure you want to continue?",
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
StaticPopupDialogs["BOSSBEATS_DELETE_ALL_TRACKS"] = {
    text = "WARNING: This will delete ALL music tracks from the list and remove them from the encounters using them.\n\nNOTE: This does NOT delete the files from your computer, it only removes them from the list in this addon.\n\nAre you sure you want to continue?",
    button1 = YES,
    button2 = NO,
    OnAccept = function()
        addon:DeleteAllTracks()
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
}
----
StaticPopupDialogs["BOSSBEATS_DELETE_ALL_MAPPINGS"] = {
    text = "WARNING: This will remove your music assignments for ALL encounters.\n\nYour overall music track list and files will remain untouched.\n\nAre you sure you want to continue?",
    button1 = YES,
    button2 = NO,
    OnAccept = function()
        addon:DeleteAllMappings()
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
    self:BuildTrackDropdownValues()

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
                name = "Music List",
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
				name = "Custom Music Folder",
				order = 2,
				desc = "Where your music is stored. Must be in the Interface folder. Defaults to Interface/Music/",
				usage = "Example: Interface/PATH/",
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

            -- Data deletion section
            deleteDataSpacer = {
                type = "description",
                name = "\n\n",
                order = 3.5,
                fontSize = "medium",
                width = "full",
            },
            deleteDataHeader = {
                type = "header",
                name = "Delete Addon Data",
                order = 4,
            },

            deleteDataWarning = {
                type = "description",
                name = "|cffff6666WARNING: THIS WILL DELETE DATA FOR THE BOSS BEATS ADDON|r",
                order = 5,
                fontSize = "medium",
            },

            deleteDataWarning2 = {
                type = "description",
                name = "You may wish to back up your data before continuing.",
                order = 6,
                fontSize = "medium"
            },
            
            deleteDataSpacer2 = {
                type = "description",
                name = "\n\n",
                order = 6.5,
                fontSize = "medium",
                width = "full",
            },

            deleteAllTracks = {
                type = "execute",
                name = "Delete All Music Tracks From List",
                desc = "Delete every music track from the list and remove them from the encoutners they are assigned to.\nNOTE: This will not delete the files on your computer, only the list in the addon.",
                order = 7,
                width = 1.5,
                func = function()
                    StaticPopup_Show("BOSSBEATS_DELETE_ALL_TRACKS")
                end,
            },

            deleteButtonsSpacer = {
                type = "description",
                name = "",
                order = 7.5,
                width = 0.1,
            },

            deleteAllMappings = {
                type = "execute",
                name = "Delete All Encounter Assignments",
                desc = "Clear all encounter assignments without deleting any music tracks from the overall list.",
                order = 8,
                width = 1.5,
                func = function()
                    StaticPopup_Show("BOSSBEATS_DELETE_ALL_MAPPINGS")
                end,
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
            name = "New Music Track",
            desc = "Enter the name or path of a music track from the custom music folder and press Enter to add it.\nYou must include the file ending (.mp3, etc)\nSet your music folder in the Settings tab.",
			usage = "Example: filename.mp3",
            order = 1,
            width = 1.5,

            get = function()
                return ""
            end,

            set = function(_, value)
                self:AddTrack(value)
            end,
        },

        importExportSpacer = {
            type = "description",
            name = "",
            order = 1.1,
            width = 0.4,
        },


        importMappings = {
            type = "execute",
            name = "Import Encounters",
            desc = "Import encounter music assignments from CSV text. Missing tracks will automatically be added to your Music List.",
            order = 1.2,
            width = 0.9,
            func = function()
                self:OpenEncounterMappingPopup("import")
            end,
        },

        exportMappings = {
            type = "execute",
            name = "Export Encounters",
            desc = "Export your encounter music assignments as CSV text.",
            order = 1.4,
            width = 0.9,
            func = function()
                self:OpenEncounterMappingPopup("export")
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
function addon:OpenTrackListPopup(mode)
    local AceGUI = LibStub("AceGUI-3.0")
    local frame = AceGUI:Create("Frame")

    frame:SetTitle(mode == "import" and "Import Music List" or "Export Music List")
    frame:SetLayout("Flow")
    frame:SetWidth(500)
    frame:SetHeight(400)
    frame:EnableResize(false)

    local textBox = AceGUI:Create("MultiLineEditBox")
    textBox:SetLabel(
        mode == "import" and "Paste music list below:" or "Copy your music list below:"
    )
    textBox:SetNumLines(19)
    textBox:SetFullWidth(true)
    textBox:DisableButton(true)

    if mode == "export" then
        textBox:SetText(self:ExportTrackList())
        textBox:SetFocus()
        textBox:HighlightText()
    end

    frame:AddChild(textBox)

    if mode == "import" then
        local importButton = AceGUI:Create("Button")
        importButton:SetText("Import")
        importButton:SetWidth(100)
        importButton:SetCallback("OnClick", function()
            local success, added, skipped = self:ImportTrackList(textBox:GetText())

            if success then
                UIErrorsFrame:AddMessage(
                    "Imported " .. added .. " tracks. Skipped " .. skipped .. " duplicates."
                )
                frame:Hide()
            else
                UIErrorsFrame:AddMessage("Import failed: " .. tostring(added))
            end
        end)

        frame:AddChild(importButton)
    else
        local copyInstructions = AceGUI:Create("Label")
        copyInstructions:SetText("Press Ctrl+C to copy the selected music list.")
        copyInstructions:SetFullWidth(true)
        frame:AddChild(copyInstructions)
    end

    frame:SetCallback("OnClose", function(widget)
        widget:Release()
    end)
end
----


function addon:OpenEncounterMapping(encounterID)

    local encounter

    for _, data in ipairs(self.encounterData) do
        if data.id == encounterID then
            encounter = data
            break
        end
    end

    if not encounter then
        return
    end

    local AceConfigDialog = LibStub("AceConfigDialog-3.0")

    AceConfigDialog:Open("BossBeats")

    C_Timer.After(0, function()

        AceConfigDialog:SelectGroup(
            "BossBeats",
            "encounters",
            "type_" .. encounter.instanceType,
            "instance_" .. encounter.instance
        )

    end)

end



----

function addon:OpenEncounterMappingPopup(mode)

    local AceGUI = LibStub("AceGUI-3.0")
    local frame = AceGUI:Create("Frame")

    frame:SetTitle(
        mode == "import"
        and "Import Encounter Mappings"
        or "Export Encounter Mappings"
    )

    frame:SetLayout("Flow")
    frame:SetWidth(500)
    frame:SetHeight(400)
    frame:EnableResize(false)

    if mode == "import" then

        local warning = AceGUI:Create("Label")
        warning:SetText(
            "|cffff6666WARNING:|r Importing will overwrite any existing music assignments for the encounters included in the import text.\nYour other encounter assignments will remain unchanged."
        )
        warning:SetFullWidth(true)
        frame:AddChild(warning)

    end

    local textBox = AceGUI:Create("MultiLineEditBox")

    textBox:SetLabel(
        mode == "import"
        and "Paste encounter mappings below:"
        or "Copy your encounter mappings below:"
    )

    textBox:SetNumLines(mode == "import" and 15 or 19)
    textBox:SetFullWidth(true)
    textBox:DisableButton(true)

    if mode == "export" then
        textBox:SetText(self:ExportEncounterMappings())
        textBox:SetFocus()
        textBox:HighlightText()
    end

    frame:AddChild(textBox)

    if mode == "import" then

        local importButton = AceGUI:Create("Button")
        importButton:SetText("Import")
        importButton:SetWidth(100)

        importButton:SetCallback("OnClick", function()

            local success, imported, tracksAdded =
                self:ImportEncounterMappings(textBox:GetText())

            if success then

                UIErrorsFrame:AddMessage(
                    "Imported " .. imported ..
                    " encounter mappings. Added " ..
                    tracksAdded .. " new tracks."
                )

                frame:Hide()

            else

                UIErrorsFrame:AddMessage(
                    "Import failed: " .. tostring(imported)
                )

            end

        end)

        frame:AddChild(importButton)

    else

        local copyInstructions = AceGUI:Create("Label")
        copyInstructions:SetText(
            "Press Ctrl+C to copy the selected encounter mappings."
        )
        copyInstructions:SetFullWidth(true)

        frame:AddChild(copyInstructions)

    end

    frame:SetCallback("OnClose", function(widget)
        widget:Release()
    end)

end

----


----
function addon:BuildTrackListUI()
    -- TODO: Warn user if they are deleting a track that is assigned to an encounter

    local args = {}
    args.newTrackInput = {
        type = "input",
        name = "New Music Track",
        desc = "Enter the name or path of a music track from the custom music folder and press Enter to add it.\nYou must include the file ending (.mp3, etc)\nSet your music folder in the Settings tab.",
        usage = "Example: filename.mp3",
        order = 1,
        width = 1.5,

        get = function()
            return ""
        end,

        set = function(_, value)
            self:AddTrack(value)
        end,
    }

    args.importExportSpacer = {
        type = "description",
        name = "",
        order = 2,
        width = 0.4,
    }

    args.importMusicList = {
        type = "execute",
        name = "Import Music List",
        desc = "Import a music list from CSV text.",
        order = 3,
            width = 0.9,
        func = function()
            self:OpenTrackListPopup("import")
        end,
    }

    args.exportMusicList = {
        type = "execute",
        name = "Export Music List",
        desc = "Export your music list as CSV text.",
        order = 4,
            width = 0.9,
        func = function()
            self:OpenTrackListPopup("export")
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
                order = string.byte(firstLetter)+3,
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
                    return "|TInterface\\AddOns\\BossBeats\\Images\\BossBeatsStopIcon.tga:16:16|t"
                end
                return "|TInterface\\AddOns\\BossBeats\\Images\\BossBeatsPlayIcon.tga:16:16|t"
            end,            
            desc = "Test " .. trackName.."\n\nPlays the music track to test it. Click the button again to stop the playback.",
            width = iconButtonWidth,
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
            name = "|TInterface\\AddOns\\BossBeats\\Images\\BossBeatsTrashIcon.tga:16:16|t",
            desc = "Delete " .. trackName,
            
            desc = "Delete " .. trackName.."\n\nRemoves the music from your music list and unassigns it from all encounters. The music file will remain on your computer.",
            width = iconButtonWidth,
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
function addon:DeleteTrack(trackName, skipRebuild, suppressMessage)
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

    if not suppressMessage then
        UIErrorsFrame:AddMessage("Track removed!")
    end

    if not skipRebuild then
        self:FullOptionsRebuild()
    end
end
----

----
function addon:DeleteAllTracks()

    -- Copy the track list so it can be safely modified during iteration.
    local tracks = {}

    for _, track in ipairs(self.db.profile.trackList) do
        table.insert(tracks, track)
    end

    -- Delete each track and its associated mappings.
    for _, track in ipairs(tracks) do
        self:DeleteTrack(track, true, true)
    end

    self:FullOptionsRebuild()

    UIErrorsFrame:AddMessage("All tracks and their mappings deleted!")
end
----

----
function addon:DeleteAllMappings()

    self.db.profile.mapping = {}

    self:FullOptionsRebuild()

    UIErrorsFrame:AddMessage("All encounter mappings deleted!")
end
----

----
function addon:BuildTrackDropdownValues()

    local values = {}

    for _, track in ipairs(self.db.profile.trackList) do
        values[track] = track
    end

    self.trackDropdownValues = values

    return values
end
----


----
function addon:BuildEncounterRow(encounter)

    local id = encounter.id

    return {
        bossName = {
            type = "description",
            name = encounter.name,
            width = 0.9,
            order = 1,
        },

        trackSelect = {
            type = "select",
            name = "",
            width = 1.3,
            order = 2,

            values = function()
                return self.trackDropdownValues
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
            name = "|TInterface\\AddOns\\BossBeats\\Images\\BossBeatsTrashIcon.tga:16:16|t",
            desc = "Delete\n\nRemoves the music assignment from this encounter. The music track itself will remain in your Music List.",
            width = iconButtonWidth,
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
