@echo off
rem FG1 (Werkbuch HalligHooge 192/193): zu Fuss ueber die Hallig - der Fussgaenger als Kamera (lauf.Gehblick), das Gehen
rem als Paket (physics.gang), Befehl "Zu Fuss" (Taste G) im Steuerhaus, fuenf Ansichten "Zu Fuss".
rem Schritte: 0 die App HalligHooge schliessen; 1 bauen (Renderer, Steuerhaus, HalligHooge, Abbild); 2 GangCheck (Gehen
rem ohne Gebiet); 3 GehweltCheck (im Gebiet: Rundgang zu Fuss, Bruecken, Haeuser, Wasser, Graeben); 4 GehblickCheck (mit
rem der Karte: Bild ohne Gehen wie vorher, im Landunter ins Wasser, der steile Blick vor die Fuesse); 5 SteuerhausCheck;
rem 6 Vorschaubilder der fuenf Ansichten zu Fuss; 7 Abbild mit den neuen Vorschaubildern; 8 Ausgaben; 9 die App.
rem Ausgaben: HalligHooge\docs\status\Status_FG1_*.txt, FG1_Gang.md, FG1_Gehwelt.md, FG1_Blick_*.png
rem Erwartete Dauer: rund 12 min. Sicherung vorher: jeweils _to_delete\vorFG1.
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
set "UE=%ST%\Status_FG1_.txt"
set "E=0"
>"%UE%" echo Lauf FG1 (zu Fuss ueber die Hallig), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4 5 6 7 8) do >"%ST%\Status_FG1_%%N.txt" echo Status_FG1_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_FG1_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_FG1_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 GangCheck (Renderer, ohne Gebiet)
set "L=%ST%\Status_FG1_2.txt"
set "N=2 GangCheck (Tempo, Hang, Auge, Haus, Wasser, Kopfbewegung)"
set "C=%R% -Djava.awt.headless=true com.dan.physics.gang.demo.GangCheck"
call :lauf
set "E2=%E%"

rem ---------------------------------------------------------------- 3 GehweltCheck (Renderer, im Gebiet, ohne Karte)
set "L=%ST%\Status_FG1_3.txt"
set "N=3 GehweltCheck (Rundgang zu Fuss, Bruecken, Haeuser, Wasser, Graeben, Gehblick)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.GehweltCheck --gebiet %HH%\daten\gebiet --weg %HH%\src\szenen\rundgang\warften.weg"
call :lauf
set "E3=%E%"

rem ---------------------------------------------------------------- 4 GehblickCheck (Renderer, mit der Karte)
set "L=%ST%\Status_FG1_4.txt"
set "N=4 GehblickCheck (Bild ohne Gehen wie vorher, Landunter, der steile Blick)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.GehblickCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E4=%E%"
popd

rem ---------------------------------------------------------------- 5 SteuerhausCheck
set "L=%ST%\Status_FG1_5.txt"
set "N=5 SteuerhausCheck (Manifest, Katalog, Pakete, Zu Fuss)"
set "C=%J% com.dan.steuerhaus.demo.SteuerhausCheck --manifest src\szenen\Hooge.steuerhaus --quellen ..\Steuerhaus\src --bilder docs\status"
call :lauf
set "E5=%E%"

rem ---------------------------------------------------------------- 6 Vorschaubilder der Ansichten zu Fuss
set "L=%ST%\Status_FG1_6.txt"
set "N=6 Vorschaubilder (nur die fuenf Ansichten zu Fuss)"
set "C=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -Dvorschau.nur=ansicht_fuss_anleger,ansicht_fuss_hanswarft,ansicht_fuss_kirchwarft,ansicht_fuss_westspitze,ansicht_fuss_landunter -jar dist\HalligHooge.jar --vorschau"
call :lauf
set "E6=%E%"

rem ---------------------------------------------------------------- 7 Abbild mit den neuen Vorschaubildern
set "L=%ST%\Status_FG1_7.txt"
set "N=7 Abbild mit den neuen Vorschaubildern"
set "C=call "%HH%\tools\abbild.cmd" "" still"
call :lauf
set "E7=%E%"

rem ---------------------------------------------------------------- 8 Ausgaben
set "L=%ST%\Status_FG1_8.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  8 Ausgaben
if exist "%RE%\docs\status\FG1_Gang.md" copy /y "%RE%\docs\status\FG1_Gang.md" "%ST%\FG1_Gang.md" >>"%L%" 2>&1
if exist "%RE%\docs\status\FG1_Gehwelt.md" copy /y "%RE%\docs\status\FG1_Gehwelt.md" "%ST%\FG1_Gehwelt.md" >>"%L%" 2>&1
copy /y "%RE%\docs\status\FG1_*.png" "%ST%\" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   8 Ausgaben

rem ---------------------------------------------------------------- 9 App
>>"%UE%" echo [%DATE% %TIME%] Start  9 App HalligHooge (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Gang %E2%, Gehwelt %E3%, Gehblick %E4%, Steuerhaus %E5%, Vorschau %E6%, Abbild %E7%)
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
