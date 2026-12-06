@echo off
rem WS4b3 (Werkbuch Wellenstudio 23): Gegenprobe zu WS4b3 mit dem alten Loeser (-Dboussinesq.rek=alt, wie bis WSF59): Liegen die
rem dunklere Brandung von Wellen 2 und das dunkle Wasser von Wellen 5 am Loeser seit WSF60? Sonst alles wie WS4b3.
rem Schritte: 1 Renderer bauen (nur das Jar, unveraendert); 2 Wellen 2 und 5 mit altem Loeser.
rem Ausgaben: HalligHooge\docs\status\Status_WS4b3_*.txt, Bilder in HalligHooge\docs\status\wellenstudio\WS4b3_*.
rem Erwartete Dauer: rund 10 min. Die App darf offen bleiben.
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
set "UE=%ST%\Status_WS4b3_.txt"
set "E=0"
>"%UE%" echo Lauf WS4b3 (Gegenprobe alter Loeser), gestartet %DATE% %TIME%
for %%N in (1 2) do >"%ST%\Status_WS4b3_%%N.txt" echo Status_WS4b3_%%N

set "L=%ST%\Status_WS4b3_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WS4b3_2.txt"
set "N=2 Wellen 2 und 5 mit altem Loeser (-Dboussinesq.rek=alt)"
pushd "%RE%"
set "C=java %U% -Dboussinesq.rek=alt --enable-native-access=ALL-UNNAMED -Xmx8g -cp dist\Renderer.jar -Dstudio.breite=1600 -Dstudio.praefix=WS4b3_ -Dstudio.brechen=4 -Dstudio.brechen.nach=4:0.8 -Dstudio.licht=1,4 -Dstudio.wolkenweg=150 -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 1,4"
call :lauf
set "E2=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Wellen 2 und 5, alter Loeser %E2%)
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
