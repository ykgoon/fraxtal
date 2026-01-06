#!/bin/bash

PROJECT_DIR="$(pwd)"
WATCH_DIRS="." # Watch current directory

echo "Watching for changes in .gd, .tscn, .tres files..."
echo "Press Ctrl+C to stop"

# Initial build
./build.sh

# Watch for changes
inotifywait -m -r -e modify,create,delete \
    --include '\.(gd|tscn|tres|shader|gdshader)$' \
    $WATCH_DIRS | while read path action file; do
    echo "Detected $action on $file"
    ./build.sh
done