@echo off
rem WS4e3 (Werkbuch Wellenstudio 24): Gegenlicht sichtbar machen (WSF67 B) und Feldsuche nachgestellt (WSF66 B).
rem 2 Wellen 5 im Augenblick des Brechens, danach Bilder 0,4 bis 2,6 s spaeter (wann steht Weisswasser vorn, wie hell im
rem   Gegenlicht); 3 Wellen 3 und 5 mit Feldsuche: Weisswasser nur auf der Seite zum Auge (vom Feld bis zum Kamm).
rem Schritte: 1 Renderer bauen (nur das Jar); 2 Wellen 5 Folge; 3 Wellen 3 und 5 mit Feldsuche.
rem Ausgaben: HalligHooge\docs\status\Status_WS4e3_*.txt, Bilder in HalligHooge\docs\status\wellenstudio\WS4e3*.
rem Erwartete Dauer: rund 12 min. Die App darf offen bleiben.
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
set "R12=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -Djava.awt.headless=true -cp dist\Renderer.jar"
set "ANT=ant"
where ant >nul 2>nul || set "ANT=C:\Program Files\Apache NetBeans\extide\ant\bin\ant.bat"

if not exist "%WS%" mkdir "%WS%"
if not exist "%ROH%" mkdir "%ROH%"
set "UE=%ST%\Status_WS4e3_.txt"
set "E=0"
>"%UE%" echo Lauf WS4e3 (Gegenlicht Folge, Feldsuche zum Auge), gestartet %DATE% %TIME%
for %%N in (1 2 3) do >"%ST%\Status_WS4e3_%%N.txt" echo Status_WS4e3_%%N

set "L=%ST%\Status_WS4e3_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WS4e3_2.txt"
set "N=2 Wellen 5 im Augenblick, Folge 0,4 bis 2,6 s danach"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4e3a_ -Dstudio.brechen=4 -Dstudio.lippenfolge=0.4,0.8,1.2,1.6,2.0,2.6 -Dstudio.licht=4 -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 4"
call :lauf
set "E2=%E%"
popd

set "L=%ST%\Status_WS4e3_3.txt"
set "N=3 Wellen 3 und 5 mit Feldsuche (Weisswasser zum Auge)"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4e3_ -Dstudio.feld=2,4 -Dstudio.feld.tiefe=2:0.3,4:0.1 -Dstudio.feld.bis=60 -Dstudio.licht=2,4 -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 2,4"
call :lauf
set "E3=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Wellen 5 Folge %E2%, Wellen 3 und 5 %E3%)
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
