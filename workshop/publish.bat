@echo off
rem Publishes Item Highlight to the Gothic 2 Steam Workshop. The item starts as "Hidden" (only you can see it).
rem Afterwards, on the Workshop page:
rem   1. "Add/Remove Required Items" -> add Union
rem   2. Paste description_en.txt (and description_pl.txt as the Polish translation)
rem   3. Change visibility to Public when you are happy with it
cd /d "%~dp0"
"E:\SteamLibrary\steamapps\common\Gothic II\launcher\GothicSteamWorkshopUploader.exe" publish --game=g2 --title="Item Highlight" --description="Shows names and rings around items lying around the player. Settings: Options - Union - Item Highlight. Requires Union." --tags="Addon" --content="%cd%\content" --preview="%cd%\preview.jpg"
pause
