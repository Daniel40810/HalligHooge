@echo off
rem WSF58 (Werkbuch Wellenstudio 20, WSF58 A): wohin geht die Energie der Wellen hinter der Erzeugungszone? Japsand und
rem Hanswarft, je vier Varianten (wie gebaut, ohne Reibung, Brechen ohne Kammkriterium, ohne Brechen) ueber 120 s.
rem Schritte: 1 Renderer bauen (nur das Jar); 2 StudioFensterCheck --wsf58, Faelle 1 und 3.
rem Ausgaben: HalligHooge\docs\status\Status_WSF58_*.txt, Bilder und Attest in HalligHooge\docs\status\wellenstudio\WSF58.
rem Erwartete Dauer: rund 30 min. Die App darf offen bleiben.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "ST=%HH%\docs\status"
set "WS=%ST%\wellenstudio\WSF58"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar"
set "ANT=ant"
where ant >nul 2>nul || set "ANT=C:\Program Files\Apache NetBeans\extide\ant\bin\ant.bat"

if not exist "%WS%" mkdir "%WS%"
set "UE=%ST%\Status_WSF58_.txt"
set "E=0"
>"%UE%" echo Lauf WSF58 (Energiebilanz quer, Japsand und Hanswarft), gestartet %DATE% %TIME%
for %%N in (1 2) do >"%ST%\Status_WSF58_%%N.txt" echo Status_WSF58_%%N

set "L=%ST%\Status_WSF58_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WSF58_2.txt"
set "N=2 StudioFensterCheck --wsf58, Japsand und Hanswarft"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.StudioFensterCheck --szenen %HH%\src\szenen\Hooge.szenen --aus %WS% --nur 1,3 --wsf58"
call :lauf
set "E2=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (StudioFensterCheck %E2%)
timeout /t 10 >nul
goto :eof

:abbruch
>>"%UE%" echo.
>>"%UE%" echo ABBRUCH %DATE% %TIME% (Bauen Exit %E%)
timeout /t 30 >nul
goto :eof

:lauf
echo [%DATE% %TIME%] Start  %N%
>>"%UE%" echo [%DATE% %TIME%] Start  %N%
>>"%L%" echo.
>>"%L%" echo ^>%C%
%C% >>"%L%" 2>&1
set "E=%ERRORLEVEL%"
echo [%DATE% %TIME%] Ende   %N%  - Exit %E%
>>"%UE%" echo [%DATE% %TIME%] Ende   %N%  - Exit %E%
goto :eof
