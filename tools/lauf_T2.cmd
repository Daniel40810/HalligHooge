@echo off
rem T2 (Werkbuch HalligHooge 190, F314 B, F315 A, F316 A): Schiffe und Tonnen in der Minikarte - erkennen und ansteuern.
rem Schritte: 1 bauen (mit Abbild); 2 MinikarteCheck (Bilder T2_*, dazu Vorschaubilder trawler und bord_trawler);
rem 3 EinblendungCheck (wie bisher); 4 SteuerhausCheck; 5 bauen (Abbild mit den neuen Vorschaubildern).
rem Ausgaben: HalligHooge\docs\status\Status_T2_*.txt, T2_*.png, src\szenen\vorschau\ansicht_trawler.png, ansicht_bord_trawler.png
rem Erwartete Dauer: rund 25 min. Kein Fenster. Netz: keins.
rem Sicherung vorher: Renderer\_to_delete\vorT2, Steuerhaus\_to_delete\vorT2, HalligHooge\_to_delete\vorT2.
rem Anhalten zwischen zwei Schritten: eine Datei STOPP.txt neben dieses Skript legen.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "ST=%HH%\docs\status"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar"
set "J=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\HalligHooge.jar"

if not exist "%ST%" mkdir "%ST%"
set "UE=%ST%\Status_T2_.txt"
set "E=0"
>"%UE%" echo Lauf T2 (Minikarte mit Schiffen), gestartet %DATE% %TIME%
for %%N in (1 2 3 4 5) do >"%ST%\Status_T2_%%N.txt" echo Status_T2_%%N

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_T2_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

rem ---------------------------------------------------------------- 2 MinikarteCheck
set "L=%ST%\Status_T2_2.txt"
set "N=2 MinikarteCheck (Schiffe und Tonnen, Vorschaubilder)"
set "C=%J% com.dan.steuerhaus.demo.MinikarteCheck --manifest src\szenen\Hooge.steuerhaus --bilder docs\status --vorschau"
call :lauf
set "E2=%E%"
set "E=0"

rem ---------------------------------------------------------------- 3 EinblendungCheck
set "L=%ST%\Status_T2_3.txt"
set "N=3 EinblendungCheck (wie bisher)"
set "C=%J% com.dan.steuerhaus.demo.EinblendungCheck --manifest src\szenen\Hooge.steuerhaus --bilder docs\status"
call :lauf
set "E3=%E%"
set "E=0"

rem ---------------------------------------------------------------- 4 SteuerhausCheck
set "L=%ST%\Status_T2_4.txt"
set "N=4 SteuerhausCheck (Manifest, Katalog, Pakete)"
set "C=%J% com.dan.steuerhaus.demo.SteuerhausCheck --manifest src\szenen\Hooge.steuerhaus --quellen ..\Steuerhaus\src --bilder docs\status"
call :lauf
set "E4=%E%"
set "E=0"

rem ---------------------------------------------------------------- 5 Bauen (das Abbild mit den neuen Vorschaubildern)
set "L=%ST%\Status_T2_5.txt"
set "N=5 Bauen (Abbild mit den Vorschaubildern)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
set "E5=%E%"
set "E=0"

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Minikarte %E2%, Einblendung %E3%, Steuerhaus %E4%, Bauen %E5%)
echo.
echo Fertig. Uebersicht: %UE%
timeout /t 30 >nul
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
