@echo off
rem WS4g1 (Werkbuch Wellenstudio 26): WSF71 A Truebe aus (Vorgabe). WSF72 A Wellen 4 im Augenblick, je Schicht aus (Lippe,
rem   Walze, Schaumdecke, Schaum schwarz) bei gehaltener Belichtung: welche Schicht den Schleier ueber der gruenen Front macht.
rem   WSF73 A Wellen 5 (Feldsuche und Augenblick +0,8 s) bei der Belichtung wie das Foto im Feld Wasser, Weiss je Feld.
rem Schritte: 1 Renderer bauen (nur das Jar); 2 Wellen 4 Schichten; 3 Wellen 5 Feldsuche angeglichen; 4 Wellen 5 +0,8 s angeglichen.
rem Ausgaben: HalligHooge\docs\status\Status_WS4g1_*.txt, Bilder in HalligHooge\docs\status\wellenstudio\WS4g1*.
rem Erwartete Dauer: rund 15 min. Die App darf offen bleiben.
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
set "UE=%ST%\Status_WS4g1_.txt"
set "E=0"
>"%UE%" echo Lauf WS4g1 (Schichten Wellen 4, Wellen 5 wie das Foto belichtet, Truebe aus), gestartet %DATE% %TIME%
for %%N in (1 2 3 4) do >"%ST%\Status_WS4g1_%%N.txt" echo Status_WS4g1_%%N

set "L=%ST%\Status_WS4g1_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WS4g1_2.txt"
set "N=2 Wellen 4 im Augenblick, je Schicht aus"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4g1_ -Dstudio.brechen=3 -Dstudio.ohne=lippe,walze,schaumdecke,schaum -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 3"
call :lauf
set "E2=%E%"
popd

set "L=%ST%\Status_WS4g1_3.txt"
set "N=3 Wellen 5 Feldsuche, wie das Foto belichtet"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4g1_ -Dstudio.feld=4 -Dstudio.feld.tiefe=4:0.1 -Dstudio.feld.bis=60 -Dstudio.licht=4 -Dstudio.ohne=angleich,schaum -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 4"
call :lauf
set "E3=%E%"
popd

set "L=%ST%\Status_WS4g1_4.txt"
set "N=4 Wellen 5 im Augenblick +0,8 s, wie das Foto belichtet"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4g1a_ -Dstudio.brechen=4 -Dstudio.brechen.nach=4:0.8 -Dstudio.licht=4 -Dstudio.ohne=angleich,schaum -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 4"
call :lauf
set "E4=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Wellen 4 %E2%, Wellen 5 Feldsuche %E3%, +0,8 s %E4%)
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
