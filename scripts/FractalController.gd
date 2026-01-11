extends Node

# Exported parameters for Inspector
@export var auto_zoom: bool = true
@export var head_tracking: bool = true
@export var zoom_speed_multiplier: float = 1.0
@export var rotation_speed_multiplier: float = 1.0
@export var max_zoom: float = 50.0
@export var min_zoom: float = 0.5

# Runtime parameters
var material: ShaderMaterial
var sky_material: ShaderMaterial
var camera: Camera3D
var webxr_interface: WebXRInterface
var current_zoom: float = 1.0
var current_rotation: float = 0.0
var target_zoom: float = 1.0
var target_rotation: float = 0.0
var target_center: Vector2 = Vector2(-0.5, 0.0)

# Performance tracking
var frame_time_history: Array[float] = []
var current_detail_level: float = 0.8
var target_fps: float = 90.0

func _ready():
    setup_material_references()
    configure_initial_parameters()

func setup_material_references():
    # Get camera reference
    camera = get_viewport().get_camera_3d()
    if not camera:
        push_error("FractalController: No camera found in viewport")
        return

    # Get WebXR interface
    if Engine.has_singleton("WebXRInterface"):
        webxr_interface = Engine.get_singleton("WebXRInterface")

    # Get fractal material from WorldEnvironment sky
    var world_env = get_tree().current_scene.get_node_or_null("WorldEnvironment")
    if world_env and world_env.environment and world_env.environment.sky:
        material = world_env.environment.sky.sky_material

func configure_initial_parameters():
    if not material:
        push_warning("FractalController: No shader material found")
        return
    
    # Set initial parameters
    material.set_shader_parameter("zoom_level", current_zoom)
    material.set_shader_parameter("segment_rotation", current_rotation)
    material.set_shader_parameter("fractal_center", target_center)
    material.set_shader_parameter("detail_level", current_detail_level)

func _process(delta):
    if not material:
        return
    
    update_fractal_parameters(delta)
    optimize_performance()

func update_fractal_parameters(delta: float):
    # Update zoom based on camera forward direction
    if auto_zoom and camera:
        var forward = -camera.global_transform.basis.z
        var forward_2d = Vector2(forward.x, forward.z).normalized()
        
        # Map forward direction to fractal center
        var map_range = 0.3
        target_center.x = -0.5 + forward_2d.x * map_range
        target_center.y = forward_2d.y * map_range
        
        # Calculate zoom based on where user is looking
        var zoom_intensity = abs(forward_2d.y)  # Zoom more when looking up/down
        target_zoom = 1.0 + zoom_intensity * 2.0
        
        # Clamp zoom values
        target_zoom = clamp(target_zoom, min_zoom, max_zoom)
    
    # Update kaleidoscope rotation based on head movement
    if head_tracking and camera and webxr_interface and webxr_interface.is_vr_active():
        # Use head yaw for kaleidoscope rotation
        var head_yaw = camera.global_rotation.y
        target_rotation = head_yaw * 0.5  # Reduce rotation sensitivity for comfort
    
    # Apply smooth transitions
    var smooth_speed = 5.0 * delta
    current_zoom = lerp(current_zoom, target_zoom, smooth_speed)
    current_rotation = lerp(current_rotation, target_rotation, smooth_speed)
    
    # Auto-rotate kaleidoscope over time
    if rotation_speed_multiplier > 0:
        current_rotation += Time.get_time_dict_from_system().second * rotation_speed_multiplier * 0.1
    
    # Update shader parameters
    material.set_shader_parameter("zoom_level", current_zoom)
    material.set_shader_parameter("segment_rotation", current_rotation)
    material.set_shader_parameter("fractal_center", target_center)

func optimize_performance():
    # Track frame times
    var current_frame_time = get_process_delta_time()
    frame_time_history.append(current_frame_time)
    
    # Keep only last 60 frames of history
    while frame_time_history.size() > 60:
        frame_time_history.pop_front()
    
    # Calculate average FPS
    if frame_time_history.size() >= 30:
        var avg_frame_time = 0.0
        for frame_time in frame_time_history:
            avg_frame_time += frame_time
        avg_frame_time /= frame_time_history.size()
        
        var current_fps = 1.0 / avg_frame_time
        
        # Adjust detail level based on performance
        var target_detail = current_detail_level
        if current_fps < target_fps * 0.8:  # Below 80% of target
            target_detail = max(0.3, current_detail_level - 0.1)
        elif current_fps < target_fps * 0.9:  # Below 90% of target
            target_detail = max(0.5, current_detail_level - 0.05)
        elif current_fps > target_fps * 1.1:  # Above 110% of target
            target_detail = min(1.0, current_detail_level + 0.05)
        
        # Smoothly adjust detail level
        if abs(target_detail - current_detail_level) > 0.01:
            current_detail_level = lerp(current_detail_level, target_detail, 0.1)
            material.set_shader_parameter("detail_level", current_detail_level)
            
            # Also adjust max iterations based on detail
            var adaptive_iterations = int(32 + current_detail_level * 160)
            material.set_shader_parameter("max_iterations", adaptive_iterations)

func _on_vr_started():
    print("FractalController: VR session started")
    # Reset parameters for VR mode
    current_zoom = 1.0
    current_rotation = 0.0
    if material:
        material.set_shader_parameter("detail_level", 0.6)  # Conservative default for VR

func _on_vr_ended():
    print("FractalController: VR session ended")
    # Reset to higher detail for desktop
    current_zoom = 1.0
    current_rotation = 0.0
    if material:
        material.set_shader_parameter("detail_level", 0.8)

# Public interface for external control
func set_zoom_level(zoom: float):
    target_zoom = clamp(zoom, min_zoom, max_zoom)

func set_kaleidoscope_rotation(rotation: float):
    target_rotation = rotation

func set_fractal_center(center: Vector2):
    target_center = center

func set_color_intensity(intensity: float):
    if material:
        material.set_shader_parameter("color_intensity", intensity)

func get_performance_info() -> Dictionary:
    return {
        "current_fps": frame_time_history.size() > 0 ? 1.0 / frame_time_history[-1] : 0.0,
        "detail_level": current_detail_level,
        "current_zoom": current_zoom,
        "target_zoom": target_zoom
    }