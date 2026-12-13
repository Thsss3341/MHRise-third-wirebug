# Permanent Third Wirebug (MH Rise / Sunbreak)

A [REFramework](https://github.com/praydog/REFramework) Lua mod for **Monster Hunter Rise** and its **Sunbreak** expansion (PC / Steam).

You always have the third wirebug, the one you normally only get for a while by picking up a wild wirebug in a quest, and its timer never runs out.

> [!IMPORTANT]
> **This mod was made by AI.** The code and the documentation were written by Claude, an AI model by Anthropic. The field names it uses were checked in game, but it has not been tested widely. Back up your save before you use it, and please open an issue if something does not work.

## Features

- The third wirebug (the same one a wild wirebug gives you) is always there in quests, from the moment you load in.
- Its timer is kept topped up, so it never expires.
- You can turn it on and off in game from the REFramework menu. The setting is saved.
- It only changes your own character. Other players in multiplayer are not affected.

## Requirements

- Monster Hunter Rise on PC, with or without Sunbreak, updated to the latest version.
- [REFramework](https://github.com/praydog/REFramework-nightly/releases) built for Monster Hunter Rise (`MHRISE.zip`).

## Installation

### 1. Install REFramework (skip if you already have it)

1. Download `MHRISE.zip` from the [REFramework releases page](https://github.com/praydog/REFramework-nightly/releases).
2. Open the zip and copy `dinput8.dll` into your game folder, next to `MonsterHunterRise.exe`.
   To find the folder: in Steam, right-click Monster Hunter Rise → **Manage** → **Browse local files**.
3. Start the game once. A `reframework` folder is created in the game folder.

### 2. Install this mod

**By hand:**

1. Download `PermanentThirdWirebug.zip` from the latest release on the [Releases](../../releases/latest) page.
2. Open the zip and go into the `PermanentThirdWirebug` folder. Copy the `reframework` folder from there into your game folder, and allow it to merge with the folder that is already there.
3. Check that this file exists:
   ```
   <game folder>\reframework\autorun\permanent_third_wirebug.lua
   ```

**With Fluffy Mod Manager:**

1. Download `PermanentThirdWirebug.zip` from the [Releases](../../releases/latest) page and put it into Fluffy Mod Manager's `Games\MHRISE\Mods` folder.
2. Open Fluffy Mod Manager, choose Monster Hunter Rise, and turn the mod on.

### 3. Check that it works

1. Start the game and press **Insert** to open the REFramework menu.
2. Open **Script Generated UI** → **Permanent Third Wirebug**.
3. Make sure **Always have the third wirebug** is ticked.
4. Go on any quest. You should see three wirebugs.

## Uninstall

Delete `reframework\autorun\permanent_third_wirebug.lua` from your game folder. You can also delete the saved setting, `reframework\data\permanent_third_wirebug.json`, and the debug dump `reframework\data\permanent_third_wirebug_dump.json` if you made one.

## How it works

Every game update, the script finds your character through `snow.player.PlayerManager` and:

- sets `<HunterWireWildNum>k__BackingField` (the number of wild wirebugs you hold) to 1, and adds the third wirebug to the HUD, the same as picking up a wild wirebug does, and
- keeps `_HunterWireNumAddTime` (the third wirebug's remaining time, in frames) at 5400, its starting value, so it never reaches zero.

Both fields are on `snow.player.PlayerBase`.

## Notes

- Some quests or areas turn wirebugs off, or the game may limit them. The mod does not try to override that.
- Game updates can rename the internal fields. If the mod stops working after an update, open **Debug info** under the mod in the REFramework menu and click **Scan wirebug fields and save to file**. It saves every wirebug-related field to `reframework\data\permanent_third_wirebug_dump.json`. Attach that file to an issue.
- Using mods online is at your own risk. Be considerate of other players.

## License

[MIT](LICENSE)
