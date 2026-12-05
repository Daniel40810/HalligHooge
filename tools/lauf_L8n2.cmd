@echo off
rem L8n2 (Seegang Werkbuch 129): nur KostenCheck, berichtigt (K1 sucht ein Gespann mit Lage, K3 bis auf Rundung). Rund 8 min.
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
set "UE=%ST%\Status_L8n2_.txt"
set "E=0"
>"%UE%" echo Lauf L8n2 (KostenCheck berichtigt: K1 mit Gespann, K3 bis auf Rundung), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4 5 6 7 8 9 10 11 12 13) do >"%ST%\Status_L8n2_%%N.txt" echo Status_L8n2_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_L8n2_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_L8n2_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 KostenCheck (K1-K6 im Bild gleich?)
set "L=%ST%\Status_L8n2_2.txt"
set "N=2 KostenCheck (K1-K6 im Bild gleich?)"
set "C=%R% -Djava.awt.headless=true -Dkosten.ohne10=an com.dan.lauf.demo.KostenCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E2=%E%"

popd
set "L=%ST%\Status_L8n2_13.txt"
copy /y "%RE%\docs\status\L8n_Kosten_Bild.md" "%ST%\L8n2_Kosten_Bild.md" >>"%L%" 2>&1
copy /y "%RE%\docs\status\L8n_*.png" "%ST%\" >>"%L%" 2>&1
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar
>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (KostenCheck %E2%)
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
