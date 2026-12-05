@echo off
rem WS3i (Werkbuch Wellenstudio 5): Suche nach dem Graben in Wellen 2. Teil 1: Loeser auf der Karte allein, Wellen 2 und
rem Abwandlungen (s 0, Hs 1,6, 1 m Gitter, schmal), je 120 s. Teil 2: Karte und Referenz im Gleichschritt, 768 x 128, 90 s.
rem Schritte: 0 Studio schliessen; 1 bauen; 2 Teil 1; 3 Teil 2. Rund 20 min. Bitte nichts am PC tun.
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
set "UE=%ST%\Status_WS3i_.txt"
>"%UE%" echo Lauf WS3i (Wellenstudio, Graben), gestartet %DATE% %TIME%
for %%N in (0 1 2 3) do >"%ST%\Status_WS3i_%%N.txt" echo Status_WS3i_%%N

rem ---------------------------------------------------------------- 0 Studio schliessen (sonst ist dist\Renderer.jar belegt)
set "L=%ST%\Status_WS3i_0.txt"
set "N=0 Studio schliessen"
set "C=powershell -NoProfile -Command "foreach($y in @(Get-Process javaw -ErrorAction SilentlyContinue)){ if($y.MainWindowTitle -like 'Wellenstudio*'){ 'schliesse '+$y.Id; [void]$y.CloseMainWindow() } }; Start-Sleep -Seconds 4""
call :lauf

rem ---------------------------------------------------------------- 1 Renderer bauen (ohne clean, ohne Paketpruefung)
set "L=%ST%\Status_WS3i_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
set "L=%ST%\Status_WS3i_2.txt"
set "N=2 Graben, Teil 1: Karte allein mit Abwandlungen"
set "C=%R% com.dan.lauf.demo.GrabenSuche 1"
call :lauf
set "E2=%E%"

set "L=%ST%\Status_WS3i_3.txt"
set "N=3 Graben, Teil 2: Karte gegen Referenz im Gleichschritt"
set "C=%R% com.dan.lauf.demo.GrabenSuche 2"
call :lauf
set "E3=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Teil 1 %E2%, Teil 2 %E3%)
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
