extends Node3D

var camera: Camera3D
var webxr_interface: WebXRInterface = null

var webxr_available = false

func _ready():
    # Setup basic scene elements first (creates camera)
    setup_scene()
    
    # Initialize WebXR
    initialize_webxr()
    
    # Initialize fractal skybox system (depends on camera)
    setup_fractal_system()

func initialize_webxr():
    if Engine.has_singleton("WebXRInterface"):
        webxr_interface = Engine.get_singleton("WebXRInterface")
        webxr_available = true
        print("WebXR Interface available")

        # Connect to WebXR events
        if webxr_interface:
            webxr_interface.session_supported.connect(_on_session_supported)
            webxr_interface.session_started.connect(_on_session_started)
            webxr_interface.session_ended.connect(_on_session_ended)

            # Check if VR is supported
            var vr_supported = webxr_interface.is_vr_supported()
            print("VR Supported: ", vr_supported)

            if vr_supported:
                # Request a VR session
                var ref_space_types = ["local-floor", "local", "bounded-floor"]
                webxr_interface.set_requested_ref_space_types(ref_space_types)

                # Request the session
                var session_mode = "immersive-vr"
                var required_features = ["local-floor", "local", "bounded-floor"]
                var optional_features = ["hand-tracking", "layers"]

                webxr_interface.request_vr_session(session_mode, required_features, optional_features)
            else:
                print("VR not supported in this browser")
    else:
        print("WebXR Interface not available - running in fallback mode")

func _on_session_supported(supported: bool, session_mode: String):
    print("Session supported: ", supported, " Mode: ", session_mode)

func _on_session_started():
    print("WebXR session started")
    # Disable mouse capture for VR mode
    Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func _on_session_ended():
    print("WebXR session ended")
    # Re-enable mouse for fallback mode
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func setup_scene():
    # Create a floor
    var floor = MeshInstance3D.new()
    floor.name = "Floor"
    floor.mesh = PlaneMesh.new()
    floor.mesh.size = Vector2(10, 10)
    floor.rotation_degrees = Vector3(-90, 0, 0)
    floor.material_override = StandardMaterial3D.new()
    floor.material_override.albedo_color = Color(0.2, 0.7, 0.3)
    add_child(floor)

    # Create a basic lighting
    var light = DirectionalLight3D.new()
    light.name = "MainLight"
    light.rotation_degrees = Vector3(45, 45, 0)
    add_child(light)

    # Create a camera
    camera = Camera3D.new()
    camera.name = "Camera3D"
    camera.current = true
    add_child(camera)
    camera.position = Vector3(0, 1.6, 0)  # Eye level height

func setup_fractal_system():
    # Add fractal skybox system
    var skybox_manager = preload("res://scripts/SkyboxManager.gd").new()
    skybox_manager.name = "SkyboxManager"
    add_child(skybox_manager)
    
    # Connect to WebXR events for fractal updates
    # Note: SkyboxManager now handles its own WebXR connections
    
    print("Main: Fractal skybox system initialized")

func _process(delta):
    # Update WebXR if available
    if webxr_available and webxr_interface and webxr_interface.is_vr_active():
        # Update camera position and rotation based on WebXR
        camera.transform = webxr_interface.get_head_pose()
    else:
        # Fallback to mouse/keyboard controls
        handle_fallback_controls(delta)

func get_webxr_interface():
    return webxr_interface

func handle_fallback_controls(delta):
    # Simple movement controls for testing without VR
    var speed = 3.0
    if Input.is_action_pressed("ui_up"):
        position += transform.basis.z * speed * delta
    if Input.is_action_pressed("ui_down"):
        position -= transform.basis.z * speed * delta
    if Input.is_action_pressed("ui_right"):
        position += transform.basis.x * speed * delta
    if Input.is_action_pressed("ui_left"):
        position -= transform.basis.x * speed * delta

func _input(event):
    if event is InputEventMouseMotion and not (webxr_available and webxr_interface and webxr_interface.is_vr_active()):
        # Handle head rotation in fallback mode only
        var sensitivity = 0.1
        rotation.y -= event.relative.x * sensitivity * 0.01
        camera.rotation.x = clamp(camera.rotation.x - event.relative.y * sensitivity * 0.01, -PI/2, PI/2)