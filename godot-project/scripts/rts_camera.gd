extends Node3D
## RTS Camera Controller - Empire Earth style camera

@export var move_speed: float = 50.0  # Faster movement for larger map
@export var edge_scroll_margin: int = 20
@export var rotation_speed: float = 2.0
@export var zoom_speed: float = 10.0  # Faster zoom
@export var min_zoom: float = 30.0  # Closer zoom
@export var max_zoom: float = 300.0  # Much higher for overview

# Wraparound map boundaries (set by World)
@export var map_width: float = 400.0  # World units (200 tiles * 2.0 tile_size)
@export var map_height: float = 400.0
@export var enable_horizontal_wrap: bool = true  # East-west wraparound
@export var clamp_vertical: bool = true  # North-south bounded (poles)

var camera_height: float = 200.0  # Start high to see whole map
var rotation_angle: float = 45.0
# Camera pitch angle explanation:
# - In Godot, when a node is positioned ABOVE the origin (high Y position),
#   a NEGATIVE X rotation makes it tilt DOWN to look at the ground
# - We store camera_angle as positive (45° or 90°) for readability
# - Then apply it as -camera_angle when setting rotation_degrees.x
# - Example: camera at (0, 200, 0) with rotation_degrees.x = -45
#   means "look down at 45° angle toward the terrain at y=0"
var camera_angle: float = 45.0  # Current camera pitch angle (positive = look down from above)
var is_top_down: bool = false  # Toggle between angled and top-down view

@onready var camera: Camera3D = $Camera3D

func _ready():
	# Position camera HIGH above the map, looking DOWN at terrain at y=0
	position = Vector3(0, camera_height, 0)
	# Rotate to look down at the ground - negative X rotation points camera down
	# Why negative? In Godot's 3D space:
	#   - Positive X rotation would tilt camera to look UP (toward +Y direction)
	#   - Negative X rotation tilts camera to look DOWN (toward -Y direction)
	# Since we're at y=200 and terrain is at y=0, we need to look DOWN
	rotation_degrees = Vector3(-camera_angle, 0, 0)

func _process(delta):
	handle_movement(delta)
	handle_rotation(delta)
	handle_zoom(delta)
	handle_view_toggle()

func handle_view_toggle():
	# Toggle between angled and top-down view with Tab key
	if Input.is_action_just_pressed("ui_cancel"):  # Escape key
		toggle_view_mode()

func toggle_view_mode():
	is_top_down = !is_top_down
	if is_top_down:
		# Top-down view (straight down like a map)
		camera_angle = 90.0  # 90° = looking straight down (bird's eye view)
	else:
		# Angled view (45° like RTS games)
		camera_angle = 45.0  # 45° = angled view (you see terrain depth/perspective)
	
	# Apply the rotation - remember to negate because we're looking DOWN from above
	# rotation_degrees.x = -90 means "look straight down"
	# rotation_degrees.x = -45 means "look down at 45° angle"
	rotation_degrees.x = -camera_angle  # Negative for looking down
	print("Camera view: ", "Top-down" if is_top_down else "Angled (45°)")

func handle_movement(delta):
	var move_direction = Vector3.ZERO
	var viewport_size = get_viewport().get_visible_rect().size
	var mouse_pos = get_viewport().get_mouse_position()
	
	# WASD movement
	if Input.is_action_pressed("camera_forward"):
		move_direction.z -= 1
	if Input.is_action_pressed("camera_back"):
		move_direction.z += 1
	if Input.is_action_pressed("camera_left"):
		move_direction.x -= 1
	if Input.is_action_pressed("camera_right"):
		move_direction.x += 1
	
	# Edge scrolling
	if mouse_pos.x < edge_scroll_margin:
		move_direction.x -= 1
	elif mouse_pos.x > viewport_size.x - edge_scroll_margin:
		move_direction.x += 1
	
	if mouse_pos.y < edge_scroll_margin:
		move_direction.z -= 1
	elif mouse_pos.y > viewport_size.y - edge_scroll_margin:
		move_direction.z += 1
	
	# Apply movement
	if move_direction != Vector3.ZERO:
		move_direction = move_direction.normalized()
		move_direction = move_direction.rotated(Vector3.UP, rotation.y)
		position += move_direction * move_speed * delta
		
		# Handle wraparound and clamping
		apply_map_boundaries()

func apply_map_boundaries():
	"""Wraps camera horizontally (east-west) and clamps vertically (north-south poles)"""
	var half_width = map_width / 2.0
	var half_height = map_height / 2.0
	
	# Horizontal wraparound (east-west like Earth's longitude)
	if enable_horizontal_wrap:
		if position.x > half_width:
			position.x -= map_width
		elif position.x < -half_width:
			position.x += map_width
	else:
		position.x = clamp(position.x, -half_width, half_width)
	
	# Vertical clamping (north/south poles bounded)
	if clamp_vertical:
		position.z = clamp(position.z, -half_height, half_height)

func handle_rotation(delta):
	# Q/E rotation
	if Input.is_action_pressed("camera_rotate_left"):
		rotate_y(rotation_speed * delta)
	if Input.is_action_pressed("camera_rotate_right"):
		rotate_y(-rotation_speed * delta)

func handle_zoom(delta):
	# Mouse wheel zoom
	if Input.is_action_just_released("ui_page_up"):
		zoom_in()
	if Input.is_action_just_released("ui_page_down"):
		zoom_out()

func zoom_in():
	camera_height = max(min_zoom, camera_height - zoom_speed)
	position.y = camera_height

func zoom_out():
	camera_height = min(max_zoom, camera_height + zoom_speed)
	position.y = camera_height

func _input(event):
	# Mouse wheel zoom
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			zoom_in()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			zoom_out()
