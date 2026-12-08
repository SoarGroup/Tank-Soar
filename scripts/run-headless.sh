#!/bin/bash
# Run TankSoar without the GUI from a configuration file (see config/headless-example.cnf).
# Usage: SOAR_HOME=/path/to/SoarSuite_9.6.x-Multiplatform scripts/run-headless.sh <config.cnf>
# Paths in the configuration (map, productions) are relative to environment/.
# Linux; on a Mac set PLATFORM=mac_x86-64 or mac_ARM64.
set -e
: "${SOAR_HOME:?set SOAR_HOME to the SoarSuite folder (the one holding bin/java)}"
CNF="$(realpath "${1:?give a configuration file}")"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
ENV="$REPO/environment"
PLATFORM="${PLATFORM:-linux_x86-64}"
NATIVE="$SOAR_HOME/bin/$PLATFORM"
[ -d "$REPO/build/classes" ] || "$REPO/scripts/build.sh"
CP="$SOAR_HOME/bin/java/*:$ENV/lib/commons-logging-1.1.1.jar:$ENV/lib/log4j-1.2.15.jar:$ENV/lib/stopwatch-0.4-with-deps.jar:$NATIVE/swt.jar:$REPO/build/classes"
cd "$ENV"
export LD_LIBRARY_PATH="$NATIVE${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export DYLD_LIBRARY_PATH="$NATIVE${DYLD_LIBRARY_PATH:+:$DYLD_LIBRARY_PATH}"
exec java -Djava.library.path="$NATIVE" -cp "$CP" edu.umich.soar.gridmap2d.Gridmap2D "$CNF"
