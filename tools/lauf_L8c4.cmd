@echo off
rem L8c4 (Seegang Werkbuch 120): S10c, vierter Lauf (Endstand): Kosten (naesse.glsl ohne Reihungen, Glanz ab 3 %, Auflauf nur ueber dem Ruhewasser), Film im Tal vor der Kante des Japsands. S10c - Film im Tal (Wasser, A46) und Naesse mit Gedaechtnis (core.szene.Naesse,
rem core/gpu/naesse.glsl, lauf.Naessefeld, render.terrain.Naessebild): seit wann trocken aus 13 Staenden zurueck,
rem Sickerflaeche, Kapillarsaum, Trocknen nach Penman, Albedo nass nach Lekner und Dorf, Pfuetzen in Senken, Gras.
rem Schritte: 0 die App schliessen; 1 bauen (mit Abbild); 2 NaesseCheck (Formeln, Testwelt, Karte gegen Prozessor,
rem im Bild: Feld, bitgleich, Film im Tal, Befund B19, Landunter, Kosten 1080p); 3 UferbandCheck (S10b haelt noch);
rem 4 SteuerhausCheck; 5 Ausgaben; 6 die App.
rem Ausgaben: HalligHooge\docs\status\Status_L8c4_*.txt, S10c_Naesse.md, S10c_*.png, S10b_*.png
rem Erwartete Dauer: rund 15 min. Sicherung vorher: _to_delete\vorS10c.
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
set "UE=%ST%\Status_L8c4_.txt"
set "E=0"
>"%UE%" echo Lauf L8c4 (S10c Naesse), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4 5) do >"%ST%\Status_L8c4_%%N.txt" echo Status_L8c4_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_L8c4_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_L8c4_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 NaesseCheck (Renderer, alle Teile)
set "L=%ST%\Status_L8c4_2.txt"
set "N=2 NaesseCheck (Formeln, Testwelt, Karte, im Bild, Kosten)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.NaesseCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E2=%E%"

rem ---------------------------------------------------------------- 3 UferbandCheck (S10b, ob alles noch haelt)
set "L=%ST%\Status_L8c4_3.txt"
set "N=3 UferbandCheck (S10b mit S10c)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.UferbandCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E3=%E%"
popd

rem ---------------------------------------------------------------- 4 SteuerhausCheck
set "L=%ST%\Status_L8c4_4.txt"
set "N=4 SteuerhausCheck (Manifest, Katalog, Pakete)"
set "C=%J% com.dan.steuerhaus.demo.SteuerhausCheck --manifest src\szenen\Hooge.steuerhaus --quellen ..\Steuerhaus\src --bilder docs\status"
call :lauf
set "E4=%E%"

rem ---------------------------------------------------------------- 5 Ausgaben
set "L=%ST%\Status_L8c4_5.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  5 Ausgaben
if exist "%RE%\docs\status\S10c_Naesse.md" copy /y "%RE%\docs\status\S10c_Naesse.md" "%ST%\S10c_Naesse.md" >>"%L%" 2>&1
if exist "%RE%\docs\status\S10b_Uferband.md" copy /y "%RE%\docs\status\S10b_Uferband.md" "%ST%\S10b_Uferband.md" >>"%L%" 2>&1
copy /y "%RE%\docs\status\S10c_*.png" "%ST%\" >>"%L%" 2>&1
copy /y "%RE%\docs\status\S10b_*.png" "%ST%\" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   5 Ausgaben

rem ---------------------------------------------------------------- 6 App
>>"%UE%" echo [%DATE% %TIME%] Start  6 App HalligHooge (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Naesse %E2%, Uferband %E3%, Steuerhaus %E4%)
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
