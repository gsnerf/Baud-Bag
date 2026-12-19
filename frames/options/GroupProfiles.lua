---@class AddonNamespace
local AddOnTable = select(2, ...)
local _

local Localized = AddOnTable.Localized

---@class OptionsGroupProfiles
---@field Header FontString
BaudBagOptionsGroupProfilesMixin = {}

local function ProfileSelection_isSelected(profileId)
    return profileId == "some profile id"
end

local function ProfileSelection_changed(newProfileId)
end

function BaudBagOptionsGroupProfilesMixin:Initialize()
    self.Header.Label:SetText(Localized.OptionsGroupProfiles)
    self.ProfileSelection.Label:SetText("current profile")
    self.ProfileSelection:SetDefaultText("no selection")

    local profileList = {}
    profileList["Default"] = "Default"

    self.ProfileSelection:Setup(profileList, ProfileSelection_isSelected, ProfileSelection_changed)

    self.NewProfileName.Label:SetText("new profile name")
    self.NewProfileName.Left:SetHeight(self.NewProfileName.textFieldHeight)
    self.NewProfileName.Middle:SetHeight(self.NewProfileName.textFieldHeight)
    self.NewProfileName.Right:SetHeight(self.NewProfileName.textFieldHeight)
end