# About

This is a WebXR project done with Godot game engine.

Its objective is to display a dynamically generated fractal kaleidoscope in 360 degree to be viewed from within a virtual reality web browser.

The kaleiscope would zoom in infinitely where the user is facing initially, and continue to zoom out infinitely behind the user.

# Development

Send commands to Godot in *headless* mode.

## Live Development Setup

This project includes a live-coding environment for rapid iteration:

### Prerequisites
```bash
# Install inotify-tools for file watching
sudo pacman -S inotify-tools

# Install browser-sync
npm install -g browser-sync
```

### Available Make Commands
- `make build` - Build the Godot project for Web
- `make watch` - Watch for changes and automatically rebuild
- `make serve` - Serve the built project with BrowserSync
- `make dev` - Run watch and serve in parallel for live development
- `make clean` - Remove build artifacts

### Workflow
For live development, run `make dev` which will:
1. Build the project initially
2. Watch for changes to .gd, .tscn, .tres, .shader, and .gdshader files
3. Automatically rebuild when changes are detected
4. Serve the project at http://localhost:8000 with auto-refresh
