extends Control
## Game UI - Main HUD for the RTS game

@onready var era_label = $TopBar/EraLabel
@onready var resources_panel = $TopBar/ResourcesPanel
@onready var food_label = $TopBar/ResourcesPanel/FoodLabel
@onready var wood_label = $TopBar/ResourcesPanel/WoodLabel
@onready var stone_label = $TopBar/ResourcesPanel/StoneLabel
@onready var metal_label = $TopBar/ResourcesPanel/MetalLabel
@onready var knowledge_label = $TopBar/ResourcesPanel/KnowledgeLabel
@onready var selection_info = $BottomPanel/SelectionInfo

var game_manager
var resource_manager
var era_manager
var selection_manager

func _ready():
	# Get manager references
	game_manager = get_node("/root/Main/Managers/GameManager")
	resource_manager = get_node("/root/Main/Managers/GameManager/ResourceManager")
	era_manager = get_node("/root/Main/Managers/GameManager/EraManager")
	selection_manager = get_node("/root/Main/Managers/SelectionManager")
	
	# Connect signals
	if resource_manager:
		resource_manager.resources_changed.connect(_on_resources_changed)
	if era_manager:
		era_manager.era_changed.connect(_on_era_changed)
	if selection_manager:
		selection_manager.selection_changed.connect(_on_selection_changed)
	
	# Initial update
	update_ui()

func _process(_delta):
	update_ui()

func update_ui():
	if not game_manager or not resource_manager or not era_manager:
		return
	
	# Update era
	var era_index = era_manager.get_current_era()
	if era_label:
		era_label.text = era_manager.get_era_name(era_index)
	
	# Update resources
	var player_id = game_manager.local_player_id
	var resources = resource_manager.get_resources(player_id)
	
	if food_label:
		food_label.text = "Food: " + str(int(resources.get("food", 0)))
	if wood_label:
		wood_label.text = "Wood: " + str(int(resources.get("wood", 0)))
	if stone_label:
		stone_label.text = "Stone: " + str(int(resources.get("stone", 0)))
	if metal_label:
		metal_label.text = "Metal: " + str(int(resources.get("metal", 0)))
	if knowledge_label:
		knowledge_label.text = "Knowledge: " + str(int(resources.get("knowledge", 0)))

func _on_resources_changed(player_id: int, resources: Dictionary):
	if not game_manager:
		return
	if player_id == game_manager.local_player_id:
		update_ui()

func _on_era_changed(new_era_index: int, era_name: String):
	if era_label:
		era_label.text = era_name
	print("UI: Era changed to ", era_name)

func _on_selection_changed(units: Array):
	if selection_info:
		if units.size() == 0:
			selection_info.text = "No units selected"
		elif units.size() == 1:
			var unit = units[0]
			if unit.has_method("get_unit_info"):
				var info = unit.get_unit_info()
				selection_info.text = info["name"]
		else:
			selection_info.text = str(units.size()) + " units selected"
