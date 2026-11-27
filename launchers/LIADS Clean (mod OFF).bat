@echo off
rem LIADS Map Reveal: turns the mod OFF (BepInEx doesn't load at all), then launches the game through Steam.
rem Keep this file in the game folder (next to LoversInADangerousSpacetime.exe).
cd /d "%~dp0"
if not exist "doorstop_config.ini" (
  echo doorstop_config.ini not found. Put this file in the game folder, next to LoversInADangerousSpacetime.exe.
  pause
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "$f='doorstop_config.ini'; (Get-Content $f) -replace '^enabled\s*=.*$','enabled = false' | Set-Content $f -Encoding ASCII"
start "" "steam://rungameid/252110"
