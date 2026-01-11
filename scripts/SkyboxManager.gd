extends Node

# Environment management
var world_environment: WorldEnvironment
var fractal_environment: Environment
var fractal_controller: Node

# Resource paths
const FRACTAL_ENV_PATH = "res://environments/FractalEnvironment.tres"

func _ready():
    setup_environment()
    setup_controller()

func setup_environment():
    # Load fractal environment
    fractal_environment = load(FRACTAL_ENV_PATH)
    if not fractal_environment:
        push_error("SkyboxManager: Failed to load fractal environment")
        return
    
    # Get or create WorldEnvironment node
    world_environment = get_tree().current_scene.get_node_or_null("WorldEnvironment")
    if not world_environment:
        world_environment = WorldEnvironment.new()
        world_environment.name = "WorldEnvironment"
        get_tree().current_scene.add_child(world_environment)
        world_environment.set_owner(get_tree().current_scene)
        print("SkyboxManager: Created new WorldEnvironment node")
    else:
        print("SkyboxManager: Found existing WorldEnvironment node")
    
    # Apply fractal environment
    world_environment.environment = fractal_environment
    
    print("SkyboxManager: Fractal environment applied successfully")

func setup_controller():
    # Create and setup fractal controller
    var fractal_controller_script = load("res://scripts/FractalController.gd")
    fractal_controller = fractal_controller_script.new()
    fractal_controller.name = "FractalController"
    add_child(fractal_controller)
    
    # Connect to WebXR events if available
    var main_scene = get_tree().current_scene
    if main_scene.has_method("get_webxr_interface"):
        var webxr_interface = main_scene.get_webxr_interface()
        if webxr_interface:
            webxr_interface.session_started.connect(_on_vr_started.bind(fractal_controller))
            webxr_interface.session_ended.connect(_on_vr_ended.bind(fractal_controller))
    
    print("SkyboxManager: Fractal controller initialized")

func get_fractal_material() -> ShaderMaterial:
    if fractal_environment and fractal_environment.sky:
        return fractal_environment.sky.sky_material as ShaderMaterial
    return null

func update_environment_parameter(param_name: String, value):
    var material = get_fractal_material()
    if material:
        material.set_shader_parameter(param_name, value)

func get_environment_info() -> Dictionary:
    var info = {}
    var material = get_fractal_material()
    if material:
        var shader_params = material.get_shader_parameter_list()
        for param in shader_params:
            info[param.name] = material.get_shader_parameter(param.name)
    
    if fractal_controller:
        info["performance"] = fractal_controller.get_performance_info()
    
    return info

# Dynamic preset switching
func apply_preset(preset_name: String):
    match preset_name:
        "high_performance":
            apply_high_performance_preset()
        "high_quality":
            apply_high_quality_preset()
        "vr_optimized":
            apply_vr_optimized_preset()
        "desktop_optimized":
            apply_desktop_optimized_preset()
        _:
            push_warning("SkyboxManager: Unknown preset: " + preset_name)

func apply_high_performance_preset():
    update_environment_parameter("max_iterations", 64)
    update_environment_parameter("detail_level", 0.4)
    update_environment_parameter("enable_smoothing", false)

func apply_high_quality_preset():
    update_environment_parameter("max_iterations", 256)
    update_environment_parameter("detail_level", 1.0)
    update_environment_parameter("enable_smoothing", true)
    update_environment_parameter("color_intensity", 1.2)

func apply_vr_optimized_preset():
    update_environment_parameter("max_iterations", 96)
    update_environment_parameter("detail_level", 0.6)
    update_environment_parameter("enable_smoothing", true)
    update_environment_parameter("color_intensity", 0.9)

func apply_desktop_optimized_preset():
    update_environment_parameter("max_iterations", 128)
    update_environment_parameter("detail_level", 0.8)
    update_environment_parameter("enable_smoothing", true)
    update_environment_parameter("color_intensity", 1.0)

# Color scheme switching
func set_color_scheme(scheme_name: String):
    match scheme_name:
        "vibrant_rainbow":
            update_environment_parameter("color_start", Color(1.0, 0.0, 0.5))
            update_environment_parameter("color_mid", Color(0.0, 1.0, 0.5))
            update_environment_parameter("color_end", Color(0.5, 0.0, 1.0))
        "cool_blues":
            update_environment_parameter("color_start", Color(0.0, 0.5, 1.0))
            update_environment_parameter("color_mid", Color(0.0, 1.0, 1.0))
            update_environment_parameter("color_end", Color(0.5, 0.5, 1.0))
        "warm_fire":
            update_environment_parameter("color_start", Color(1.0, 0.0, 0.0))
            update_environment_parameter("color_mid", Color(1.0, 0.5, 0.0))
            update_environment_parameter("color_end", Color(1.0, 1.0, 0.0))
        "monochrome":
            update_environment_parameter("color_start", Color(1.0, 1.0, 1.0))
            update_environment_parameter("color_mid", Color(0.5, 0.5, 0.5))
            update_environment_parameter("color_end", Color(0.0, 0.0, 0.0))

# Kaleidoscope configuration
func set_kaleidoscope_segments(segments: int):
    update_environment_parameter("kaleidoscope_segments", float(clamp(segments, 3, 16)))

func set_rotation_speed(speed: float):
    if fractal_controller:
        fractal_controller.rotation_speed_multiplier = speed

# WebXR event helpers
func _on_vr_started(controller):
    if controller and controller.has_method("_on_vr_started"):
        controller._on_vr_started()

func _on_vr_ended(controller):
    if controller and controller.has_method("_on_vr_ended"):
        controller._on_vr_ended()