@echo off
rem Wetter W6d (Wetter Werkbuch 9): die zwei offenen Punkte nach W6c (Daniel 01.12.2026, 12:42 "Los!") -
rem (1) die Windrippel quer zum Wind der Szene (Gelaendebild.wind: folgt ihm ab 5 m/s, Zeitkonstante 1 h; Kopf sandWind);
rem (2) die Referenzpruefung mit der Nahstruktur des Sands: Ansichten 1 (Westspitze, Niedrigwasser) und 4 (Abendsonne,
rem Suedwestdeich), Gestalt aus wie P12c, einmal mit Sand, einmal mit -Dlauf.sand=aus (der Stand vor W6b) zum Vergleich.
rem Schritte: 0 offene Wetterbuehne beenden, die App HalligHooge schliessen; 1 bauen (Renderer, Steuerhaus, HalligHooge,
rem Abbild); 2 BlickBefund (Sand, Windrippel West gegen Nord, Regel); 3 ReferenzCheck mit Sand; 4 ReferenzCheck ohne
rem Sand; 5 Vorschaubilder; 7 Abbild mit den neuen Vorschaubildern; 8 Ausgaben; 9 die App HalligHooge.
rem Ausgaben: HalligHooge\docs\status\Status_WetterW6d_*.txt, W6d_Referenz_Sand.md, W6d_Referenz_ohneSand.md, W6_*.png
rem Erwartete Dauer: rund 40 min (die Referenz je Lauf rund 14 min). Sicherung vorher: jeweils _to_delete\vorWetterW6d.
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
set "D=D:\Daten\HalligHooge"
set "RA=com.dan.lauf.demo.ReferenzCheck --gebiet %D%\gebiet --archiv %D%\_p8c\archiv --archiv-ruhig %D%\_p8c\archiv_ruhig --pfade 256 --nur 14"
set "RJ=--enable-native-access=ALL-UNNAMED -Xmx16g -cp dist\Renderer.jar"

if not exist "%ST%" mkdir "%ST%"
set "UE=%ST%\Status_WetterW6d_.txt"
set "E=0"
>"%UE%" echo Lauf W6d (Wetter: Windrippel, Referenzpruefung), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4 5 6 7 8) do >"%ST%\Status_WetterW6d_%%N.txt" echo Status_WetterW6d_%%N

rem ---------------------------------------------------------------- 0 Buehne und App schliessen
set "L=%ST%\Status_WetterW6d_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 Wetterbuehne beenden, App schliessen
powershell -NoProfile -Command "$p = @(Get-CimInstance Win32_Process | Where-Object { $_.Name -like 'java*.exe' -and $_.CommandLine -like '*com.dan.lauf.demo.WetterBuehne*' }); 'Wetterbuehnen offen: ' + $p.Count; foreach ($x in $p) { Stop-Process -Id $x.ProcessId -Force; 'beendet: ' + $x.ProcessId }; $a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_WetterW6d_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 BlickBefund (Renderer)
set "L=%ST%\Status_WetterW6d_2.txt"
set "N=2 BlickBefund (Nahstruktur des Sands, Windrippel quer zum Wind)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.BlickBefund"
call :lauf
set "E2=%E%"


rem ---------------------------------------------------------------- 3 ReferenzCheck mit Sand
set "L=%ST%\Status_WetterW6d_3.txt"
set "N=3 ReferenzCheck Ansichten 1 und 4, Gestalt aus, mit der Nahstruktur des Sands"
set "C=java %U% -Dlauf.gestalt=aus %RJ% %RA% --name W6d_Referenz_Sand"
call :lauf
set "E3=%E%"

rem ---------------------------------------------------------------- 4 ReferenzCheck ohne Sand (der Stand vor W6b)
set "L=%ST%\Status_WetterW6d_4.txt"
set "N=4 ReferenzCheck Ansichten 1 und 4, Gestalt aus, ohne die Nahstruktur des Sands"
set "C=java %U% -Dlauf.gestalt=aus -Dlauf.sand=aus %RJ% %RA% --name W6d_Referenz_ohneSand"
call :lauf
set "E4R=%E%"
popd

rem ---------------------------------------------------------------- 5 Vorschaubilder mit Wetter
set "L=%ST%\Status_WetterW6d_5.txt"
set "N=5 Vorschaubilder (--vorschau; Szenarien mit ihrem Wetter, Ansichten ohne)"
set "C=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar --vorschau"
call :lauf
set "E4=%E%"


rem ---------------------------------------------------------------- 7 Abbild mit den neuen Vorschaubildern
set "L=%ST%\Status_WetterW6d_7.txt"
set "N=7 Abbild mit den neuen Vorschaubildern"
set "C=call "%HH%\tools\abbild.cmd" "" still"
call :lauf
set "E7=%E%"

rem ---------------------------------------------------------------- 8 Ausgaben
set "L=%ST%\Status_WetterW6d_8.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  8 Ausgaben
if exist "%RE%\docs\status\W2_Wetterbild.md" copy /y "%RE%\docs\status\W2_Wetterbild.md" "%ST%\W2_Wetterbild.md" >>"%L%" 2>&1
if exist "%RE%\docs\status\W4_WetterApp.md" copy /y "%RE%\docs\status\W4_WetterApp.md" "%ST%\W4_WetterApp.md" >>"%L%" 2>&1
copy /y "%RE%\docs\status\W2_*.png" "%ST%\" >>"%L%" 2>&1
copy /y "%RE%\docs\status\W4_*.png" "%ST%\" >>"%L%" 2>&1
copy /y "%RE%\docs\status\W6_*.png" "%ST%\" >>"%L%" 2>&1
copy /y "%RE%\docs\status\W6d_Referenz*.*" "%ST%\" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   8 Ausgaben

rem ---------------------------------------------------------------- 9 App
>>"%UE%" echo [%DATE% %TIME%] Start  9 App HalligHooge (Startseite mit dem Katalog) (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (BlickBefund %E2%, Referenz mit Sand %E3%, ohne Sand %E4R%, Vorschau %E4%, Abbild %E7%)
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
