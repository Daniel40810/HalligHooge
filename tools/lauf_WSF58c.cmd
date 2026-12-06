@echo off
rem WSF58c (Werkbuch Wellenstudio 20, WSF58 A): ist die Daempfung die des Begrenzers der Steigungen (theta 1,3)?
rem Japsand und Hanswarft, weit: theta 1,3 gegen MC (theta 2), je mit Hs wie das Szenario und mit Hs x 0,25.
rem Schritte: 1 Renderer bauen (nur das Jar); 2 StudioFensterCheck --wsf58c, Faelle 1 und 3.
rem Ausgaben: HalligHooge\docs\status\Status_WSF58c_*.txt, Bilder und Attest in HalligHooge\docs\status\wellenstudio\WSF58c.
rem Erwartete Dauer: rund 10 min. Die App darf offen bleiben.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "ST=%HH%\docs\status"
set "WS=%ST%\wellenstudio\WSF58c"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar"
set "ANT=ant"
where ant >nul 2>nul || set "ANT=C:\Program Files\Apache NetBeans\extide\ant\bin\ant.bat"

if not exist "%WS%" mkdir "%WS%"
set "UE=%ST%\Status_WSF58c_.txt"
set "E=0"
>"%UE%" echo Lauf WSF58c (Energiebilanz quer, Japsand und Hanswarft), gestartet %DATE% %TIME%
for %%N in (1 2) do >"%ST%\Status_WSF58c_%%N.txt" echo Status_WSF58c_%%N

set "L=%ST%\Status_WSF58c_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WSF58c_2.txt"
set "N=2 StudioFensterCheck --wsf58c, Japsand und Hanswarft"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.StudioFensterCheck --szenen %HH%\src\szenen\Hooge.szenen --aus %WS% --nur 1,3 --wsf58c"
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
