extends Node
## Game Manager - Controls overall game state and flow

# Game state
var current_era: int = 0
var game_time: float = 0.0
var is_paused: bool = false

# References to managers
@onready var era_manager = $EraManager
@onready var resource_manager = $ResourceManager
var world = null
var ui = null

# Player data
var players: Array = []
var local_player_id: int = 0

func _ready():
	print("Historical Empire RTS - Game Manager Initialized")

	# Resolve optional nodes (safe lookup because scene tree order may vary)
	world = get_node_or_null("../World")
	if not world:
		world = get_node_or_null("/root/Main/World")
	ui = get_node_or_null("/root/Main/UI")
	if not ui:
		ui = get_node_or_null("../UI")

	setup_game()

func setup_game():
	# Initialize players
	add_player("Player 1", true)
	add_player("AI Player", false)
	
	# Start in Prehistoric Era
	era_manager.set_current_era(0)
	
	# Give starting resources
	resource_manager.add_resources(local_player_id, {
		"food": 200,
		"wood": 200,
		"stone": 100,
		"metal": 0,
		"knowledge": 0
	})
	
	print("Game setup complete - Era: ", era_manager.get_era_name(0))

func _process(delta):
	if is_paused:
		return
	
	game_time += delta
	
	# Update all managers
	era_manager.update(delta)
	resource_manager.update(delta)

func add_player(player_name: String, is_human: bool):
	var player = {
		"id": players.size(),
		"name": player_name,
		"is_human": is_human,
		"civilization": "Western European", # Default
		"color": Color(randf(), randf(), randf())
	}
	players.append(player)
	return player["id"]

func get_player(player_id: int):
	if player_id >= 0 and player_id < players.size():
		return players[player_id]
	return null

func pause_game():
	is_paused = true
	get_tree().paused = true

func resume_game():
	is_paused = false
	get_tree().paused = false

func get_game_time() -> float:
	return game_time
