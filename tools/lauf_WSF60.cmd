@echo off
rem WSF60 (Werkbuch Wellenstudio 22, WSF62 A, WSF63 A): Rekonstruktion gemischt - 4. Ordnung ohne Begrenzer, wo die
rem Dispersion gilt, sonst theta 1,3; alt per -Dboussinesq.rek=alt.
rem Schritte: 1 Renderer bauen (nur das Jar); 2 DaempfungPruefung (D1-D4, Prozessor); 3 BoussinesqPruefung neu (D5, D8);
rem 4 BoussinesqPruefung alt (D8 zum Vergleich); 5 StudioFensterCheck --wsf60, Japsand und Hanswarft (D6, WSF61).
rem Ausgaben: HalligHooge\docs\status\Status_WSF60_*.txt, Atteste in HalligHooge\docs\status\wellenstudio\WSF60.
rem Erwartete Dauer: rund 15 min. Die App darf offen bleiben.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "ST=%HH%\docs\status"
set "WS=%ST%\wellenstudio\WSF60"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar"
set "ANT=ant"
where ant >nul 2>nul || set "ANT=C:\Program Files\Apache NetBeans\extide\ant\bin\ant.bat"

if not exist "%WS%" mkdir "%WS%"
set "UE=%ST%\Status_WSF60_.txt"
set "E=0"
>"%UE%" echo Lauf WSF60 (Rekonstruktion gemischt, D1-D6, D8), gestartet %DATE% %TIME%
for %%N in (1 2 3 4 5) do >"%ST%\Status_WSF60_%%N.txt" echo Status_WSF60_%%N

set "L=%ST%\Status_WSF60_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WSF60_2.txt"
set "N=2 DaempfungPruefung (D1-D4)"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.DaempfungPruefung --aus %WS%"
call :lauf
set "E2=%E%"
popd

set "L=%ST%\Status_WSF60_3.txt"
set "N=3 BoussinesqPruefung neu (Karte gegen Referenz, Leistung 512)"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.BoussinesqPruefung 512"
call :lauf
set "E3=%E%"
popd

set "L=%ST%\Status_WSF60_4.txt"
set "N=4 BoussinesqPruefung alt (-Dboussinesq.rek=alt)"
pushd "%RE%"
set "C=java %U% -Dboussinesq.rek=alt --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar com.dan.lauf.demo.BoussinesqPruefung 512"
call :lauf
set "E4=%E%"
popd

set "L=%ST%\Status_WSF60_5.txt"
set "N=5 StudioFensterCheck --wsf60, Japsand und Hanswarft"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.StudioFensterCheck --szenen %HH%\src\szenen\Hooge.szenen --aus %WS% --nur 1,3 --wsf60"
call :lauf
set "E5=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Daempfung %E2%, Boussinesq neu %E3%, alt %E4%, StudioFensterCheck %E5%)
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
