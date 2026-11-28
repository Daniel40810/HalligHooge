@echo off
rem K5d (Werkbuch HalligHooge 187): Befund "Von Warft zu Warft laeuft nicht" - die App mit dem Rundgang, 60 s, Ausgabe mitschreiben.
rem Schritte: 1 App mit Rundgang warften (60 s); 2 App mit Rundgang landunter (40 s) zum Vergleich.
rem Ausgaben: HalligHooge\docs\status\Status_K5d_*.txt. Erwartete Dauer: rund 3 min. Das Fenster der App oeffnet sich zweimal.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."
set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "ST=%HH%\docs\status"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "J=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\HalligHooge.jar"
set "UE=%ST%\Status_K5d_.txt"
set "E=0"
>"%UE%" echo Lauf K5d (Rundgang warften), gestartet %DATE% %TIME%
for %%N in (1 2) do >"%ST%\Status_K5d_%%N.txt" echo Status_K5d_%%N

set "L=%ST%\Status_K5d_1.txt"
set "N=1 App: Rundgang Von Warft zu Warft, 60 s"
set "C=%J% com.dan.hallighooge.HalligHooge --rundgang warften --sekunden 60 --einstellungen docs\status\X3_einstellungen.properties"
call :lauf

set "L=%ST%\Status_K5d_2.txt"
set "N=2 App: Rundgang Landunter, 40 s"
set "C=%J% com.dan.hallighooge.HalligHooge --rundgang landunter --sekunden 40 --einstellungen docs\status\X3_einstellungen.properties"
call :lauf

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
