---@class AddonNamespace
local AddOnTable = select(2, ...)
local _
local Localized = AddOnTable.Localized
local Prefix    = "BaudBagOptions"

BACKDROP_BB_OPTIONS_CONTAINER = {
	bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
	edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
	tile = true,
	tileEdge = true,
	tileSize = 16,
	edgeSize = 16,
	insets = { left = 5, right = 5, top = 5, bottom = 5 },
}

-- [[ ################## Vars ################## ]] --
local SelectedBags      = BagSetType.Backpack.Id
local SelectedContainer = 1
local SetSize           = {} -- this list will be filled with values read from the specific BagSetType defined at time of AddOnTable:EssentialsLoaded()
local MaxBags   = math.max(
                    1 + AddOnTable.BlizzConstants.BACKPACK_CONTAINER_NUM + AddOnTable.BlizzConstants.BACKPACK_REAGENT_BAG_NUM, -- number of bag containers
                    1 + AddOnTable.BlizzConstants.BANK_CONTAINER_NUM + (AddOnTable.State.ReagentBankSupported and 1 or 0), --number of regular bank containers
                    AddOnTable.BlizzConstants.ACCOUNT_BANK_CONTAINER_NUM
                ) -- identify the maximum number of bags that any of the known bagsets will contain

-- [[ ################## checkbox and slider handling ################## ]] --

---@param savedVar string the name of the saved variable to change
---@param value boolean the new value to store
local function storeBagSetCheckboxValue(savedVar, value)
    AddOnTable.Functions.DebugMessage("Options", "Update bag set variable: "..savedVar)
    
    AddOnTable.Config.Current[SelectedBags][savedVar] = value

    if (savedVar == "Enabled") then
        local linkedSetType = AddOnTable.Sets[SelectedBags].Type.LinkedSet()
        if (linkedSetType) then
            AddOnTable.Config.Current[linkedSetType.Id][savedVar] = value
        end
        if (not value) then
            AddOnTable.Sets[SelectedBags]:Close()
            if (linkedSetType) then
                AddOnTable.Sets[linkedSetType.Id]:Close()
            end
        end        
        AddOnTable:ConfigUpdated()
    end
end

---@param savedVar string name of the variable to update
---@param value number the numerical value to store
local function storeContainerSliderValue(savedVar, value)
    AddOnTable.Functions.DebugMessage("Options", "Updating value of container slider for "..savedVar.." to "..value)

    -- save updated value
    AddOnTable.Config.Current[SelectedBags][SelectedContainer][savedVar] = value

    -- cause the appropriate update  -- TODO: move to BaudBagBBConfig save?
    if (savedVar == "Scale") then
        AddOnTable.Sets[SelectedBags].Containers[SelectedContainer]:UpdateFromConfig()
    elseif (savedVar=="Columns") then
        AddOnTable.Sets[SelectedBags].Containers[SelectedContainer]:Rebuild()
        AddOnTable.Sets[SelectedBags].Containers[SelectedContainer]:Update()
    end
end

---@param savedVar string the name of the saved variable to change
---@param value boolean the new value to store
local function storeContainerCheckboxValue(savedVar, value)
    AddOnTable.Functions.DebugMessage("Options", "Update container variable: "..savedVar)
    AddOnTable.Config.Current[SelectedBags][SelectedContainer][savedVar] = value

    -- make sure options who need it (visible things) update the affected container
    if (savedVar == "BlankTop") or (savedVar == "RarityColor") then -- or (savedVar == "RarityColorAltern") then
        AddOnTable.Functions.DebugMessage("Options", "Want to update container: "..Prefix.."Container"..SelectedBags.."_"..SelectedContainer)
        AddOnTable.Sets[SelectedBags].Containers[SelectedContainer]:Update() -- TODO: move to BaudBagBBConfig save?
    end
end

---@param savedVar number the ID of the bag to update
---@param value boolean the new value to store
local function storeBagJoinCheckboxValue(savedVar, value)
    AddOnTable.Config.Current[SelectedBags].Joined[savedVar] = value
    local ContNum = 2
    for Bag = 2,(savedVar-1) do
        if (AddOnTable.Config.Current[SelectedBags].Joined[Bag] == false) then
            ContNum = ContNum + 1
        end
    end
    if value then
        tremove(AddOnTable.Config.Current[SelectedBags], ContNum)
    else
        tinsert(AddOnTable.Config.Current[SelectedBags], ContNum, AddOnTable.Functions.CopyTable(AddOnTable.Config.Current[SelectedBags][ContNum-1]))
    end
    AddOnTable.Sets[SelectedBags]:ReloadConfig()
end


-- [[ ################## BagSet ################## ]] --

---@class OptionsBagSet: Frame
---@field NameInput EditBox
---@field ResetPositionButton Button
---@field BackgroundSelection DropdownButton
---@field EnabledCheck CheckButton
---@field CloseAllCheck CheckButton
BaudBagOptionsBagSetMixin = {}

local function CreateBagSetBagButtons(self)
    --[[
        create stubs for all possibly needed bag buttons:
        1. create bag button
        2. create container frame
        3. create join checkbox if bag > 1
    ]]
    local Button, Container, Check
    for Bag = 1, MaxBags do
        Button    = CreateFrame("Button", Prefix.."Bag"..Bag,       self.BagFrame, Prefix.."BagTemplate")
        Container = CreateFrame("Frame",  Prefix.."Container"..Bag, self.BagFrame, Prefix.."ContainerTemplate")
        if (Bag == 1) then
            -- first bag only has a container
            Container:SetPoint("LEFT", _G[Prefix.."Bag1"], "LEFT", -6, 0)
        else
            -- all other bags also have a button to mark joins with the previous bags
            Button:SetPoint("LEFT", Prefix.."Bag"..(Bag-1), "RIGHT", 8, 0)
            Check = CreateFrame("CheckButton", Prefix.."JoinCheck"..Bag, Button, "BaudBagOptionsBagJoinCheckButtonTemplate")
            Check:SetPoint("BOTTOM", Button, "TOP", 0, 4)
            Check:SetPoint("LEFT", Button, "LEFT", -17, 0)
            Check:SetID(Bag)
            Check.tooltipText = Localized.CheckTooltip
            Check.savedVar = Bag
            Check.storeCheckboxValue = storeBagJoinCheckboxValue

            if (Bag == MaxBags) then
                Check:SetChecked(false)
                Check:Disable()
                Check:Hide()
            end
        end
    end
end

local function ContainerBackgroundChanged(newThemeId)
    AddOnTable.Functions.DebugMessage("Options", "container theme was changed", newThemeId)

    AddOnTable.Config.Current[SelectedBags][SelectedContainer].Theme = newThemeId
    local container = AddOnTable.Sets[SelectedBags].Containers[SelectedContainer]
    container:Rebuild()
    container:Update()
end

local function BackgroundSelection_isSelected(themeId)
    return themeId == AddOnTable.Config.Current[SelectedBags][SelectedContainer].Theme
end

local function containerPositionReset(self)
    local container = AddOnTable.Sets[SelectedBags].Containers[SelectedContainer]
    self:ResetContainerPosition(SelectedBags, SelectedContainer, container)
end

--- Initializes the BagSet group frame:
--- * puts localized texts on all UI elements
--- * hooks events
--- * assigns fixed boundaries
--- * reates all the bag buttons that might be necessary for all of the bag sets
function BaudBagOptionsBagSetMixin:Initialize()
    -- localized text fields and buttons
    self.BagSettings.NameInput.Text:SetText(Localized.ContainerName)
    self.BagSettings.ResetPositionButton.Text:SetText(Localized.OptionsResetContainerPosition)
    self.BagSettings.ResetPositionButton.tooltipText = Localized.OptionsResetContainerPositionTooltip
    self.BagSettings.ResetPositionButton.ResetPosition = containerPositionReset
    self.BagSettings.BackgroundSelection:SetDefaultText(Localized.Background)
    
    -- localized checkbox labels
    self.EnabledCheck:UpdateText(Localized.Enabled, Localized.EnabledTooltip)
    self.CloseAllCheck:UpdateText(Localized.CloseAll, Localized.CloseAllTooltip)
    self.EnabledCheck.storeCheckboxValue = storeBagSetCheckboxValue
    self.CloseAllCheck.storeCheckboxValue = storeBagSetCheckboxValue


    for Key, Value in ipairs(AddOnTable.Config.Options.Container.CheckButtons) do
        local checkButton = self.BagSettings["CheckButton"..Key]
        checkButton:UpdateText(Value.Text, Value.TooltipText)
        checkButton.savedVar = Value.SavedVar
        checkButton.storeCheckboxValue = storeContainerCheckboxValue
    end

    -- set slider bounds
    for Key, Value in ipairs(AddOnTable.Config.Options.Container.SliderBars) do
        local slider = self.BagSettings["Slider"..Key]
        slider.Low:SetText(Value.Low)
        slider.High:SetText(Value.High)
        slider.tooltipText = Value.TooltipText
        slider.valueStep   = Value.Step
        slider.description = Value.Text
        slider.savedVar    = Value.SavedVar
        slider.storeSliderValue = storeContainerSliderValue
    end

    CreateBagSetBagButtons(self)

    local backgroundList = {}
    for _, theme in pairs(AddOnTable.Themes) do
        backgroundList[theme.Id] = theme.Name
    end

    self.BagSettings.BackgroundSelection:Setup(backgroundList, BackgroundSelection_isSelected, ContainerBackgroundChanged)
end

local function UpdateBagButtons(self)
    -- prepare vars
    local Button, Check, Container, Texture
    local ContNum = 1
    local Bags = SetSize[SelectedBags]
    local BagSet = AddOnTable.Sets[SelectedBags]

    -- load bag specific options (position and show each button that belongs to the current set,
    --		check joined box and create container frames)
    BagSet:ForEachBag(
        function(Bag, Index)
            ---@type Button
            Button	= _G[Prefix.."Bag"..Index]
            Check	= _G[Prefix.."JoinCheck"..Index]

            AddOnTable.Functions.DebugMessage("Options", "[UpdateBagButtons] updating bag '"..Bag.."' with index '"..Index.."'")
            
            if (Index == 1) then
                AddOnTable.Functions.DebugMessage("Options", "[UpdateBagButtons] first bag of the set, position it at a reasonable place")
                -- only the first bag needs its position set, since the others are anchored to it
                Button:SetPoint("LEFT", self.BagFrame, "CENTER", ((Bags / 2) * -44), 0)
                Button:SetPoint("BOTTOM", self.BagFrame, "BOTTOM", 0, 10)
            elseif (not BagSet.Type.CanContainerBeJoined(Bag)) then
                AddOnTable.Functions.DebugMessage("Options", "[UpdateBagButtons] bag cannot be joined with others, disabling the check button")
                -- some containers, like the reagent bank and the reagent bag might not be joined with anything else
                _G[Prefix.."Container"..ContNum]:SetPoint("RIGHT", Prefix.."Bag"..(Index - 1), "RIGHT", 6,0)
                ContNum = ContNum + 1
                _G[Prefix.."Container"..ContNum]:SetPoint("LEFT", Prefix.."Bag"..Index, "LEFT", -6,0)
                Check:SetChecked(false)
                Check:Disable()
            else
                AddOnTable.Functions.DebugMessage("Options", "[UpdateBagButtons] first bag of the set, position it at a reasonable place")
                -- all other bag slots that are actually filled with bags may have a changeable joined state
                if (BagSet.SubContainers[Bag].Size == 0) then
                    AddOnTable.Functions.DebugMessage("Options", "[UpdateBagButtons] empty bag (probably no bag in slot or not bought bank slot)")
                    Check:SetChecked(true)
                    Check:Disable()
                else
                    AddOnTable.Functions.DebugMessage("Options", "[UpdateBagButtons] regular bag")
                    Check:SetChecked(AddOnTable.Config.Current[SelectedBags].Joined[Index]~=false)
                    Check:Enable()
                end

                if not Check:GetChecked() then
                    AddOnTable.Functions.DebugMessage("Options", "[UpdateBagButtons] current bag not joined with previous one, starting a new container representation")
                    -- if not joined the last container needs to be aligned to the last bag and the current container needs to start here
                    _G[Prefix.."Container"..ContNum]:SetPoint("RIGHT", Prefix.."Bag"..(Index - 1), "RIGHT", 6,0)
                    ContNum = ContNum + 1
                    _G[Prefix.."Container"..ContNum]:SetPoint("LEFT", Prefix.."Bag"..Index, "LEFT", -6,0)
                end
            end
			
            -- assign bag texture, id and get item to be shown
            Texture = BagSet:GetSubContainerTexture(Bag)
            AddOnTable.Functions.DebugMessage("Options", "[UpdateBagButtons] updating button with texture", Texture)
            Button.Icon:SetTexture(Texture or select(2, AddOnTable.BlizzAPI.GetInventorySlotInfo("BAG0SLOT")))
            Button:SetID(ContNum)
            Button.SubContainerId = Bag
            Button:Show()
        end
    )
    AddOnTable.Functions.DebugMessage("Options", "[UpdateBagButtons] all bag buttons updated, identified "..ContNum.." containers")
    _G[Prefix.."Container"..ContNum]:SetPoint("RIGHT", Prefix.."Bag"..Bags,"RIGHT",6,0)

    -- make sure all bags after the last visible bag to be shown is hidden (e.g. the inventory has less bags then the bank)
    for Index = Bags + 1, MaxBags do
        AddOnTable.Functions.DebugMessage("Options", "[UpdateBagButtons] removing additional bag button "..Index)
        _G[Prefix.."Bag"..Index]:Hide()
    end

    -- it must be made sure an existing container is selected
    if (SelectedContainer > ContNum) then
        AddOnTable.Functions.DebugMessage("Options", "[UpdateBagButtons] last selected container was higher than the number of currently existing ones... switching to container 1")
        SelectedContainer = 1
    end

    -- mark currently selected bags and container or reset the markings
    -- (checked-state for buttons and border for container)
    local R, G, B
    for Bag = 1, MaxBags do
        Container	= _G[Prefix.."Container"..Bag]
        Button		= _G[Prefix.."Bag"..Bag]
        if (Button:GetID()==SelectedContainer) then
            Button.SlotHighlightTexture:Show()
        else
            Button.SlotHighlightTexture:Hide()
        end
        if (Bag <= ContNum) then
            if (Bag==SelectedContainer) then
                Container:SetBackdropColor(1, 1, 0)
                Container:SetBackdropBorderColor(1, 1, 0)
            else
                Container:SetBackdropColor(1, 1, 1)
                Container:SetBackdropBorderColor(1, 1, 1)
            end
            Container:Show()
        else
            Container:Hide()
        end
    end
end

function BaudBagOptionsBagSetMixin:UpdateContent()
    -- update global checkboxes
    self.EnabledCheck:SetChecked(AddOnTable.Config.Current[SelectedBags].Enabled~=false)
    self.CloseAllCheck:SetChecked(AddOnTable.Config.Current[SelectedBags].CloseAll~=false)

    local linkedSetType = AddOnTable.Sets[SelectedBags].Type.LinkedSet()
    if (linkedSetType) then
        self.LinkedSet.Image:Show()
        self.LinkedSet.tooltipText = format( Localized.EnabledLinkedSet, linkedSetType.Name)
    else
        self.LinkedSet.Image:Hide()
        self.LinkedSet.tooltipText = ""
    end

    UpdateBagButtons(self)

    -- load container name into the textbox
    local nameInput = self.BagSettings.NameInput
    nameInput:SetText(AddOnTable.Config.Current[SelectedBags][SelectedContainer].Name or "test")
    nameInput:SetCursorPosition(0)

    -- load slider values
    for Key, Value in ipairs(AddOnTable.Config.Options.Container.SliderBars) do
        local Slider = self.BagSettings["Slider"..Key]
        Slider:SetValue(AddOnTable.Config.Current[SelectedBags][SelectedContainer][Value.SavedVar])
    end

    -- load checkbox values
    for Key, Value in ipairs(AddOnTable.Config.Options.Container.CheckButtons) do
        local Button = self.BagSettings["CheckButton"..Key]
        Button:SetChecked(AddOnTable.Config.Current[SelectedBags][SelectedContainer][Value.SavedVar])
    end

    -- load checkbox enabled
    for Key, Value in ipairs(AddOnTable.Config.Options.Container.CheckButtons) do
        local Button = self.BagSettings["CheckButton"..Key]
        if (Value.DependsOn ~= nil and not AddOnTable.Config.Current[SelectedBags][SelectedContainer][Value.DependsOn]) then
            Button:Disable()
        else
            Button:Enable()
        end
    end

    local selectedBackground = AddOnTable.Config.Current[SelectedBags][SelectedContainer].Background
    self.BagSettings.BackgroundSelection:UpdateSelection(selectedBackground)
end

function BaudBagOptionsBagSetMixin:ChangeBagSet(bagSetId)
    SelectedBags = bagSetId
    BaudBagOptions:Update()
end

-- [[ ################## LinkedSet ################## ]] --

BaudBagLinkedSetMixin = {}

function BaudBagLinkedSetMixin:LinkedSet_OnEnter()
    if ( self.tooltipText ) then
        GetAppropriateTooltip():SetOwner(self, self.tooltipOwnerPoint or "ANCHOR_RIGHT")
        GetAppropriateTooltip():SetText(self.tooltipText, nil, nil, nil, nil, true)
    end
end

-- [[ ################## Dynamic Bags/Container Clicks ################## ]] --
function BaudBagOptionsBag_OnClick(self, event, ...)
    SelectedContainer = self:GetID()
    BaudBagOptions:Update()
end


-- [[ ################## Name TextBox functions ################## ]]
function BaudBagOptionsNameEditBox_OnTextChanged(self, wasUserInput)
    -- TODO: fix reference to Updating in Options.lua
    if Updating or not wasUserInput then
        return
    end

    AddOnTable.Config.Current[SelectedBags][SelectedContainer].Name =self:GetText()
    AddOnTable.Sets[SelectedBags].Containers[SelectedContainer]:UpdateName() -- TODO: move to BaudBagBBConfig save?
end

-- [[ ################## GroupContainer ################## ]] --


---@class OptionsGroupContainer
---@field Header FontString
---@field BagSet OptionsBagSet the options for a specific container in the selected bag set
BaudBagOptionsGroupContainerMixin = {}

---Creates a tab button for a bag set by it's BagSetType, structure can be seen as comment in the GroupContainer in XML
---@param parent Frame the frame to use as a parent for the new button
---@param bagSetType BagSetTypeClass the bag set type as used in BagSetType global as value
---@param lastTabButton Button the previous tab button used as an anchor for the new one
---@return Button|MinimalTabTemplate
local function CreateBagSetTabButton(parent, bagSetType, lastTabButton)
    local tabButtonName = "Tab"..bagSetType.TypeName
    local tabButton = CreateFrame("Button", nil, parent, "MinimalTabTemplate")
    parent[tabButtonName] = tabButton
    tabButton:SetHeight(37)
    tabButton.tabText = bagSetType.Name
    tabButton.tabId = bagSetType.Id
    if (lastTabButton) then
        tabButton:SetPoint("TOPRIGHT", lastTabButton, "TOPLEFT", 0, 0)
    else
        tabButton:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -30, 10)
    end
    tabButton:OnLoad()
    return tabButton
end

function BaudBagOptionsGroupContainerMixin:Initialize()
    self.Header:SetText(Localized.OptionsGroupContainer)
    self.tabButtons = {}
    self.tabFrames = {}
    self.tabsGroup = CreateRadioButtonGroup()

    AddOnTable.Functions.DebugMessage("Options", "BaudBagOptionsBagSetMixin:EssentialsLoaded()")
    local lastTabButton
    for _, type in ipairs(BagSetTypeArray) do
        -- create tabs for bagset selection
        local tabButton = CreateBagSetTabButton(self, type, lastTabButton)
        table.insert(self.tabButtons, tabButton)
        lastTabButton = tabButton

        -- ensure that we know how many container buttons are needed for this BagSetType
        SetSize[type.Id] = type.NumberOfContainers
    end

    self.tabsGroup:AddButtons(self.tabButtons)
    self.tabsGroup:SelectAtIndex(1)
    self.tabsGroup:RegisterCallback(ButtonGroupBaseMixin.Event.Selected, self.OnTabSelected, self)
end

function BaudBagOptionsGroupContainerMixin:OnTabSelected(tab, tabIndex)
    self.BagSet:ChangeBagSet(tab.tabId)
	PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
end