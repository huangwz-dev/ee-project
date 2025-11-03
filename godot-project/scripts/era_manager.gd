extends Node
## Era Manager - Handles historical era progression

# Era definitions
const ERAS = [
	{
		"name": "Prehistoric Era",
		"index": 0,
		"description": "The dawn of humanity",
		"population_required": 10,
		"tech_required": 2,
		"time_minimum": 300.0
	},
	{
		"name": "Stone Age",
		"index": 1,
		"description": "Agriculture begins",
		"population_required": 25,
		"tech_required": 4,
		"time_minimum": 600.0
	},
	{
		"name": "Copper Age",
		"index": 2,
		"description": "First metals discovered",
		"population_required": 50,
		"tech_required": 6,
		"time_minimum": 900.0
	},
	{
		"name": "Bronze Age",
		"index": 3,
		"description": "Bronze working revolutionizes civilization",
		"population_required": 100,
		"tech_required": 8,
		"time_minimum": 1200.0
	},
	{
		"name": "Iron Age",
		"index": 4,
		"description": "Iron tools and weapons dominate",
		"population_required": 200,
		"tech_required": 10,
		"time_minimum": 1500.0
	},
	{
		"name": "Dark Ages",
		"index": 5,
		"description": "Knowledge preserved through turmoil",
		"population_required": 300,
		"tech_required": 12,
		"time_minimum": 1800.0
	},
	{
		"name": "Middle Ages",
		"index": 6,
		"description": "Feudalism and castles",
		"population_required": 500,
		"tech_required": 15,
		"time_minimum": 2100.0
	},
	{
		"name": "Renaissance",
		"index": 7,
		"description": "Art and science flourish",
		"population_required": 750,
		"tech_required": 18,
		"time_minimum": 2400.0
	},
	{
		"name": "Imperial Age",
		"index": 8,
		"description": "Global empires emerge",
		"population_required": 1000,
		"tech_required": 22,
		"time_minimum": 2700.0
	},
	{
		"name": "Industrial Age",
		"index": 9,
		"description": "Machines transform society",
		"population_required": 1500,
		"tech_required": 26,
		"time_minimum": 3000.0
	},
	{
		"name": "Modern Age",
		"index": 10,
		"description": "Technology accelerates",
		"population_required": 2000,
		"tech_required": 30,
		"time_minimum": 3300.0
	},
	{
		"name": "Information Age",
		"index": 11,
		"description": "Digital revolution",
		"population_required": 3000,
		"tech_required": 35,
		"time_minimum": 3600.0
	}
]

var current_era: int = 0
var time_in_era: float = 0.0

signal era_changed(new_era_index: int, era_name: String)
signal era_advancement_available()

func _ready():
	print("Era Manager initialized - Starting era: ", ERAS[0]["name"])

func update(delta: float):
	time_in_era += delta
	check_advancement_available()

func set_current_era(era_index: int):
	if era_index >= 0 and era_index < ERAS.size():
		current_era = era_index
		time_in_era = 0.0
		era_changed.emit(current_era, ERAS[current_era]["name"])

func can_advance(player_population: int, player_tech_count: int) -> bool:
	if current_era >= ERAS.size() - 1:
		return false
	
	var next_era = ERAS[current_era + 1]
	return (time_in_era >= next_era["time_minimum"] and
			player_population >= next_era["population_required"] and
			player_tech_count >= next_era["tech_required"])

func advance_era(player_population: int, player_tech_count: int) -> bool:
	if can_advance(player_population, player_tech_count):
		current_era += 1
		time_in_era = 0.0
		print("Advanced to ", ERAS[current_era]["name"], "!")
		era_changed.emit(current_era, ERAS[current_era]["name"])
		return true
	return false

func check_advancement_available():
	# This would check against actual game state
	# For now, it's a placeholder
	pass

func get_current_era() -> int:
	return current_era

func get_era_name(era_index: int) -> String:
	if era_index >= 0 and era_index < ERAS.size():
		return ERAS[era_index]["name"]
	return "Unknown Era"

func get_era_description(era_index: int) -> String:
	if era_index >= 0 and era_index < ERAS.size():
		return ERAS[era_index]["description"]
	return ""

func get_all_eras() -> Array:
	return ERAS
