@echo off
rem WSF58b (Werkbuch Wellenstudio 20, WSF58 A): Reibung und Brechen sind es nicht (WSF58). Aufloesung oder Nichtlinearitaet?
rem Japsand und Hanswarft: weit 1 m und fein 0,5 m, je mit Hs wie das Szenario und mit Hs x 0,25; Spektrum je Streifen.
rem Schritte: 1 Renderer bauen (nur das Jar); 2 StudioFensterCheck --wsf58b, Faelle 1 und 3.
rem Ausgaben: HalligHooge\docs\status\Status_WSF58b_*.txt, Bilder und Attest in HalligHooge\docs\status\wellenstudio\WSF58b.
rem Erwartete Dauer: rund 15 min. Die App darf offen bleiben.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "ST=%HH%\docs\status"
set "WS=%ST%\wellenstudio\WSF58b"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar"
set "ANT=ant"
where ant >nul 2>nul || set "ANT=C:\Program Files\Apache NetBeans\extide\ant\bin\ant.bat"

if not exist "%WS%" mkdir "%WS%"
set "UE=%ST%\Status_WSF58b_.txt"
set "E=0"
>"%UE%" echo Lauf WSF58b (Energiebilanz quer, Japsand und Hanswarft), gestartet %DATE% %TIME%
for %%N in (1 2) do >"%ST%\Status_WSF58b_%%N.txt" echo Status_WSF58b_%%N

set "L=%ST%\Status_WSF58b_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WSF58b_2.txt"
set "N=2 StudioFensterCheck --wsf58b, Japsand und Hanswarft"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.StudioFensterCheck --szenen %HH%\src\szenen\Hooge.szenen --aus %WS% --nur 1,3 --wsf58b"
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
