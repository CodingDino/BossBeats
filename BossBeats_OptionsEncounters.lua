
local addon = LibStub("AceAddon-3.0"):GetAddon("BossBeats")
ACR = LibStub("AceConfigRegistry-3.0")
local iconButtonWidth = 0.27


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