@echo off
rem LIADS Map Reveal: PRACTICE launch. Turns the mod on, then starts the game through Steam.
rem Keep this file in the game folder.
cd /d "%~dp0"
if not exist "LoversInADangerousSpacetime.exe" (
  echo Put this file in the game folder, next to LoversInADangerousSpacetime.exe.
  pause
  exit /b 1
)
if not exist "winhttp.dll" (
  if exist "winhttp.dll.off" (
    ren "winhttp.dll.off" "winhttp.dll"
  ) else (
    echo The mod loader winhttp.dll is missing. Re-extract the LIADS Map Reveal zip into this folder.
    pause
    exit /b 1
  )
)
if exist "doorstop_config.ini" powershell -NoProfile -ExecutionPolicy Bypass -Command "$f='doorstop_config.ini'; (Get-Content $f) -replace '^enabled\s*=.*$','enabled = true' | Set-Content $f -Encoding ASCII"
start "" "steam://rungameid/252110"
