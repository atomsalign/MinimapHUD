# MinimapHUD

A World of Warcraft 1.12.1 addon that turns your minimap into a large, see-through overlay in the middle of the screen. Press a key and you see herb and ore tracking dots, pfQuest pins and pfQuest-Router routes around your character, without looking at the corner of the screen.

## How it works

The addon moves your real minimap to the screen centre, makes it bigger and lowers its opacity. The game keeps drawing its own tracking dots on it, so you see live nodes. Clicks pass through the overlay, so it never blocks targeting or camera turning. Toggle it off and the minimap returns to its normal place.

## Installation

1. Download the repository and name the folder `MinimapHUD`.
2. Copy it to `Interface\AddOns\MinimapHUD`.
3. Restart the game.

## Commands

| Command | What it does |
|---|---|
| `/hud` | Toggle the overlay |
| `/hud size <px>` | Size across, default 600 |
| `/hud alpha <0-1>` | See-through amount, default 0.55 |
| `/hud zoom <0-5>` | 0 is far, 5 is close, default 2 |
| `/hud move <x> <y>` | Offset from the screen centre |
| `/hud shape` | Square or round, default square |
| `/hud tint <0-0.8>` | Darken the terrain, 0 is off |
| `/hud reset` | Back to default settings |
| `/hud help` | List all commands |

Set a key under Key Bindings, MinimapHUD, Toggle minimap HUD. All settings are saved.

## Good to know

- Opacity applies to the whole minimap, so terrain and dots fade together. Raise `alpha` if the dots get hard to see.
- `/hud tint` adds a dark layer over the map. If the tracking dots stay bright while the ground darkens, keep it. If the dots dim too, set it back to 0.
- While the overlay is on, your normal minimap corner is empty and minimap buttons are hidden. They return when you toggle it off.
- Works with pfQuest and pfQuest-Router. Both draw on the minimap, so they follow it onto the overlay.
