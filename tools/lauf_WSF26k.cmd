@echo off
rem WSF26k (Werkbuch Wellenstudio 22, Pruefstein D7): alle Pruefsteine des Studios an den vier Orten mit der neuen
rem Rekonstruktion des Loesers (WSF60: 4. Ordnung ohne Begrenzer, wo die Dispersion gilt); Kosten Studio gegen ohne (D8).
rem Schritte: 0 App schliessen; 1 bauen; 3 StudioFensterCheck (4 Orte); 5 die App.
rem Ausgaben: HalligHooge\docs\status\Status_WSF26k_*.txt, Bilder und Attest in HalligHooge\docs\status\wellenstudio\WSF26k.
rem Erwartete Dauer: rund 27 min. Bitte nichts am PC tun, bis die App offen ist.
rem Anhalten zwischen zwei Schritten: eine Datei STOPP.txt neben dieses Skript legen.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "SH=%P%\Steuerhaus"
set "ST=%HH%\docs\status"
set "WS=%ST%\wellenstudio\WSF26k"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar"

if not exist "%ST%" mkdir "%ST%"
if not exist "%WS%" mkdir "%WS%"
set "UE=%ST%\Status_WSF26k_.txt"
set "E=0"
>"%UE%" echo Lauf WSF26k (D7: Studio mit neuer Rekonstruktion WSF60), gestartet %DATE% %TIME%
for %%N in (0 1 3) do >"%ST%\Status_WSF26k_%%N.txt" echo Status_WSF26k_%%N

rem ---------------------------------------------------------------- 0 App und Studio schliessen
set "L=%ST%\Status_WSF26k_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and ($_.MainWindowTitle -like '*Hooge*' -or $_.MainWindowTitle -like 'Wellenstudio*')) }); 'offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_WSF26k_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

rem ---------------------------------------------------------------- 3 StudioFensterCheck
set "L=%ST%\Status_WSF26k_3.txt"
set "N=3 StudioFensterCheck (Japsand, Westspitze, Hanswarft, Japsand-Rand), Rekonstruktion WSF60"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.StudioFensterCheck --szenen %HH%\src\szenen\Hooge.szenen --aus %WS%"
call :lauf
set "E3=%E%"
popd

rem ---------------------------------------------------------------- 5 App mit dem Studio
>>"%UE%" echo [%DATE% %TIME%] Start  5 App HalligHooge mit dem Studio, Szenario Xaver (Fenster bleibt offen)
start "HalligHooge" java %U% -Dstudio=an --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar --szenen src\szenen\Hooge.szenen --szenario xaver --arbeitsbereich studio

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (StudioFensterCheck %E3%)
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
