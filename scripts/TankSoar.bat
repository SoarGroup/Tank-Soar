@echo off
rem Build (first time) and start TankSoar with the GUI on Windows.
rem Usage: set SOAR_HOME=C:\path\to\SoarSuite_9.6.x-Multiplatform
rem        scripts\TankSoar.bat [config.cnf]      (default: environment\config\tanksoar.cnf)
rem Needs a Java JDK (javac) on the PATH. Not yet tested on Windows.
setlocal
if "%SOAR_HOME%"=="" (echo Set SOAR_HOME to the SoarSuite folder & exit /b 1)
set REPO=%~dp0..
set ENV=%REPO%\environment
set NATIVE=%SOAR_HOME%\bin\win_x86-64
set CP=%SOAR_HOME%\bin\java\*;%ENV%\lib\commons-logging-1.1.1.jar;%ENV%\lib\log4j-1.2.15.jar;%ENV%\lib\stopwatch-0.4-with-deps.jar;%NATIVE%\swt.jar
if not exist "%REPO%\build\classes" (
  mkdir "%REPO%\build\classes"
  dir /s /b "%ENV%\src\main\java\*.java" > "%REPO%\build\sources.txt"
  javac -nowarn -d "%REPO%\build\classes" -cp "%CP%" @"%REPO%\build\sources.txt" || exit /b 1
  xcopy /e /i /q /y "%ENV%\src\main\resources" "%REPO%\build\classes" > nul
)
set CNF=%~f1
if "%CNF%"=="" set CNF=%ENV%\config\tanksoar.cnf
set PATH=%NATIVE%;%PATH%
cd /d "%ENV%"
java -Djava.library.path="%NATIVE%" -cp "%CP%;%REPO%\build\classes" edu.umich.soar.gridmap2d.Gridmap2D "%CNF%"
