@echo off
rem WS4f2 (Werkbuch Wellenstudio 25): nach Befund WS4f1. WSF68 A: Dauer des Brechens nur am Kamm gezaehlt, die Front nimmt die
rem   ihres Kamms; nach dem Aufschlag Schwall 2 bis 4 s auch ohne Brechen im Loeser. Anteil Weiss je Feld: schwarzer Schaum bei
rem   gehaltener Belichtung und Foto gegen Studio nach Otsu. WSF69 A: Truebe wie WS4f1 (ohne Truebe nun bei gehaltener Belichtung).
rem Schritte: 1 Renderer bauen (nur das Jar); 2 Wellen 1 bis 5 (3 und 5 mit Feldsuche, 4 im Augenblick); 3 Wellen 4 und 5 im
rem   Augenblick +0,8 s; 4 dieselben +1,6 s.
rem Ausgaben: HalligHooge\docs\status\Status_WS4f2_*.txt, Bilder in HalligHooge\docs\status\wellenstudio\WS4f2*.
rem Erwartete Dauer: rund 30 min. Die App darf offen bleiben.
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
set "UE=%ST%\Status_WS4f2_.txt"
set "E=0"
>"%UE%" echo Lauf WS4f2 (Walze am Kamm gezaehlt, Schwall, Weiss nach Otsu), gestartet %DATE% %TIME%
for %%N in (1 2 3 4) do >"%ST%\Status_WS4f2_%%N.txt" echo Status_WS4f2_%%N

set "L=%ST%\Status_WS4f2_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WS4f2_2.txt"
set "N=2 Wellen 1 bis 5 (3 und 5 mit Feldsuche, 4 im Augenblick), ohne Truebe, schwarzer Schaum"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4f2_ -Dstudio.feld=2,4 -Dstudio.feld.tiefe=2:0.3,4:0.1 -Dstudio.feld.bis=60 -Dstudio.brechen=3 -Dstudio.licht=2,4 -Dstudio.ohne=truebe,schaum -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 0,1,2,3,4"
call :lauf
set "E2=%E%"
popd

set "L=%ST%\Status_WS4f2_3.txt"
set "N=3 Wellen 4 und 5 im Augenblick +0,8 s"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4f2a_ -Dstudio.brechen=3,4 -Dstudio.brechen.nach=3:0.8,4:0.8 -Dstudio.ohne=schaum -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 3,4"
call :lauf
set "E3=%E%"
popd

set "L=%ST%\Status_WS4f2_4.txt"
set "N=4 Wellen 4 und 5 im Augenblick +1,6 s"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4f2b_ -Dstudio.brechen=3,4 -Dstudio.brechen.nach=3:1.6,4:1.6 -Dstudio.ohne=schaum -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 3,4"
call :lauf
set "E4=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Wellen 1 bis 5 %E2%, +0,8 s %E3%, +1,6 s %E4%)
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
