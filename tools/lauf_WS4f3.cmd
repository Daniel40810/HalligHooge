@echo off
rem WS4f3 (Werkbuch Wellenstudio 25, WSF70 A): die App mit dem neuen Renderer (Mittel der Wolken, Gegenlicht, Walze nach dem
rem Aufschlag, Truebe). 1 App schliessen (tools\app_schliessen.ps1); 2 bauen.cmd: Renderer, Steuerhaus, HalligHooge (clean jar),
rem Abbild dist\abbild\HalligHooge\HalligHooge.exe mit Verknuepfung auf dem Desktop; 4 App wieder oeffnen wie vorher
rem (Xaver, Arbeitsbereich Studio, Wellenstudio an). Dazwischen 3: Wellen 3 noch einmal mit Feldsuche, die Vergleichsbilder (ohne
rem Truebe, schwarzer Schaum) nun mit der Belichtung des Bilds selbst (Befund B106: WS4f2 hielt die des Bogens).
rem Ausgaben: HalligHooge\docs\status\Status_WS4f3_*.txt, Bilder WS4f3_*. Erwartete Dauer: rund 10 min.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "ST=%HH%\docs\status"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "RE=%P%\Renderer"
set "WS=%ST%\wellenstudio"
set "ROH=D:\Daten\HalligHooge\wellenstudio"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx8g -cp dist\Renderer.jar"
set "UE=%ST%\Status_WS4f3_.txt"
set "E=0"
>"%UE%" echo Lauf WS4f3 (App mit neuem Renderer und Abbild), gestartet %DATE% %TIME%
for %%N in (1 2 3) do >"%ST%\Status_WS4f3_%%N.txt" echo Status_WS4f3_%%N

set "L=%ST%\Status_WS4f3_1.txt"
set "N=1 App schliessen"
set "C=powershell -NoProfile -ExecutionPolicy Bypass -File "%HH%\tools\app_schliessen.ps1""
call :lauf

set "L=%ST%\Status_WS4f3_2.txt"
set "N=2 bauen.cmd (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WS4f3_3.txt"
set "N=3 Wellen 3 mit Feldsuche, Vergleich bei der Belichtung des Bilds"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4f3_ -Dstudio.feld=2 -Dstudio.feld.tiefe=2:0.3 -Dstudio.feld.bis=60 -Dstudio.licht=2 -Dstudio.ohne=truebe,schaum -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 2"
call :lauf
popd

echo [%DATE% %TIME%] Start  4 App oeffnen
>>"%UE%" echo [%DATE% %TIME%] Start  4 App oeffnen (Xaver, Studio)
start "HalligHooge" java %U% -Dstudio=an --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar --szenen src\szenen\Hooge.szenen --szenario xaver --arbeitsbereich studio
>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME%
timeout /t 10 >nul
goto :eof

:abbruch
>>"%UE%" echo.
>>"%UE%" echo ABBRUCH %DATE% %TIME% (bauen.cmd Exit %E%)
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
