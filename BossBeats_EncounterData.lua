
local addon = LibStub("AceAddon-3.0"):GetAddon("BossBeats")

-- Encounter defines
----
addon.INSTANCE_TYPE = {};
addon.INSTANCE_TYPE.RAID = "Raid";
addon.INSTANCE_TYPE.DUNGEON = "Dungeon";
addon.INSTANCE_TYPE.DELVE = "Delve";
addon.INSTANCE_TYPE.SCENARIO = "Scenario";
addon.INSTANCE_TYPE.OUTDOOR = "Outdoor";
addon.INSTANCE_TYPE.CUSTOM = "Custom";
----


addon.encounterData = {}


function addon:BuildEncounterDatabase()
    -- Walk the Encounter Journal here
    self:Debug("Building encounter data...")
	local numTiers = EJ_GetNumTiers()

	for tier = numTiers, 1, -1  do
		local tierName = EJ_GetTierInfo(tier)

        -- TODO: How to handle other languages?!
        if tierName ~= "Current Season" then
            
            -- TODO: Exclude Current Tier

            --print("=== TIER:", tier, tierName, "===")

            EJ_SelectTier(tier)

            -- RAIDS
            self:BuildEncountersForTier(tierName, self.INSTANCE_TYPE.RAID)

            -- DUNGEONS
            self:BuildEncountersForTier(tierName, self.INSTANCE_TYPE.DUNGEON)
        end

	end

    -- Manually build additional encounter data

    -- FOREVER ONLY
    self:BuildManualEncounters_Forever_Instance()

    self:Debug("Encounter database contains " .. #self.encounterData .. " encounters.", addon.LOGLEVEL.DEBUG)

end



function addon:BuildEncountersForTier(expansionName, instanceType)
    
	local instanceIndex = 1
    
    while true do
        
        local intanceID, instanceName = EJ_GetInstanceByIndex(instanceIndex, instanceType == self.INSTANCE_TYPE.RAID)

        if not intanceID then
            break
        end

        --print("Instance:", instanceIndex, intanceID, instanceName)

        EJ_SelectInstance(intanceID)

        local encounterIndex = 1

        while true do
            local encounterName, _, _, _, _, _, dungeonEncounterID =
                EJ_GetEncounterInfoByIndex(encounterIndex, intanceID)

            if not encounterName or not dungeonEncounterID then
                break
            end

            --print("  Encounter:", encounterIndex, encounterName, dungeonEncounterID)

            self.encounterData[#self.encounterData + 1] = {
                id = dungeonEncounterID,
                name = encounterName,
                expansion = expansionName,
                instanceType = instanceType,
                instance = instanceName,
            }

            encounterIndex = encounterIndex + 1
        end

        instanceIndex = instanceIndex + 1
    end
end

function addon:BuildManualEncounters_Forever_Instance()

    local expansionName = "Forever"
    local instanceType = self.INSTANCE_TYPE.DUNGEON

    local instances = {

        -- Ragefire Chasm
        {
            name = "Ragefire Chasm",
            encounters = {
                { id = 430, name = "Oggleflint" },
                { id = 431, name = "Taragaman the Hungerer" },
                { id = 432, name = "Jergosh the Invoker" },
                { id = 433, name = "Bazzalan" },
            }
        },

        -- Wailing Caverns
        {
            name = "Wailing Caverns",
            encounters = {
                -- Add encounters here
            }
        },

        -- The Deadmines
        {
            name = "The Deadmines",
            encounters = {
                -- Add encounters here
            }
        },

    }

    for _, instance in ipairs(instances) do
        for _, encounter in ipairs(instance.encounters) do

            self.encounterData[#self.encounterData + 1] = {
                id = encounter.id,
                name = encounter.name,
                expansion = expansionName,
                instanceType = instanceType,
                instance = instance.name,
            }

        end
    end

end