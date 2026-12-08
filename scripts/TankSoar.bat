@echo off
rem Start TankSoar with its GUI on Windows.
rem Usage: scripts\TankSoar.bat [SoarSuite folder] [config.cnf]
rem   SoarSuite folder: a SoarSuite 9.6.x-Multiplatform folder (default: %SOAR_SUITE%).
rem   config.cnf: default config\tanksoar-gui.cnf (paths in it are relative to environment\).
rem Needs Java 8 or later (javaw on the PATH). Uses the prebuilt bin\TankSoar.jar.
setlocal
set REPO=%~dp0..
set SUITE=%~1
if "%SUITE%"=="" set SUITE=%SOAR_SUITE%
if "%SUITE%"=="" (echo Give the SoarSuite folder as the first argument or set SOAR_SUITE & pause & exit /b 1)

rem The suite's first run of setup.bat (or of VisualSoar.bat / SoarJavaDebugger.bat) moves the
rem Windows files from bin\win_x86-64 into bin, and swt.jar into bin\java.
if exist "%SUITE%\bin\Soar.dll" (
  set NATIVE=%SUITE%\bin
  set SWT=%SUITE%\bin\java\swt.jar
) else (
  set NATIVE=%SUITE%\bin\win_x86-64
  set SWT=%SUITE%\bin\win_x86-64\swt.jar
)
if not exist "%NATIVE%\Java_sml_ClientInterface.dll" (echo No Soar Java library in %NATIVE% & pause & exit /b 1)

if "%~2"=="" (set CNF=%REPO%\config\tanksoar-gui.cnf) else (set CNF=%~f2)
set PATH=%NATIVE%;%PATH%
cd /d "%REPO%\environment"
start "TankSoar" javaw -Djava.library.path="%NATIVE%" -cp "%SUITE%\bin\java\*;%SWT%;%REPO%\bin\TankSoar.jar" edu.umich.soar.gridmap2d.Gridmap2D "%CNF%"
