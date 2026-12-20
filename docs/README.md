# Baud Bag developer documentation

## Coding Guidelines

Currently there are a number of different styles mixed together in this addon.
To make the code better readable and more coherent we want to achieve a consistent style that fits in better with what the WoW API uses itself.
To achieve this try to follow these guides:

- local variables are lowerCamelCase: `totallyImportantValue`
- functions are upper CamelCase: `GetSomeValue()`
- members are upperCamelCase: `someObject.SomeMember`
- all members that are supposed to be accessible from the outside should have a getter: `someObject.GetSomeMember()`
- boolean variables should indicate that they hold booleans: `isOfType`, `hasSomeProperty` etc.
- the same goes for methods that return booleans
- if you create a new file ALWAYS place `local _` at the top! (prevents unwanted tainting of official UI code)
- no `;` for line endings!

## AddOnTable

The addon table is supposed to be the namespace holding all parts of BaudBag together. Each system is represented by it's own substructure. The overall structure looks like this, each system will get it's own subsection below.

```lua new table struture
AddOnTable = {
    Blizz = { -- wrapper for all of the blizzard interfaces
        API = { ... },
        Constants = { ... },
        Enum = { ... }
    },
    Cache = { ... }, -- contains all of the cached information for the current character
    Config = { -- wrapps all data that has to do with the settings screen and settings
        Current = { ... }, -- the currently loaded configuration
        Options = { ... }, -- collection of the configurable parts shown in the settings screen
        Category = { ... }, -- the category holding the settings screen, used to interact with blizzards options window
    },
    ContainerIdOptionsIndexMap = { ... }, -- really dump way to easily access the joined state for bags
    Events = { ... }, -- collection of events registered by BaudBag
    Functions = { ... }, -- collection of generally used functions that don't fit a specific part, like debugging bag identification accross sets etc.
    Localized = { ... }, -- translations
    Sets = { ... }, -- entry to the bag sets known and used
    State = { ... }, -- contains some information about the current open/closed states without the necessity for direct access to other parts of the system
    SubBags = { ... }, -- quick entry to specific bags
    TextureHelper = { ... }, -- helper methods to work with pre-existing textures (especially non atlas ones), predominately by Themes
    Themes = { ... }, -- all currently known themes, can be extended dynamically
}
```

### Blizz

This system is the home for all interfaces to world of warcraft. It is holding together:
* all global method and API section calls in `API` subtable
* all constants used in `Constants` subtable
* all enumerations used in `Enum` subtable

Note: Right now this is the target structure, and the subtables are instead represented by `AddOnTable.BlizzAPI`, `AddOnTable.Constants` and `AddOnTable.BlizzEnum`.

The idea behind this wrapper is to be able to achieve a stable inteface across all flavors or WoW, where some APIs are missing in some flavors and some might return different values for the same methods etc. With the wrapper it can be ensured, that all calls will be successfull without breaking anything.

### Cache

This system is a persistent structure that holds the content of all containers supporting caching. This is mostly imporant for bank and warband bank, as these can't be accessed at any time but the user might still want to see what's in there.
The cache stores it's values per container. The persistence is user specific through the saved variable `BaudBag_Cache`.

### Config

This system represents everything configurable about the addon. It consists of the currently active configuration in `Current`, a list of `Profiles` available for selection (being linked to `Current`), a set of `Options` for usage in the options window and a `Category` which is the connector between blizzards options window and the options frame of the addon.

Each profile and thus also the currently selected configuration consists of a number of global configuration options, as well as bag set specific configurations which in turn can have container specific configurations. The overall structure looks like like this:

    Configuration
	|-1 (Bagset)
	| |-Enabled
	| |-Joined
	| |-ShowBags
	| |-0  (Container with joined bags)
	| |... (Container with joined bags)
	| \-X  (Container with joined bags)
	|   |-BlankTop
	|   |-Columns
	|   |-Scale
	|   |-Coords
	|   |  |-0 (X)
	|   |  \-1 (Y)
	|   |-AutoOpen
	|   |-Name
	|   |-Locked
	|   \-Theme
	|
	|-2 (BagSet)
	| |-...
	| \-...
	|
	| [Global options from here on]
	|-RarityColor (true/false)
	|-RarityIntensity (0.5-2.5)
	|-SellJunk (true/false)
	|-ShowNewItems (true/false)
	\-UseMasque (true/false)

### Events

TODO

### Functions

TODO

### Localization

TODO

### Sets & SubBags

TODO

### Themes

TODO

## Containers and IDs

WoW knows several different kinds of containers and adresses them with different IDs. Some of them are globally available in all flavors, some only in newer ones. Containers that belong to the same 'kind' are grouped within 'BagSet's within the addon:

* backpack (with or without reagent bags in all flavors)
* keyring (only some flavors)
* bank (all flavors)
* reagent bank (only in specific expansion ranges)
* warband bank (only in recent expansions)

Within those sets additional containers can be aquired, like the backpack set which starts out only with the bagpack and can be extended with additional bags.

Depending on the flavor those can have different IDs. For a good overview over those IDs have a look here: https://warcraft.wiki.gg/wiki/BagID
Within BaudBag those IDs are wrapped within `AddOnTable.Blizz.Constants`.

## Events

Just a short overview over the events BaudBag is listening to. This is a take over from the old documentation and is most likely neither complete nor up to date.

### Global
- ADDON_LOADED
- PLAYER_LOGIN
- PLAYER_MONEY
- ITEM_LOCK_CHANGED
- ITEM_PUSH
- BAG_UPDATE_COOLDOWN
- QUEST_ACCEPTED
- QUEST_REMOVED
- BANKFRAME_OPENED
- PLAYERBANKBAGSLOTS_CHANGED
- MERCHANT_SHOW
- MAIL_SHOW
- AUCTION_HOUSE_SHOW
- MERCHANT_CLOSED
- MAIL_CLOSED
- AUCTION_HOUSE_CLOSED
- BAG_OPEN
- BAG_UPDATE
- BAG_CLOSED
- PLAYERBANKSLOTS_CHANGED
- PLAYERREAGENTBANKSLOTS_CHANGED
- REAGENTBANK_PURCHASED

### Bank related
- BANKFRAME_CLOSED


### On subbags
- BAG_UPDATE
- BAG_CLOSED
- ITEM_LOCK_CHANGED
- BAG_UPDATE_COOLDOWN
- UPDATE_INVENTORY_ALERTS

## Some notes on bag creation

- the frames for all existing (bought/equipped) bags (or what wow calls "container"s) are created on addon loading or uppon equipping/unlocking ("SubContainer")
- to be able to join multiple bags a wrapper container needs to be created ("Container")
- the first container for each bag set (Bank/Backpack/etc.) is created on startup, the rest uppon configuration
- as the connection Container <-> SubContainer is not fixed on startup SubContainers are initially created without a parent frame
- the parent needs to be set as soon as the appropriate containers are generated (either immediately after startup or after reconfiguring the system)