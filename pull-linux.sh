#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${1:-./linux-kernel}"
FEED_URL="https://www.kernel.org/releases.json"

if ! command -v wget >/dev/null 2>&1; then
    echo "Error: 'wget' is not installed." >&2
    exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
    echo "Error: 'python3' is not installed." >&2
    exit 1
fi

echo "Fetching latest Linux kernel info from kernel.org..."

PARSED_INFO="$(wget -qO- "$FEED_URL" | python3 -c '
import json, sys

data = json.load(sys.stdin)
for rel in data.get("releases", []):
    if rel.get("moniker") == "stable":
        version = rel.get("version", "")
        released = rel.get("released", {}).get("isodate", "Unknown")
        url = rel.get("source", "")
        print(f"{version}|{released}|{url}")
        break
')"

if [ -z "$PARSED_INFO" ]; then
    echo "Error: Could not retrieve the latest stable release info." >&2
    exit 1
fi

IFS='|' read -r VERSION RELEASE_DATE TARBALL_URL <<< "$PARSED_INFO"
ARCHIVE_NAME="$(basename "$TARBALL_URL")"

mkdir -p "$TARGET_DIR"
DEST_PATH="$TARGET_DIR/$ARCHIVE_NAME"

echo "----------------------------------------"
echo "Kernel Version   : Linux $VERSION (stable)"
echo "Release Date     : $RELEASE_DATE"
echo "Target Directory : $TARGET_DIR"
echo "File Name        : $ARCHIVE_NAME"
echo "----------------------------------------"

echo "Downloading source archive with wget..."
wget -c --show-progress -O "$DEST_PATH" "$TARBALL_URL"

FILE_SIZE="$(du -h "$DEST_PATH" | cut -f1)"

echo "Done!"
echo "Saved location   : $DEST_PATH"
echo "File size        : $FILE_SIZE"
