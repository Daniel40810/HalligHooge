@echo off
rem WS4j1 (Werkbuch Wellenstudio 29): WSF80 A Feldsuche ueber den Sehstrahl gegen die Wasseroberflaeche; Wellen 4 (8 Grad) neu
rem   gesucht: Front Wasser, vorn weiss. WSF81 A Wellen 5 mit Weissabgleich R 1,90 / B 1,88 (kleinstes mittleres dE), +0,8 s.
rem Schritte: 1 Renderer bauen (nur das Jar); 2 Wellen 4 Feldsuche; 3 Wellen 5 +0,8 s.
rem Ausgaben: HalligHooge\docs\status\Status_WS4j1_*.txt, Bilder WS4j1*. Erwartete Dauer: rund 10 min. Die App darf offen bleiben.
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
set "UE=%ST%\Status_WS4j1_.txt"
set "E=0"
>"%UE%" echo Lauf WS4j1 (Feldsuche ueber den Sehstrahl, Weissabgleich nach dE), gestartet %DATE% %TIME%
for %%N in (1 2 3) do >"%ST%\Status_WS4j1_%%N.txt" echo Status_WS4j1_%%N

set "L=%ST%\Status_WS4j1_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WS4j1_2.txt"
set "N=2 Wellen 4 (8 Grad) Feldsuche ueber den Sehstrahl, Schaum vorn"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4j1_ -Dstudio.feld=3 -Dstudio.feld.tiefe=3:0.3 -Dstudio.feld.vorn=3:0.4 -Dstudio.feld.bis=60 -Dstudio.ohne=lippe,schaum -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 3"
call :lauf
set "E2=%E%"
popd

set "L=%ST%\Status_WS4j1_3.txt"
set "N=3 Wellen 5 +0,8 s, Weissabgleich 1,90 / 1,88"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4j1a_ -Dstudio.brechen=4 -Dstudio.brechen.nach=4:0.8 -Dstudio.licht=4 -Dstudio.ohne=angleich,schaum,abzug -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 4"
call :lauf
set "E3=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Wellen 4 %E2%, Wellen 5 %E3%)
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
