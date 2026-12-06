@echo off
rem WS4b4 (Werkbuch Wellenstudio 23): Gegenprobe Wellen 5 ohne den Augenblick des Brechens (Bild am Ende des Vorlaufs wie in WS4d),
rem neuer Loeser: Liegt das dunkle Wasser am Augenblick? Ohne Bauen (Jar von WS4b4).
rem Ausgaben: HalligHooge\docs\status\Status_WS4b4_*.txt, Bilder in HalligHooge\docs\status\wellenstudio\WS4b4_*.
rem Erwartete Dauer: rund 4 min. Die App darf offen bleiben.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "ST=%HH%\docs\status"
set "WS=%ST%\wellenstudio"
set "ROH=D:\Daten\HalligHooge\wellenstudio"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx8g -cp dist\Renderer.jar"
set "ANT=ant"
where ant >nul 2>nul || set "ANT=C:\Program Files\Apache NetBeans\extide\ant\bin\ant.bat"

if not exist "%WS%" mkdir "%WS%"
if not exist "%ROH%" mkdir "%ROH%"
set "UE=%ST%\Status_WS4b4_.txt"
set "E=0"
>"%UE%" echo Lauf WS4b4 (Wellen 5 ohne Augenblick), gestartet %DATE% %TIME%
for %%N in (1 2) do >"%ST%\Status_WS4b4_%%N.txt" echo Status_WS4b4_%%N

set "L=%ST%\Status_WS4b4_2.txt"
set "N=2 Wellen 5 ohne Augenblick, Kette"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4b4_ -Dstudio.licht=4 -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 4"
call :lauf
set "E2=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Wellen 5 ohne Augenblick %E2%)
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
