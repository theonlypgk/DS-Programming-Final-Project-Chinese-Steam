#!/bin/bash
# Double-click this file to run the whole project: packages, notebook and report.
cd "$(dirname "$0")" || exit 1

# Hide messages that are not errors.
export PIP_DISABLE_PIP_VERSION_CHECK=1

# Download Quarto and Python into .tools if this computer does not have them. Tools that are already there are skipped.
export PATH="$PATH:$PWD/.tools/quarto/bin:/opt/homebrew/bin:/usr/local/bin"
if ! command -v quarto >/dev/null; then
    echo "Quarto is missing. Downloading it, 210 MB, please wait ..."
    mkdir -p .tools/quarto
    curl -fL -# https://github.com/quarto-dev/quarto-cli/releases/download/v1.8.27/quarto-1.8.27-macos.tar.gz | tar -xz -C .tools/quarto
fi
command -v quarto >/dev/null || { echo "Quarto could not be downloaded. Check the internet and double-click run.command again."; exit 1; }

[ -x .venv/bin/python ] || python3.13 -m venv .venv 2>/dev/null
if [ ! -x .venv/bin/python ]; then
    echo "Python 3.13 is missing. Downloading it, please wait ..."
    mkdir -p .tools/uv
    CHIP=$([ "$(uname -m)" = arm64 ] && echo aarch64 || echo x86_64)
    curl -fL -# "https://github.com/astral-sh/uv/releases/download/0.14.0/uv-$CHIP-apple-darwin.tar.gz" | tar -xz --strip-components=1 -C .tools/uv
    .tools/uv/uv venv --clear --seed --python 3.13 .venv
fi
[ -x .venv/bin/python ] || { echo "Python 3.13 could not be downloaded. Check the internet and double-click run.command again."; exit 1; }

# Delete the old results first, so that everything seen afterwards comes from this run.
rm -f report/report.pdf
.venv/bin/python -c "import json, pathlib; p = pathlib.Path('scripts/steam_chinese_analysis.ipynb'); n = json.loads(p.read_text(encoding='utf-8')); [c.update(outputs=[], execution_count=None) for c in n['cells'] if c['cell_type'] == 'code']; p.write_text(json.dumps(n, indent=1, ensure_ascii=False) + chr(10), encoding='utf-8'); [f.unlink() for f in pathlib.Path('outputs').rglob('*.*') if f.is_file() and f.name != '.gitkeep']" || { echo "The old results were not deleted. Read the message above."; exit 1; }
echo "[1/3] Old results deleted: report.pdf, notebook outputs, tables, graphs and models."
echo "      Started at $(date +%H:%M:%S)"
open report

echo "[2/3] Installing the packages. The first run takes a few minutes, please wait ..."
.venv/bin/python -m pip install -q -r requirements.txt || { echo "The packages were not installed. Read the message above."; exit 1; }

echo "[3/3] Running the notebook and building the report. The first run also downloads 650 MB of data, please wait ..."
.venv/bin/python -m nbconvert --log-level=ERROR --ExecutePreprocessor.extra_arguments=--log-level=40 --to notebook --execute --inplace scripts/steam_chinese_analysis.ipynb || { echo "The notebook stopped with an error. Read the message above."; exit 1; }

echo "Finished at $(date +%H:%M:%S). New results: report/report.pdf and scripts/steam_chinese_analysis.ipynb"
open report/report.pdf
command -v code >/dev/null && code . scripts/steam_chinese_analysis.ipynb
exit 0
