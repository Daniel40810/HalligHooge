@echo off
rem WSF26c (Werkbuch Wellenstudio 17, WSF47-51 A): keine Krause beim Schwallbrecher; Kaemme ab 0,15 m (L-2 vollstaendig:
rem erreicht die Spitze den Trog?); Spitze laengs des Kamms gestreut und ausgefranst; WSF50: Raender des Fensters ins
rem markierte Bild, dunkle Bildpunkte auf dem Wasser verortet, Bild ohne Loeser im Wasser der App; WSF51: Weiss im Bild
rem ueber dem Fenster ohne/mit Studio, Schaum am Rand aus den Feldern.
rem Schritte: 0 App schliessen; 1 bauen; 2 StudioBilder Wellen 4 mit Bildfolge der Lippe; 3 StudioFensterCheck; 5 die App.
rem Ausgaben: HalligHooge\docs\status\Status_WSF26c_*.txt, Bilder und Attest in HalligHooge\docs\status\wellenstudio\WSF26c.
rem Erwartete Dauer: rund 33 min. Bitte nichts am PC tun, bis die App offen ist.
rem Anhalten zwischen zwei Schritten: eine Datei STOPP.txt neben dieses Skript legen.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "SH=%P%\Steuerhaus"
set "ST=%HH%\docs\status"
set "WS=%ST%\wellenstudio\WSF26c"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar"

if not exist "%ST%" mkdir "%ST%"
if not exist "%WS%" mkdir "%WS%"
set "UE=%ST%\Status_WSF26c_.txt"
set "E=0"
>"%UE%" echo Lauf WSF26c (Lippe: WSF47-51), gestartet %DATE% %TIME%
for %%N in (0 1 2 3) do >"%ST%\Status_WSF26c_%%N.txt" echo Status_WSF26c_%%N

rem ---------------------------------------------------------------- 0 App und Studio schliessen
set "L=%ST%\Status_WSF26c_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and ($_.MainWindowTitle -like '*Hooge*' -or $_.MainWindowTitle -like 'Wellenstudio*')) }); 'offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_WSF26c_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

rem ---------------------------------------------------------------- 2 StudioBilder Wellen 4
set "L=%ST%\Status_WSF26c_2.txt"
set "N=2 StudioBilder Wellen 4 (768 x 512 zu 0,5 m, Vorlauf 180 s), Bildfolge der Lippe"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WSF26c_ -Dstudio.brechen=3 -Dstudio.lippenfolge=0.3,0.5,0.7,0.9 com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 3"
call :lauf
set "E2=%E%"
popd

rem ---------------------------------------------------------------- 3 StudioFensterCheck
set "L=%ST%\Status_WSF26c_3.txt"
set "N=3 StudioFensterCheck (Japsand, Westspitze, Hanswarft, Japsand-Rand), Lippe L-1 bis L-6, WSF50, WSF51"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.StudioFensterCheck --szenen %HH%\src\szenen\Hooge.szenen --aus %WS%"
call :lauf
set "E3=%E%"
popd

rem ---------------------------------------------------------------- 5 App mit dem Studio
>>"%UE%" echo [%DATE% %TIME%] Start  5 App HalligHooge mit dem Studio, Szenario Xaver (Fenster bleibt offen)
start "HalligHooge" java %U% -Dstudio=an --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar --szenen src\szenen\Hooge.szenen --szenario xaver --arbeitsbereich studio

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (StudioBilder %E2%, StudioFensterCheck %E3%)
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
