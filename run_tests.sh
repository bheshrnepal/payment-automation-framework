#!/usr/bin/env bash
# Starts the demo app, runs the Robot suites, then stops the app.
#
# Usage:
#   ./run_tests.sh                 # run everything
#   ./run_tests.sh --include smoke # only smoke tests
#   ./run_tests.sh --include api   # only API tests
#   PARALLEL=1 ./run_tests.sh      # run suites in parallel with pabot
set -e
cd "$(dirname "$0")"

python3 demo_app/app.py > results/app.log 2>&1 &
APP_PID=$!
trap 'kill $APP_PID 2>/dev/null' EXIT

# wait until the app answers
for i in {1..20}; do
  curl -s http://127.0.0.1:5050/api/health > /dev/null && break
  sleep 0.5
done

if [ "${PARALLEL:-0}" = "1" ]; then
  pabot --processes 3 --outputdir results --variable ENV:local "$@" tests/
else
  robot --outputdir results --variable ENV:local "$@" tests/
fi
