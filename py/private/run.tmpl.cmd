@echo off
setlocal EnableExtensions EnableDelayedExpansion

call :init_runfiles || exit /b 1

call :rlocation "{{VENV_TOOL}}" || exit /b 1
set "VENV_TOOL=!RLOCATION!"

if /I "{{RUNFILES_INTERPRETER}}"=="true" (
    call :rlocation "{{ARG_PYTHON}}" || exit /b 1
    set "PYTHON_LOCATION=!RLOCATION!"
) else (
    set "PYTHON_LOCATION={{ARG_PYTHON}}"
)

call :rlocation "{{ARG_PTH_FILE}}" || exit /b 1
set "PTH_FILE=!RLOCATION!"

call :rlocation "{{ENTRYPOINT}}" || exit /b 1
set "ENTRYPOINT_PATH=!RLOCATION!"

set "VIRTUAL_ENV=%RUNFILES_DIR%\{{ARG_VENV_NAME}}"
set "PATH=%VIRTUAL_ENV%\Scripts;%PATH%"
set "VIRTUAL_ENV=%VIRTUAL_ENV%"

"%VENV_TOOL%" ^
    --location "%VIRTUAL_ENV%" ^
    --python "%PYTHON_LOCATION%" ^
    --pth-file "%PTH_FILE%" ^
    --collision-strategy "{{ARG_COLLISION_STRATEGY}}" ^
    --venv-name "{{ARG_VENV_NAME}}"
if errorlevel 1 exit /b %ERRORLEVEL%

{{PYTHON_ENV}}

"%VIRTUAL_ENV%\Scripts\{{EXEC_PYTHON_BIN}}" {{INTERPRETER_FLAGS}} "%ENTRYPOINT_PATH%" %*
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
