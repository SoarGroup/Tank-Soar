#!/bin/bash
# Build the TankSoar/Eaters environment (Gridmap2D) against an installed SoarSuite 9.6.x.
# Usage: SOAR_HOME=/path/to/SoarSuite_9.6.x-Multiplatform scripts/build.sh
# Output: build/classes (the classes and the image resources).
set -e
: "${SOAR_HOME:?set SOAR_HOME to the SoarSuite folder (the one holding bin/java)}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
ENV="$REPO/environment"
OUT="$REPO/build/classes"
mkdir -p "$OUT"
# The SoarSuite's own sml.jar must match its native library, so the suite's jars come first;
# the environment's lib/ supplies logging, stopwatch and the SWT API stubs used at compile time.
CP="$SOAR_HOME/bin/java/*:$ENV/lib/commons-logging-1.1.1.jar:$ENV/lib/log4j-1.2.15.jar:$ENV/lib/stopwatch-0.4-with-deps.jar:$ENV/lib/swt.jar"
javac -nowarn -d "$OUT" -cp "$CP" $(find "$ENV/src/main/java" -name "*.java")
cp -r "$ENV/src/main/resources/." "$OUT/"
echo "built $OUT"
