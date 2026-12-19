extends Node2D

var level: int = 1
var current_level_root: Node = null

@onready var qte_scene: Control = $QTELayer/QteScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	qte_scene.sequence_finished.connect(_on_qte_sequence_finished)
	current_level_root = get_node("LevelRoot")
	_load_level(level)

#-----------------------
# LEVEL MANAGEMENT
#-----------------------

func _load_level(level_number: int) -> void:
	
	if current_level_root:
		current_level_root.queue_free()
	
	if level_number >= 3:
		level_number = 1
		level = 1
	
	# Change level
	var level_path = "res://scenes/levels/level%s.tscn" % level_number
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)
	

func _setup_level(level_root: Node) -> void:
	
	#connect exit
	var exit = level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)
	
	#connect collectables
	var collectables = level_root.get_node_or_null("Collectables")
	if collectables:
		for collectable in collectables.get_children():
			collectable.collected.connect(_on_collectable_collected)

#-----------------------
# SIGNAL HANDLERS
#-----------------------

func _on_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		level += 1
		body.can_move = false
		_load_level.call_deferred(level)

func _on_collectable_collected() -> void:
	_set_player_can_move(false)
	qte_scene.start_sequence()

func _on_qte_sequence_finished(passed: bool) -> void:
	_set_player_can_move(true)

func _set_player_can_move(value: bool) -> void:
	if current_level_root:
		var player = current_level_root.get_node_or_null("Player")
		if player:
			player.can_move = value
			if not value:
				player.velocity = Vector2.ZERO
