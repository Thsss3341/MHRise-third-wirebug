# Permanent Third Wirebug (MH Rise / Sunbreak)

A [REFramework](https://github.com/praydog/REFramework) Lua mod for **Monster Hunter Rise** and its **Sunbreak** expansion (PC / Steam).

You always have the third (bonus) wirebug, the one you normally only get for a while from a golden or ruby wirebug, and its timer never runs out.

> [!IMPORTANT]
> **This mod was made by AI.** The code and the documentation were written by Claude, an AI model by Anthropic. No person has tested it in game. Back up your save before you use it, and please open an issue if something does not work.

## Features

- The third wirebug is always there in quests, from the moment you load in.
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

1. Download this repository (green **Code** button → **Download ZIP**), or the `PermanentThirdWirebug` zip from the latest successful run on the [Actions](../../actions) tab.
2. Copy the `reframework` folder from the download into your game folder. Allow it to merge with the folder that is already there.
3. Check that this file exists:
   ```
   <game folder>\reframework\autorun\permanent_third_wirebug.lua
   ```

**With Fluffy Mod Manager:**

1. Put the `PermanentThirdWirebug` zip from the Actions tab into Fluffy Mod Manager's `Games\MHRISE\Mods` folder.
2. Open Fluffy Mod Manager, choose Monster Hunter Rise, and turn the mod on.

### 3. Check that it works

1. Start the game and press **Insert** to open the REFramework menu.
2. Open **Script Generated UI** → **Permanent Third Wirebug**.
3. Make sure **Always have the third wirebug** is ticked.
4. Go on any quest. You should see three wirebugs.

## Uninstall

Delete `reframework\autorun\permanent_third_wirebug.lua` from your game folder. You can also delete the saved setting, `reframework\data\permanent_third_wirebug.json`.

## How it works

Every game update, the script finds your character through `snow.player.PlayerManager` and:

- sets `_HunterWireWildNum` (the number of bonus wirebugs) to 1, and
- keeps `_HunterWireNumAddTime` (the bonus wirebug's remaining time) above the normal duration, so it never reaches zero.

## Notes

- Some quests or areas turn wirebugs off, or the game may limit them. The mod does not try to override that.
- Game updates can rename the internal fields. If the mod stops working after an update, please open an issue.
- Using mods online is at your own risk. Be considerate of other players.

## License

[MIT](LICENSE)
