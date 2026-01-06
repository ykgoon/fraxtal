#!/bin/bash

PROJECT_DIR="$(pwd)"
BUILD_DIR="$PROJECT_DIR/build/web"
GODOT_BIN="godot" # or full path like /usr/bin/godot

echo "Building Godot project..."
$GODOT_BIN --headless --export-release "Web" "$BUILD_DIR/index.html"

if [ $? -eq 0 ]; then
    echo "Build successful at $(date '+%H:%M:%S')"
else
    echo "Build failed!"
fi