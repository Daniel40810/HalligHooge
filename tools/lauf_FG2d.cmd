@echo off
rem FG2d (Werkbuch HalligHooge 195): Nacharbeit aus den Laeufen FG2 bis FG2c - die Wegsuche flutet vor der Suche vom Ziel
rem aus; liegt es auf einer Insel hinter Graeben, endet die Suche frueh am naechsten erreichten Ort (vorher 14 s
rem Rechenzeit). Ein Schiff liegt am Anleger, wenn es an seinem Liegeplatz steht und fest ist oder der Lotse LIEGT meldet.
rem Schritte: 0 die App schliessen; 1 bauen (mit Abbild); 2 GangCheck; 3 GehweltCheck; 5 MitfahrtCheck; 9 Ausgaben;
rem 10 die App.
rem Ausgaben: HalligHooge\docs\status\Status_FG2d_*.txt, FG2_Gang.md, FG2_Gehwelt.md
rem Erwartete Dauer: rund 5 min. Sicherung vorher: jeweils _to_delete\vorFG2.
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
set "UE=%ST%\Status_FG2d_.txt"
set "E=0"
>"%UE%" echo Lauf FG2d (Wegsuche: Inselprobe; Schiff liegt, wo es zu sehen ist), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 5 9) do >"%ST%\Status_FG2d_%%N.txt" echo Status_FG2d_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_FG2d_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_FG2d_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 GangCheck (Renderer, ohne Gebiet)
set "L=%ST%\Status_FG2d_2.txt"
set "N=2 GangCheck (Gehen, Rad, Kante, Wegsuche ohne Gebiet)"
set "C=%R% -Djava.awt.headless=true com.dan.physics.gang.demo.GangCheck"
call :lauf
set "E2=%E%"

rem ---------------------------------------------------------------- 3 GehweltCheck (Renderer, im Gebiet, ohne Karte)
set "L=%ST%\Status_FG2d_3.txt"
set "N=3 GehweltCheck (im Gebiet; dazu Anleger und Stege, Wegsuche, gefuehrt gehen)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.GehweltCheck --gebiet %HH%\daten\gebiet --weg %HH%\src\szenen\rundgang\warften.weg"
call :lauf
set "E3=%E%"

rem ---------------------------------------------------------------- 5 MitfahrtCheck (Renderer, mit der Karte)
set "L=%ST%\Status_FG2d_5.txt"
set "N=5 MitfahrtCheck (gefuehrt mit der Karte, auf den Bock, auf die Faehre)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.MitfahrtCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E5=%E%"
popd

rem ---------------------------------------------------------------- 9 Ausgaben
set "L=%ST%\Status_FG2d_9.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  9 Ausgaben
if exist "%RE%\docs\status\FG2_Gang.md" copy /y "%RE%\docs\status\FG2_Gang.md" "%ST%\FG2_Gang.md" >>"%L%" 2>&1
if exist "%RE%\docs\status\FG2_Gehwelt.md" copy /y "%RE%\docs\status\FG2_Gehwelt.md" "%ST%\FG2_Gehwelt.md" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   9 Ausgaben

rem ---------------------------------------------------------------- 10 App
>>"%UE%" echo [%DATE% %TIME%] Start  10 App HalligHooge (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Gang %E2%, Gehwelt %E3%, Mitfahrt %E5%)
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
