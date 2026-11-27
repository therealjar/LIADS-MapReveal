# Third-party notices

The release zip bundles the unmodified BepInEx 5.4.23.6 (win x86) distribution so that installing is a single unzip.
Each component keeps its own license. The full texts are in `LIADS-MapReveal-licenses/` inside the zip, and in `third-party-licenses/` in the repository.

| Component | Files in the zip | License | Source |
|---|---|---|---|
| BepInEx 5.4.23.6 | `BepInEx/core/BepInEx*.dll` | MIT | https://github.com/BepInEx/BepInEx |
| UnityDoorstop 4.x | `winhttp.dll`, `doorstop_config.ini`, `.doorstop_version` | LGPL-2.1 | https://github.com/NeighTools/UnityDoorstop |
| HarmonyX | `BepInEx/core/0Harmony*.dll`, `HarmonyXInterop.dll` | MIT | https://github.com/BepInEx/HarmonyX |
| MonoMod | `BepInEx/core/MonoMod.*.dll` | MIT | https://github.com/MonoMod/MonoMod |
| Mono.Cecil | `BepInEx/core/Mono.Cecil*.dll` | MIT | https://github.com/jbevain/cecil |

UnityDoorstop is distributed unmodified. Its complete source code is available at the link above.

The only change from a stock BepInEx install is `BepInEx/config/BepInEx.cfg`. Its `[Preloader.Entrypoint]` points at the game's `GameManager.Awake` instead of `UnityEngine.Application..cctor`, because the default entrypoint crashes on Unity 5.0.

Lovers in a Dangerous Spacetime is © Asteroid Base. This project contains no game files or game code. The plugin only references the game's assemblies when compiling.
