# EnchantCost

**Buy enchanting materials straight from the Auction House in WoW: Forever.**

On Forever, getting an enchant usually means buying the mats yourself and sending them to an enchanter. EnchantCost adds an **Enchants** tab to the Auction House so you can do that in a few clicks: pick the enchant, see what it costs, and buy exactly the materials it needs.

## Features

- **Enchants tab in the Auction House**, next to Buy, Sell and Auctions. It works alongside Auctionator.
- **170 enchants**, both vanilla and Forever-only. That includes the necklace and off-hand enchants, Lotus Claw, Superior Agility, Mighty Spell Power, Spellblasting and more.
- **Recipe data from the Forever client**, including the reagent changes Forever made to vanilla enchants.
- **Live material prices**: each material is priced against current listings, with the cost per item and the total cost of the enchant.
- **Exact-quantity buying**: each material has a **Buy xN** button for exactly the amount you're missing, and a confirmation shows the quantity and price before anything is bought.
- **Bag-aware**: mats already in your bags are subtracted from what you need to buy. You can still buy a material you already have enough of; the confirmation warns you first and its button reads **Buy anyway**.
- **Search and categories**: browse by slot (Weapon, 2H Weapon, Bracer, Boots, Chest, Cloak, Gloves, Shield, Off-Hand, Necklace) or switch to a full list. Search works in both views.
- **Native look**: uses Blizzard's own Auction House textures and templates.

## Usage

1. Open the Auction House and click the **Enchants** tab.
2. Find your enchant by category or with the search box.
3. Check the prices, then click **Buy xN** on each material and confirm.
4. Mail the mats to your enchanter.

The status line at the bottom shows what's happening, for example *Buying 12x Illusion Dust…* or *Bought 12x Illusion Dust*.

## Commands

- `/ec` shows addon info.
- `/ec debug` toggles debug output.

## Installation

Copy the `EnchantCost` folder into `World of Warcraft\_forever_\Interface\AddOns\` and restart the game or `/reload`.

## Adding enchants

Enchant data lives in `Data/Enchants.lua`, one line per enchant. New Forever recipes can be added by hand in the same format, or by appending their spell IDs to `Tools/ids.txt` and rerunning `Tools/gen_enchants.js`.

Download the client tables for a specific Forever build (`&build=<version>` on the wago.tools URLs, see the header of `Tools/gen_enchants.js`). Without the build, wago.tools can serve stale reagent counts. After regenerating, check a changed recipe against its in-game tooltip.

To find recipes that aren't in the addon yet, also download the `SkillLineAbility` and `TradeSkillCategory` tables (see the header of `Tools/gen_enchants.js`). The script then lists every Forever enchanting recipe missing from `ids.txt`, and `--add` appends them before generating:

```
node Tools/gen_enchants.js <dataDir> Data/Enchants.lua --add
```
