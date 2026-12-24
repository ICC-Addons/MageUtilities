# Mage Utilities

**Small helpers for mages, starting with an Arcane Blast stack tracker.**

Arcane Blast stacks a debuff on you up to 4 times. Mage Utilities shows those stacks as a row of four pips near the middle of your screen, with a bar for the time left before they drop off. The pips turn gold at 4 stacks, and a sound can play when you reach them. More mage tools may be added later.

Version 0.1.0 · By **TheRhadamanthos** · Made for WoW Forever (interface 16001)

## Installing

1. Download the zip from the **Releases** page and unzip it.
2. Copy the **`MageUtilities`** folder into:
   ```
   World of Warcraft\_forever_\Interface\AddOns\
   ```
   It should end up as `...\Interface\AddOns\MageUtilities\MageUtilities.toc`.
3. Start the game (or type `/reload`), and check that **Mage Utilities** is ticked in the AddOns list.

## Using it

The tracker appears when you have Arcane Blast stacks and hides when they drop off. To move it, open the settings, untick **Lock position**, drag it, and tick it again. The settings also cover the size, the timer, the sound, and showing the empty pips all the time.

The minimap button (an Arcane Blast icon) opens the settings. Drag it to move it around the minimap, or right-click to hide it; `/icc` brings hidden buttons back.

## Commands

| Command | What it does |
|---|---|
| `/mageutils` (or `/mageutilities`) | Open the settings |
| `/mageutils unlock` · `/mageutils lock` | Let the tracker be dragged, or lock it in place |
| `/mageutils reset` | Move the tracker back to the middle of the screen |
| `/mageutils status` | Print your current Arcane Blast stacks |
