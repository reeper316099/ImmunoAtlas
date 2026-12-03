#!/usr/bin/env bash
# Tests and lints the Python pipeline. Needs: pip install -r pipeline/requirements.txt
set -euo pipefail
cd "$(dirname "$0")/../pipeline"
py="${PYTHON:-.venv/bin/python}"
"$py" -m ruff check .
"$py" -m ruff format --check .
"$py" -m pytest -q
"$py" validate_base.py
