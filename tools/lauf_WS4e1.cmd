@echo off
rem WS4e1 (Werkbuch Wellenstudio 24): WSF65 B, WSF66 B, WSF67 B.
rem WSF65: Wolken als Mittel ueber die Bilder (Ursache der Sprenkel: Feines der Karte gegen Schritte von 150 bis 470 m);
rem   Wellen 2 mit Mittel und ohne (wie bis WS4b), Rauschen je Bildpunkt; dazu die Buehne der Anwendung durch das Fernglas.
rem WSF66: Wellen 3 mit Feldsuche (Stand und Augenblick, Wasser vor der brechenden Welle im Feld).
rem WSF67: Gegenlicht (Durchscheinen ueber die Rueckseite, Schaum nach vorn gestreut); Wellen 5 mit Feldsuche und im
rem   Augenblick wie WS4b2 (+0,8 s); Wellen 4 im Augenblick (Gegenprobe Licht von vorn links).
rem Schritte: 1 Renderer bauen (nur das Jar); 2 Wellen 2; 3 Wellen 3, 4, 5; 4 Wellen 5 im Augenblick; 5 Fernglas (Anwendung).
rem Ausgaben: HalligHooge\docs\status\Status_WS4e1_*.txt, Bilder in HalligHooge\docs\status\wellenstudio\WS4e1*.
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
set "UE=%ST%\Status_WS4e1_.txt"
set "E=0"
>"%UE%" echo Lauf WS4e1 (WSF65 B Wolken, WSF66 B Feldsuche, WSF67 B Gegenlicht), gestartet %DATE% %TIME%
for %%N in (1 2 3 4 5) do >"%ST%\Status_WS4e1_%%N.txt" echo Status_WS4e1_%%N

set "L=%ST%\Status_WS4e1_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WS4e1_2.txt"
set "N=2 Wellen 2: Wolken mit Mittel und ohne, Rauschen"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4e1_ -Dstudio.licht=1 -Dstudio.ohne=wolkenmittel -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 1"
call :lauf
set "E2=%E%"
popd

set "L=%ST%\Status_WS4e1_3.txt"
set "N=3 Wellen 3 und 5 mit Feldsuche, Wellen 4 im Augenblick, Gegenlicht"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4e1_ -Dstudio.feld=2,4 -Dstudio.auchVorher=2,4 -Dstudio.brechen=3 -Dstudio.licht=2,4 -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 2,3,4"
call :lauf
set "E3=%E%"
popd

set "L=%ST%\Status_WS4e1_4.txt"
set "N=4 Wellen 5 im Augenblick wie WS4b2 (+0,8 s), Gegenlicht"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4e1a_ -Dstudio.brechen=4 -Dstudio.brechen.nach=4:0.8 -Dstudio.licht=4 -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 4"
call :lauf
set "E4=%E%"
popd

set "L=%ST%\Status_WS4e1_5.txt"
set "N=5 Fernglas: Buehne der Anwendung, Wolken mit Mittel und ohne"
pushd "%RE%"
set "C=%R12% com.dan.lauf.demo.WolkenFernglas --szenen "%HH%\src\szenen\Hooge.szenen" --aus "%WS%" --praefix WS4e1_"
call :lauf
set "E5=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Wellen 2 %E2%, Wellen 3-5 %E3%, Wellen 5 Augenblick %E4%, Fernglas %E5%)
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
