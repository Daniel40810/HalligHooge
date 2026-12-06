@echo off
rem WS4g2 (Werkbuch Wellenstudio 26, WSF72 A): Wellen 4 vom Augenblick an in Schritten (0, 0,2, 0,4, 0,6 s): wie weit die Lippe
rem   ist (groesstes p, Alter), ehe sie angegangen wird. Kein Bau (Renderer.jar aus WS4g1).
rem Ausgaben: HalligHooge\docs\status\Status_WS4g2_*.txt, Bilder WS4g2_3_lippe_*.png. Erwartete Dauer: rund 4 min.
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
set "UE=%ST%\Status_WS4g2_.txt"
set "E=0"
>"%UE%" echo Lauf WS4g2 (Lippe von Wellen 4 in Schritten), gestartet %DATE% %TIME%
>"%ST%\Status_WS4g2_1.txt" echo Status_WS4g2_1

set "L=%ST%\Status_WS4g2_1.txt"
set "N=1 Wellen 4 vom Augenblick an"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4g2_ -Dstudio.brechen=3 -Dstudio.lippenfolge=0,0.2,0.4,0.6 -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 3"
call :lauf
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Exit %E%)
timeout /t 10 >nul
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
