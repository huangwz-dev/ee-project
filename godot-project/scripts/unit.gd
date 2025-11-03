extends CharacterBody3D
## Unit - Basic RTS unit with movement and selection

@export var move_speed: float = 5.0
@export var unit_name: String = "Worker"
@export var player_id: int = 0

var is_selected: bool = false
var target_position: Vector3 = Vector3.ZERO
var is_moving: bool = false

@onready var selection_indicator = $SelectionIndicator
@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D

func _ready():
	# Hide selection indicator by default
	if selection_indicator:
		selection_indicator.visible = false
	
	# Setup navigation
	navigation_agent.velocity_computed.connect(_on_velocity_computed)

func _physics_process(delta):
	if is_moving and navigation_agent.is_navigation_finished():
		is_moving = false
		return
	
	if is_moving:
		var next_path_position = navigation_agent.get_next_path_position()
		var direction = global_position.direction_to(next_path_position)
		
		var new_velocity = direction * move_speed
		
		# Avoid other units
		if navigation_agent.avoidance_enabled:
			navigation_agent.set_velocity(new_velocity)
		else:
			_on_velocity_computed(new_velocity)

func _on_velocity_computed(safe_velocity: Vector3):
	velocity = safe_velocity
	move_and_slide()
	
	# Rotate to face movement direction
	if velocity.length() > 0.1:
		look_at(global_position + velocity.normalized(), Vector3.UP)

func move_to(target: Vector3):
	target_position = target
	navigation_agent.target_position = target
	is_moving = true

func select():
	is_selected = true
	if selection_indicator:
		selection_indicator.visible = true

func deselect():
	is_selected = false
	if selection_indicator:
		selection_indicator.visible = false

func get_unit_info() -> Dictionary:
	return {
		"name": unit_name,
		"player_id": player_id,
		"position": global_position,
		"health": 100, # TODO: Add health system
		"is_moving": is_moving
	}
