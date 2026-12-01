@echo off
rem FG2 (Werkbuch HalligHooge 194/195): zu Fuss von selbst ans Ziel (Wegsuche ueber das begehbare Gelaende, gefuehrtes
rem Gehen), Fahrrad (Taste R), mitfahren (Taste F: auf den Bock eines stehenden Pferdebusses, vom Anleger an Bord der
rem Faehre), Anleger und Stege als Boden, Tafel eines Orts bei Annaeherung.
rem Schritte: 0 die App HalligHooge schliessen; 1 bauen (Renderer, Steuerhaus, HalligHooge, Abbild); 2 GangCheck (Gehen,
rem Rad, Wegsuche ohne Gebiet); 3 GehweltCheck (im Gebiet: dazu Decks, Wegsuche, gefuehrt gehen); 4 GehblickCheck (mit
rem der Karte: Bild ohne Gehen wie vorher); 5 MitfahrtCheck (mit der Karte: Bock und Faehre); 6 SteuerhausCheck;
rem 7 Vorschaubild der Ansicht auf dem Faehranleger; 8 Abbild mit dem neuen Vorschaubild; 9 Ausgaben; 10 die App.
rem Ausgaben: HalligHooge\docs\status\Status_FG2_*.txt, FG2_Gang.md, FG2_Gehwelt.md
rem Erwartete Dauer: rund 10 min. Sicherung vorher: jeweils _to_delete\vorFG2.
rem Anhalten zwischen zwei Schritten: eine Datei STOPP.txt neben dieses Skript legen.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "SH=%P%\Steuerhaus"
set "ST=%HH%\docs\status"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar"
set "J=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\HalligHooge.jar"

if not exist "%ST%" mkdir "%ST%"
set "UE=%ST%\Status_FG2_.txt"
set "E=0"
>"%UE%" echo Lauf FG2 (gefuehrt gehen, Rad, mitfahren), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4 5 6 7 8 9) do >"%ST%\Status_FG2_%%N.txt" echo Status_FG2_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_FG2_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_FG2_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 GangCheck (Renderer, ohne Gebiet)
set "L=%ST%\Status_FG2_2.txt"
set "N=2 GangCheck (Gehen, Rad, Kante, Wegsuche ohne Gebiet)"
set "C=%R% -Djava.awt.headless=true com.dan.physics.gang.demo.GangCheck"
call :lauf
set "E2=%E%"

rem ---------------------------------------------------------------- 3 GehweltCheck (Renderer, im Gebiet, ohne Karte)
set "L=%ST%\Status_FG2_3.txt"
set "N=3 GehweltCheck (im Gebiet; dazu Anleger und Stege, Wegsuche, gefuehrt gehen)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.GehweltCheck --gebiet %HH%\daten\gebiet --weg %HH%\src\szenen\rundgang\warften.weg"
call :lauf
set "E3=%E%"

rem ---------------------------------------------------------------- 4 GehblickCheck (Renderer, mit der Karte)
set "L=%ST%\Status_FG2_4.txt"
set "N=4 GehblickCheck (Bild ohne Gehen wie vorher, Landunter, der steile Blick)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.GehblickCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E4=%E%"

rem ---------------------------------------------------------------- 5 MitfahrtCheck (Renderer, mit der Karte)
set "L=%ST%\Status_FG2_5.txt"
set "N=5 MitfahrtCheck (gefuehrt mit der Karte, auf den Bock, auf die Faehre)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.MitfahrtCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E5=%E%"
popd

rem ---------------------------------------------------------------- 6 SteuerhausCheck
set "L=%ST%\Status_FG2_6.txt"
set "N=6 SteuerhausCheck (Manifest, Katalog, Pakete, Zu Fuss FG1 und FG2)"
set "C=%J% com.dan.steuerhaus.demo.SteuerhausCheck --manifest src\szenen\Hooge.steuerhaus --quellen ..\Steuerhaus\src --bilder docs\status"
call :lauf
set "E6=%E%"

rem ---------------------------------------------------------------- 7 Vorschaubild der Ansicht auf dem Faehranleger
set "L=%ST%\Status_FG2_7.txt"
set "N=7 Vorschaubild (nur die Ansicht auf dem Faehranleger)"
set "C=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -Dvorschau.nur=ansicht_fuss_faehre -jar dist\HalligHooge.jar --vorschau"
call :lauf
set "E7=%E%"

rem ---------------------------------------------------------------- 8 Abbild mit dem neuen Vorschaubild
set "L=%ST%\Status_FG2_8.txt"
set "N=8 Abbild mit dem neuen Vorschaubild"
set "C=call "%HH%\tools\abbild.cmd" "" still"
call :lauf
set "E8=%E%"

rem ---------------------------------------------------------------- 9 Ausgaben
set "L=%ST%\Status_FG2_9.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  9 Ausgaben
if exist "%RE%\docs\status\FG2_Gang.md" copy /y "%RE%\docs\status\FG2_Gang.md" "%ST%\FG2_Gang.md" >>"%L%" 2>&1
if exist "%RE%\docs\status\FG2_Gehwelt.md" copy /y "%RE%\docs\status\FG2_Gehwelt.md" "%ST%\FG2_Gehwelt.md" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   9 Ausgaben

rem ---------------------------------------------------------------- 10 App
>>"%UE%" echo [%DATE% %TIME%] Start  10 App HalligHooge (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Gang %E2%, Gehwelt %E3%, Gehblick %E4%, Mitfahrt %E5%, Steuerhaus %E6%, Vorschau %E7%, Abbild %E8%)
echo.
echo Fertig. Uebersicht: %UE%
timeout /t 10 >nul
goto :eof

:abbruch
>>"%UE%" echo.
>>"%UE%" echo ABBRUCH %DATE% %TIME% (Bauen Exit %E%)
timeout /t 30 >nul
goto :eof

:lauf
if not exist "%~dp0STOPP.txt" goto :lauf2
echo [%DATE% %TIME%] STOPP  %N%
>>"%UE%" echo [%DATE% %TIME%] STOPP  %N%  - uebersprungen
set "E=99"
goto :eof
:lauf2
echo [%DATE% %TIME%] Start  %N%
>>"%UE%" echo [%DATE% %TIME%] Start  %N%
>>"%L%" echo.
>>"%L%" echo ^>%C%
%C% >>"%L%" 2>&1
set "E=%ERRORLEVEL%"
echo [%DATE% %TIME%] Ende   %N%  - Exit %E%
>>"%UE%" echo [%DATE% %TIME%] Ende   %N%  - Exit %E%
goto :eof
