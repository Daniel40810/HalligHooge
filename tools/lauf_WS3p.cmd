@echo off
rem WS3p (Werkbuch Wellenstudio 6): Suche B22 weiter - Dispersion bis 2,5 m mit voller Pruefung (ungueltige Zellen, groesster
rem Ausschlag; Wellen 2, Wellen 1, Wellen 2 ohne mittelfrei) und Shapiro-Filter 4. Ordnung alle 25 bzw. 10 Schritte, je 300 s.
rem Schritte: 0 schliessen; 1 bauen; 2 Graben-Suche Teile 8 und 7. Rund 25 min. Bitte nichts am PC tun.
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
set "UE=%ST%\Status_WS3p_.txt"
>"%UE%" echo Lauf WS3p (Wellenstudio, Dispersion und Filter), gestartet %DATE% %TIME%
for %%N in (0 1 2) do >"%ST%\Status_WS3p_%%N.txt" echo Status_WS3p_%%N

rem ---------------------------------------------------------------- 0 Studio schliessen (sonst ist dist\Renderer.jar belegt)
set "L=%ST%\Status_WS3p_0.txt"
set "N=0 Studio schliessen"
set "C=powershell -NoProfile -Command "foreach($y in @(Get-Process javaw -ErrorAction SilentlyContinue)){ if($y.MainWindowTitle -like 'Wellenstudio*'){ 'schliesse '+$y.Id; [void]$y.CloseMainWindow() } }; Start-Sleep -Seconds 4""
call :lauf

rem ---------------------------------------------------------------- 1 Renderer bauen (ohne clean, ohne Paketpruefung)
set "L=%ST%\Status_WS3p_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
set "L=%ST%\Status_WS3p_2.txt"
set "N=2 Graben, Teile 8 und 7: Dispersion bis 2,5 m, Filter"
set "C=%R% com.dan.lauf.demo.GrabenSuche 87"
call :lauf
set "E2=%E%"


popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Graben %E2%)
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
