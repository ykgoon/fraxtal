# Makefile for Fraxtal WebXR Project

# Default target
help:
	@echo "Available targets:"
	@echo "  build    - Build the Godot project for Web"
	@echo "  watch    - Watch for changes and automatically rebuild"
	@echo "  serve    - Serve the built project with BrowserSync"
	@echo "  dev      - Run watch and serve in parallel for live development"
	@echo "  clean    - Remove build artifacts"

build:
	@echo "Building Godot project..."
	@./build.sh

watch:
	@echo "Starting file watcher..."
	@./watch.sh

serve:
	@echo "Starting BrowserSync server..."
	@./serve.sh

dev:
	@echo "Starting live development environment..."
	@echo "Building initial version..."
	@./build.sh
	@echo "Starting file watcher and server in background..."
	@./watch.sh &
	@./serve.sh

clean:
	@echo "Removing build artifacts..."
	@rm -rf build/

.PHONY: help build watch serve dev clean