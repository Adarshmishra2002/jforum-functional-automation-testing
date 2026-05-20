#!/bin/bash
set -e

echo "======================================"
echo " jForum Functional Test Suite"
echo "======================================"

cd /home/adarsh/functional-testing
source /home/adarsh/functional-testing/venv/bin/activate

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT_DIR="/home/adarsh/functional-testing/reports/${TIMESTAMP}"
mkdir -p "${REPORT_DIR}"

echo "[INFO] Running all tests in headless mode..."

/home/adarsh/functional-testing/venv/bin/robot \
  --variable BROWSER:headless-chrome \
  --outputdir "${REPORT_DIR}" \
  --output output.xml \
  --log log.html \
  --report report.html \
  --report-title "jForum Functional Test Report" \
  /home/adarsh/functional-testing/tests/

EXIT_CODE=$?

echo ""
echo "======================================"
if [ $EXIT_CODE -eq 0 ]; then
  echo " RESULT: ALL TESTS PASSED ✅"
else
  echo " RESULT: SOME TESTS FAILED ❌"
fi
echo " Reports saved in: ${REPORT_DIR}"
echo "======================================"

exit $EXIT_CODE
