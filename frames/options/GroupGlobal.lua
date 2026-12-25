---@class AddonNamespace
local AddOnTable = select(2, ...)
local _

local Localized = AddOnTable.Localized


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
    AddOnTable.Config.Current[savedVar] = value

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
        
    -- save updated value
    AddOnTable.Config.Current[savedVar] = value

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
    for Key, Value in ipairs(AddOnTable.Config.Options.Global.CheckButtons) do
        local checkButton = self["CheckButton"..Key]
        checkButton:UpdateText(Value.Text, Value.TooltipText)
        checkButton.savedVar = Value.SavedVar
        checkButton.storeCheckboxValue = storeGlobalCheckboxValue

        if (not Value.CanBeSet) then
            checkButton:Disable()
            checkButton:SetText(Value.Text.." ("..Value.UnavailableText..")")
        end
    end
    for Key, Value in ipairs(AddOnTable.Config.Options.Global.SliderBars) do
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
    for Key, Value in ipairs(AddOnTable.Config.Options.Global.CheckButtons) do
        local Button = self["CheckButton"..Key]
        Button:SetChecked(AddOnTable.Config.Current[Value.SavedVar])
    end
    for Key, Value in ipairs(AddOnTable.Config.Options.Global.SliderBars) do
        local slider = self["Slider"..Key]
        slider:SetValue(AddOnTable.Config.Current[Value.SavedVar])

        if (Value.DependsOn ~= nil and not AddOnTable.Config.Current[Value.DependsOn]) then
            slider:Disable()
            slider.Text:SetFontObject("GameFontDisable")
        else
            slider:Enable()
            slider.Text:SetFontObject("GameFontNormal")
        end
    end
end