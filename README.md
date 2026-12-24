# MinimapHUD

MinimapHUD puts the dots from your minimap in the middle of your screen, inside a ring with compass directions. You see herb and ore nodes, quests and your route around your character. Your eyes stay on the world. Built for the World of Warcraft 1.12.1 client, with a look based on FarmHud from WotLK.

![MinimapHUD in game](images/minimaphud-circle.png)

## 1.14.2 support is experimental

This addon now loads on the 1.14.2 client. The author has not tested it in game on that client yet. Expect bugs. Report them on GitHub or Discord, with the error text or a screenshot. Type `/console scriptErrors 1` to show errors.

## How it works

The addon moves your real minimap to the screen centre, makes it bigger and hides the map itself. The game keeps drawing its own tracking dots, so you see live nodes and nothing else. A green ring and the directions N to NW sit around your character. North is always up, like the minimap. Clicks pass through the overlay, so it never blocks targeting or camera turning. Toggle it off and the minimap returns to its normal place.

## Commands

| Command | What it does |
|---|---|
| `/hud` | Toggle the overlay |
| `/hud terrain` | Show or hide the map, hidden by default. The dots stay |
| `/hud hover <alt\|shift\|ctrl\|off>` | Hold this key to see the names of herb and ore dots, default Alt |
| `/hud ring` | Ring and directions on or off |
| `/hud size <px>` | Size across, default 720 |
| `/hud alpha <0-1>` | Opacity with the map shown, default 0.55 |
| `/hud nodealpha <0-1>` | Opacity with the map hidden, default 0.9 |
| `/hud zoom <0-5>` | 0 is far, 5 is close, default 2 |
| `/hud move <x> <y>` | Offset from the screen centre |
| `/hud tint <0-0.8>` | Darken the terrain, 0 is off |
| `/hud reset` | Back to default settings |
| `/hud help` | List all commands |

Set a key under Key Bindings, MinimapHUD, Toggle minimap HUD. All settings are saved.

## Good to know

- With the map hidden, `nodealpha` sets how strong the dots show. With the map shown, `alpha` fades map and dots together.
- `/hud tint` adds a dark layer over the map, when you show it with `/hud terrain`. If the tracking dots stay bright while the ground darkens, keep it. If the dots dim too, set it back to 0.
- The overlay lets clicks through, so herb and ore dots only show their names while you hold the hover key. pfQuest markers show their tooltips without it.
- Near towns, the game sometimes draws a gray arrow pointing at the town, close to your character. The game draws it itself, so no addon can hide it. It goes away when you get close or move far away. `/hud zoom 0` makes it show less often.
- While the overlay is on, your normal minimap corner is empty and minimap buttons are hidden. They return when you toggle it off.
- Works with pfQuest and pfQuest-Router. Both draw on the minimap, so they follow it onto the overlay.
