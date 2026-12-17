---@class AddonNamespace
local AddOnTable = select(2, ...)
local _

local Localized = AddOnTable.Localized
local Prefix    = "BaudBagOptions"
local Updating  = false

BACKDROP_BB_OPTIONS_CONTAINER = {
	bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
	edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
	tile = true,
	tileEdge = true,
	tileSize = 16,
	edgeSize = 16,
	insets = { left = 5, right = 5, top = 5, bottom = 5 },
}

---@class BaudBagOptions: Frame
---@field GroupContainer OptionsGroupContainer the group representing the container options for a specific bag set
BaudBagOptionsMixin = {}

--[[
    Needed functions:
    - option window loaded => nothing done at all for the moment
    - after ensured that cache and options have been loaded => call options initialize
    - option window loaded => set all basic control settings and add dynamic components
    - bagset changed (dropdown event) => load bags, choose first container (see next point)
    - selected container changed => load container specific data
    (name, background, columns, scaling, autoopen, empty spaces on top, rarity coloring)
  ]]

--[[ All actual processing needs to be done after we are sure we have a config to load from! ]]
function BaudBagOptionsMixin:Initialize(event, ...)
    -- add to options windows
    self.name			= "Baud Bag"
    self.okay			= self.OnOkay
    self.cancel			= self.OnCancel
    self.refresh		= self.OnRefresh
    
    -- register with wow api
    if (Settings ~= nil and Settings.RegisterCanvasLayoutCategory ~= nil) then
        local category = Settings.RegisterCanvasLayoutCategory(self, "Baud Bag")
        Settings.RegisterAddOnCategory(category)
        AddOnTable.Functions.DebugMessage("Options", "Using new settings system to register category", category)
        AddOnTable.SettingsCategory = category
    else
        InterfaceOptions_AddCategory(self)
    end

    -- set localized labels
    self.Title:SetText("Baud Bag "..Localized.Options)
    self.Version:SetText("(v"..AddOnTable.BlizzAPI.GetAddOnMetadata("BaudBag","Version")..")")
    
    self.GroupGlobal:Initialize()
    self.GroupContainer:Initialize()
    self.GroupContainer.BagSet:Initialize()

    -- some slash command settings
    SlashCmdList[Prefix..'_SLASHCMD'] = function()
        local category = AddOnTable.SettingsCategory
        if (category ~= nil) then
            -- retail options system
            AddOnTable.Functions.DebugMessage("Options", "Using new settings system to open category", category:GetID())
            Settings.OpenToCategory(category:GetID())
        else
            -- classic options system
            -- double call is needed to work around what seems to be a bug in blizzards code...
            InterfaceOptionsFrame_OpenToCategory(self)
            InterfaceOptionsFrame_OpenToCategory(self)
        end
    end
    _G["SLASH_"..Prefix.."_SLASHCMD1"] = '/baudbag'
    _G["SLASH_"..Prefix.."_SLASHCMD2"] = '/bb'
    DEFAULT_CHAT_FRAME:AddMessage(Localized.AddMessage)

    -- make sure the view is updated with the data loaded from the config
    self:Update()
end

--[[ BaudBagOptions frame related events and methods ]]

-- TODO: identify if this is still a thing!
function BaudBagOptionsMixin:OnRefresh(event, ...)
    AddOnTable.Functions.DebugMessage("Options", "OnRefresh was called!")
    self:Update()
end


--[[ slider functions ]]--
BaudBagOptionsSliderTemplateMixin = {}
function BaudBagOptionsSliderTemplateMixin:OnValueChanged()
    --[[
        This is called when the value of a slider is changed.
        First the new value directly shown in the title.
        Next the new value is saved in the correct BBConfig entry.
      ]]

    --[[ !!!TEMPORARY!!! This is a workaround for a possible bug in the sliders behavior ignoring the set step size when dragging the slider]]--
    if not self._onsetting then   -- is single threaded 
        self._onsetting = true
        self:SetValue(self:GetValue())
        self._onsetting = false
    else
        return
    end               -- ignore recursion for actual event handler
    --[[ END !!!TEMPORARY!!! ]]--

    -- update description of slider
    self.Text:SetText( format( self.description, self:GetValue() ) )
    
    -- events are also called when values are set on load, make sure to not end in an update loop
    if Updating then
        AddOnTable.Functions.DebugMessage("Options", "It seems we are already updating, skipping further update...")
        return
    end
    
    self.storeSliderValue(self.savedVar, self:GetValue())
end


function BaudBagOptionsMixin:Update()
    Updating = true
    
    self.GroupGlobal:UpdateContent()
    self.GroupContainer.BagSet:UpdateContent()

    Updating = false
end

function BaudBagOptionsSelectContainer(BagSet, Container)
    SelectedBags = BagSet
    SelectedContainer = Container
    BaudBagOptions:Update()
end

hooksecurefunc(AddOnTable, "Configuration_Updated", function(self) BaudBagOptions:Update() end)

PositionResetMixin = {}

function PositionResetMixin:ResetContainerPosition(bagSet, containerId, container)
    container.Frame:ClearAllPoints()
    container.Frame:SetPoint("CENTER", UIParent)
    local x, y = container.Frame:GetCenter()
    BBConfig[bagSet][containerId].Coords = {x, y}
end

function PositionResetMixin:ResetPosition()
    -- wrapper method because I apparently can't just easily override this method
    self.ResetPosition(self)
end


---@class OptionsCheckButton: CheckButton
---@field Text FontString Holds the visible text for the button. Note: tag in XML is named ButtonText which (according to schema) is just an alias for FontString
---@field tooltipText string text to show in tooltip on hover
---@field tooltipOwnerPoint TooltipAnchor
---@field tooltipRequirement string
BaudBagOptionsCheckButtonMixin = {}

function BaudBagOptionsCheckButtonMixin:UpdateText(text, tooltip)
    self:SetText(text)
    self.tooltipText = tooltip
    self:SetWidth(self:GetNormalTexture():GetWidth() + self.Text:GetWidth() + 5) -- first 5 is the offset between text and texture, the second 5 is extra spacing that the text seems to need
end

function BaudBagOptionsCheckButtonMixin:OnEnter()
    if ( self.tooltipText ) then
        GetAppropriateTooltip():SetOwner(self, self.tooltipOwnerPoint or "ANCHOR_RIGHT")
        GetAppropriateTooltip():SetText(self.tooltipText, nil, nil, nil, nil, true)
    end
    if ( self.tooltipRequirement ) then
        GetAppropriateTooltip():AddLine(self.tooltipRequirement, 1.0, 1.0, 1.0, true)
        GetAppropriateTooltip():Show()
    end
end

function BaudBagOptionsCheckButtonMixin:OnLeave()
    GetAppropriateTooltip():Hide()
end

function BaudBagOptionsCheckButtonMixin:OnClick()
    self.storeCheckboxValue(self.savedVar, self:GetChecked())
    BaudBagOptions:Update()
end

hooksecurefunc(AddOnTable, "Configuration_Loaded", function() BaudBagOptions:Initialize() end)


---@class OptionsGroupGlobal
---@field Header FontString
BaudBagOptionsGroupGlobalMixin = {}

local function globalPositionReset(self)
    AddOnTable.Functions.ForEachContainer(function(bagSet, containerId, container)
        self:ResetContainerPosition(bagSet, containerId, container)
    end)
end

---@param savedVar string the name of the saved variable to change
---@param value boolean the new value to store
local function storeGlobalCheckboxValue(savedVar, value)
    AddOnTable.Functions.DebugMessage("Options", "Update global variable: "..savedVar)
    BBConfig[savedVar] = value

    if (savedVar == "RarityColor") then
        AddOnTable.Functions.ForEachOpenContainer(
            function (container)
                container:Update()
            end
        )
    end
end

---@param savedVar string name of the variable to update
---@param value number the numerical value to store
local function storeGlobalSliderValue(savedVar, value)
    AddOnTable.Functions.DebugMessage("Options", "Updating value of global slider for "..savedVar.." to "..value)
        
    -- save BBConfig entry
    BBConfig[savedVar] = value

    AddOnTable.Functions.ForEachOpenContainer(
        function (container)
            container:Update()
        end
    )
end

function BaudBagOptionsGroupGlobalMixin:Initialize()
    self.Header.Label:SetText(Localized.OptionsGroupGlobal)
    self.ResetPositionsButton.Text:SetText(Localized.OptionsResetAllPositions)
    self.ResetPositionsButton.tooltipText = Localized.OptionsResetAllPositionsTooltip
    self.ResetPositionsButton.ResetPosition = globalPositionReset

    -- localized global checkbox labels
    for Key, Value in ipairs(AddOnTable.ConfigOptions.Global.CheckButtons) do
        local checkButton = self["CheckButton"..Key]
        checkButton:UpdateText(Value.Text, Value.TooltipText)
        checkButton.savedVar = Value.SavedVar
        checkButton.storeCheckboxValue = storeGlobalCheckboxValue

        if (not Value.CanBeSet) then
            checkButton:Disable()
            checkButton:SetText(Value.Text.." ("..Value.UnavailableText..")")
        end
    end
    for Key, Value in ipairs(AddOnTable.ConfigOptions.Global.SliderBars) do
        local slider = self["Slider"..Key]
        slider.Low:SetText(Value.Low)
        slider.High:SetText(Value.High)
        slider.tooltipText = Value.TooltipText
        slider.valueStep   = Value.Step
        slider.description = Value.Text
        slider.savedVar    = Value.SavedVar
        slider.storeSliderValue = storeGlobalSliderValue
    end
end

function BaudBagOptionsGroupGlobalMixin:UpdateContent()
    for Key, Value in ipairs(AddOnTable.ConfigOptions.Global.CheckButtons) do
        local Button = self["CheckButton"..Key]
        Button:SetChecked(BBConfig[Value.SavedVar])
    end
    for Key, Value in ipairs(AddOnTable.ConfigOptions.Global.SliderBars) do
        local slider = self["Slider"..Key]
        slider:SetValue(BBConfig[Value.SavedVar])

        if (Value.DependsOn ~= nil and not BBConfig[Value.DependsOn]) then
            slider:Disable()
            slider.Text:SetFontObject("GameFontDisable")
        else
            slider:Enable()
            slider.Text:SetFontObject("GameFontNormal")
        end
    end
end