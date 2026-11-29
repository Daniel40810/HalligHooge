@echo off
rem T2c (Werkbuch HalligHooge 191): Klick in die Minikarte, auf einen Ortsnamen oder ein Lesezeichen verlaesst den Blick vom Bock oder an Bord.
rem Schritte: 1 bauen (mit Abbild); 4 SteuerhausCheck. Vorher die App schliessen.
rem Ausgaben: HalligHooge\docs\status\Status_T2c_*.txt
rem Erwartete Dauer: rund 5 min. Kein Fenster. Netz: keins.
rem Sicherung vorher: Renderer\_to_delete\vorT2, Steuerhaus\_to_delete\vorT2c.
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
set "UE=%ST%\Status_T2c_.txt"
set "E=0"
>"%UE%" echo Lauf T2c (Flug verlaesst den Bock), gestartet %DATE% %TIME%
for %%N in (1 2 3 4 5) do >"%ST%\Status_T2c_%%N.txt" echo Status_T2c_%%N

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_T2c_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

set "E2=-"
set "E3=-"

rem ---------------------------------------------------------------- 4 SteuerhausCheck
set "L=%ST%\Status_T2c_4.txt"
set "N=4 SteuerhausCheck (Manifest, Katalog, Pakete)"
set "C=%J% com.dan.steuerhaus.demo.SteuerhausCheck --manifest src\szenen\Hooge.steuerhaus --quellen ..\Steuerhaus\src --bilder docs\status"
call :lauf
set "E4=%E%"
set "E=0"

set "E5=-"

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
