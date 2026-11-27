@echo off
rem LIADS Map Reveal: CLEAN launch. Turns the mod completely off, then starts the game through Steam.
rem The mod loader (winhttp.dll) is renamed to winhttp.dll.off, so Windows uses its own winhttp.dll
rem and no mod code is loaded into the game at all. Keep this file in the game folder.
cd /d "%~dp0"
if not exist "LoversInADangerousSpacetime.exe" (
  echo Put this file in the game folder, next to LoversInADangerousSpacetime.exe.
  pause
  exit /b 1
)
if exist "winhttp.dll" (
  if exist "winhttp.dll.off" del /f /q "winhttp.dll.off"
  ren "winhttp.dll" "winhttp.dll.off"
)
if exist "winhttp.dll" (
  echo Couldn't turn the mod off. Close the game and try again.
  pause
  exit /b 1
)
if exist "doorstop_config.ini" powershell -NoProfile -ExecutionPolicy Bypass -Command "$f='doorstop_config.ini'; (Get-Content $f) -replace '^enabled\s*=.*$','enabled = false' | Set-Content $f -Encoding ASCII"
start "" "steam://rungameid/252110"
