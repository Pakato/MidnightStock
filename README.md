# MidnightStock

## Overview

MidnightStock helps you restock consumables for raids and Mythic+ in WoW Retail. Set your targets per character, then open the bank to update your Auctionator shopping list with exactly what’s missing from your bags, personal bank, and Warband Bank.

## Installation

1. Download the **MidnightStock** ZIP from the [latest release](https://github.com/Pakato/MidnightStock/releases/latest).
2. Extract it into `World of Warcraft/_retail_/Interface/AddOns/`. The addon file should be at `AddOns/MidnightStock/MidnightStock.toc`.
3. Install **Auctionator** separately to enable shopping lists. Make sure both addons are enabled on the character selection screen. If MidnightStock doesn’t appear, restart WoW.

This guide covers MidnightStock 1.8.4 for WoW Retail 12.1.7 with Auctionator 361.

## Your first shopping list

1. Type `/mstock` to review the **Default** set. It comes with [ten raid consumables](#default-consumables). Adjust **Target** and **Reserve**, then click **Save**.
2. Open the bank and let the Warband tabs load. Use `/mstock status` to check your counts.
3. At the Auction House, open **Auctionator → Shopping** and select **MidnightStock**. If that name was already in use, look for **MidnightStock 2** or the next available number.
4. Buy what you need and collect it from your mailbox. MidnightStock counts purchases once they reach your bags.

MidnightStock manages one shopping list for the character you’re playing. Keep unrelated purchases on a separate list because the next update replaces manual edits. MidnightStock leaves purchases, mail collection, and item transfers to you.

## Sets and character assignments

Use **Sets** to create a shared list of items and quantities. For example, keep your usual flasks and potions in **Default** and create a second set for supplies you only use when tanking.

- **Edit a set.** Enter an item ID, paste an item link, or drag an item from your bags. **Remove** takes an item out of the set. **Save** applies changes to everyone using that set. **Undo** discards pending edits.
- **Activate a set.** Creating, duplicating, or editing a set leaves your active selection unchanged. Click **Activate** or **Deactivate** for your current character. The panel header and minimap tooltip show which sets are active.
- **Manage alts.** Open **Assignments** to select any combination of sets for each character. Characters appear after their first login with MidnightStock enabled. New characters start with **Default** checked. Clear all sets to empty the managed list when playing that character. Assignments save immediately.
- **Restore or delete.** When editing **Default**, click **Restore list** and then **Save** to restore the original ten items and quantities. You can deactivate Default at any time. For other sets, **Delete set** removes the set and its assignments across the account after confirmation.

## How quantities are calculated

**Target** is how many you want to carry. **Reserve** is how many extra you want in stock. If several active sets include the same item ID, MidnightStock takes the highest target and the highest reserve independently. For example, targets of 10 and 15 with reserves of 40 and 20 give a combined target of 15 and a reserve of 40.

```text
Buy = max(0, target + reserve − bags − personal bank − Warband Bank)
```

Suppose you want 10 flasks on hand and 40 in reserve. With 3 in your bags, 5 in your personal bank, and 20 in the Warband Bank, you need **22 more**. Moving flasks between those locations keeps the total unchanged. Once you have enough, the item drops off the shopping list.

Only the current character’s targets count. Extra items in your bags also count toward the reserve. Outside the bank, MidnightStock uses the last saved bank counts. Reopen the bank to refresh them after another character changes shared stock.

## Settings

Open `/mstock settings` to choose an accent color, adjust window scale from 70% to 130%, or toggle the minimap button. Click the scale value to reset it to 100%. These settings apply across your account.

**Automatic (WoW)** follows your game language, with English as the fallback. You can also select English, Brazilian Portuguese, or Spanish. Changing the interface language leaves item names, set names, and commands unchanged.

With EllesmereUI installed, you can manage the optional theme integration under **Blizzard Skins+ → Window Skins → Third-Party Addons → MidnightStock**.

## Commands

| Command | Action |
| --- | --- |
| `/mstock` | Open or close the main window. |
| `/mstock assignments` | Manage active sets for each character. |
| `/mstock settings` | Open display and language settings. |
| `/mstock minimap` | Show or hide the minimap button. |
| `/mstock status` | Show active sets, stock counts, and quantities to buy. |
| `/mstock set 241326 10 40` | Set a target of 10 and a reserve of 40 for Flask of the Shattered Sun. If the item appears in multiple active sets, use the editor. |
| `/mstock sync` | Recalculate and update the shopping list immediately, even with the Auction House open. |

Automatic updates wait until you close the Auction House to avoid interrupting a search or purchase. A manual sync can start a new Auctionator search.

Left-click the minimap button to toggle the window, right-click to recalculate, or drag to reposition it.

## Default consumables

| Consumable | Item ID | Target | Reserve |
|---|---:|---:|---:|
| Flask of the Shattered Sun | 241326 | 10 | 40 |
| Flask of the Blood Knights | 241324 | 10 | 40 |
| Flask of the Magisters | 241322 | 10 | 40 |
| Potion of Recklessness | 241288 | 40 | 200 |
| Light's Potential | 241308 | 20 | 100 |
| Liquid Luster | 271887 | 20 | 100 |
| Concentrated Silvermoon Health Potion | 271884 | 40 | 200 |
| Royal Roast | 242275 | 20 | 100 |
| Thalassian Phoenix Oil | 243734 | 10 | 50 |
| Void-Touched Augment Rune | 259085 | 20 | 100 |

Auctionator searches use Rank 2 for all items above except Royal Roast and Void-Touched Augment Rune, which have no quality filter. Stock counts use item IDs, so variants with different IDs count separately.
