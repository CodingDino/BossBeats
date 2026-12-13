local addon = LibStub("AceAddon-3.0"):GetAddon("BossBeats")

----
local function EscapeCSV(value)

    value = tostring(value)

    -- Double any existing quotation marks.
    value = value:gsub('"', '""')

    -- Wrap the field in quotation marks if it contains special characters.
    if value:find('[,"\r\n]') then
        value = '"' .. value .. '"'
    end

    return value
end
----


----
local function ParseCSV(data)

    local rows = {}
    local row = {}
    local field = ""

    local inQuotes = false
    local afterQuote = false
    local i = 1

    while i <= #data do

        local char = data:sub(i, i)

        if inQuotes then

            if char == '"' then

                -- An escaped quotation mark.
                if data:sub(i + 1, i + 1) == '"' then
                    field = field .. '"'
                    i = i + 1
                else
                    inQuotes = false
                    afterQuote = true
                end

            else
                field = field .. char
            end

        elseif afterQuote then

            if char == "," then
                table.insert(row, field)
                field = ""
                afterQuote = false

            elseif char == "\r" or char == "\n" then
                table.insert(row, field)
                table.insert(rows, row)

                row = {}
                field = ""
                afterQuote = false

                -- Handle Windows CRLF.
                if char == "\r" and data:sub(i + 1, i + 1) == "\n" then
                    i = i + 1
                end

            else
                return nil, "Unexpected character after a quoted CSV field."
            end

        else

            if char == '"' then

                if field ~= "" then
                    return nil, "Unexpected quotation mark in CSV field."
                end

                inQuotes = true

            elseif char == "," then

                table.insert(row, field)
                field = ""

            elseif char == "\r" or char == "\n" then

                table.insert(row, field)
                table.insert(rows, row)

                row = {}
                field = ""

                -- Handle Windows CRLF.
                if char == "\r" and data:sub(i + 1, i + 1) == "\n" then
                    i = i + 1
                end

            else
                field = field .. char
            end

        end

        i = i + 1
    end

    if inQuotes then
        return nil, "Unclosed quotation mark in CSV data."
    end

    -- Add the final row if it contains anything.
    if field ~= "" or #row > 0 or afterQuote then
        table.insert(row, field)
        table.insert(rows, row)
    end

    return rows
end
----


----
function addon:ExportTrackList()

    local tracks = self.db.profile.trackList or {}

    local output = {}

    -- Sort a copy so exporting doesn't change the saved list.
    local sortedTracks = {}

    for _, track in ipairs(tracks) do
        table.insert(sortedTracks, track)
    end

    table.sort(sortedTracks, function(a, b)
        return a:lower() < b:lower()
    end)

    for _, track in ipairs(sortedTracks) do
        table.insert(output, EscapeCSV(track))
    end

    return table.concat(output, "\n")
end
----


----

function addon:ImportTrackList(importString)

    if not importString or importString == "" then
        return false, "No import data provided."
    end

    local rows, errorMessage = ParseCSV(importString)

    if not rows then
        return false, errorMessage
    end

    -- Ensure the track list exists.
    if not self.db.profile.trackList then
        self.db.profile.trackList = {}
    end

    local tracks = self.db.profile.trackList

    -- Build a case-insensitive lookup of existing tracks.
    local existing = {}

    for _, track in ipairs(tracks) do
        existing[track:lower()] = true
    end

    local pending = {}
    local added = 0
    local skipped = 0

    -- Validate and collect tracks BEFORE modifying the saved list.
    for _, row in ipairs(rows) do

        -- Only accept one-column CSV data.
        if #row ~= 1 then
            return false, "Invalid CSV format: expected one column."
        end

        -- Remove surrounding whitespace.
        local track = row[1]:gsub("^%s+", ""):gsub("%s+$", "")

        if track ~= "" then

            local key = track:lower()

            if existing[key] then
                skipped = skipped + 1
            else
                table.insert(pending, track)
                existing[key] = true
                added = added + 1
            end

        end
    end

    -- Add all validated tracks.
    for _, track in ipairs(pending) do
        table.insert(tracks, track)
    end

    -- Sort the resulting list.
    table.sort(tracks, function(a, b)
        return a:lower() < b:lower()
    end)

    -- Rebuild the options only once.
    if added > 0 then
        self:FullOptionsRebuild()
    end

    return true, added, skipped
end

----