@echo off
rem Uploads a new version of Item Highlight (Workshop ID 3859094333).
rem Run ..\build.ps1 first so content\Data\ItemHighlight.vdf is up to date.
rem Usage: update.bat "What changed"
cd /d "%~dp0"
set NOTE=%~1
if "%NOTE%"=="" set NOTE=Update
"E:\SteamLibrary\steamapps\common\Gothic II\launcher\GothicSteamWorkshopUploader.exe" update --game=g2 --mod=3859094333 --content="%cd%\content" --changenote="%NOTE%"
pause
