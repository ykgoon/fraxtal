# Fraxtal WebXR Experience

A basic WebXR project built with Godot, designed to run in virtual reality (VR) browsers and devices.

## Features

- WebXR VR support for immersive experiences
- Fallback controls for non-VR environments
- Basic 3D scene with interactive elements
- Ready for export to web platforms

## Prerequisites

- Godot Engine 4.x (with WebXR support)
- A WebXR-compatible browser (Chrome, Firefox with extensions, etc.)
- VR headset (optional, fallback controls available)

## Installing Godot Engine

### Linux

1. Download the latest Godot 4.x release from the [official website](https://godotengine.org/download/)
2. Extract the downloaded archive:
   ```bash
   tar -xzf Godot_v4.x_linux.x86_64.zip
   ```
3. Move the executable to a directory in your PATH:
   ```bash
   sudo mv Godot_v4.x_linux.x86_64 /usr/local/bin/godot
   ```
4. Verify installation:
   ```bash
   godot --version
   ```

Alternatively, install via package manager:
```bash
# Arch Linux
sudo pacman -S godot

# Ubuntu/Debian (may have older version)
sudo apt install godot
```

### Windows

1. Download the Godot 4.x Standard or .NET version from the [official website](https://godotengine.org/download/)
2. Extract the ZIP file to a preferred location
3. Run `Godot_v4.x.exe`

### macOS

1. Download the Godot 4.x release for macOS from the [official website](https://godotengine.org/download/)
2. Drag the Godot application to your Applications folder
3. Launch Godot from Applications

### WebXR Export Templates

After installing Godot:

1. Download the export templates from the [Godot download page](https://godotengine.org/download/)
2. In Godot, go to `Editor > Manage Export Templates > Download and Install`
3. Select the WebXR export template for web builds

## Project Structure

```
fraxtal_webxr_project/
├── project.godot          # Godot project configuration
├── export_presets.cfg     # Export settings for web
├── index.html             # Custom HTML template for WebXR
├── default_env.tres       # Default environment settings
├── icon.svg               # Project icon
├── scenes/
│   ├── Main.tscn          # Main scene
│   └── Main.tscn.gd       # Main scene script
├── scripts/
│   └── WebXRInterface.gd  # WebXR functionality
├── assets/                # 3D models, textures, etc.
├── scripts/               # Additional scripts
└── addons/                # Godot addons
```

## Getting Started

1. Open this project in Godot 4.x
2. Make sure you have the WebXR export templates installed
3. Select "Main.tscn" as your main scene in Project Settings
4. Export for the Web platform using the provided export preset

## Development Workflow

This project includes a live-coding setup for rapid development:

### Prerequisites for Live Development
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

### Live Development Setup
For a split-screen live coding setup:
1. Run `make dev` to start watching files and serving the project
2. Open your browser to http://localhost:8000
3. Make changes to your Godot scripts/scenes and see them automatically rebuild and refresh in the browser

## WebXR Implementation

The project includes:

- WebXR initialization and session management
- VR head pose tracking
- Fallback mouse/keyboard controls
- Session state handling
- Basic WebXR event handling

## Exporting for Web

1. In Godot editor, go to `Project > Export`
2. Select the "Web" preset
3. Click "Export Project" and choose a destination
4. Host the exported files on a web server with HTTPS (required for WebXR)

## Testing

- For VR testing: Use a WebXR-compatible browser with a VR headset
- For fallback testing: Use any modern browser with mouse/keyboard controls
- Movement: Arrow keys or WASD
- Look around: Mouse movement

## Notes

- WebXR requires HTTPS to work in browsers (except localhost for development)
- Not all browsers support WebXR - check compatibility before deployment
- VR controllers are supported but not fully implemented in this basic example

## Troubleshooting

- If WebXR doesn't work, check browser compatibility and security requirements
- Make sure your VR headset is properly connected and configured
- Check browser console for WebXR-related errors

## Resources

- [Godot WebXR Documentation](https://docs.godotengine.org/en/stable/tutorials/xr/webxr.html)
- [WebXR Device API](https://developer.mozilla.org/en-US/docs/Web/API/WebXR_Device_API)
- [WebXR Samples](https://immersive-web.github.io/webxr-samples/)
