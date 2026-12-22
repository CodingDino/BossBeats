
local addon = LibStub("AceAddon-3.0"):GetAddon("BossBeats")
ACR = LibStub("AceConfigRegistry-3.0")
local iconButtonWidth = 0.27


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
                    volumeSpacer = {
                        type = "description",
                        name = "",
                        order = 2.75,
                        width = 0.1,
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


            -- Debug section
            deleteDataSpacer = {
                type = "description",
                name = "\n\n",
                order = 9,
                fontSize = "medium",
                width = "full",
            },
            deleteDataHeader = {
                type = "header",
                name = "Debug",
                order = 10,
            },

            
            debugLevelDropdown = {
                type = "select",
                name = "Debug Level",
                order = 11,
                desc = "Set how much debugging information Boss Beats displays.",
                values = {
                    [addon.LOGLEVEL.NONE] = "NONE",
                    [addon.LOGLEVEL.ERROR] = "ERROR",
                    [addon.LOGLEVEL.WARNING] = "WARNING",
                    [addon.LOGLEVEL.DEBUG] = "DEBUG",
                },
                get = function(info)
                    return self.db.profile.debugLevel
                end,
                set = function(info, val)
                    self.db.profile.debugLevel = val
                    self.DebugLevel = val
                end,
            },

            debugLevelSpacer = {
                type = "description",
                name = "",
                order = 12,
                width = 0.1,
            },

            exportRawEncounters = {
                type = "execute",
                name = "Export Raw Encounters",
                desc = "Export all encounter names and IDs found in the Encounter Journal and manual encounter definitions. Debug use only.",
                order = 13,
                width = 1.2,
                func = function()
                    self:OpenRawEncounterDataPopup()
                end,
            },
        }
    return args
end


function addon:OpenRawEncounterDataPopup()

    local AceGUI = LibStub("AceGUI-3.0")
    local frame = AceGUI:Create("Frame")

    frame:SetTitle("Export Raw Encounter Data")
    frame:SetLayout("Flow")
    frame:SetWidth(600)
    frame:SetHeight(450)
    frame:EnableResize(false)

    local textBox = AceGUI:Create("MultiLineEditBox")

    textBox:SetLabel("Copy raw encounter data below:")
    textBox:SetNumLines(22)
    textBox:SetFullWidth(true)
    textBox:DisableButton(true)

    textBox:SetText(self:ExportRawEncounterData())
    textBox:SetFocus()
    textBox:HighlightText()

    frame:AddChild(textBox)

    local copyInstructions = AceGUI:Create("Label")
    copyInstructions:SetText(
        "Press Ctrl+C to copy the selected encounter data."
    )
    copyInstructions:SetFullWidth(true)

    frame:AddChild(copyInstructions)

    frame:SetCallback("OnClose", function(widget)
        widget:Release()
    end)

end

function addon:ExportRawEncounterData()

    local lines = {
        "Encounter ID,Encounter Name,Expansion,Instance Type,Instance"
    }

    for _, encounter in ipairs(self.encounterData) do

        -- Escape CSV fields containing commas, quotes or newlines
        local function EscapeCSV(value)
            value = tostring(value or "")
            value = value:gsub('"', '""')

            if value:find('[,"\n\r]') then
                value = '"' .. value .. '"'
            end

            return value
        end

        lines[#lines + 1] = table.concat({
            EscapeCSV(encounter.id),
            EscapeCSV(encounter.name),
            EscapeCSV(encounter.expansion),
            EscapeCSV(encounter.instanceType),
            EscapeCSV(encounter.instance),
        }, ",")

    end

    return table.concat(lines, "\n")

end