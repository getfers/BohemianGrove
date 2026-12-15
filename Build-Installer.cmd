@echo off
setlocal
cd /d "%~dp0" || exit /b 1
if not defined UNITY_EXE set "UNITY_EXE=%ProgramFiles%\Unity\Hub\Editor\2022.3.62f1\Editor\Unity.exe"
if not exist "%UNITY_EXE%" (
  echo Unity 2022.3.62f1 not found. See SETUP_GUIDE.md or set UNITY_EXE.
  pause
  exit /b 1
)
if not exist Builds mkdir Builds
"%UNITY_EXE%" -batchmode -quit -nographics -projectPath "%CD%" -buildTarget Win64 -executeMethod BuildScript.BuildInstaller -logFile "%CD%\Builds\installer.log"
if errorlevel 1 goto failed
if not exist "Builds\BohemianGrove_Setup.exe" goto failed
echo Ready: Builds\BohemianGrove_Setup.exe
pause
exit /b 0
:failed
echo Build failed. See Builds\installer.log and SETUP_GUIDE.md.
pause
exit /b 1
