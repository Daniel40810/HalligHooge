@echo off
rem L8p (Seegang Werkbuch 131): SF216 A - Reichweite von S10 (ganz, 300 m, 150 m) im Wechsel und im Bild; K7 zurueck. App 2.22.
rem Schritte: 0 App schliessen; 1 bauen; 2 Pause 15 min (der Rechner kuehlt ab, B43); 3 SeegangAbnahme (zuerst, kuehl);
rem 4 KostenCheck (Reichweite im Bild); 5 WaterCheck; 6 BildCheck; 7 SpurenCheck; 8 NaesseCheck; 9 UferbandCheck; 10 FrontCheck;
rem 11 KostenDiagnose (R300, R150 im Wechsel, Bilder je Ansicht); 13 Ausgaben; 14 App. Rund 70 min. Bitte nichts am PC tun.
rem Sicherung: _to_delete\vorL8p (HalligHooge und Renderer).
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
set "UE=%ST%\Status_L8p_.txt"
set "E=0"
>"%UE%" echo Lauf L8p (SF216 A: Reichweite von S10), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4 5 6 7 8 9 10 11 12 13) do >"%ST%\Status_L8p_%%N.txt" echo Status_L8p_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_L8p_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_L8p_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 Pause 15 min (abkuehlen)
set "L=%ST%\Status_L8p_2.txt"
set "N=2 Pause 15 min (abkuehlen)"
set "C=powershell -NoProfile -Command Start-Sleep -Seconds 900"
call :lauf
set "E2=%E%"

rem ---------------------------------------------------------------- 3 SeegangAbnahme (zuerst nach der Pause; Reichweite ganz)
set "L=%ST%\Status_L8p_3.txt"
set "N=3 SeegangAbnahme (zuerst nach der Pause; Reichweite ganz)"
set "C=%R% com.dan.lauf.demo.SeegangAbnahme --szenen %HH%\src\szenen\Hooge.szenen --aus S10R"
call :lauf
set "E3=%E%"

rem ---------------------------------------------------------------- 4 KostenCheck (Reichweite im Bild)
set "L=%ST%\Status_L8p_4.txt"
set "N=4 KostenCheck (Reichweite im Bild)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.KostenCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E4=%E%"

rem ---------------------------------------------------------------- 5 WaterCheck
set "L=%ST%\Status_L8p_5.txt"
set "N=5 WaterCheck"
set "C=%R% -Djava.awt.headless=true com.dan.render.water.demo.WaterCheck"
call :lauf
set "E5=%E%"

rem ---------------------------------------------------------------- 6 BildCheck (ohne Attest)
set "L=%ST%\Status_L8p_6.txt"
set "N=6 BildCheck (ohne Attest)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.BildCheck --ohne-attest"
call :lauf
set "E6=%E%"

rem ---------------------------------------------------------------- 7 SpurenCheck
set "L=%ST%\Status_L8p_7.txt"
set "N=7 SpurenCheck"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.SpurenCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E7=%E%"

rem ---------------------------------------------------------------- 8 NaesseCheck
set "L=%ST%\Status_L8p_8.txt"
set "N=8 NaesseCheck"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.NaesseCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E8=%E%"

rem ---------------------------------------------------------------- 9 UferbandCheck
set "L=%ST%\Status_L8p_9.txt"
set "N=9 UferbandCheck"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.UferbandCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E9=%E%"

rem ---------------------------------------------------------------- 10 FrontCheck
set "L=%ST%\Status_L8p_10.txt"
set "N=10 FrontCheck"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.FrontCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E10=%E%"

rem ---------------------------------------------------------------- 11 KostenDiagnose (Reichweite 300 und 150 m im Wechsel)
set "L=%ST%\Status_L8p_11.txt"
set "N=11 KostenDiagnose (Reichweite 300 und 150 m im Wechsel)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.KostenDiagnose --szenen %HH%\src\szenen\Hooge.szenen --aus L8p --varianten R300,R150 --bilder-reichweite"
call :lauf
set "E11=%E%"

popd

rem ---------------------------------------------------------------- 13 Ausgaben
set "L=%ST%\Status_L8p_13.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  13 Ausgaben
for %%F in (L8p_Kosten.md L8p_Kosten.csv S10R_Abnahme.md P6_Wasser.md S10d_Spuren.md S10c_Naesse.md S10b_Uferband.md L8f_Front.md K1_Bild.md) do if exist "%RE%\docs\status\%%F" copy /y "%RE%\docs\status\%%F" "%ST%\%%F" >>"%L%" 2>&1
copy /y "%RE%\docs\status\L8p_*.png" "%ST%\" >>"%L%" 2>&1
copy /y "%RE%\docs\status\L8n_Kosten_Bild.md" "%ST%\L8p_Kosten_Bild.md" >>"%L%" 2>&1
copy /y "%RE%\docs\status\L8n_K*.png" "%ST%\" >>"%L%" 2>&1
copy /y "%RE%\docs\status\S10R_*_*.png" "%ST%\" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   13 Ausgaben

rem ---------------------------------------------------------------- 14 App
>>"%UE%" echo [%DATE% %TIME%] Start  14 App HalligHooge (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Abnahme %E3%, KostenCheck %E4%, Water %E5%, Bild %E6%, Spuren %E7%, Naesse %E8%, Uferband %E9%, Front %E10%, KostenDiagnose %E11%)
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
