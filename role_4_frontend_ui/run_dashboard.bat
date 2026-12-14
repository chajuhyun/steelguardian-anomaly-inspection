@echo off
chcp 65001 >nul
title POSCO Smart Factory AI Dashboard Launcher
cd /d "%~dp0"

echo ========================================================
echo   POSCO Smart Factory AI Dashboard Starting...
echo ========================================================

set "STREAMLIT_HOST=127.0.0.1"
set "STREAMLIT_PORT=8501"

if exist ".env" (
    for /f "usebackq tokens=1,2 delims==" %%a in (".env") do (
        if "%%a"=="STREAMLIT_HOST" set "STREAMLIT_HOST=%%b"
        if "%%a"=="STREAMLIT_PORT" set "STREAMLIT_PORT=%%b"
    )
)

if exist ".venv\Scripts\streamlit.exe" (
    ".venv\Scripts\streamlit.exe" run app.py --server.address %STREAMLIT_HOST% --server.port %STREAMLIT_PORT% --browser.gatherUsageStats false
) else (
    py -3.12 -m streamlit run app.py --server.address %STREAMLIT_HOST% --server.port %STREAMLIT_PORT% --browser.gatherUsageStats false
)
pause
