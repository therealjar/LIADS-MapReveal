# Changelog

## v1.0.1
- **The Clean launcher is now fully clean.** `LIADS Clean (mod OFF).bat` renames the mod loader (`winhttp.dll` → `winhttp.dll.off`), so Windows uses its own `winhttp.dll` and no mod code is loaded into the game at all. Before, the loader still loaded but did nothing.
- `LIADS Practice (mod ON).bat` renames the loader back. If the loader is missing, it now tells you to re-extract the zip.
- Both launchers check that they're in the game folder, and Clean refuses to launch if it couldn't turn the mod off.
- The README explains how Clean works and covers `winhttp.dll.off` in the uninstall and troubleshooting steps.
- The plugin itself is unchanged.

**Upgrading from v1.0.0:** extract the new zip over your install and let it replace files.

## v1.0.0
- First release: clears fog-of-war clouds, reveals friend locations on the map, has an F9 toggle and blocks the fog achievement.
- Comes with BepInEx 5.4.23.6 x86, preconfigured to start from `GameManager.Awake` for Unity 5.0.
- Includes the Practice/Clean launchers.
