@echo off
rem FG3 (Werkbuch HalligHooge 196/197): Watt begehen (Boden aus dem Sediment, Lahnungen sperren, Buhnen und Deckwerk
rem langsam, Pferdebusse als Hindernis, "hier trocken bis"), Wind (bremst und schiebt, Rad nach Leistung, gebueckt im
rem Sturm), Ton (Tritte nach dem Boden, Waten, Rad). Neue Ansicht "Zu Fuss am Watt vor der Westspitze".
rem Schritte: 0 die App schliessen; 1 bauen (mit Abbild); 2 GangCheck; 3 GehweltCheck; 4 GehblickCheck; 5 MitfahrtCheck;
rem 6 WattCheck; 7 SoundscapeCheck; 8 SteuerhausCheck; 9 Vorschaubild; 10 Abbild; 11 Ausgaben; 12 die App.
rem Ausgaben: HalligHooge\docs\status\Status_FG3_*.txt, FG3_Gang.md, FG3_Gehwelt.md
rem Erwartete Dauer: rund 10 min. Sicherung vorher: jeweils _to_delete\vorFG3.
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
set "UE=%ST%\Status_FG3_.txt"
set "E=0"
>"%UE%" echo Lauf FG3 (Watt, Wind, Ton, Hindernisse), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4 5 6 7 8 9 10 11) do >"%ST%\Status_FG3_%%N.txt" echo Status_FG3_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_FG3_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_FG3_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 GangCheck (Renderer, ohne Gebiet)
set "L=%ST%\Status_FG3_2.txt"
set "N=2 GangCheck (Gehen, Rad, Wegsuche, Wind, Sturm, Boden ohne Gebiet)"
set "C=%R% -Djava.awt.headless=true com.dan.physics.gang.demo.GangCheck"
call :lauf
set "E2=%E%"

rem ---------------------------------------------------------------- 3 GehweltCheck (Renderer, im Gebiet, ohne Karte)
set "L=%ST%\Status_FG3_3.txt"
set "N=3 GehweltCheck (im Gebiet; dazu Watt, Lahnungen, Buhnen, Pferdebus, Tide, weit ins Watt)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.GehweltCheck --gebiet %HH%\daten\gebiet --weg %HH%\src\szenen\rundgang\warften.weg"
call :lauf
set "E3=%E%"

rem ---------------------------------------------------------------- 4 GehblickCheck (Renderer, mit der Karte)
set "L=%ST%\Status_FG3_4.txt"
set "N=4 GehblickCheck (Bild ohne Gehen wie vorher, Landunter, der steile Blick)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.GehblickCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E4=%E%"

rem ---------------------------------------------------------------- 5 MitfahrtCheck (Renderer, mit der Karte)
set "L=%ST%\Status_FG3_5.txt"
set "N=5 MitfahrtCheck (gefuehrt mit der Karte, auf den Bock, auf die Faehre)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.MitfahrtCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E5=%E%"

rem ---------------------------------------------------------------- 6 WattCheck (Renderer, mit der Karte)
set "L=%ST%\Status_FG3_6.txt"
set "N=6 WattCheck (Tide gegen das Wasser der Buehne, Wind, Tritte, Pferdebus, Weg zum Japsand, Strom im Landunter)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.WattCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E6=%E%"

rem ---------------------------------------------------------------- 7 SoundscapeCheck (Renderer)
set "L=%ST%\Status_FG3_7.txt"
set "N=7 SoundscapeCheck (alle Stimmen; dazu Tritte und Fahrrad)"
set "C=%R% -Djava.awt.headless=true com.dan.soundscape.demo.SoundscapeCheck"
call :lauf
set "E7=%E%"
findstr /c:"FEHLER" "%L%" >nul && set "E7=1"
popd

rem ---------------------------------------------------------------- 8 SteuerhausCheck
set "L=%ST%\Status_FG3_8.txt"
set "N=8 SteuerhausCheck (Manifest, Katalog, Pakete, Zu Fuss FG1 bis FG3)"
set "C=%J% com.dan.steuerhaus.demo.SteuerhausCheck --manifest src\szenen\Hooge.steuerhaus --quellen ..\Steuerhaus\src --bilder docs\status"
call :lauf
set "E8=%E%"

rem ---------------------------------------------------------------- 9 Vorschaubild der Ansicht am Watt
set "L=%ST%\Status_FG3_9.txt"
set "N=9 Vorschaubild (nur die Ansicht am Watt)"
set "C=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -Dvorschau.nur=ansicht_fuss_watt -jar dist\HalligHooge.jar --vorschau"
call :lauf
set "E9=%E%"

rem ---------------------------------------------------------------- 10 Abbild mit dem neuen Vorschaubild
set "L=%ST%\Status_FG3_10.txt"
set "N=10 Abbild mit dem neuen Vorschaubild"
set "C=call "%HH%\tools\abbild.cmd" "" still"
call :lauf
set "E10=%E%"

rem ---------------------------------------------------------------- 11 Ausgaben
set "L=%ST%\Status_FG3_11.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  11 Ausgaben
if exist "%RE%\docs\status\FG3_Gang.md" copy /y "%RE%\docs\status\FG3_Gang.md" "%ST%\FG3_Gang.md" >>"%L%" 2>&1
if exist "%RE%\docs\status\FG3_Gehwelt.md" copy /y "%RE%\docs\status\FG3_Gehwelt.md" "%ST%\FG3_Gehwelt.md" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   11 Ausgaben

rem ---------------------------------------------------------------- 12 App
>>"%UE%" echo [%DATE% %TIME%] Start  12 App HalligHooge (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Gang %E2%, Gehwelt %E3%, Gehblick %E4%, Mitfahrt %E5%, Watt %E6%, Soundscape %E7%, Steuerhaus %E8%, Vorschau %E9%, Abbild %E10%)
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
