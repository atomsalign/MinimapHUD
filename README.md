# MinimapHUD

MinimapHUD puts the dots from your minimap in the middle of your screen, inside a ring with compass directions. You see herbs, ore, quests and your route around your character. Built for the 1.12.1 client, with a look based on FarmHud from WotLK.

![MinimapHUD in game](images/minimaphud-circle.png)

## What it does

- Moves your real minimap to the screen centre, makes it bigger and hides the map itself. The dots stay live.
- Shows the names of herb and ore dots while you hold Alt.
- Keeps north up, like the minimap.
- Lets clicks through, so targeting and camera turning work as usual.
- Works with pfQuest and pfQuest-Router. Their markers and routes follow onto the overlay.

## Commands

| Command | What it does |
|---|---|
| `/hud` | Overlay on or off |
| `/hud help` | List all commands |
| `/hud terrain` | Show or hide the map. Hidden by default |
| `/hud hover <alt\|shift\|ctrl\|off>` | Key to hold for herb and ore names, default Alt |
| `/hud ring` | Ring and directions on or off |
| `/hud size <px>` | Size across, default 720 |
| `/hud zoom <0-5>` | 0 is far, 5 is close, default 2 |
| `/hud move <x> <y>` | Offset from the screen centre |
| `/hud nodealpha <0-1>` | Opacity with the map hidden, default 0.9 |
| `/hud alpha <0-1>` | Opacity with the map shown, default 0.55 |
| `/hud tint <0-0.8>` | Darken the map when you show it. 0 is off |
| `/hud reset` | Back to default settings |

## Good to know

- Set a key under Key Bindings, MinimapHUD, Toggle minimap HUD.
- While the overlay is on, your minimap corner is empty and the minimap buttons are hidden. They return when you toggle it off.
- pfQuest markers show their tooltips without the hover key.
- Near towns, the game sometimes draws a gray arrow close to your character. No addon is able to hide it. `/hud zoom 0` makes it show less often.
- Do your tracking dots dim with `/hud tint`? Set it back to 0.

## 1.14.2 support is experimental

The addon loads on the 1.14.2 client. The author has not tested it in game there yet, so expect bugs. Type `/console scriptErrors 1` to show errors. Report them on GitHub or Discord with the error text or a screenshot.
