# RobloxAI

A small collection of Roblox Luau scripts.

## Anti-Void Teleporter

Server script: `ServerScriptService/AntiVoidTeleporter.server.lua`

This script automatically:

1. Creates a large (8192 x 8 x 8192), invisible, non-collidable part named
   `VoidFloor` placed at `Y = -500` in the workspace (below most maps).
2. Listens for `Touched` events on `VoidFloor`. When a player's character
   touches it (i.e. they fell into the void), the script:
   - Plays a funny sound effect attached to the player's `HumanoidRootPart`.
   - Subtracts `50` from `Player.leaderstats.Aura` if it exists.
   - Teleports the player's `HumanoidRootPart` back to the game's
     `SpawnLocation` (or to `(0, 25, 0)` if none is found).
3. Uses a per-player 2 second debounce so a single fall only triggers once.

### Installation

1. In Roblox Studio, open the Explorer.
2. Place the file `AntiVoidTeleporter.server.lua` inside `ServerScriptService`
   as a `Script` named `AntiVoidTeleporter`.
3. Make sure each player has a `leaderstats` folder with an `IntValue` (or
   `NumberValue`) named `Aura` for the penalty to apply. If not present, the
   teleport and sound still work, but no Aura is deducted.

### Customisation

Tweak the constants at the top of the script:

- `VOID_FLOOR_Y` – Y level of the floor.
- `VOID_FLOOR_SIZE` – size of the floor (cover your whole map).
- `AURA_PENALTY` – amount of Aura to remove per void touch.
- `TOUCH_COOLDOWN_SECONDS` – per-player debounce window.
- `FUNNY_SOUND_ID` – asset ID of the funny sound to play. Replace with any
  sound you own or that is publicly available on the Roblox catalog.
