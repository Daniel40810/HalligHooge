@echo off
rem Wetter W4b (Wetter Werkbuch 7): Nachbesserung nach Lauf WetterW4 - Gegenlicht im Gewitter (Sonne unter der regnenden Wolke
rem durch die Wolke, nicht durch ihre Luecken), Pruefungen der Dachflaechen und der Regenringe (Ort mit Wasser).
rem Schritte: 0 offene Wetterbuehne beenden, die App HalligHooge schliessen (wie ein Klick auf das Kreuz);
rem 1 bauen (Renderer, Steuerhaus, HalligHooge, Abbild); 2 WetterBildCheck (W2 unveraendert? Bilder W2_*);
rem 3 WetterAppCheck (Szenen, Schnee auf Daechern und Halmen, Regenringe, ein Wind, Bildrate; Bilder W4_*);
rem 4 entfaellt (Steuerhaus unveraendert); 5 Ausgaben; 6 die App mit "Gewitter ueber Hooge".
rem Ausgaben: HalligHooge\docs\status\Status_WetterW4b_*.txt, W4_WetterApp.md, W2_Wetterbild.md, W4_*.png, W4_Ton_Gewitter.wav
rem Erwartete Dauer: rund 10 min. Netz: fuer Live-Wetter in der App. Datenbank: wie die Ablage (WETTER oder Dateien).
rem Sicherung vorher: Renderer, Steuerhaus und HalligHooge jeweils _to_delete\vorWetterW4.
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
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar;%HH%\lib\ojdbc11.jar"
set "J=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\HalligHooge.jar"

if not exist "%ST%" mkdir "%ST%"
set "UE=%ST%\Status_WetterW4b_.txt"
set "E=0"
>"%UE%" echo Lauf W4b (Wetter in der App, Nachbesserung), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4 5) do >"%ST%\Status_WetterW4b_%%N.txt" echo Status_WetterW4b_%%N

rem ---------------------------------------------------------------- 0 Buehne und App schliessen
set "L=%ST%\Status_WetterW4b_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 Wetterbuehne beenden, App schliessen
powershell -NoProfile -Command "$p = @(Get-CimInstance Win32_Process | Where-Object { $_.Name -like 'java*.exe' -and $_.CommandLine -like '*com.dan.lauf.demo.WetterBuehne*' }); 'Wetterbuehnen offen: ' + $p.Count; foreach ($x in $p) { Stop-Process -Id $x.ProcessId -Force; 'beendet: ' + $x.ProcessId }; $a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_WetterW4b_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

rem ---------------------------------------------------------------- 2 WetterBildCheck (Renderer)
pushd "%RE%"
set "L=%ST%\Status_WetterW4b_2.txt"
set "N=2 WetterBildCheck (W2: Wetter im Bild, Bilder, Bildrate)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.WetterBildCheck"
call :lauf
set "E2=%E%"

rem ---------------------------------------------------------------- 3 WetterAppCheck (Renderer)
set "L=%ST%\Status_WetterW4b_3.txt"
set "N=3 WetterAppCheck (W4: Szenen, Schnee, Regenringe, ein Wind, Bildrate)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.WetterAppCheck"
call :lauf
set "E3=%E%"
popd

set "E4=-"

rem ---------------------------------------------------------------- 5 Ausgaben
set "L=%ST%\Status_WetterW4b_5.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  5 Ausgaben
if exist "%RE%\docs\status\W2_Wetterbild.md" copy /y "%RE%\docs\status\W2_Wetterbild.md" "%ST%\W2_Wetterbild.md" >>"%L%" 2>&1
if exist "%RE%\docs\status\W4_WetterApp.md" copy /y "%RE%\docs\status\W4_WetterApp.md" "%ST%\W4_WetterApp.md" >>"%L%" 2>&1
copy /y "%RE%\docs\status\W2_*.png" "%ST%\" >>"%L%" 2>&1
copy /y "%RE%\docs\status\W4_*.png" "%ST%\" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   5 Ausgaben

rem ---------------------------------------------------------------- 6 App
>>"%UE%" echo [%DATE% %TIME%] Start  6 App HalligHooge mit "Gewitter ueber Hooge" (Szenario gewitter) (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar --szenario gewitter

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (WetterBild %E2%, WetterApp %E3%, Steuerhaus %E4%)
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
