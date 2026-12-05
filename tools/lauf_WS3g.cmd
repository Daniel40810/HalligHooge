@echo off
rem WS3g (Werkbuch Wellenstudio 4): Suche. Wellen 2 laeuft am Ende der Erzeugungszone leer (Graben bei x = 67 m). Einmal
rem Wellen 2 allein, einmal nach Wellen 1 wie bisher; beide mit Profil. Schritte: 0 schliessen; 1 bauen; 2 und 3 Standbilder
rem mit Profil; 4 Studio. Rund 10 min. Bitte nichts am PC tun.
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
set "UE=%ST%\Status_WS3g_.txt"
>"%UE%" echo Lauf WS3g (Wellenstudio), gestartet %DATE% %TIME%
for %%N in (0 1 2 3) do >"%ST%\Status_WS3g_%%N.txt" echo Status_WS3g_%%N

rem ---------------------------------------------------------------- 0 Studio schliessen (sonst ist dist\Renderer.jar belegt)
set "L=%ST%\Status_WS3g_0.txt"
set "N=0 Studio schliessen"
set "C=powershell -NoProfile -Command "foreach($y in @(Get-Process javaw -ErrorAction SilentlyContinue)){ if($y.MainWindowTitle -like 'Wellenstudio*'){ 'schliesse '+$y.Id; [void]$y.CloseMainWindow() } }; Start-Sleep -Seconds 4""
call :lauf

rem ---------------------------------------------------------------- 1 Renderer bauen (ohne clean, ohne Paketpruefung)
set "L=%ST%\Status_WS3g_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
set "L=%ST%\Status_WS3g_2.txt"
set "N=2 Wellen 2 allein mit Profil (768 x 512 zu 0,5 m, Vorlauf 90 s)"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS3g_allein_ -Dstudio.profil=1 com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 90 1"
call :lauf
set "E2=%E%"
set "L=%ST%\Status_WS3g_3.txt"
set "N=3 Wellen 1 dann 2, mit Profil (768 x 512 zu 0,5 m, Vorlauf 90 s)"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS3g_folge_ -Dstudio.profil=1 com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 90 0,1"
call :lauf
set "E3=%E%"
popd

>>"%UE%" echo [%DATE% %TIME%] Start  4 Wellenstudio (Fenster bleibt offen)
call "%RE%\tools\wellenstudio.cmd"
>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (allein %E2%, Folge %E3%)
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
