@echo off
setlocal ENABLEDELAYEDEXPANSION
title YouTube Academy - AI Video Suite Installer
chcp 65001 >nul

REM ===== Go to script folder =====
cd /d "%~dp0"

echo =====================================================
echo  YouTube Academy - AI Video Suite Installer
echo  ComfyUI + AnimateDiff + Flux video toolkit
echo =====================================================
echo.

REM ===== Create / update prerequisites.txt =====
>prerequisites.txt echo Prerequisites for "YouTube Academy AI Video Suite":
>>prerequisites.txt echo - Windows 10 or 11, 64-bit
>>prerequisites.txt echo - Python 3.10.x or 3.11.x with "Add Python to PATH" enabled
>>prerequisites.txt echo - Git for Windows
>>prerequisites.txt echo - NVIDIA GPU with updated drivers is recommended
>>prerequisites.txt echo After installing these, run install.bat again.

REM ===== Check Python =====
where python >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python was not found.
    echo Please install Python 3.10 or 3.11 and make sure "Add Python to PATH" is checked.
    goto END
)

REM ===== Check Git =====
where git >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Git was not found.
    echo Please install "Git for Windows" and then run this installer again.
    goto END
)

REM ===== Create venv if needed =====
if not exist venv (
    echo [INFO] Creating Python virtual environment "venv" ...
    python -m venv venv
    if errorlevel 1 (
        echo [ERROR] Failed to create virtual environment.
        goto END
    )
)

REM ===== Activate venv =====
call "%~dp0venv\Scripts\activate.bat"
if errorlevel 1 (
    echo [ERROR] Failed to activate virtual environment.
    goto END
)

REM ===== Upgrade pip =====
echo [INFO] Upgrading pip ...
python -m pip install --upgrade pip

REM ===== Install Torch (CUDA if NVIDIA exists, otherwise CPU) =====
echo [INFO] Checking for NVIDIA GPU ...
nvidia-smi >nul 2>&1
if errorlevel 1 (
    echo [WARN] NVIDIA GPU not detected. Installing CPU version of Torch.
    python -m pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu
) else (
    echo [INFO] NVIDIA GPU detected. Installing CUDA Torch.
    python -m pip install torch torchvision --index-url https://download.pytorch.org/whl/cu121
)

if errorlevel 1 (
    echo [ERROR] Failed to install Torch / Torchvision.
    echo Check your internet connection and try again.
    goto END
)

REM ===== Clone ComfyUI =====
if not exist ComfyUI (
    echo [INFO] Cloning ComfyUI ...
    git clone https://github.com/comfyanonymous/ComfyUI.git
    if errorlevel 1 (
        echo [ERROR] Failed to clone ComfyUI.
        goto END
    )
) else (
    echo [INFO] ComfyUI folder already exists, skipping clone.
)

REM ===== Install ComfyUI requirements =====
cd ComfyUI
echo [INFO] Installing ComfyUI Python requirements ...
python -m pip install -r requirements.txt
if errorlevel 1 (
    echo [ERROR] Failed to install ComfyUI requirements.
    goto END
)

REM ===== Install custom nodes =====
if not exist custom_nodes mkdir custom_nodes
cd custom_nodes

if not exist ComfyUI-AnimateDiff-Evolved (
    echo [INFO] Cloning AnimateDiff Evolved ...
    git clone https://github.com/Kosinkadink/ComfyUI-AnimateDiff-Evolved.git
)

if not exist x-flux-comfyui (
    echo [INFO] Cloning x-flux-comfyui ...
    git clone https://github.com/XLabs-AI/x-flux-comfyui.git
)

if not exist comfyui-deforum-x-flux-nodes (
    echo [INFO] Cloning comfyui-deforum-x-flux-nodes ...
    git clone https://github.com/A043-studios/comfyui-deforum-x-flux-nodes.git
)

if not exist ComfyUI_Fill-Nodes (
    echo [INFO] Cloning ComfyUI_Fill-Nodes ...
    git clone https://github.com/filliptm/ComfyUI_Fill-Nodes.git
)

cd ..

REM ===== Ensure models and workflow folders exist =====
if not exist models mkdir models
if not exist example_workflows mkdir example_workflows

cd /d "%~dp0"

REM ===== Copy YouTube Academy workflows if present =====
if exist "%~dp0workflows" (
    echo [INFO] Copying YouTube Academy workflows ...

    if not exist "ComfyUI\example_workflows" mkdir "ComfyUI\example_workflows"
    copy /Y "workflows\*.json" "ComfyUI\example_workflows\" >nul 2>&1

    if not exist "ComfyUI\user" mkdir "ComfyUI\user"
    if not exist "ComfyUI\user\default" mkdir "ComfyUI\user\default"
    if not exist "ComfyUI\user\default\workflows" mkdir "ComfyUI\user\default\workflows"
    copy /Y "workflows\*.json" "ComfyUI\user\default\workflows\" >nul 2>&1
) else (
    echo [WARN] "workflows" folder not found. No preset workflows were copied.
)

REM ===== Create run_comfyui.bat =====
echo [INFO] Creating run_comfyui.bat ...

>run_comfyui.bat echo @echo off
>>run_comfyui.bat echo title YouTube Academy - AI Video Suite
>>run_comfyui.bat echo chcp 65001 ^>nul
>>run_comfyui.bat echo echo ================================================
>>run_comfyui.bat echo echo  Welcome to YouTube Academy AI Video Suite
>>run_comfyui.bat echo echo  Local AI for video and animation creation
>>run_comfyui.bat echo echo  Licensed exclusively to "YouTube Academy"
>>run_comfyui.bat echo echo  Unauthorized redistribution may lead to strikes
>>run_comfyui.bat echo echo ================================================
>>run_comfyui.bat echo cd /d "%%~dp0"
>>run_comfyui.bat echo call "venv\Scripts\activate.bat"
>>run_comfyui.bat echo cd ComfyUI
>>run_comfyui.bat echo python main.py
>>run_comfyui.bat echo echo.
>>run_comfyui.bat echo echo If the browser did not open automatically,
>>run_comfyui.bat echo echo open this address in your browser:
>>run_comfyui.bat echo echo   http://127.0.0.1:8188
>>run_comfyui.bat echo echo.
>>run_comfyui.bat echo pause

echo.
echo =====================================================
echo  Installation finished successfully.
echo  You can now run:  run_comfyui.bat
echo  The panel will open in your browser.
echo =====================================================
echo.

REM ===== Auto-run ComfyUI once after install =====
call run_comfyui.bat

:END
echo.
echo Press any key to close...
pause >nul
endlocal
