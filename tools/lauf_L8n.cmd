@echo off
rem L8n (Seegang Werkbuch 129): SF213 A / SF214 A - Schritt Kosten nach S10, K1-K6 gebaut. App 2.20.
rem Schritte: 0 App schliessen; 1 bauen; 2 KostenCheck (Bild gleich?); 3 SeegangAbnahme (Bildrate, wie L8l); 4 WaterCheck;
rem 5 BildCheck; 6 SpurenCheck; 7 NaesseCheck; 8 UferbandCheck; 9 FrontCheck; 10 GespannBildCheck; 11 GespanneCheck;
rem 12 KostenDiagnose (Ersparnis je Schritt im Wechsel); 13 Ausgaben; 14 App.
rem Erwartete Dauer rund 75 min (Bau 4, KostenCheck 3, Abnahme 15, Pruefungen 15, KostenDiagnose 30). Bitte waehrend der
rem Messungen (Schritte 3 und 12) nichts am PC tun. Sicherung vorher: _to_delete\vorL8n.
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
set "UE=%ST%\Status_L8n_.txt"
set "E=0"
>"%UE%" echo Lauf L8n (SF213 A: Schritt Kosten K1-K6), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4 5 6 7 8 9 10 11 12 13) do >"%ST%\Status_L8n_%%N.txt" echo Status_L8n_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_L8n_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_L8n_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 KostenCheck (K1-K6 im Bild gleich?)
set "L=%ST%\Status_L8n_2.txt"
set "N=2 KostenCheck (K1-K6 im Bild gleich?)"
set "C=%R% -Djava.awt.headless=true -Dkosten.ohne10=an com.dan.lauf.demo.KostenCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E2=%E%"

rem ---------------------------------------------------------------- 3 SeegangAbnahme (Bildrate je Stufe nach K1-K6, wie L8l)
set "L=%ST%\Status_L8n_3.txt"
set "N=3 SeegangAbnahme (Bildrate je Stufe nach K1-K6, wie L8l)"
set "C=%R% com.dan.lauf.demo.SeegangAbnahme --szenen %HH%\src\szenen\Hooge.szenen --aus S10K"
call :lauf
set "E3=%E%"

rem ---------------------------------------------------------------- 4 WaterCheck (render.water)
set "L=%ST%\Status_L8n_4.txt"
set "N=4 WaterCheck (render.water)"
set "C=%R% -Djava.awt.headless=true com.dan.render.water.demo.WaterCheck"
call :lauf
set "E4=%E%"

rem ---------------------------------------------------------------- 5 BildCheck (ohne Attest)
set "L=%ST%\Status_L8n_5.txt"
set "N=5 BildCheck (ohne Attest)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.BildCheck --ohne-attest"
call :lauf
set "E5=%E%"

rem ---------------------------------------------------------------- 6 SpurenCheck (S10d)
set "L=%ST%\Status_L8n_6.txt"
set "N=6 SpurenCheck (S10d)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.SpurenCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E6=%E%"

rem ---------------------------------------------------------------- 7 NaesseCheck (S10c)
set "L=%ST%\Status_L8n_7.txt"
set "N=7 NaesseCheck (S10c)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.NaesseCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E7=%E%"

rem ---------------------------------------------------------------- 8 UferbandCheck (S10b)
set "L=%ST%\Status_L8n_8.txt"
set "N=8 UferbandCheck (S10b)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.UferbandCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E8=%E%"

rem ---------------------------------------------------------------- 9 FrontCheck (Teile 1-3)
set "L=%ST%\Status_L8n_9.txt"
set "N=9 FrontCheck (Teile 1-3)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.FrontCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E9=%E%"

rem ---------------------------------------------------------------- 10 GespannBildCheck (K1 Gespann im Bild)
set "L=%ST%\Status_L8n_10.txt"
set "N=10 GespannBildCheck (K1 Gespann im Bild)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.GespannBildCheck"
call :lauf
set "E10=%E%"

rem ---------------------------------------------------------------- 11 GespanneCheck (Kutschen in der Buehne)
set "L=%ST%\Status_L8n_11.txt"
set "N=11 GespanneCheck (Kutschen in der Buehne)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.GespanneCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E11=%E%"

rem ---------------------------------------------------------------- 12 KostenDiagnose (Ersparnis je Schritt im Wechsel)
set "L=%ST%\Status_L8n_12.txt"
set "N=12 KostenDiagnose (Ersparnis je Schritt im Wechsel)"
set "C=%R% -Dkosten.ohne10=an com.dan.lauf.demo.KostenDiagnose --szenen %HH%\src\szenen\Hooge.szenen --aus L8n --varianten ALT_K1,ALT_K2,ALT_K3,ALT_K5,OHNE_TIEFE,OHNE_S10,OHNE_S10_UEBERSETZT"
call :lauf
set "E12=%E%"

popd

rem ---------------------------------------------------------------- 13 Ausgaben
set "L=%ST%\Status_L8n_13.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  13 Ausgaben
for %%F in (L8n_Kosten_Bild.md L8n_Kosten.md L8n_Kosten.csv S10K_Abnahme.md P6_Wasser.md S10d_Spuren.md S10c_Naesse.md S10b_Uferband.md L8f_Front.md K1_Bild.md) do if exist "%RE%\docs\status\%%F" copy /y "%RE%\docs\status\%%F" "%ST%\%%F" >>"%L%" 2>&1
copy /y "%RE%\docs\status\L8n_*.png" "%ST%\" >>"%L%" 2>&1
copy /y "%RE%\docs\status\S10K_*_*.png" "%ST%\" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   13 Ausgaben

rem ---------------------------------------------------------------- 14 App
>>"%UE%" echo [%DATE% %TIME%] Start  14 App HalligHooge (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (KostenCheck %E2%, Abnahme %E3%, Water %E4%, Bild %E5%, Spuren %E6%, Naesse %E7%, Uferband %E8%, Front %E9%, GespannBild %E10%, Gespanne %E11%, KostenDiagnose %E12%)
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
