extends Node
## Resource Manager - Handles all player resources

# Resource types
enum ResourceType {
	FOOD,
	WOOD,
	STONE,
	METAL,
	KNOWLEDGE
}

# Player resources (indexed by player_id)
var player_resources: Dictionary = {}

# Resource generation rates per player
var resource_rates: Dictionary = {}

signal resources_changed(player_id: int, resources: Dictionary)
signal resource_depleted(player_id: int, resource_type: ResourceType)

func _ready():
	print("Resource Manager initialized")

func initialize_player(player_id: int):
	player_resources[player_id] = {
		"food": 0,
		"wood": 0,
		"stone": 0,
		"metal": 0,
		"knowledge": 0
	}
	
	resource_rates[player_id] = {
		"food": 0.0,      # Disabled auto-generation for now
		"wood": 0.0,
		"stone": 0.0,
		"metal": 0.0,
		"knowledge": 0.0
	}

func update(delta: float):
	# Generate resources over time for all players
	for player_id in player_resources.keys():
		generate_resources(player_id, delta)

func generate_resources(player_id: int, delta: float):
	if not player_id in player_resources:
		return
	
	var rates = resource_rates[player_id]
	var resources = player_resources[player_id]
	
	resources["food"] += rates["food"] * delta
	resources["wood"] += rates["wood"] * delta
	resources["stone"] += rates["stone"] * delta
	resources["metal"] += rates["metal"] * delta
	resources["knowledge"] += rates["knowledge"] * delta
	
	# Cap resources
	for key in resources.keys():
		resources[key] = min(resources[key], 99999)
	
	resources_changed.emit(player_id, resources)

func add_resources(player_id: int, amounts: Dictionary):
	if not player_id in player_resources:
		initialize_player(player_id)
	
	var resources = player_resources[player_id]
	for key in amounts.keys():
		if key in resources:
			resources[key] += amounts[key]
	
	resources_changed.emit(player_id, resources)

func spend_resources(player_id: int, costs: Dictionary) -> bool:
	if not player_id in player_resources:
		return false
	
	var resources = player_resources[player_id]
	
	# Check if we have enough
	for key in costs.keys():
		if key in resources:
			if resources[key] < costs[key]:
				return false
		else:
			return false
	
	# Spend resources
	for key in costs.keys():
		resources[key] -= costs[key]
	
	resources_changed.emit(player_id, resources)
	return true

func get_resources(player_id: int) -> Dictionary:
	if player_id in player_resources:
		return player_resources[player_id].duplicate()
	return {}

func get_resource_amount(player_id: int, resource_name: String) -> float:
	if player_id in player_resources:
		if resource_name in player_resources[player_id]:
			return player_resources[player_id][resource_name]
	return 0.0

func set_resource_rate(player_id: int, resource_name: String, rate: float):
	if not player_id in resource_rates:
		initialize_player(player_id)
	
	if resource_name in resource_rates[player_id]:
		resource_rates[player_id][resource_name] = rate

func modify_resource_rate(player_id: int, resource_name: String, multiplier: float):
	if player_id in resource_rates:
		if resource_name in resource_rates[player_id]:
			resource_rates[player_id][resource_name] *= multiplier
