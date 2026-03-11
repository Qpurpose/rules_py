@echo off
setlocal EnableExtensions

set "PYTHON_BIN={{PYTHON_BIN}}"

if not defined VIRTUAL_ENV goto run_direct

if not exist "%VIRTUAL_ENV%\Scripts" mkdir "%VIRTUAL_ENV%\Scripts" >nul 2>nul
set "PYTHON_REAL=%VIRTUAL_ENV%\Scripts\python.exe"
for %%I in ("%PYTHON_BIN%") do set "PYTHON_DIR=%%~dpI"

if not exist "%PYTHON_REAL%" (
    copy /Y "%PYTHON_BIN%" "%PYTHON_REAL%" >nul || goto run_direct
    copy /Y "%PYTHON_DIR%python*.dll" "%VIRTUAL_ENV%\Scripts\" >nul 2>nul
    copy /Y "%PYTHON_DIR%vcruntime*.dll" "%VIRTUAL_ENV%\Scripts\" >nul 2>nul
)

"%PYTHON_REAL%" %*
exit /b %ERRORLEVEL%

:run_direct
"%PYTHON_BIN%" %*
exit /b %ERRORLEVEL%
