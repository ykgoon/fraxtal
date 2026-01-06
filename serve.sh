#!/bin/bash

BUILD_DIR="$(pwd)/build/web"
PORT=8000

echo "Starting BrowserSync on http://localhost:$PORT"
browser-sync start --server "$BUILD_DIR" --port $PORT --no-open --files "$BUILD_DIR/**/*"