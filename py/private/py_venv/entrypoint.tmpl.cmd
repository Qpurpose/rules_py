@echo off
setlocal EnableExtensions EnableDelayedExpansion

if /I "{{DEBUG}}"=="true" echo on

call :init_runfiles || exit /b 1
call :rlocation "{{VENV}}" || exit /b 1
set "VIRTUAL_ENV=!RLOCATION!"
set "PATH=%VIRTUAL_ENV%\Scripts;%PATH%"

{{PYTHON_ENV}}

set "MAIN_ARG="
if not "{{MAIN}}"=="" (
    call :rlocation "{{MAIN}}" || exit /b 1
    set "MAIN_ARG=!RLOCATION!"
)

"%VIRTUAL_ENV%\Scripts\python.exe" {{INTERPRETER_FLAGS}} !MAIN_ARG! %*
exit /b %ERRORLEVEL%

:init_runfiles
if defined RUNFILES_DIR if exist "%RUNFILES_DIR%" exit /b 0

if exist "%~f0.runfiles" (
    set "RUNFILES_DIR=%~f0.runfiles"
    exit /b 0
)

if not defined RUNFILES_MANIFEST_FILE if exist "%~f0.runfiles_manifest" set "RUNFILES_MANIFEST_FILE=%~f0.runfiles_manifest"
if not defined RUNFILES_MANIFEST_FILE if exist "%~f0.exe.runfiles_manifest" set "RUNFILES_MANIFEST_FILE=%~f0.exe.runfiles_manifest"

if defined RUNFILES_MANIFEST_FILE (
    set "RUNFILES_DIR=%RUNFILES_MANIFEST_FILE:_manifest=%"
    exit /b 0
)

echo ERROR: Unable to locate runfiles directory for %~f0 1>&2
exit /b 1

:rlocation
set "RLOCATION="
set "logical=%~1"

if defined RUNFILES_DIR (
    set "candidate=%RUNFILES_DIR%\%logical:/=\%"
    if exist "!candidate!" (
        set "RLOCATION=!candidate!"
        exit /b 0
    )
)

if defined RUNFILES_MANIFEST_FILE (
    for /f "tokens=1,* delims= " %%A in ('findstr /b /l /c:"%logical% " "%RUNFILES_MANIFEST_FILE%"') do (
        if "%%A"=="%logical%" (
            set "RLOCATION=%%B"
            exit /b 0
        )
    )
)

echo ERROR: Unable to resolve runfile %logical% 1>&2
exit /b 1
