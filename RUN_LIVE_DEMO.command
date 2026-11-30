#!/bin/bash
# Double-click this file in Finder to run the framework live on your Mac.
cd "$(dirname "$0")"
echo "=== Payment Manager - Robot Framework live demo ==="
if ! command -v python3 >/dev/null; then echo "Python 3 is not installed. Install it from python.org and try again."; read -p "Press Enter to close"; exit 1; fi
echo "Step 1/3: Setting up a Python environment (first time takes ~1 minute)..."
[ -d .venv ] || python3 -m venv .venv
source .venv/bin/activate
pip install -q --upgrade pip
pip install -q -r requirements.txt
echo "Step 2/3: Running all 16 tests - watch the Chrome window!"
chmod +x run_tests.sh
./run_tests.sh --variable HEADLESS:False --variable SPEED:0.6s
echo "Step 3/3: Opening the test report..."
open results/report.html
read -p "Done. Press Enter to close this window."
