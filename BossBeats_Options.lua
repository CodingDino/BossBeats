
local addon = LibStub("AceAddon-3.0"):GetAddon("BossBeats")
ACR = LibStub("AceConfigRegistry-3.0")


function addon:OpenOptions()
    LibStub("AceConfigDialog-3.0"):Open("BossBeats")
end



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


function addon:RefreshOptions()

    self:BuildOptionsTable()
	ACR:NotifyChange("BossBeats")
	
end