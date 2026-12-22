---@class AddonNamespace
local AddOnTable = select(2, ...)
local _

local Localized = AddOnTable.Localized

---@class OptionsGroupProfiles
---@field Header FontString
BaudBagOptionsGroupProfilesMixin = {}

local function ProfileSelection_isSelected(profileId)
    return profileId == AddOnTable.Config.CurrentProfile
end

local function ProfileSelection_changed(newProfileId)
    -- switch profile
    AddOnTable.Config.CurrentProfile = newProfileId
    AddOnTable.Config.Current = AddOnTable.Config.Profiles.Stored[newProfileId].Config
    
    -- update dependent elements (note: this seems silly... should probably unify)
    AddOnTable:Configuration_Updated()
    AddOnTable:ConfigUpdated()
    for _, set in pairs(AddOnTable.Sets) do
        set:ReloadConfig()
    end
end

function BaudBagOptionsGroupProfilesMixin:Initialize()
    self.Header.Label:SetText(Localized.OptionsGroupProfiles)
    self.ProfileSelection.Label:SetText("current profile")
    self.ProfileSelection:SetDefaultText("no selection")

    local profileList = {}
    for _, profile in pairs(AddOnTable.Config.Profiles.Stored) do
        profileList[profile.Name] = profile.Name
    end

    self.ProfileSelection:Setup(profileList, ProfileSelection_isSelected, ProfileSelection_changed)

    self.NewProfileName.Label:SetText("new profile name")
    self.NewProfileName.Left:SetHeight(self.NewProfileName.textFieldHeight)
    self.NewProfileName.Middle:SetHeight(self.NewProfileName.textFieldHeight)
    self.NewProfileName.Right:SetHeight(self.NewProfileName.textFieldHeight)
end

function BaudBagOptionsGroupProfilesMixin:UpdateContent()
    local config = AddOnTable.Config
    self.DeleteProfile:SetEnabled(not config.Profiles.Stored[config.CurrentProfile].Locked)
end