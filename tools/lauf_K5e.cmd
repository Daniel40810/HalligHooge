@echo off
rem K5e (Werkbuch HalligHooge 187): "Von Warft zu Warft laeuft nicht" - eine Fahrt nimmt den Blick vom Bock weg (Regisseur).
rem Schritte: 1 bauen (mit Abbild); 2 App mit Rundgang warften (60 s, gemerkte Ansicht "bock"); 3 PferdebusCheck.
rem Ausgaben: HalligHooge\docs\status\Status_K5e_*.txt. Erwartete Dauer: rund 5 min. Das Fenster der App oeffnet sich einmal.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."
set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "ST=%HH%\docs\status"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "J=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\HalligHooge.jar"
set "UE=%ST%\Status_K5e_.txt"
set "E=0"
>"%UE%" echo Lauf K5e (Rundgang warften, Blick vom Bock), gestartet %DATE% %TIME%
for %%N in (1 2 3) do >"%ST%\Status_K5e_%%N.txt" echo Status_K5e_%%N

set "L=%ST%\Status_K5e_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :ende

set "L=%ST%\Status_K5e_2.txt"
set "N=2 App: Rundgang Von Warft zu Warft, 60 s"
set "C=%J% com.dan.hallighooge.HalligHooge --rundgang warften --sekunden 60 --einstellungen docs\status\X3_einstellungen.properties"
call :lauf

set "L=%ST%\Status_K5e_3.txt"
set "N=3 PferdebusCheck"
set "C=%J% com.dan.steuerhaus.demo.PferdebusCheck --manifest src\szenen\Hooge.steuerhaus --bilder docs\status"
call :lauf

:ende
>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME%
timeout /t 10 >nul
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
