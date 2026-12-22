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
---@field Deletable boolean weather the profile can be deleted or not (mostly to avoid the build in one to be deleted)
---@field Config Config configuration to load when profile is applied

---@class Profile
local ProfileMixin = {}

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
            Stored = {
                Default = AddOnTable.Config:RestoreConfigToObject(nil)
            }
        }
    end

    -- fallback if the user killed all his profiles
    if table.count(BaudBag_Profiles.Stored) == 0 then
        BaudBag_Profiles.Default = "Default"
        BaudBag_Profiles.Stored = {
            Default = AddOnTable.Config:RestoreConfigToObject(nil)
        }
    end

    BaudBag_Profiles = Mixin(BaudBag_Profiles, ProfileMixin)
    AddOnTable.Config.Profiles = BaudBag_Profiles

    -- todo: add migration mechanism to move from old system to new system, similar to cache migration
end