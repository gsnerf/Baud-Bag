---@class AddonNamespace
local AddOnTable = select(2, ...)
local _

-- some locally needed variables
local Localized	= AddOnTable.Localized

---@class ContainerConfig
---@field Columns integer the number of columns to render in a container
---@field Scale integer the scale in percentage to use for defining the size
---@field AutoOpen boolean whether to automatically open the container when going to a merchant, post, bank or whatever
---@field AutoClose boolean whether to automatically close the container if it has been opened automatically before
---@field BlankTop boolean wheter to show "blank" items (when number of items / columns != 0) on the top or bottom of the container
---@field Background integer the "old style" background definition for a container
---@field Theme Theme this replaces the Background field and contains background as well as other things like item button configurations

---@class BagSetConfig
---@field Enabled boolean whether to cover this bag set with baud bag or leave it to stock UI
---@field CloseAll boolean whether to close all containers when the first one in the set has been closed
---@field Joined table<integer,boolean?> for each container defines if it is joined with the previous one or not, if the value is nil it cannot be joined!
---@field ShowBags boolean wheter to show the bag window of this container or not (only applies to first container of a set)
---@field [integer] ContainerConfig the configuration for the container with ID == value

---@class Config
---@field ShowNewItems boolean whether to highlight new items in the bags or not
---@field SellJunk boolean whether to automatically sell junk or not
---@field UseMasque boolean whether to integrate with the Masque skinning addon or not
---@field RarityColor boolean whether to show a rarity border around items
---@field ShowItemLevel boolean whether to show an item level on top of an item or not
---@field RarityIntensity number the intensity of the rarity border to use
---@field [integer] BagSetConfig the configuration of bag set with ID == value

---@class SettingsCategory type marker to represent the category returned when registering the options frame with the settings system

---This is the entry for the whole configuration system, it needs to be put into the AddOnTable basically immediately on load and then initialized when then saved variables are available!
---@class ConfigSystem
local ConfigSystem = {
    ---@type Config
    Current = nil,
    ---@type string
    CurrentProfile = nil,
    ---@type ConfigOptions
    Options = nil,
    ---@type SettingsCategory
    Category = nil,
    Profiles = nil
}
AddOnTable.Config = ConfigSystem

local savedVarStructureVersion = 120107

--- helper method to minify the code, checks the given variable and possibly returns a default value
---@param toCheck table|boolean|number|string a variable to check
---@param compareWith type a type definition to check the variable against
---@param default table|boolean|number|string a default value to apply if the type of toCheck doesn't match
---@param log string any string to put into the log
---@return table|boolean|number|string checkResult toCheck if type matches or default value if it doesn't
local function checkValue(toCheck, compareWith, default, log)
    -- default check if applied, return default value
    if (type(toCheck) ~= compareWith) then
        AddOnTable.Functions.DebugMessage("Config", log.." (default)", default);
        return default;
    end

    -- check did not match, return original value
    return toCheck;
end

---@param configObject Config?
---@return Config
function ConfigSystem:RestoreConfigToObject(configObject)
    ---@type Config
    configObject = checkValue(configObject, "table", {}, "- basic config object damaged or missing, creating now")

    -- global options first
    for _, buttonConfig in ipairs(AddOnTable.Config.Options.Global.CheckButtons) do
        configObject[buttonConfig.SavedVar] = checkValue(configObject[buttonConfig.SavedVar], "boolean", buttonConfig.Default, "- Global CheckBox["..buttonConfig.SavedVar.."] data damaged or missing, creating now")
    end
    for _, sliderConfig in ipairs(AddOnTable.Config.Options.Global.SliderBars) do
        configObject[sliderConfig.SavedVar] = checkValue(configObject[sliderConfig.SavedVar], "number", sliderConfig.Default, "- Global Slider["..sliderConfig.SavedVar.."] data damaged or missing, creating now")
    end

    -- bag set configs now
    for _, bagSetType in pairs(BagSetType) do
        local bagSetID = bagSetType.Id
        configObject[bagSetID]          = checkValue(configObject[bagSetID],          "table",   {},   "- BBConfig for BagSet "..bagSetID.." damaged or missing, creating now")
		configObject[bagSetID].Enabled  = checkValue(configObject[bagSetID].Enabled,  "boolean", true, "- enabled state for BagSet "..bagSetID.." damaged or missing, creating now")
        configObject[bagSetID].CloseAll = checkValue(configObject[bagSetID].CloseAll, "boolean", true, "- close all state for BagSet "..bagSetID.." damaged or missing, creating now")
        configObject[bagSetID].Joined   = checkValue(configObject[bagSetID].Joined,   "table",   {},   "- joins for BagSet "..bagSetID.." damaged or missing, creating now")
        configObject[bagSetID].ShowBags = checkValue(configObject[bagSetID].ShowBags, "boolean", (bagSetID == 2), "- show information for BagSet "..bagSetID.." damaged or missing, creating now")

        bagSetType.ApplyConfigRestorationSpecificalities(configObject)
        local containerID = 0
        AddOnTable.Functions.ForEachBag(bagSetID, function(bagID, index)

            if (containerID == 0) or (configObject[bagSetID].Joined[index] == false) then
                containerID = containerID + 1;
                
                local isFirstContainer = containerID == 1

                if (type(configObject[bagSetID][containerID]) ~= "table") then
                    AddOnTable.Functions.DebugMessage("Config", "- BagSet["..bagSetID.."], Bag["..bagID.."], Container["..containerID.."] container data damaged or missing, creating now")
                    if isFirstContainer or bagSetType.DefaultConfig.RequiresFreshConfig(bagID) then
                        configObject[bagSetID][containerID] = {}
                    else
                        configObject[bagSetID][containerID] = AddOnTable.Functions.CopyTable(configObject[bagSetID][containerID-1])
                    end
                end

                if not configObject[bagSetID][containerID].Name then
                    AddOnTable.Functions.DebugMessage("Config", "- BagSet["..bagSetID.."], Bag["..bagID.."], Container["..containerID.."] container name missing, creating now")
                    local nameAddition = bagSetType.DefaultConfig.GetNameAddition(bagID)
                    configObject[bagSetID][containerID].Name = UnitName("player")..Localized.Of..nameAddition
                end

                if (type(configObject[bagSetID][containerID].Theme) ~= "string" or AddOnTable.Themes[configObject[bagSetID][containerID].Theme] == nil) then
                    AddOnTable.Functions.DebugMessage("Config", "- BagSet["..bagSetID.."], Bag["..bagID.."], Container["..containerID.."] container theme damaged or missing, creating now")
                    configObject[bagSetID][containerID].Theme = bagSetType.DefaultConfig.Theme
                end

                for _, sliderConfig in ipairs(AddOnTable.Config.Options.Container.SliderBars) do
                    configObject[bagSetID][containerID][sliderConfig.SavedVar] = checkValue(configObject[bagSetID][containerID][sliderConfig.SavedVar], "number", bagSetType.DefaultConfig[sliderConfig.SavedVar], "- BagSet["..bagSetID.."], Bag["..bagID.."], Container["..containerID.."] Slider["..sliderConfig.SavedVar.."] data damaged or missing, creating now")
                end

                for _, buttonConfig in ipairs(AddOnTable.Config.Options.Container.CheckButtons) do
                    configObject[bagSetID][containerID][buttonConfig.SavedVar] = checkValue(configObject[bagSetID][containerID][buttonConfig.SavedVar], "boolean", buttonConfig.Default, "- BagSet["..bagSetID.."], Bag["..bagID.."], Container["..containerID.."] CheckBox["..buttonConfig.SavedVar.."] data damaged or missing, creating now")
                end
            end
        end)
    end

    return configObject
end

local function ConvertBackgroundToTheme(backgroundId)
    if backgroundId == 1 then
        return "BlizzInventoryClassic"
    elseif backgroundId == 2 then
        return "BlizzBankClassic"
    elseif backgroundId == 3 then
        return "BlizzKeyring"
    elseif backgroundId == 4 then
        return "Transparent"
    elseif backgroundId == 5 then
        return "Solid"
    elseif backgroundId == 6 then
        return "ElvUI"
    end

    return nil
end

local function ConvertPreProfileConfig(configToConvert)
    -- take over old sell junk data
    local BBConfig = configToConvert
    if (type(BBConfig[1]) == "table" and type(BBConfig[1].SellJunk) == "boolean") then
        AddOnTable.Functions.DebugMessage("Config", "- sell junk state is now global, converting old value from bag set 1");
        BBConfig.SellJunk = BBConfig[1].SellJunk;
        BBConfig[1].SellJunk = nil;
        BBConfig[2].SellJunk = nil;
    end

    -- take over old new items highlight data
    if (type(BBConfig[1]) == "table" and type(BBConfig[1][1]) == "table" and type(BBConfig[1][1].ShowNewItems) == "boolean") then
        AddOnTable.Functions.DebugMessage("Config", "- show new items state is now global, converting old value from first bagpack container");
        BBConfig.ShowNewItems = BBConfig[1][1].ShowNewItems;
        for BagSet = 1, 2 do
            local Container = 0;
            AddOnTable.Functions.ForEachBag(BagSet, function(Bag, Index)
                if (Container == 0) or (BBConfig[BagSet].Joined[Index] == false) then
                    Container = Container + 1;
                    if (type(BBConfig[BagSet][Container].ShowNewItems) == "boolean") then
                        BBConfig[BagSet][Container].ShowNewItems = nil;
                    end
                end
            end);
        end
    end

    --take over old background configuration to new theme configuration
    for _, bagSet in pairs(BagSetType) do
        local bagSetConfig = BBConfig[bagSet.Id]
        -- containers in the configuration are assigned to indexes 1..#containers
        for _, container in ipairs(bagSetConfig) do
            if container.Background ~= nil then
                container.Theme = ConvertBackgroundToTheme(container.Background)
                if container.Theme ~= nil then
                    container.Background = nil
                end
            end
        end
    end

    -- remove outdated fading animation config
    -- TODO: enable in 1-2 versions
    --[[if (BBConfig["EnableFadeAnimation"]) then
        BBConfig["EnableFadeAnimation"] = nil
    end]]
    
end

function ConfigSystem:CheckSavedVariable()

    -- first load case
    if (BaudBag_Cfg == nil) then
        BaudBag_Cfg = {
            StructureVersion = savedVarStructureVersion,
            ProfileName = self.Profiles.Default
        }
        return
    end

    -- first load after introduction of profile system
    if (type(BaudBag_Cfg) == "table" and BaudBag_Cfg.StructureVersion == nil) then
        -- ensure, that the old config object is complete
        self:RestoreConfigToObject(BaudBag_Cfg)

        -- now check that we migrated all previous changes
        ConvertPreProfileConfig(BaudBag_Cfg)

        -- lastly convert to profile
        local profileName = self.Profiles:ConvertToProfile(BaudBag_Cfg)
        BaudBag_Cfg = {
            StructureVersion = savedVarStructureVersion,
            ProfileName = profileName
        }
    end
end

function ConfigSystem:Restore()
    AddOnTable.Functions.DebugMessage("Config", "Restoring config structure:");
	
    -- ensure profile system is available
    self:InitProfiles()

    -- update saved variable
    self:CheckSavedVariable()
    
    -- load profile from saved var
    self.CurrentProfile = BaudBag_Cfg.ProfileName
    self.Current = self.Profiles.Stored[self.CurrentProfile].Config

    -- wakeup everyone that is reliant on the configuration
    AddOnTable:Configuration_Loaded()
end

function ReloadConfigDependant()
    AddOnTable.Functions.DebugMessage("Config", "Reloading configuration depending objects");
    for _, bagSet in pairs(BagSetType) do
        AddOnTable.Sets[bagSet.Id]:ReloadConfig()
    end
end

--[[--------------------------------------------------------------------------------
------------------------ config specific hooks for binding -------------------------
----------------------------------------------------------------------------------]]

function AddOnTable:Configuration_Loaded()
    -- just an empty hook for other addons or extensions
end

function AddOnTable:Configuration_Updated()
    -- just an empty hook for other addons or extensions
end