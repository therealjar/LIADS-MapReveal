# LIADS Map Reveal

A **practice tool** for speedrunners of *Lovers in a Dangerous Spacetime* (Steam, Windows).

It removes all fog-of-war clouds and shows every friend's location on the map, so you can learn and plan routes.

![Map with all fog cleared and friends shown](docs/map-revealed.webp)

> ⚠️ **Practice only.** This is a mod. Don't use it for runs you submit to a leaderboard. The included **Clean** launcher turns it off completely with one click.

---

## What it does

- **Clears all fog clouds** on the level, using the same game function that runs when your ship flies through a cloud.
- **Shows every friend (rescue target) icon** on the map from the start.
- **Leaves the `?` powerup / map-info markers alone**, so they behave as normal.
- **Is on as soon as the game starts.** Press **F9** in-game to turn it off or back on.
- **Blocks the "Remove all fog from a level" Steam achievement** after the mod has cleared fog, so practice doesn't unlock it for you.

## Requirements

- *Lovers in a Dangerous Spacetime* on **Steam for Windows**.
- That's it. Everything else, including BepInEx (the mod loader), is in the zip.

---

## Tutorial

### 1. Download

Download the `LIADS-MapReveal-v….zip` file from the **[latest release](https://github.com/therealjar/LIADS-MapReveal/releases/latest)**.

### 2. Open your game folder

In Steam: right-click **Lovers in a Dangerous Spacetime** → **Manage** → **Browse local files**.
A folder opens with `LoversInADangerousSpacetime.exe` in it. This is the **game folder**.

### 3. Unzip into the game folder

Extract **everything** from the zip straight into the game folder, so the files sit **next to** `LoversInADangerousSpacetime.exe`. Don't put them in a subfolder.

When you're done, the game folder should contain:

```
LoversInADangerousSpacetime.exe          (was already there)
LoversInADangerousSpacetime_Data\        (was already there)
BepInEx\                                 (new: the mod loader + this plugin)
winhttp.dll                              (new: starts BepInEx)
doorstop_config.ini                      (new: the on/off switch)
.doorstop_version                        (new)
LIADS Practice (mod ON).bat              (new: launcher)
LIADS Clean (mod OFF).bat                (new: launcher)
LIADS-MapReveal-README.md                (new: this file)
LIADS-MapReveal-licenses\                (new)
```

If Windows asks whether to replace files, click **Yes**.

### 4. Launch and check it works

Double-click **`LIADS Practice (mod ON).bat`**. You can also just press Play in Steam.

Start any campaign level and look at the minimap (or sit at the ship's **map station**):

- The purple fog fades away within a second or two.
- Friend icons appear on the map right away.

### 5. Using it while you practice

| Key | What it does |
|---|---|
| **F9** | Turn Map Reveal **off** or back **on** at any time. When you turn it on again, clouds clear within half a second. |

Turning it **off** stops any further clearing and revealing. Fog that's already gone stays gone until you load a new level.

### 6. Switching between practice and clean play

The two launchers in the game folder switch the mod on or off **before** the game starts. Both start the game through Steam.

| Launcher | Result |
|---|---|
| `LIADS Practice (mod ON).bat` | BepInEx + Map Reveal load. Use this for practice. |
| `LIADS Clean (mod OFF).bat` | Renames the mod loader (`winhttp.dll` → `winhttp.dll.off`). Windows then uses its own `winhttp.dll`, so **no mod code is loaded into the game at all**. Use this for real runs. |

How Clean works: BepInEx only gets into the game through `winhttp.dll` in the game folder. With that file renamed, the game starts exactly as it would without the mod. The other mod files stay in the folder but are never read. *Practice* renames the loader back.

**The setting sticks.** If you last used *Clean*, pressing Play in Steam also starts the game clean, until you use *Practice* again.

**Desktop shortcuts:** right-click a `.bat` → **Show more options** → **Send to** → **Desktop (create shortcut)**.
To give the shortcut the game's icon: right-click the shortcut → **Properties** → **Change Icon…** → browse to `LoversInADangerousSpacetime.exe`.

> Close the game before you switch. A launcher used while the game is running doesn't affect the copy that's already open.

### 7. Uninstall

Delete these from the game folder:
`BepInEx\`, `winhttp.dll` (or `winhttp.dll.off`), `doorstop_config.ini`, `.doorstop_version`, the two `.bat` launchers, `LIADS-MapReveal-README.md` and `LIADS-MapReveal-licenses\`.

Steam's **Verify integrity of game files** does **not** remove mod files. You have to delete them yourself.
If a leaderboard needs proof that your game is unmodded, delete everything above before your runs.

---

## Troubleshooting

**The game shows an "Oops! The game crashed" box at startup**
Open `BepInEx\config\BepInEx.cfg` and check that the `[Preloader.Entrypoint]` section says:
```
Assembly = Assembly-CSharp.dll
Type = GameManager
Method = Awake
```
The BepInEx default (`UnityEngine.dll` / `Application` / `.cctor`) crashes this game, because it uses a very old Unity version (5.0). The zip ships with the fixed setting. This can happen if you installed BepInEx separately, or if another mod's install overwrote the config.

**Nothing happens: fog is still there**
- Check that you launched with the **Practice** launcher. If you used *Clean* last, Steam's Play button also starts clean.
- Check that the game folder has `winhttp.dll`, not `winhttp.dll.off` (the Practice launcher fixes this), and that `doorstop_config.ini` says `enabled = true`.
- Check that Steam's **Launch Options** for the game (Properties → General) are empty.
- Open `BepInEx\LogOutput.log` and look for the line `Map Reveal loaded`. If the log file doesn't exist, BepInEx didn't start.
- You may have pressed F9 and turned it off. Press it again.

**My best times / save got updated during practice**
The game saves level completions and times as usual, even while you practice with the mod. If you care about your save, back it up before practicing.

**Steam Deck / Linux (Proton)**
This is untested. Proton usually needs the launch option `WINEDLLOVERRIDES="winhttp=n,b" %command%` for BepInEx to load. The `.bat` launchers are Windows-only.

---

## How it works (for the curious)

The game's fog is made of `CloudRegionComponentController` objects. Each one has a public `FadeOut()` method that fades the cloud out over 1 second and deletes it. Normally the game calls it when the ship's hit sphere touches the cloud.
Friend map icons (`MapIconMacGuffinController`) start hidden and appear when their `MapDiscovery` component's `Discover()` is called.

Every half second while the mod is on, it calls `FadeOut()` on every active cloud and `Discover()` on every friend icon.
A small Harmony patch on `AchievementManager.unlockAchievement` skips only the `RemoveAllFogFromLevel` achievement once the mod has cleared fog.

## Building from source

You need the [.NET SDK 8+](https://dotnet.microsoft.com/download) and the game installed.

```powershell
.\build.ps1
# or, if the game is somewhere else:
.\build.ps1 -GameDir "D:\SteamLibrary\steamapps\common\Lovers in a Dangerous Spacetime"
```

The script downloads BepInEx 5.4.23.6 x86 once (checked against a pinned SHA-256), compiles the plugin against your game's DLLs and writes `dist\LIADS-MapReveal-v<version>.zip`.
The plugin targets .NET 3.5 (the game's Mono runtime) and uses no NuGet packages. Game files are only referenced, never copied into the repository or the zip.

## License

The plugin, launchers and scripts are under the MIT license (see `LICENSE`).
The bundled BepInEx components keep their own licenses (see `THIRD-PARTY-NOTICES.md`).
*Lovers in a Dangerous Spacetime* is © Asteroid Base. This is an unofficial fan tool, not affiliated with or endorsed by Asteroid Base.
