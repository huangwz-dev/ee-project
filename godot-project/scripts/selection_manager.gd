extends Node
## Selection Manager - Handles unit selection like RTS games

var selected_units: Array = []
var selection_start: Vector2 = Vector2.ZERO
var is_box_selecting: bool = false

@onready var camera = get_viewport().get_camera_3d()

signal selection_changed(units: Array)

func _ready():
	print("Selection Manager initialized")

func _input(event):
	# Left click - Start selection
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			selection_start = event.position
			is_box_selecting = true
		else:
			finish_selection(event.position)
			is_box_selecting = false
	
	# Right click - Command selected units
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if event.pressed and selected_units.size() > 0:
			command_units(event.position)

func finish_selection(end_position: Vector2):
	var start = selection_start
	var end = end_position
	
	# Single click selection
	if (end - start).length() < 5.0:
		select_single_unit(end)
	else:
		# Box selection
		select_units_in_box(start, end)

func select_single_unit(screen_pos: Vector2):
	clear_selection()
	
	if not camera:
		return
	
	var space_state = camera.get_world_3d().direct_space_state
	var from = camera.project_ray_origin(screen_pos)
	var to = from + camera.project_ray_normal(screen_pos) * 1000
	
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 2 # Units layer
	
	var result = space_state.intersect_ray(query)
	
	if result:
		var unit = result.collider
		if unit.has_method("select"):
			unit.select()
			selected_units.append(unit)
			selection_changed.emit(selected_units)

func select_units_in_box(start: Vector2, end: Vector2):
	clear_selection()
	
	var min_x = min(start.x, end.x)
	var max_x = max(start.x, end.x)
	var min_y = min(start.y, end.y)
	var max_y = max(start.y, end.y)
	
	# Get all units
	var units = get_tree().get_nodes_in_group("units")
	
	for unit in units:
		var screen_pos = camera.unproject_position(unit.global_position)
		
		if screen_pos.x >= min_x and screen_pos.x <= max_x and \
		   screen_pos.y >= min_y and screen_pos.y <= max_y:
			if unit.has_method("select"):
				unit.select()
				selected_units.append(unit)
	
	if selected_units.size() > 0:
		selection_changed.emit(selected_units)

func command_units(screen_pos: Vector2):
	if not camera:
		return
		
	var space_state = camera.get_world_3d().direct_space_state
	var from = camera.project_ray_origin(screen_pos)
	var to = from + camera.project_ray_normal(screen_pos) * 1000
	
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 1 # Terrain layer
	
	var result = space_state.intersect_ray(query)
	
	if result:
		var target_pos = result.position
		
		# Move all selected units
		for unit in selected_units:
			if unit.has_method("move_to"):
				unit.move_to(target_pos)

func clear_selection():
	for unit in selected_units:
		if unit and is_instance_valid(unit) and unit.has_method("deselect"):
			unit.deselect()
	selected_units.clear()
	selection_changed.emit(selected_units)

func get_selected_units() -> Array:
	return selected_units
