---@class AddonNamespace
local AddOnTable = select(2, ...)
local _

local Localized = AddOnTable.Localized

-- note: this seems silly... should probably unify the calls into ONE
local function triggerProfileReload()
    AddOnTable:Configuration_Updated()
    AddOnTable:ConfigUpdated()
    for _, set in pairs(AddOnTable.Sets) do
        set:ReloadConfig()
    end
end

---@class OptionsGroupProfiles
---@field Header FontString
BaudBagOptionsGroupProfilesMixin = {}

-- [[ ------------------------ Profile Selection Dropdown ------------------------ ]] --

local function ProfileSelection_isSelected(profileId)
    return profileId == AddOnTable.Config.CurrentProfile
end

local function ProfileSelection_changed(newProfileId)
    -- switch profile
    AddOnTable.Config.CurrentProfile = newProfileId
    AddOnTable.Config.Current = AddOnTable.Config.Profiles.Stored[newProfileId].Config
    BaudBag_Cfg.ProfileName = newProfileId
    
    -- update dependent elements
    triggerProfileReload()
end


function BaudBagOptionsGroupProfilesMixin:InitDropdown()
    local profileList = {}
    for _, profile in pairs(AddOnTable.Config.Profiles.Stored) do
        profileList[profile.Name] = profile.Name
    end

    self.ProfileSelection:Setup(profileList, ProfileSelection_isSelected, ProfileSelection_changed)
end

-- [[ ------------------------ Reset Profile Button ------------------------ ]] --

local function performReset()
    -- gather
    local profileName = AddOnTable.Config.CurrentProfile
    local profile = AddOnTable.Config.Profiles.Stored[profileName]
    AddOnTable.Functions.DebugMessage("Profiles", "resetting profile '"..profileName.."'")

    -- reset
    profile.Config = AddOnTable.Config:RestoreConfigToObject(nil)
    AddOnTable.Config.Current = profile.Config

    -- update
    triggerProfileReload()
end

StaticPopupDialogs["BAUDBAG_PROFILES_RESET"] = {
    text = Localized.OptionsProfilesResetConfirmation,
    button1 = ACCEPT,
    button2 = CANCEL,
    showAlert = true,
    OnAccept = function(self)
        AddOnTable.Functions.DebugMessage("Profiles", "reset confirmed by user")
        performReset()
    end,
    OnCancel = function(self, data, reason)
        if reason == "clicked" then
            AddOnTable.Functions.DebugMessage("Profiles", "reset cancelled by user")
        end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

ResetProfileMixin = {}

function ResetProfileMixin:ResetProfile()
    StaticPopup_Show("BAUDBAG_PROFILES_RESET")
end

-- [[ ------------------------ Delete Profile Button ------------------------ ]] --

local function performDelete()
    -- gather
    local profileName = AddOnTable.Config.CurrentProfile
    AddOnTable.Functions.DebugMessage("Profiles", "deleting profile '"..profileName.."'")

    -- delete
    AddOnTable.Config.CurrentProfile = AddOnTable.Config.Profiles.Default
    AddOnTable.Config.Current = AddOnTable.Config.Profiles.Stored[AddOnTable.Config.CurrentProfile].Config
    AddOnTable.Config.Profiles.Stored[profileName] = nil
    BaudBag_Cfg.ProfileName = AddOnTable.Config.CurrentProfile

    -- update
    triggerProfileReload()
end

StaticPopupDialogs["BAUDBAG_PROFILES_DELETE"] = {
    text = Localized.OptionsProfilesDeleteConfirmation,
    button1 = ACCEPT,
    button2 = CANCEL,
    showAlert = true,
    OnAccept = function(self)
        AddOnTable.Functions.DebugMessage("Profiles", "delete confirmed by user")
        performDelete()
    end,
    OnCancel = function(self, data, reason)
        if reason == "clicked" then
            AddOnTable.Functions.DebugMessage("Profiles", "delete cancelled by user")
        end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

DeleteProfileMixin = {}

function DeleteProfileMixin:DeleteProfile()
    StaticPopup_Show("BAUDBAG_PROFILES_DELETE")
end

-- [[ ------------------------ Add Profile Button ------------------------ ]] --

AddProfileMixin = {}

function AddProfileMixin:AddProfile()
    -- gather
    local nameEditBox = self:GetParent().NewProfileName
    local profileName = nameEditBox:GetText()

    if profileName == "" then
        AddOnTable.Functions.DebugMessage("Profiles", "skipping addition as profile name is empty")
        return
    end

    -- add
    AddOnTable.Config.Profiles.Stored[profileName] = {
        Name = profileName,
        Config = AddOnTable.Config:RestoreConfigToObject(nil)
    }
    AddOnTable.Config.CurrentProfile = profileName
    AddOnTable.Config.Current = AddOnTable.Config.Profiles.Stored[profileName].Config
    BaudBag_Cfg.ProfileName = profileName

    -- update
    nameEditBox:SetText("")
    triggerProfileReload()
end

-- [[ ------------------------ Overall Profile Group ------------------------ ]] --

function BaudBagOptionsGroupProfilesMixin:Initialize()
    self.Header.Label:SetText(Localized.OptionsGroupProfiles)
    self.ProfileSelection.Label:SetText("current profile")
    self.ProfileSelection:SetDefaultText("no selection")

    self:InitDropdown()
    
    self.NewProfileName.Label:SetText("new profile name")
    self.NewProfileName.Left:SetHeight(self.NewProfileName.textFieldHeight)
    self.NewProfileName.Middle:SetHeight(self.NewProfileName.textFieldHeight)
    self.NewProfileName.Right:SetHeight(self.NewProfileName.textFieldHeight)
end

function BaudBagOptionsGroupProfilesMixin:UpdateContent()
    local config = AddOnTable.Config
    self:InitDropdown()
    self.DeleteProfile:SetEnabled(not config.Profiles.Stored[config.CurrentProfile].Locked)
end