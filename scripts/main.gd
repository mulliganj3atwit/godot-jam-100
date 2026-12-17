extends Node2D

var level: int = 1
var current_level_root: Node = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	current_level_root = get_node("LevelRoot")
	await _load_level(level, true, false)

#-----------------------
# LEVEL MANAGEMENT
#-----------------------

func _load_level(level_number: int, first_load: bool, reset_score: bool) -> void:
	
	if current_level_root:
		current_level_root.queue_free()
		
	# Change level
	var level_path = "res://scenes/levels/level%s.tscn" % level_number
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)
	

func _setup_level(level_root: Node) -> void:
	pass
	#connect exit
	#var exit = level_root.get_node_or_null("Exit")
	#if exit:
	#	exit.body_entered.connect(_on_exit_body_entered)
	
	#conect collectables
	#var collectable = level_root.get_node_or_null("Collectables")
	#if collectables:
	#	for collectable in collectables.get_children():
	#		collectable.collected.connect(increase_score)
	
	#conect enemies
	#var enemies = level_root.get_node_or_null("Enemies")
	#if enemies:
	#	for enemy in enemies.get_children():
	#		enemy.player_died.connect(_on_player_died)

#-----------------------
# SIGNAL HANDLERS
#-----------------------



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
