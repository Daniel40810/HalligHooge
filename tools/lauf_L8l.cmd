@echo off
rem L8l (Seegang Werkbuch 127): SF209 A - S10 abgenommen. Kosten der Naesse jetzt bis 1,5 ms (NaesseCheck), dazu die
rem Abnahme der Bildrate wie in S9 (SeegangAbnahme --aus S10), zum Vergleich mit L7m (S9m_Abnahme.md): braucht die
rem Bildrate am PC den Schritt A48? Schritte: 0 App schliessen; 1 bauen; 2 NaesseCheck; 3 SeegangAbnahme; 6 Ausgaben; 7 App.
rem Erwartete Dauer rund 20 min (Bau 2,5, NaesseCheck 2,5, Abnahme 12 bis 16). Bitte waehrend der Messung nichts am PC tun.
rem Sicherung vorher: _to_delete\vorL8l.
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
set "UE=%ST%\Status_L8l_.txt"
set "E=0"
>"%UE%" echo Lauf L8l (SF209 A: NaesseCheck bis 1,5 ms, Abnahme der Bildrate mit S10), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4 5 6) do >"%ST%\Status_L8l_%%N.txt" echo Status_L8l_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_L8l_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_L8l_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 NaesseCheck (S10c mit S10d, Kosten bis 1,5 ms)
set "L=%ST%\Status_L8l_2.txt"
set "N=2 NaesseCheck (S10c mit S10d, Kosten A48 bis 1,5 ms)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.NaesseCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E2=%E%"

rem ---------------------------------------------------------------- 3 SeegangAbnahme (Bildrate je Stufe mit S10)
set "L=%ST%\Status_L8l_3.txt"
set "N=3 SeegangAbnahme (Bildrate je Stufe mit S10, wie L7m)"
set "C=%R% com.dan.lauf.demo.SeegangAbnahme --szenen %HH%\src\szenen\Hooge.szenen --aus S10"
call :lauf
set "E3=%E%"

set "E4=-"
set "E5=-"
popd

rem ---------------------------------------------------------------- 6 Ausgaben
set "L=%ST%\Status_L8l_6.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  6 Ausgaben
if exist "%RE%\docs\status\S10c_Naesse.md" copy /y "%RE%\docs\status\S10c_Naesse.md" "%ST%\S10c_Naesse.md" >>"%L%" 2>&1
if exist "%RE%\docs\status\S10_Abnahme.md" copy /y "%RE%\docs\status\S10_Abnahme.md" "%ST%\S10_Abnahme.md" >>"%L%" 2>&1
copy /y "%RE%\docs\status\S10_*_*.png" "%ST%\" >>"%L%" 2>&1
copy /y "%RE%\docs\status\S10c_*.png" "%ST%\" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   6 Ausgaben

rem ---------------------------------------------------------------- 7 App
>>"%UE%" echo [%DATE% %TIME%] Start  7 App HalligHooge (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Naesse %E2%, Abnahme %E3%)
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
