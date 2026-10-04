#!/bin/sh
# Packages the data field for every watch in manifest.xml as bin/DotRun.iq, to
# upload to the Connect IQ store (https://apps.garmin.com/developer/upload).
set -eu
cd "$(dirname "$0")/.."
. scripts/sdk.sh
scripts/key.sh
mkdir -p bin
monkeyc -f monkey.jungle -e -y developer_key.der -r -w -o bin/DotRun.iq
echo "Packaged bin/DotRun.iq"
