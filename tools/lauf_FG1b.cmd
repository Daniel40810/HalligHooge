@echo off
rem FG1b (Werkbuch HalligHooge 193): Nacharbeit aus Lauf FG1 - GehblickCheck (Grenze "3 s gehen" richtig, Klinker im
rem steilen Blick), die Ansicht "Zu Fuss auf der Hanswarft" schaut den Klinkerweg entlang statt auf eine Hauswand,
rem Hinweis mit den Tasten auch bei einer Ansicht zu Fuss und bei hohem Zeitraffer.
rem Schritte: 0 die App schliessen; 1 bauen (mit Abbild); 4 GehblickCheck; 5 SteuerhausCheck; 6 Vorschaubild der Ansicht;
rem 7 Abbild; 8 Ausgaben; 9 die App.
rem Ausgaben: HalligHooge\docs\status\Status_FG1b_*.txt, FG1_Blick_*.png
rem Erwartete Dauer: rund 5 min. Sicherung vorher: jeweils _to_delete\vorFG1.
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
set "UE=%ST%\Status_FG1b_.txt"
set "E=0"
>"%UE%" echo Lauf FG1b (zu Fuss: Nacharbeit aus Lauf FG1), gestartet %DATE% %TIME%
for %%N in (0 1 4 5 6 7 8) do >"%ST%\Status_FG1b_%%N.txt" echo Status_FG1b_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_FG1b_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_FG1b_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 4 GehblickCheck (Renderer, mit der Karte)
set "L=%ST%\Status_FG1b_4.txt"
set "N=4 GehblickCheck (Bild ohne Gehen wie vorher, Landunter, der steile Blick)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.GehblickCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E4=%E%"
popd

rem ---------------------------------------------------------------- 5 SteuerhausCheck
set "L=%ST%\Status_FG1b_5.txt"
set "N=5 SteuerhausCheck (Manifest, Katalog, Pakete, Zu Fuss)"
set "C=%J% com.dan.steuerhaus.demo.SteuerhausCheck --manifest src\szenen\Hooge.steuerhaus --quellen ..\Steuerhaus\src --bilder docs\status"
call :lauf
set "E5=%E%"

rem ---------------------------------------------------------------- 6 Vorschaubilder der Ansichten zu Fuss
set "L=%ST%\Status_FG1b_6.txt"
set "N=6 Vorschaubild (Zu Fuss auf der Hanswarft)"
set "C=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -Dvorschau.nur=ansicht_fuss_hanswarft -jar dist\HalligHooge.jar --vorschau"
call :lauf
set "E6=%E%"

rem ---------------------------------------------------------------- 7 Abbild mit den neuen Vorschaubildern
set "L=%ST%\Status_FG1b_7.txt"
set "N=7 Abbild mit den neuen Vorschaubildern"
set "C=call "%HH%\tools\abbild.cmd" "" still"
call :lauf
set "E7=%E%"

rem ---------------------------------------------------------------- 8 Ausgaben
set "L=%ST%\Status_FG1b_8.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  8 Ausgaben
if exist "%RE%\docs\status\FG1_Gang.md" copy /y "%RE%\docs\status\FG1_Gang.md" "%ST%\FG1_Gang.md" >>"%L%" 2>&1
if exist "%RE%\docs\status\FG1_Gehwelt.md" copy /y "%RE%\docs\status\FG1_Gehwelt.md" "%ST%\FG1_Gehwelt.md" >>"%L%" 2>&1
copy /y "%RE%\docs\status\FG1_*.png" "%ST%\" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   8 Ausgaben

rem ---------------------------------------------------------------- 9 App
>>"%UE%" echo [%DATE% %TIME%] Start  9 App HalligHooge (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Gehblick %E4%, Steuerhaus %E5%, Vorschau %E6%, Abbild %E7%)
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
