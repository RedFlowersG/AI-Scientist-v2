@echo off
rem AI-Scientist-v2 ideation launcher for Windows
setlocal enabledelayedexpansion
cd /d "%~dp0"

if exist ".env" (
  for /f "usebackq tokens=1,* delims==" %%A in (".env") do set "%%A=%%B"
)
if not defined DEEPSEEK_API_KEY (
  echo [ERROR] DEEPSEEK_API_KEY not found. Put it in .env like: DEEPSEEK_API_KEY=sk-xxx
  exit /b 1
)

if not exist ".venv\Scripts\python.exe" (
  echo [ERROR] .venv not found. Create it with:
  echo   python -m venv .venv
  echo   .venv\Scripts\python.exe -m pip install openai anthropic backoff tiktoken requests
  exit /b 1
)

if not defined MODEL set MODEL=deepseek-v4-flash
if not defined GEN set GEN=1
if not defined REF set REF=3

if not exist "runs" mkdir runs
copy /Y "ai_scientist\ideas\i_cant_believe_its_not_better.md" "runs\workshop.md" >nul

echo Model=%MODEL% GEN=%GEN% REF=%REF%
.venv\Scripts\python.exe ai_scientist\perform_ideation_temp_free.py --workshop-file runs\workshop.md --model %MODEL% --max-num-generations %GEN% --num-reflections %REF%
echo Done. Output: runs\workshop.json
