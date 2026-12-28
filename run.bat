@echo off
rem Double-click this file to run the whole project: packages, notebook and report.
cd /d "%~dp0"

rem Read text as UTF-8, because the names in the report have Vietnamese letters. Hide messages that are not errors.
set PYTHONUTF8=1
set PIP_DISABLE_PIP_VERSION_CHECK=1
set PYTHONWARNINGS=ignore::RuntimeWarning:zmq._future

rem Download Quarto and Python into .tools if this computer does not have them. Tools that are already there are skipped.
set "PATH=%~dp0.tools\quarto\bin;%PATH%"
where quarto >nul 2>nul || (
    echo Quarto is missing. Downloading it, 130 MB, please wait ...
    if not exist ".tools\quarto" mkdir ".tools\quarto"
    "%SystemRoot%\System32\curl.exe" -f -L -# -o ".tools\quarto.zip" https://github.com/quarto-dev/quarto-cli/releases/download/v1.8.27/quarto-1.8.27-win.zip
    "%SystemRoot%\System32\tar.exe" -xf ".tools\quarto.zip" -C ".tools\quarto"
)
where quarto >nul 2>nul || (echo Quarto could not be downloaded. Check the internet and double-click run.bat again. & pause & exit /b 1)

if not exist ".venv\Scripts\python.exe" py -3.13 -m venv .venv 2>nul
if not exist ".venv\Scripts\python.exe" (
    echo Python 3.13 is missing. Downloading it, please wait ...
    if not exist ".tools\uv" mkdir ".tools\uv"
    "%SystemRoot%\System32\curl.exe" -f -L -# -o ".tools\uv.zip" https://github.com/astral-sh/uv/releases/download/0.14.0/uv-x86_64-pc-windows-msvc.zip
    "%SystemRoot%\System32\tar.exe" -xf ".tools\uv.zip" -C ".tools\uv"
    ".tools\uv\uv.exe" venv --clear --seed --python 3.13 .venv
)
if not exist ".venv\Scripts\python.exe" (echo Python 3.13 could not be downloaded. Check the internet and double-click run.bat again. & pause & exit /b 1)

rem Delete the old results first, so that everything seen afterwards comes from this run.
if exist "report\report.pdf" del /q "report\report.pdf"
if exist "report\report.pdf" (echo report.pdf is open. Close it and double-click run.bat again. & pause & exit /b 1)
".venv\Scripts\python.exe" -c "import json, pathlib; p = pathlib.Path('scripts/steam_chinese_analysis.ipynb'); n = json.loads(p.read_text(encoding='utf-8')); [c.update(outputs=[], execution_count=None) for c in n['cells'] if c['cell_type'] == 'code']; p.write_text(json.dumps(n, indent=1, ensure_ascii=False) + chr(10), encoding='utf-8'); [f.unlink() for f in pathlib.Path('outputs').rglob('*.*') if f.is_file() and f.name != '.gitkeep']" || (echo The old results were not deleted. Read the message above. & pause & exit /b 1)
echo [1/3] Old results deleted: report.pdf, notebook outputs, tables, graphs and models.
echo       Started at %time:~0,8%
start "" "report"

echo [2/3] Installing the packages. The first run takes a few minutes, please wait ...
".venv\Scripts\python.exe" -m pip install -q -r requirements.txt || (echo The packages were not installed. Read the message above. & pause & exit /b 1)

echo [3/3] Running the notebook and building the report. The first run also downloads 650 MB of data, please wait ...
".venv\Scripts\python.exe" -m nbconvert --log-level=ERROR --ExecutePreprocessor.extra_arguments=--log-level=40 --to notebook --execute --inplace scripts\steam_chinese_analysis.ipynb || (echo The notebook stopped with an error. Read the message above. & pause & exit /b 1)

echo Finished at %time:~0,8%. New results: report\report.pdf and scripts\steam_chinese_analysis.ipynb
start "" "report\report.pdf"
where code >nul 2>nul && call code . scripts\steam_chinese_analysis.ipynb
pause
