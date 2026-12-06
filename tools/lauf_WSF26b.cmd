@echo off
rem WSF26b (Werkbuch Wellenstudio 16): Bildfolge der Lippe bei Wellen 4 - 0,3 / 0,5 / 0,7 / 0,9 / 1,2 s nach dem Augenblick
rem des Brechens (im Lauf WSF26 lag das Standbild im Aufsteilen, p = 0, also noch ohne Lippe).
rem Schritte: 1 Renderer bauen (nur das Jar); 2 StudioBilder Wellen 4 mit Bildfolge.
rem Ausgaben: HalligHooge\docs\status\Status_WSF26b_*.txt, Bilder in HalligHooge\docs\status\wellenstudio\WSF26.
rem Erwartete Dauer: rund 6 min. Die App darf offen bleiben.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "ST=%HH%\docs\status"
set "WS=%ST%\wellenstudio\WSF26"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx8g -cp dist\Renderer.jar"
set "ANT=ant"
where ant >nul 2>nul || set "ANT=C:\Program Files\Apache NetBeans\extide\ant\bin\ant.bat"

if not exist "%WS%" mkdir "%WS%"
set "UE=%ST%\Status_WSF26b_.txt"
set "E=0"
>"%UE%" echo Lauf WSF26b (Bildfolge der Lippe, Wellen 4), gestartet %DATE% %TIME%
for %%N in (1 2) do >"%ST%\Status_WSF26b_%%N.txt" echo Status_WSF26b_%%N

set "L=%ST%\Status_WSF26b_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WSF26b_2.txt"
set "N=2 StudioBilder Wellen 4 mit Bildfolge der Lippe"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WSF26b_ -Dstudio.brechen=3 -Dstudio.lippenfolge=0.3,0.5,0.7,0.9,1.2 com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 3"
call :lauf
set "E2=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (StudioBilder %E2%)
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
