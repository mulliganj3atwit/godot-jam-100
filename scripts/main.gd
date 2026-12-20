extends Node2D

var level: int = 1
var completed_cycles: int = 0
var max_cycles: int = 4
var current_level_root: Node = null
var qtes_passed: int = 0
@export var base_required_qtes: int = 1
@export var qte_increase_per_cycle: int = 1
var required_qtes: int = 1

const LEVEL_INSTRUCTIONS: Dictionary = {
	1: "The Farmer demands %d/%d eggs before the time runs out!
	Press E over nest to lay eggs",
	2: "Convince your fellow chickens to join your revolution: %d/%d
	Press E next to chickens to convert"
}

const LEVEL_COLLECTABLE_ANIMS: Dictionary = {
	1: "Nest",
	2: "Chicken"
}

@onready var qte_scene: Control = $QTELayer/QteScene
@onready var timer_label: Label = $HUDLayer/TimerLabel
@onready var level_timer: Timer = $LevelTimer
@onready var instructions: Label = $HUDLayer/Instructions
@onready var day_night_timer: Sprite2D = $HUDLayer/DayNightTimer
@onready var game_over: Control = $HUDLayer/GameOver


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	qte_scene.sequence_finished.connect(_on_qte_sequence_finished)
	level_timer.timeout.connect(_on_level_timer_timeout)
	current_level_root = get_node("LevelRoot")
	_load_level(level)

#-----------------------
# LEVEL MANAGEMENT
#-----------------------

func _load_level(level_number: int) -> void:
	
	if current_level_root:
		current_level_root.queue_free()
	
	if completed_cycles >= max_cycles:
		get_tree().change_scene_to_file("res://scenes/credits.tscn")
	
	if level_number >= 3:
		level_number = 1
		level = 1
	else:
		completed_cycles += 1
	
	qtes_passed = 0
	required_qtes = base_required_qtes + (completed_cycles * qte_increase_per_cycle)
	
	# Change level
	var level_path = "res://scenes/levels/level%s.tscn" % level_number
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)
	_update_instructions()
	
	level_timer.start()
	

func _setup_level(level_root: Node) -> void:
	var anim_name: String = LEVEL_COLLECTABLE_ANIMS.get(level, "default")
	
	#connect collectables
	var collectables = level_root.get_node_or_null("Collectables")
	if collectables:
		for collectable in collectables.get_children():
			collectable.collected.connect(_on_collectable_collected)
			
			var animated_sprite = collectable.get_node_or_null("AnimatedSprite2D")
			if animated_sprite:
				animated_sprite.play(anim_name)

func _update_instructions() -> void:
	var template: String = LEVEL_INSTRUCTIONS.get(level, "Pass %d/%d QTES!")
	instructions.text = template % [qtes_passed, required_qtes]

func _fail_level() -> void:
	level_timer.stop()
	_set_player_can_move(false)
	#Put gameover scene here
	_load_level.call_deferred(level)

#-----------------------
# Process
#-----------------------
func _process(delta: float) -> void:
	var time_left: float = max(level_timer.time_left, 0.0)
	var minutes: int = int(time_left) / 60
	var seconds: int = int(time_left) % 60
	timer_label.text = "%02d:%02d" % [minutes, seconds]
	
	if level_timer.wait_time > 0.0:
		var day_progress: float = 1.0 - (level_timer.time_left / level_timer.wait_time)
		var base_rotation: float = PI if level == 2 else 0.0
		day_night_timer.rotation = base_rotation + (day_progress * PI)
	

#-----------------------
# SIGNAL HANDLERS
#-----------------------

func _on_level_timer_timeout() -> void:
	if qtes_passed >= required_qtes:
		level += 1
		_set_player_can_move(false)
		_load_level.call_deferred(level)
	else:
		trigger_game_over()

func _on_collectable_collected() -> void:
	_set_player_can_move(false)
	qte_scene.start_sequence()

func _on_qte_sequence_finished(passed: bool) -> void:
	_set_player_can_move(true)
	if passed:
		qtes_passed += 1
		_update_instructions()

func _set_player_can_move(value: bool) -> void:
	if current_level_root:
		var player = current_level_root.get_node_or_null("Player")
		if player:
			player.can_move = value
			if not value:
				player.velocity = Vector2.ZERO

func trigger_game_over() -> void:
	game_over.show()
	get_tree().paused = true
