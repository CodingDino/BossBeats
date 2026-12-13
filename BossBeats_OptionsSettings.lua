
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

            debugLevelDropdown = {
                type = "select",
                name = "Debug Level",
                order = 1.5,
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
                order = 1.75,
                width = 0.1,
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
        }
    return args
end