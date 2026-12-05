@echo off
rem L8m (Seegang Werkbuch 128): SF212 A - messen, nicht bauen. Was kostet nach S10 welcher Teil? KostenDiagnose: je Ansicht
rem der Abnahme (Hoch) ein Vorlauf, dann drei Runden im Wechsel: alles an, ohne S10, ohne Uferband, ohne Naesse und Spuren,
rem ohne Saum/Netz/Front/Loch, ohne Sand, ohne Kutschen, ohne Regenringe. Schritte: 0 App schliessen; 1 bauen; 2 KostenDiagnose;
rem 6 Ausgaben; 7 App. Erwartete Dauer rund 25 min (Bau 3,5, Diagnose rund 20). Bitte waehrend der Messung nichts am PC tun.
rem Sicherung vorher: _to_delete\vorL8m.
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
set "UE=%ST%\Status_L8m_.txt"
set "E=0"
>"%UE%" echo Lauf L8m (SF212 A: Kosten nach S10 je Teil), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4 5 6) do >"%ST%\Status_L8m_%%N.txt" echo Status_L8m_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_L8m_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_L8m_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 KostenDiagnose (je Teil im Wechsel)
set "L=%ST%\Status_L8m_2.txt"
set "N=2 KostenDiagnose (Kosten nach S10 je Teil, acht Ansichten in Hoch)"
set "C=%R% com.dan.lauf.demo.KostenDiagnose --szenen %HH%\src\szenen\Hooge.szenen --aus L8m"
call :lauf
set "E2=%E%"
set "E3=-"

set "E4=-"
set "E5=-"
popd

rem ---------------------------------------------------------------- 6 Ausgaben
set "L=%ST%\Status_L8m_6.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  6 Ausgaben
if exist "%RE%\docs\status\L8m_Kosten.md" copy /y "%RE%\docs\status\L8m_Kosten.md" "%ST%\L8m_Kosten.md" >>"%L%" 2>&1
if exist "%RE%\docs\status\L8m_Kosten.csv" copy /y "%RE%\docs\status\L8m_Kosten.csv" "%ST%\L8m_Kosten.csv" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   6 Ausgaben

rem ---------------------------------------------------------------- 7 App
>>"%UE%" echo [%DATE% %TIME%] Start  7 App HalligHooge (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Kosten %E2%)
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
