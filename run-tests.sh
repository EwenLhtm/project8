
#!/usr/bin/env bash

set -uo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPORT_DIR="$ROOT_DIR/test-results"

ANGULAR_STATUS=0
JAVA_STATUS=0

mkdir -p "$REPORT_DIR/angular" "$REPORT_DIR/java"

echo "===================================="
echo "       EXECUTION DES TESTS"
echo "===================================="

# ------------------------------------
# 1. TESTS ANGULAR
# ------------------------------------

echo ""
echo ">>> TESTS ANGULAR"

cd "$ROOT_DIR/appAngular" || exit 1

npm ci

if npm test; then
    echo "Angular : SUCCESS"
else
    ANGULAR_STATUS=$?
    echo "Angular : FAILED"
fi

# ------------------------------------
# 2. TESTS JAVA
# ------------------------------------

echo ""
echo ">>> TESTS JAVA"

cd "$ROOT_DIR/appJava" || exit 1

if ./gradlew clean test; then
    echo "Java : SUCCESS"
else
    JAVA_STATUS=$?
    echo "Java : FAILED"
fi

# ------------------------------------
# 3. COPIE DES RAPPORTS JAVA
# ------------------------------------

JAVA_REPORT="$ROOT_DIR/appJava/build/test-results/test"

if [[ -d "$JAVA_REPORT" ]]; then
    find "$JAVA_REPORT" \
        -maxdepth 1 \
        -type f \
        -name 'TEST-*.xml' \
        -exec cp {} "$REPORT_DIR/java/" \;
fi

# ------------------------------------
# 4. BILAN
# ------------------------------------

echo ""
echo "===================================="
echo "             RESULTATS"
echo "===================================="

echo "Angular : $ANGULAR_STATUS"
echo "Java    : $JAVA_STATUS"

echo ""
echo "Rapports disponibles :"

find "$REPORT_DIR" -type f -name '*.xml' -print

if [[ "$ANGULAR_STATUS" -ne 0 || "$JAVA_STATUS" -ne 0 ]]; then
    echo ""
    echo "ECHEC : certains tests ont echoue."
    exit 1
fi

echo ""
echo "SUCCES : tous les tests sont passes."

exit 0
