@tool
extends Node

# WebXRInterface.gd - Handles WebXR specific functionality

var webxr_interface = null
var vr_active = false
var controllers = []

func _ready():
    # Check if WebXR is available
    if Engine.has_singleton("WebXRInterface"):
        webxr_interface = Engine.get_singleton("WebXRInterface")
        print("WebXR Interface available: ", webxr_interface != null)
        
        if webxr_interface:
            # Connect to WebXR events
            webxr_interface.session_supported.connect(_on_session_supported)
            webxr_interface.session_started.connect(_on_session_started)
            webxr_interface.session_ended.connect(_on_session_ended)
            webxr_interface.visibility_changed.connect(_on_visibility_changed)
            
            # Check if VR is supported
            var vr_supported = webxr_interface.is_vr_supported()
            print("VR Supported: ", vr_supported)
            
            if vr_supported:
                # Request a VR session
                var ref_space_types = ["local-floor", "local", "bounded-floor"]
                webxr_interface.set_requested_ref_space_types(ref_space_types)
                
                # Request the session
                var session_mode = "immersive-vr"  # or "immersive-ar" for AR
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
    vr_active = true

func _on_session_ended():
    print("WebXR session ended")
    vr_active = false

func _on_visibility_changed(visibility_state: String):
    print("Visibility changed: ", visibility_state)

func is_vr_active() -> bool:
    return vr_active and webxr_interface and webxr_interface.is_vr_active()

func get_head_pose() -> Transform3D:
    if webxr_interface and is_vr_active():
        return webxr_interface.get_head_pose()
    else:
        return Transform3D()

func get_controller_pose(controller_id: int) -> Transform3D:
    if webxr_interface and is_vr_active():
        return webxr_interface.get_controller_pose(controller_id)
    else:
        return Transform3D()

func _process(delta):
    if webxr_interface and is_vr_active():
        # Update controller states if needed
        update_controllers()
        
func update_controllers():
    # Check for connected controllers
    for i in range(2):  # Check for up to 2 controllers
        if webxr_interface.get_controller_is_active(i):
            if i >= controllers.size():
                # Add new controller
                controllers.resize(i + 1)
                print("Controller ", i, " connected")
            
            # Get controller pose
            var pose = get_controller_pose(i)
            # Handle controller input here if needed
            handle_controller_input(i)
        else:
            if i < controllers.size() and controllers[i] != null:
                print("Controller ", i, " disconnected")
                controllers[i] = null

func handle_controller_input(controller_id: int):
    # Handle controller button presses
    if webxr_interface.get_controller_button(controller_id, 0):  # Primary button
        print("Controller ", controller_id, " button 0 pressed")
    if webxr_interface.get_controller_button(controller_id, 1):  # Secondary button
        print("Controller ", controller_id, " button 1 pressed")