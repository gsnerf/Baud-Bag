---@class AddonNamespace
local AddOnTable = select(2, ...)
local _
local Localized = AddOnTable.Localized

-- -------------------------------------
-- helpers -----------------------------
-- -------------------------------------
local structureVersion = 120107
local function DebugMsg(message, ...)
    AddOnTable.Functions.DebugMessage("Profiles", message, ...)
end

-- -------------------------------------
-- mixin -------------------------------
-- -------------------------------------

---@class CharProfile
---@field Name string profile name shown in selection and used for referencing
---@field Locked boolean weather the profile can be deleted or not (mostly to avoid the build in one to be deleted), can be nil
---@field Config Config configuration to load when profile is applied

---@class Profile
local ProfileMixin = {}

---@return string string representation of the profile key to use for storing and accessing the profile
local function CreateKey()
    local firstname, surname = UnitName("player")

    -- surname will only be filled on forever, we want the profile to have the full name in this case
    if (surname ~= nil) then
        return firstname.." "..surname
    end

    -- on other systems we want the realm name to be part of the key, to ensure a unique profile even if the player reuses the same char name on multiple realms
    
    return firstname.." - "..GetRealmName()
end

---this comes into play when we migrate an "BaudBag_Cfg" that wasn't based on profiles to a new profile
---@param oldConfig Config
function ProfileMixin:ConvertToProfile(oldConfig)
    local profileName = CreateKey()
    local profile = {
        Name = profileName,
        Config = oldConfig
    }
    self.Stored[profileName] = profile
    return profileName
end

-- -------------------------------------
-- init --------------------------------
-- -------------------------------------

function AddOnTable.Config:InitProfiles()

    DebugMsg("initalizing profiles")

    -- this is the first load
    if (type(BaudBag_Profiles) ~= "table") then
        DebugMsg("no profiles found, creating new one")
        BaudBag_Profiles = {
            StructureVersion = structureVersion,
            Default = "Default",
            Stored = {}
        }
    end

    -- fallback for first load or if the user killed all his profiles
    if table.count(BaudBag_Profiles.Stored) == 0 then
        BaudBag_Profiles.Default = "Default"
        BaudBag_Profiles.Stored = {
            Default = {
                Name = "Default",
                Locked = true,
                Config = AddOnTable.Config:RestoreConfigToObject(nil)
            }
        }
    end

    BaudBag_Profiles = Mixin(BaudBag_Profiles, ProfileMixin)
    AddOnTable.Config.Profiles = BaudBag_Profiles

    -- todo: add migration mechanism to move from old system to new system, similar to cache migration
end