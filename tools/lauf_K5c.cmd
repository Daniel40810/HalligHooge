@echo off
rem K5c (Werkbuch HalligHooge 186): Fussgaenger der Rundgaenge ueber die Decks der Bruecken (Wegenetz.profil), dazu A32
rem (Importregel: Szenenapp setzt die Spiegelung ueber die Buehne). Schritte: 1 bauen (mit Abbild); 2 Wege der Rundgaenge
rem (--wege); 3 SteuerhausCheck (Pruefstein 5, Rundgaenge); 4 PferdebusCheck.
rem Ausgaben: HalligHooge\docs\status\Status_K5c_*.txt; src\szenen\rundgang\*.weg neu
rem Erwartete Dauer: rund 7 min. Kein Fenster. Netz: keins. Platte D: muss angeschlossen sein (OSM der Wege).
rem Sicherung vorher: HalligHooge\_to_delete\vorK5c (*.weg), Renderer\_to_delete\vorK5b, Steuerhaus\_to_delete\vorK5b.
rem Anhalten zwischen zwei Schritten: eine Datei STOPP.txt neben dieses Skript legen.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "ST=%HH%\docs\status"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "J=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\HalligHooge.jar"

if not exist "%ST%" mkdir "%ST%"
set "UE=%ST%\Status_K5c_.txt"
set "E=0"
>"%UE%" echo Lauf K5c (Fussgaenger ueber Bruecken, A32), gestartet %DATE% %TIME%
for %%N in (1 2 3 4) do >"%ST%\Status_K5c_%%N.txt" echo Status_K5c_%%N

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_K5c_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

rem ---------------------------------------------------------------- 2 Wege
set "L=%ST%\Status_K5c_2.txt"
set "N=2 Wege der Rundgaenge (--wege)"
set "C=%J% com.dan.hallighooge.HalligHooge --wege"
call :lauf
if not "%E%"=="0" goto :abbruch

rem ---------------------------------------------------------------- 3 SteuerhausCheck
set "L=%ST%\Status_K5c_3.txt"
set "N=3 SteuerhausCheck (Pruefstein 5, Rundgaenge)"
set "C=%J% com.dan.steuerhaus.demo.SteuerhausCheck --manifest src\szenen\Hooge.steuerhaus --quellen ..\Steuerhaus\src --bilder docs\status"
call :lauf
set "E3=%E%"
set "E=0"

rem ---------------------------------------------------------------- 4 PferdebusCheck
set "L=%ST%\Status_K5c_4.txt"
set "N=4 PferdebusCheck"
set "C=%J% com.dan.steuerhaus.demo.PferdebusCheck --manifest src\szenen\Hooge.steuerhaus --bilder docs\status"
call :lauf
set "E4=%E%"
set "E=0"

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Steuerhaus %E3%, Pferdebus %E4%)
echo.
echo Fertig. Uebersicht: %UE%
timeout /t 30 >nul
goto :eof

:abbruch
>>"%UE%" echo.
>>"%UE%" echo ABBRUCH %DATE% %TIME% nach: %N%
echo.
echo Abbruch nach: %N%  - siehe %L%
timeout /t 60 >nul
exit /b 1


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
