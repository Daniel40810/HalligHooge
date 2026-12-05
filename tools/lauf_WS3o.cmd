@echo off
rem WS3o (Werkbuch Wellenstudio 6): Suche B22 weiter - Tiefe in allen Dispersionsgliedern begrenzt (3 und 2,5 m bei 0,5 m
rem Gitter; die expliziten d^3-Glieder wachsen mit (d/dx)^3), je 300 s. Schritte: 0 schliessen; 1 bauen; 2 Graben-Suche Teil 6.
rem Rund 13 min. Bitte nichts am PC tun.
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
set "UE=%ST%\Status_WS3o_.txt"
>"%UE%" echo Lauf WS3o (Wellenstudio, Dispersion), gestartet %DATE% %TIME%
for %%N in (0 1 2) do >"%ST%\Status_WS3o_%%N.txt" echo Status_WS3o_%%N

rem ---------------------------------------------------------------- 0 Studio schliessen (sonst ist dist\Renderer.jar belegt)
set "L=%ST%\Status_WS3o_0.txt"
set "N=0 Studio schliessen"
set "C=powershell -NoProfile -Command "foreach($y in @(Get-Process javaw -ErrorAction SilentlyContinue)){ if($y.MainWindowTitle -like 'Wellenstudio*'){ 'schliesse '+$y.Id; [void]$y.CloseMainWindow() } }; Start-Sleep -Seconds 4""
call :lauf

rem ---------------------------------------------------------------- 1 Renderer bauen (ohne clean, ohne Paketpruefung)
set "L=%ST%\Status_WS3o_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
set "L=%ST%\Status_WS3o_2.txt"
set "N=2 Graben, Teil 6: Tiefe in der Dispersion begrenzt"
set "C=%R% com.dan.lauf.demo.GrabenSuche 6"
call :lauf
set "E2=%E%"


popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Dispersion %E2%)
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
