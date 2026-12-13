
local addon = LibStub("AceAddon-3.0"):GetAddon("BossBeats")
ACR = LibStub("AceConfigRegistry-3.0")
local iconButtonWidth = 0.27
local currentlyTesting = nil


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
        width = 0.3,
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