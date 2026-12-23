# MinimapHUD

A World of Warcraft 1.12.1 addon that turns your minimap into a large, see-through overlay in the middle of the screen, with a ring and compass directions around your character. Press a key and you see herb and ore tracking dots, pfQuest pins and pfQuest-Router routes around you, without looking at the corner of the screen.

![MinimapHUD in game](images/minimaphud-hud.png)

## How it works

The addon moves your real minimap to the screen centre, makes it bigger and hides the map itself. The game keeps drawing its own tracking dots, so you see live nodes and nothing else. A green ring and the directions N to NW sit around your character. North is always up, like the minimap. Clicks pass through the overlay, so it never blocks targeting or camera turning. Toggle it off and the minimap returns to its normal place.

## Commands

| Command | What it does |
|---|---|
| `/hud` | Toggle the overlay |
| `/hud mouse` | Hover nodes for their names. Again to make the overlay click-through. MOUSE ON shows while it is on |
| `/hud terrain` | Show or hide the map, hidden by default. The dots stay |
| `/hud ring` | Ring and directions on or off |
| `/hud size <px>` | Size across, default 720 |
| `/hud alpha <0-1>` | Opacity with the map shown, default 0.55 |
| `/hud nodealpha <0-1>` | Opacity with the map hidden, default 0.9 |
| `/hud zoom <0-5>` | 0 is far, 5 is close, default 2 |
| `/hud move <x> <y>` | Offset from the screen centre |
| `/hud tint <0-0.8>` | Darken the terrain, 0 is off |
| `/hud reset` | Back to default settings |
| `/hud help` | List all commands |

Set keys under Key Bindings, MinimapHUD: one to toggle the overlay, one for the mouse. All settings are saved.

## Good to know

- With the map hidden, `nodealpha` sets how strong the dots show. With the map shown, `alpha` fades map and dots together.
- `/hud tint` adds a dark layer over the map. If the tracking dots stay bright while the ground darkens, keep it. If the dots dim too, set it back to 0.
- While the overlay is on, your normal minimap corner is empty and minimap buttons are hidden. They return when you toggle it off.
- Works with pfQuest and pfQuest-Router. Both draw on the minimap, so they follow it onto the overlay.
