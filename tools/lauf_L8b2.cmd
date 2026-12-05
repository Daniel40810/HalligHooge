@echo off
rem L8b2 (Seegang Werkbuch 119): S10b Uferband - Zunge, Brandung, Glanz, Naesse und Spuelsaum am Ufer aus einem
rem Ereignismodell (core.szene.Uferband, core/gpu/uferband.glsl), Feld um das Auge (lauf.Uferfeld), auf die Karte mit
rem render.water.Uferbild. Ersetzt das Weisswasser der Statistik an der Wasserlinie (A35).
rem Schritte: 0 die App schliessen; 1 bauen (mit Abbild); 2 UferbandCheck (Formeln, Zunge gegen den Loeser, Feld in einer
rem Testwelt, Karte gegen Prozessor, im Bild: Windstille bitgleich, Ufer gesucht, Bilder, Kosten 1080p); 3 SteuerhausCheck;
rem 4 Ausgaben; 5 die App.
rem L8b2: Sperre aus dem Abstand zum Wasser (B9), Schaum nur auf der Zunge, lange Wellen im Band tiefenbegrenzt, Feld neu mit dem Seegang (B8), Blicke laengs des Ufers.
rem Ausgaben: HalligHooge\docs\status\Status_L8b2_*.txt, S10b_Uferband.md, S10b_*.png
rem Erwartete Dauer: rund 10 min. Sicherung vorher: _to_delete\vorS10b.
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
set "UE=%ST%\Status_L8b2_.txt"
set "E=0"
>"%UE%" echo Lauf L8b2 (S10b Uferband), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4) do >"%ST%\Status_L8b2_%%N.txt" echo Status_L8b2_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_L8b2_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_L8b2_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 UferbandCheck (Renderer, alle Teile)
set "L=%ST%\Status_L8b2_2.txt"
set "N=2 UferbandCheck (Formeln, Zunge, Feld, Karte, im Bild, Kosten)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.UferbandCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E2=%E%"
popd

rem ---------------------------------------------------------------- 3 SteuerhausCheck
set "L=%ST%\Status_L8b2_3.txt"
set "N=3 SteuerhausCheck (Manifest, Katalog, Pakete)"
set "C=%J% com.dan.steuerhaus.demo.SteuerhausCheck --manifest src\szenen\Hooge.steuerhaus --quellen ..\Steuerhaus\src --bilder docs\status"
call :lauf
set "E3=%E%"

rem ---------------------------------------------------------------- 4 Ausgaben
set "L=%ST%\Status_L8b2_4.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  4 Ausgaben
if exist "%RE%\docs\status\S10b_Uferband.md" copy /y "%RE%\docs\status\S10b_Uferband.md" "%ST%\S10b_Uferband.md" >>"%L%" 2>&1
copy /y "%RE%\docs\status\S10b_*.png" "%ST%\" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   4 Ausgaben

rem ---------------------------------------------------------------- 5 App
>>"%UE%" echo [%DATE% %TIME%] Start  5 App HalligHooge (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Uferband %E2%, Steuerhaus %E3%)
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
