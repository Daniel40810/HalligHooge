@echo off
rem WSF26e (Werkbuch Wellenstudio 17, WSF50c): die dunkle Linie am Rand des Japsands - behoben im Netz (netz_fuss.glsl), Gegenprobe auf dem alten Weg.
rem Schritte: 1 Renderer bauen (nur das Jar); 2 StudioFensterCheck nur Fall 4 (Rand des Japsands).
rem Ausgaben: HalligHooge\docs\status\Status_WSF26e_*.txt, Bilder und Attest in HalligHooge\docs\status\wellenstudio\WSF26e.
rem Erwartete Dauer: rund 17 min. Die App darf offen bleiben.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "ST=%HH%\docs\status"
set "WS=%ST%\wellenstudio\WSF26e"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar"
set "ANT=ant"
where ant >nul 2>nul || set "ANT=C:\Program Files\Apache NetBeans\extide\ant\bin\ant.bat"

if not exist "%WS%" mkdir "%WS%"
set "UE=%ST%\Status_WSF26e_.txt"
set "E=0"
>"%UE%" echo Lauf WSF26e (dunkle Linie behoben, Gegenprobe alter Weg), gestartet %DATE% %TIME%
for %%N in (1 2) do >"%ST%\Status_WSF26e_%%N.txt" echo Status_WSF26e_%%N

set "L=%ST%\Status_WSF26e_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WSF26e_2.txt"
set "N=2 StudioFensterCheck, nur Rand des Japsands"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.StudioFensterCheck --szenen %HH%\src\szenen\Hooge.szenen --aus %WS% --nur 4"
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
