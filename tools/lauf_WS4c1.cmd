@echo off
rem WS4c1 (Werkbuch Wellenstudio 9): Wellen 4 im Augenblick des Brechens (WSF22 A, Kamera 1,5 m naeher), Wellen 5 Licht
rem messen (WSF21 A): HDR-Bild, Himmelsbogen zur Sonne, Kette Szene -> Bild, dazu ohne Kurve und mit klarer Luft.
rem Schritte: 0 schliessen; 1 bauen; 2 Wellen 4; 3 Wellen 5 messen; 4 Studio. Rund 9 min. Bitte nichts am PC tun.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "ST=%HH%\docs\status"
set "WS=%ST%\wellenstudio"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx8g -cp dist\Renderer.jar"
set "ANT=ant"
where ant >nul 2>nul || set "ANT=C:\Program Files\Apache NetBeans\extide\ant\bin\ant.bat"

if not exist "%WS%" mkdir "%WS%"
set "UE=%ST%\Status_WS4c1_.txt"
>"%UE%" echo Lauf WS4c1 (Wellenstudio, Brechen Wellen 4, Licht Wellen 5), gestartet %DATE% %TIME%
for %%N in (0 1 2 3) do >"%ST%\Status_WS4c1_%%N.txt" echo Status_WS4c1_%%N

rem ---------------------------------------------------------------- 0 Studio schliessen (sonst ist dist\Renderer.jar belegt)
set "L=%ST%\Status_WS4c1_0.txt"
set "N=0 Studio schliessen"
set "C=powershell -NoProfile -Command "foreach($y in @(Get-Process javaw -ErrorAction SilentlyContinue)){ if($y.MainWindowTitle -like 'Wellenstudio*'){ 'schliesse '+$y.Id; [void]$y.CloseMainWindow() } }; Start-Sleep -Seconds 4""
call :lauf

rem ---------------------------------------------------------------- 1 Renderer bauen (ohne clean, ohne Paketpruefung)
set "L=%ST%\Status_WS4c1_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

pushd "%RE%"


set "L=%ST%\Status_WS4c1_2.txt"
set "N=2 Wellen 4 im Augenblick des Brechens (768 x 512 zu 0,5 m, Vorlauf 180 s, Kamera 0,5 m hinter der Wasserlinie)"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4c1_ -Dstudio.brechen=3 com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 3"
call :lauf
set "E2=%E%"

if not exist "D:\Daten\HalligHooge\wellenstudio" mkdir "D:\Daten\HalligHooge\wellenstudio"
set "L=%ST%\Status_WS4c1_3.txt"
set "N=3 Wellen 5 Licht messen: HDR, Himmelsbogen, Kette, ohne Kurve, klare Luft (Rohdaten nach D:\Daten\HalligHooge\wellenstudio)"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4c1_ -Dstudio.licht=4 -Dstudio.ohne=kurve,dunst -Dstudio.roh=D:\Daten\HalligHooge\wellenstudio com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 4"
call :lauf
set "E3=%E%"
popd

>>"%UE%" echo [%DATE% %TIME%] Start  4 Wellenstudio (Fenster bleibt offen)
call "%RE%\tools\wellenstudio.cmd"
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
type "%L%" >>"%UE%"
goto :eof
