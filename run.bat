@echo off
rem Double-click this file to run the whole project: packages, notebook and report.
cd /d "%~dp0"

rem Read text as UTF-8, because the names in the report have Vietnamese letters. Hide messages that are not errors.
set PYTHONUTF8=1
set PIP_DISABLE_PIP_VERSION_CHECK=1
set PYTHONWARNINGS=ignore::RuntimeWarning:zmq._future

rem Stop early if a tool is missing, because the run cannot finish without it.
where quarto >nul 2>nul || (echo Quarto is not installed. See step 1 in README.md. & pause & exit /b 1)
if not exist ".venv\Scripts\python.exe" py -3.13 -m venv .venv
if not exist ".venv\Scripts\python.exe" (echo Python 3.13 is not installed. See step 1 in README.md. & pause & exit /b 1)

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
