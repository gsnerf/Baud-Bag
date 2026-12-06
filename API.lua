---@class AddonNamespace
local AddOnTable = select(2, ...)
local _

local interfaceVersion = select(4, GetBuildInfo())

---@class BlizzAPI
AddOnTable.BlizzAPI = {
    CloseBankFrame = CloseBankFrame,
    GetInventorySlotInfo = GetInventorySlotInfo,
    GetItemIcon = GetItemIcon,
    GetItemInfo = GetItemInfo,
    GetItemFamily = GetItemFamily,
    GetDetailedItemLevelInfo = GetDetailedItemLevelInfo,
    ---returns the number of watched tokens or the maximum number of watched tokens in old API
    ---@return integer
    --GetNumWatchedTokens = function() return BackpackTokenFrame:GetNumWatchedTokens() end,
    -- this is necessary until TokenFrame was rewritten to be able to handle an arbitrary number of tokens
    GetNumWatchedTokens = function() return 5 end,
    GetIgnoreCleanupFlag = function() return Enum.BagSlotFlags.DisableAutoSort end,
    GetJunkFlag = function() return Enum.BagSlotFlags.PriorityJunk end,
    -- not yet available in WotLK
    CanContainerUseFilterMenu = ContainerFrame_CanContainerUseFilterMenu and ContainerFrame_CanContainerUseFilterMenu or function() return false end,
    -- introduced somewhere around BfA but removed in DF
    IsContainerItemAnUpgrade = IsContainerItemAnUpgrade and IsContainerItemAnUpgrade or function() return false end,
    IsInventoryItemLocked = IsInventoryItemLocked,
    IsInventoryItemProfessionBag = IsInventoryItemProfessionBag,
    GetInventoryItemTexture = GetInventoryItemTexture,
    GetInventoryItemQuality = GetInventoryItemQuality,
    GetInventoryItemLink = GetInventoryItemLink,
    GetInventoryItemCount = GetInventoryItemCount,
    CursorUpdate = CursorUpdate,
    CursorHasItem = CursorHasItem,
    ResetCursor = ResetCursor,
    PickupBagFromSlot = PickupBagFromSlot,
    PutItemInBag = PutItemInBag,
    -- introduced with warlords of draenor
    IsReagentBankUnlocked = IsReagentBankUnlocked and IsReagentBankUnlocked or function() return false end,
    GetReagentBankCost = GetReagentBankCost and GetReagentBankCost or function() return 0 end,
    -- introduced with wotlk
    GetKeyRingSize = GetKeyRingSize and GetKeyRingSize or function() return 0 end,
    IsAddOnLoaded = IsAddOnLoaded,
    GetAddOnMetadata = GetAddOnMetadata,
    GetNumBankSlots = GetNumBankSlots,
    GetBankSlotCost = GetBankSlotCost,
    GetMoney = GetMoney,
    BankButtonIDToInvSlotID = BankButtonIDToInvSlotID,
}

local API = AddOnTable.BlizzAPI

-- this is the API as introduced with Dragonflight (and mostly backported to wotlk classic)
if C_Container ~= nil then
    API.ContainerIDToInventoryID = C_Container.ContainerIDToInventoryID
    API.GetContainerNumSlots = C_Container.GetContainerNumSlots
    API.GetContainerNumFreeSlots = C_Container.GetContainerNumFreeSlots
    API.GetContainerFreeSlots = C_Container.GetContainerFreeSlots
    ---wrapper for the regular GetContainerItemInfo so we can support the addon in multiple interface levels
    ---@param containerId number ID of the container the item is located in
    ---@param slotIndex number ID of the slot in the container the item is located in
    ---@return ContainerItemInfo
    API.GetContainerItemInfo = C_Container.GetContainerItemInfo
    API.GetContainerItemQuestInfo = C_Container.GetContainerItemQuestInfo
    API.GetBackpackAutosortDisabled = C_Container.GetBackpackAutosortDisabled
    API.GetBankAutosortDisabled = C_Container.GetBankAutosortDisabled
    API.GetContainerItemID = C_Container.GetContainerItemID
    API.GetContainerItemLink = C_Container.GetContainerItemLink
    API.IsBattlePayItem = C_Container.IsBattlePayItem
    API.PickupContainerItem = C_Container.PickupContainerItem
    API.SetBackpackAutosortDisabled = C_Container.SetBackpackAutosortDisabled
    API.SetBankAutosortDisabled = C_Container.SetBankAutosortDisabled
    API.SortBags = C_Container.SortBags
    API.SortBankBags = C_Container.SortBankBags
    API.SortReagentBankBags = C_Container.SortReagentBankBags
    API.SortAccountBankBags = C_Container.SortAccountBankBags
    API.SplitContainerItem = C_Container.SplitContainerItem
    API.UseContainerItem = C_Container.UseContainerItem
    API.GetBagSlotFlag = C_Container.GetBagSlotFlag
    API.SetBagSlotFlag = C_Container.SetBagSlotFlag
    -- it is NOT a typo, that the BankBagSlot references the same method as the BagSlots!
    API.GetBankBagSlotFlag = C_Container.GetBagSlotFlag
    API.SetBankBagSlotFlag = C_Container.SetBagSlotFlag
else
    -- this is the API as currently seen in vanilla
    API.ContainerIDToInventoryID = ContainerIDToInventoryID
    API.GetContainerNumSlots = GetContainerNumSlots
    API.GetContainerNumFreeSlots = GetContainerNumFreeSlots
    API.GetContainerFreeSlots = GetContainerFreeSlots
    ---wrapper for the regular GetContainerItemInfo so we can support the addon in multiple interface levels
    ---@param containerId number ID of the container the item is located in
    ---@param slotIndex number ID of the slot in the container the item is located in
    ---@return ContainerItemInfo
    API.GetContainerItemInfo = function(containerId, slotIndex)
        local texture, count, locked, quality, isReadable, lootable, link, isFiltered, hasNoValue, itemID, isBound = GetContainerItemInfo(containerId, slotIndex)
        return {
            iconFileID = texture,
            stackCount = count,
            isLocked = locked,
            quality = quality,
            isReadable = isReadable,
            hasLoot = lootable,
            hyperlink = link,
            isFiltered = isFiltered,
            hasNoValue = hasNoValue,
            itemID = itemID,
            isBound = isBound,
        }
    end
    --- returns information about quest related information from an item
    ---@param containerID number ID of the container 
    ---@param slotIndex number index of the slot in the container
    ---@return {isQuestItem: boolean, questID: number?, isActive: boolean }
    API.GetContainerItemQuestInfo = function(containerID, slotIndex)
        local isQuestItem, questID, isActive = GetContainerItemQuestInfo(containerID, slotIndex)
        return {
            isQuestItem = isQuestItem,
            questID = questID,
            isActive = isActive
        }
    end
    API.GetBackpackAutosortDisabled = GetBackpackAutosortDisabled
    API.GetBankAutosortDisabled = GetBankAutosortDisabled
    API.GetContainerItemID = GetContainerItemID
    API.GetContainerItemLink = GetContainerItemLink
    API.IsBattlePayItem = IsBattlePayItem
    API.PickupContainerItem = PickupContainerItem
    API.SetBackpackAutosortDisabled = SetBackpackAutosortDisabled
    API.SetBankAutosortDisabled = SetBankAutosortDisabled
    API.SortBags = SortBags
    API.SortBankBags = SortBankBags
    API.SortReagentBankBags = SortReagentBankBags
    API.SortAccountBankBags = function() end
    API.SplitContainerItem = SplitContainerItem
    API.UseContainerItem = UseContainerItem
    ---returns the number of watched tokens or the maximum number of watched tokens in old API
    ---@return integer
    API.GetNumWatchedTokens = function() return MAX_WATCHED_TOKENS end
    API.GetIgnoreCleanupFlag = function() return LE_BAG_FILTER_FLAG_IGNORE_CLEANUP end
    API.GetJunkFlag = function() return LE_BAG_FILTER_FLAG_JUNK end
    API.GetBagSlotFlag = GetBagSlotFlag
    API.SetBagSlotFlag = SetBagSlotFlag
    API.GetBankBagSlotFlag = GetBankBagSlotFlag
    API.SetBankBagSlotFlag = SetBankBagSlotFlag
end

if C_Item ~= nil then
    API.GetItemIcon = C_Item.GetItemIconByID;
	API.GetItemInfo = C_Item.GetItemInfo;
    API.GetItemFamily = C_Item.GetItemFamily;
	API.GetDetailedItemLevelInfo = C_Item.GetDetailedItemLevelInfo;
    API.GetStackCount = C_Item.GetStackCount;
end

-- introduced with tww
if C_Bank ~= nil then
    API.CloseBankFrame = C_Bank.CloseBankFrame
    -- not used right now, need to cull based on necessity
    API.AutoDepositItemsIntoBank = C_Bank.AutoDepositItemsIntoBank
    API.CanDepositMoney = C_Bank.CanDepositMoney
    API.CanPurchaseBankTab = C_Bank.CanPurchaseBankTab
    API.CanUseBank = C_Bank.CanUseBank
    API.CanViewBank = C_Bank.CanViewBank
    API.CanWithdrawMoney = C_Bank.CanWithdrawMoney
    API.DepositMoney = C_Bank.DepositMoney
    API.FetchDepositedMoney = C_Bank.FetchDepositedMoney
    API.FetchNextPurchasableBankTabData = C_Bank.FetchNextPurchasableBankTabData
    API.FetchNumPurchasedBankTabs = C_Bank.FetchNumPurchasedBankTabs
    API.FetchPurchasedBankTabData = C_Bank.FetchPurchasedBankTabData
    ---@return BankTabData[]
    API.FetchPurchasedBankTabIDs = C_Bank.FetchPurchasedBankTabIDs
    ---@return number
    if C_Bank.FetchMaxNumBankTabs then
        API.FetchMaxNumBankTabs = C_Bank.FetchMaxNumBankTabs
    else
        API.FetchMaxNumBankTabs = function(bankType)
            if bankType == Enum.BankType.Character then
                return 6
            end
            if bankType == Enum.BankType.Guild then
                return 8
            end
            if bankType == Enum.BankType.Account then
                return 5
            end
        end
    end
    API.HasMaxBankTabs = C_Bank.HasMaxBankTabs
    API.IsItemAllowedInBankType = C_Bank.IsItemAllowedInBankType
    API.PurchaseBankTab = C_Bank.PurchaseBankTab
    API.UpdateBankTabSettings = C_Bank.UpdateBankTabSettings
    API.WithdrawMoney = C_Bank.WithdrawMoney
    if C_Bank.FetchViewableBankTypes then
        API.FetchViewableBankTypes = C_Bank.FetchViewableBankTypes
    else
        API.FetchViewableBankTypes = function() return { Enum.BankType.Character } end
    end

    if C_Bank.AutoDepositItemsIntoBank then
        API.AutoDepositItemsIntoBank = C_Bank.AutoDepositItemsIntoBank
    else
        API.AutoDepositItemsIntoBank = function() end
    end

    if C_Bank.DoesBankTypeSupportAutoDeposit then
        API.DoesBankTypeSupportAutoDeposit = C_Bank.DoesBankTypeSupportAutoDeposit
    else
        API.DoesBankTypeSupportAutoDeposit = function() return false end
    end
else
    API.CanUseBank = function(bankType)
        if (bankType == AddOnTable.BlizzEnum.BankType.Account) then
            -- it is known that this doesn't exist until C_Bank was introduced
            return false
        else
            -- there is no way to identify this for other types, so we just rely on the events themselves for that
            return true
        end
    end
end

-- introduced with tww
if C_AddOns ~= nil then
    API.IsAddOnLoaded = C_AddOns.IsAddOnLoaded
    API.GetAddOnMetadata = C_AddOns.GetAddOnMetadata
end

local localEnumerateBagGearFilters = function()
    return ipairs({
        2, --Enum.BagSlotFlags.PriorityEquipment (1),
        3, --Enum.BagSlotFlags.PriorityConsumables (4),
        4, --Enum.BagSlotFlags.PriorityTradeGoods (8),
        5, --Enum.BagSlotFlags.PriorityJunk (16),
        --seemingly does not exist before DF: Enum.BagSlotFlags.PriorityQuestItems (32)
    })
end
API.EnumerateBagGearFilters = ContainerFrameUtil_EnumerateBagGearFilters and ContainerFrameUtil_EnumerateBagGearFilters or localEnumerateBagGearFilters

-- this 
API.SupportsContainerSorting = function()
    return GetExpansionLevel() >= 6 or WOW_PROJECT_ID == WOW_PROJECT_CAMELOT
end

API.IsNewItem = C_NewItems and C_NewItems.IsNewItem or function() return false end

if (API.IsBattlePayItem == nil) then
    API.IsBattlePayItem = function() return false end
end
local numBagSlots = Constants.InventoryConstants.NumBagSlots
local numReagentBagSlots = Constants.InventoryConstants.NumReagentBagSlots or 0
local numEquippableBagSlots = numBagSlots + numReagentBagSlots
---@emum BlizzConstants
AddOnTable.BlizzConstants = {
    REAGENTBANK_CONTAINER = -3, -- REAGENTBANK_CONTAINER (from WoD onwards)
    KEYRING_CONTAINER = Enum.BagIndex and Enum.BagIndex.Keyring or -2, -- KEYRING_CONTAINER (only exists in classic BC and WotLK as well as forever, but different value in forever)
    BANK_CONTAINER = -1, -- BANK_CONTAINER (keyring and bank id swapped in forever)
    BACKPACK_CONTAINER = 0, -- BACKPACK_CONTAINER
    BACKPACK_CONTAINER_NUM = numBagSlots, -- NUM_BAG_SLOTS
    BACKPACK_REAGENT_BAG_NUM = numReagentBagSlots, -- NUM_REAGENTBAG_SLOTS,
    BACKPACK_TOTAL_BAGS_NUM = numEquippableBagSlots, -- == NUM_BAG_SLOTS + NUM_REAGENTBAG_SLOTS
    BACKPACK_FIRST_CONTAINER = 0, -- == BACKPACK_CONTAINER
    BACKPACK_LAST_BAG_CONTAINER = Constants.InventoryConstants.NumBagSlots, -- == NUM_BAG_SLOTS
    BACKPACK_FIRST_REAGENT_CONTAINER = Constants.InventoryConstants.NumBagSlots + (Constants.InventoryConstants.NumReagentBagSlots and 1 or 0),
    BACKPACK_LAST_CONTAINER = numEquippableBagSlots, -- == BACKPACK_CONTAINER + NUM_TOTAL_EQUIPPED_BAG_SLOTS ( == NUM_BAG_SLOTS + NUM_REAGENTBAG_SLOTS)
    BACKPACK_BASE_SIZE = 16, -- == local copy from ContainerFrame local variable
    BANK_CONTAINER_NUM = 7, -- == NUM_BANKBAGSLOTS
    BANK_FIRST_CONTAINER = numEquippableBagSlots + 1, -- == NUM_TOTAL_EQUIPPED_BAG_SLOTS + 1
    BANK_LAST_CONTAINER = numEquippableBagSlots + 7, -- == NUM_TOTAL_EQUIPPED_BAG_SLOTS + NUM_BANKBAGSLOTS
    BANK_PANEL_TITLE = "",
    BANK_TAB_PURCHASE_PROMPT = "",
    BANK_SLOTS_NUM = NUM_BANKGENERIC_SLOTS,
    BAG_FILTER_ASSIGNED_TO = BAG_FILTER_ASSIGNED_TO, -- localized "Assigned To:"
    BAG_FILTER_LABELS = BAG_FILTER_LABELS, -- list of localized filter names, like "Consumables", "Trade Goods", etc.
    BAG_ITEM_QUALITY_COLORS = BAG_ITEM_QUALITY_COLORS, -- list of quality colors, index is quality id
    BAG_FILTER_IGNORE = BAG_FILTER_IGNORE, -- localized string for "ignore bag" filter
    BAG_CLEANUP_BAGS = BAG_CLEANUP_BAGS, -- localized string for "cleanup bag"
    BAG_CLEANUP_REAGENT_BANK = BAG_CLEANUP_REAGENT_BANK, -- localized string for "cleanup reagent bank"
    BAG_CLEANUP_BANK = BAG_CLEANUP_BANK, -- localized string for "cleanup bank"
    BAG_CLEANUP_ACCOUNT_BANK = BAG_CLEANUP_ACCOUNT_BANK, -- localized string for "cleanup warband bank"
    BAG_FILTER_ASSIGN_TO = BAG_FILTER_ASSIGN_TO, -- localized string for filter assignment
    BACKPACK_AUTHENTICATOR_INCREASE_SIZE = BACKPACK_AUTHENTICATOR_INCREASE_SIZE, -- localized string for backpack extension through securing account
    ACCOUNT_BANK_CONTAINER_NUM = 0, -- only available from warwithin (11)
    ACCOUNT_BANK_CONTAINER = nil, -- Enum.BagIndex.Accountbanktab (from TWW onwards)
    ACCOUNT_BANK_FIRST_SUB_CONTAINER = nil, -- Enum.BagIndex.AccountBankTab_1 (from TWW onwards)
    ACCOUNT_BANK_LAST_SUB_CONTAINER = nil, -- Enum.BagIndex.AccountBankTab_1 (from TWW onwards)
    ACCOUNT_BANK_PANEL_TITLE = "",
    ACCOUNT_BANK_TAB_PURCHASE_PROMPT = "",
    REAGENTBANK_DEPOSIT = REAGENTBANK_DEPOSIT and REAGENTBANK_DEPOSIT or "",
    ACCOUNT_BANK_DEPOSIT_BUTTON_LABEL = ACCOUNT_BANK_DEPOSIT_BUTTON_LABEL and ACCOUNT_BANK_DEPOSIT_BUTTON_LABEL or "",
    CHARACTER_BANK_DEPOSIT_BUTTON_LABEL = CHARACTER_BANK_DEPOSIT_BUTTON_LABEL and CHARACTER_BANK_DEPOSIT_BUTTON_LABEL or "",
}

if (GetExpansionLevel() >= 9) then
    --AddOnTable.BlizzConstants.BACKPACK_REAGENT_BAG_NUM = 1 -- NUM_REAGENTBAG_SLOTS,
    --AddOnTable.BlizzConstants.BACKPACK_TOTAL_BAGS_NUM = 5 -- == NUM_BAG_SLOTS + NUM_REAGENTBAG_SLOTS
    --AddOnTable.BlizzConstants.BACKPACK_FIRST_REAGENT_CONTAINER = 5 -- == NUM_BAG_SLOTS + 1
    --AddOnTable.BlizzConstants.BACKPACK_LAST_CONTAINER = 5 -- == BACKPACK_CONTAINER + NUM_TOTAL_EQUIPPED_BAG_SLOTS ( == NUM_BAG_SLOTS + NUM_REAGENTBAG_SLOTS)
    AddOnTable.BlizzConstants.BANK_FIRST_CONTAINER = 6 -- == NUM_TOTAL_EQUIPPED_BAG_SLOTS + 1
    AddOnTable.BlizzConstants.BANK_LAST_CONTAINER = 12 -- == NUM_TOTAL_EQUIPPED_BAG_SLOTS + 1 + NUM_BANKBAGSLOTS
end

if (interfaceVersion >= 110000) then -- from "The War Within" onwards
    AddOnTable.BlizzConstants.ACCOUNT_BANK_CONTAINER_NUM = 5 -- according to Enum.BagIndex AccountBankTab_1 to AccountBankTab_5 (Accountbanktab isn't actually a usable bank tab)
    AddOnTable.BlizzConstants.ACCOUNT_BANK_CONTAINER = Enum.BagIndex.Accountbanktab -- -5
    AddOnTable.BlizzConstants.ACCOUNT_BANK_FIRST_SUB_CONTAINER = Enum.BagIndex.AccountBankTab_1 -- 13
    AddOnTable.BlizzConstants.ACCOUNT_BANK_LAST_SUB_CONTAINER = Enum.BagIndex.AccountBankTab_5 -- 17
    AddOnTable.BlizzConstants.ACCOUNT_BANK_PANEL_TITLE = ACCOUNT_BANK_PANEL_TITLE
    AddOnTable.BlizzConstants.ACCOUNT_BANK_TAB_PURCHASE_PROMPT = ACCOUNT_BANK_TAB_PURCHASE_PROMPT
end

if (interfaceVersion >= 110200) then -- the big bank rework in "The War Within"
    AddOnTable.BlizzConstants.REAGENTBANK_CONTAINER = -99999 -- has been removed
    AddOnTable.BlizzConstants.KEYRING_CONTAINER = Enum.BagIndex.Keyring
    AddOnTable.BlizzConstants.BANK_CONTAINER = Enum.BagIndex.Characterbanktab
    AddOnTable.BlizzConstants.BANK_FIRST_CONTAINER = Enum.BagIndex.CharacterBankTab_1
    AddOnTable.BlizzConstants.BANK_LAST_CONTAINER = Enum.BagIndex.CharacterBankTab_6
    AddOnTable.BlizzConstants.BANK_CONTAINER_NUM = 6
    AddOnTable.BlizzConstants.BANK_PANEL_TITLE = BANK
end

if C_CurrencyInfo ~= nil and C_CurrencyInfo.GetBackpackCurrencyInfo ~= nil then
    AddOnTable.BlizzAPI.GetBackpackCurrencyInfo = C_CurrencyInfo.GetBackpackCurrencyInfo
else
    AddOnTable.BlizzAPI.GetBackpackCurrencyInfo = GetBackpackCurrencyInfo
end

---@class BlizzEnum
AddOnTable.BlizzEnum = {}

if (Enum.BankType) then
    AddOnTable.BlizzEnum.BankType = Enum.BankType
else
    AddOnTable.BlizzEnum.BankType = {
        Character = 0,
        Guild = 1,
        Account = 2
    }
end