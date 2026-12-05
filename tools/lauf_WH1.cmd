@echo off
rem WH1-WH3 (Werkbuch Wellenstudio 12): das Wellenstudio in der App HalligHooge (WSF29-WSF33 A).
rem Schritte: 0 App schliessen; 1 bauen (alle drei Projekte, mit Abbild); 2 die Verknuepfung "Wellenstudio" vom Desktop
rem nach Renderer\_to_delete\vorWH1 (das eigene Programm entfaellt, WSF32 A); 3 StudioFensterCheck (Japsand, Westspitze,
rem Hanswarft: ohne Studio, weit, fein; Bilder und Kosten); 4 SteuerhausCheck; 5 die App mit dem Studio (Fenster bleibt offen).
rem Ausgaben: HalligHooge\docs\status\Status_WH1_*.txt, Bilder und Attest in HalligHooge\docs\status\wellenstudio\WH_*.
rem Erwartete Dauer: rund 25 min. Bitte nichts am PC tun, bis die App offen ist.
rem Anhalten zwischen zwei Schritten: eine Datei STOPP.txt neben dieses Skript legen.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "SH=%P%\Steuerhaus"
set "ST=%HH%\docs\status"
set "WS=%ST%\wellenstudio"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar"
set "J=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\HalligHooge.jar"

if not exist "%ST%" mkdir "%ST%"
if not exist "%WS%" mkdir "%WS%"
set "UE=%ST%\Status_WH1_.txt"
set "E=0"
>"%UE%" echo Lauf WH1 (Wellenstudio in der App), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4) do >"%ST%\Status_WH1_%%N.txt" echo Status_WH1_%%N

rem ---------------------------------------------------------------- 0 App und Studio schliessen
set "L=%ST%\Status_WH1_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and ($_.MainWindowTitle -like '*Hooge*' -or $_.MainWindowTitle -like 'Wellenstudio*')) }); 'offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_WH1_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

rem ---------------------------------------------------------------- 2 Verknuepfung Wellenstudio weg (verschieben, nicht loeschen)
set "L=%ST%\Status_WH1_2.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  2 Verknuepfung Wellenstudio nach _to_delete
if not exist "%RE%\_to_delete\vorWH1" mkdir "%RE%\_to_delete\vorWH1"
powershell -NoProfile -Command "$d = [Environment]::GetFolderPath('Desktop'); $v = Join-Path $d 'Wellenstudio.lnk'; if (Test-Path $v) { Move-Item -Force $v '%RE%\_to_delete\vorWH1\Wellenstudio.lnk'; 'verschoben: ' + $v } else { 'keine Verknuepfung: ' + $v }" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   2
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 3 StudioFensterCheck
set "L=%ST%\Status_WH1_3.txt"
set "N=3 StudioFensterCheck (Japsand, Westspitze, Hanswarft)"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.StudioFensterCheck --szenen %HH%\src\szenen\Hooge.szenen --aus %WS%"
call :lauf
set "E3=%E%"
popd

rem ---------------------------------------------------------------- 4 SteuerhausCheck
set "L=%ST%\Status_WH1_4.txt"
set "N=4 SteuerhausCheck (Manifest, Katalog, Pakete, Arbeitsbereiche)"
set "C=%J% com.dan.steuerhaus.demo.SteuerhausCheck --manifest src\szenen\Hooge.steuerhaus --quellen ..\Steuerhaus\src --bilder docs\status"
call :lauf
set "E4=%E%"

rem ---------------------------------------------------------------- 5 App mit dem Studio
>>"%UE%" echo [%DATE% %TIME%] Start  5 App HalligHooge mit dem Studio (Fenster bleibt offen)
start "HalligHooge" java %U% -Dstudio=an --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar --szenen src\szenen\Hooge.szenen --szenario seegang --arbeitsbereich studio

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (StudioFensterCheck %E3%, SteuerhausCheck %E4%)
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
