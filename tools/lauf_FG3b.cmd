@echo off
rem FG3b (Werkbuch HalligHooge 197): Nacharbeit aus dem Lauf FG3 - der Ereignisklang nimmt die Boeden der Tritte von
rem der Buehne (Importregel des Steuerhauses); der GehblickCheck geht im Landunter nach dem Umherirren gezielt ins
rem Wasser (im Sturm ist die Person langsamer); der SteuerhausCheck findet die Ansicht am Watt im Katalog.
rem Schritte: 0 die App schliessen; 1 bauen (mit Abbild); 4 GehblickCheck; 8 SteuerhausCheck; 12 die App.
rem Ausgaben: HalligHooge\docs\status\Status_FG3b_*.txt
rem Erwartete Dauer: rund 5 min. Sicherung vorher: jeweils _to_delete\vorFG3.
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
set "UE=%ST%\Status_FG3b_.txt"
set "E=0"
>"%UE%" echo Lauf FG3b (Importregel, GehblickCheck im Landunter, Katalog), gestartet %DATE% %TIME%
for %%N in (0 1 4 8) do >"%ST%\Status_FG3b_%%N.txt" echo Status_FG3b_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_FG3b_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_FG3b_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 4 GehblickCheck (Renderer, mit der Karte)
set "L=%ST%\Status_FG3b_4.txt"
set "N=4 GehblickCheck (Bild ohne Gehen wie vorher, Landunter, der steile Blick)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.GehblickCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E4=%E%"

popd

rem ---------------------------------------------------------------- 8 SteuerhausCheck
set "L=%ST%\Status_FG3b_8.txt"
set "N=8 SteuerhausCheck (Manifest, Katalog, Pakete, Zu Fuss FG1 bis FG3)"
set "C=%J% com.dan.steuerhaus.demo.SteuerhausCheck --manifest src\szenen\Hooge.steuerhaus --quellen ..\Steuerhaus\src --bilder docs\status"
call :lauf
set "E8=%E%"

rem ---------------------------------------------------------------- 12 App
>>"%UE%" echo [%DATE% %TIME%] Start  12 App HalligHooge (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Gehblick %E4%, Steuerhaus %E8%)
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
