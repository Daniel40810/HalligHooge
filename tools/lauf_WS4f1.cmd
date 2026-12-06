@echo off
rem WS4f1 (Werkbuch Wellenstudio 25): WSF68 A Walze nach dem Aufschlag ueber die ganze Front (Sturzbrecher), Anteil Schaum
rem   je Feld (Bild gegen schwarzen Schaum), Feld Brecher fuer Wellen 3 und 5; WSF69 A Truebe der Brandung (mit und ohne im Bild).
rem 2 Wellen 1 bis 5 (3 und 5 mit Feldsuche, 4 im Augenblick); 3 Wellen 5 im Augenblick +0,8 s wie WS4b2 und die Laeufe danach.
rem Schritte: 1 Renderer bauen (nur das Jar); 2 Wellen 1 bis 5; 3 Wellen 5 im Augenblick.
rem Ausgaben: HalligHooge\docs\status\Status_WS4f1_*.txt, Bilder in HalligHooge\docs\status\wellenstudio\WS4f1*.
rem Erwartete Dauer: rund 20 min. Die App darf offen bleiben.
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
set "UE=%ST%\Status_WS4f1_.txt"
set "E=0"
>"%UE%" echo Lauf WS4f1 (Walze nach dem Aufschlag, Truebe), gestartet %DATE% %TIME%
for %%N in (1 2 3) do >"%ST%\Status_WS4f1_%%N.txt" echo Status_WS4f1_%%N

set "L=%ST%\Status_WS4f1_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WS4f1_2.txt"
set "N=2 Wellen 1 bis 5 (3 und 5 mit Feldsuche, 4 im Augenblick), ohne Truebe, schwarzer Schaum"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4f1_ -Dstudio.feld=2,4 -Dstudio.feld.tiefe=2:0.3,4:0.1 -Dstudio.feld.bis=60 -Dstudio.brechen=3 -Dstudio.licht=2,4 -Dstudio.ohne=truebe,schaum -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 0,1,2,3,4"
call :lauf
set "E2=%E%"
popd

set "L=%ST%\Status_WS4f1_3.txt"
set "N=3 Wellen 5 im Augenblick +0,8 s"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4f1a_ -Dstudio.brechen=4 -Dstudio.brechen.nach=4:0.8 -Dstudio.licht=4 -Dstudio.ohne=schaum -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 4"
call :lauf
set "E3=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Wellen 1 bis 5 %E2%, Wellen 5 Augenblick %E3%)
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
