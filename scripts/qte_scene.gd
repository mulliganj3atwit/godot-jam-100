extends Control

signal sequence_finished(passed: bool)

@onready var timer: Timer = $Timer
const QTE = preload("res://scenes/qte.tscn")

var POSSIBLE_KEYS = [
	{"keyString": "W", "keyCode": KEY_W},
	{"keyString": "A", "keyCode": KEY_A},
	{"keyString": "S", "keyCode": KEY_S},
	{"keyString": "D", "keyCode": KEY_D},
]

@export var total_qtes: int = 6
var count = 0
var keyPressedList = []

func _ready() -> void:
	randomize()

func _on_timer_timeout() -> void:
	if count == total_qtes:
		timer.stop()
		return
	
	var random_key = POSSIBLE_KEYS.pick_random()
	print("Picked key: ", random_key.keyString)
	
	var keyNode = QTE.instantiate()
	keyNode.finished.connect(_on_key_finished)
	keyNode.keyCode = random_key.keyCode
	keyNode.keyString = random_key.keyString
	
	add_child(keyNode)
	count+=1

func _on_key_finished(keySuccess):
	keyPressedList.append(keySuccess)
	
	if not keySuccess:
		timer.stop()
		for child in get_children():
			if child != timer:
				child.queue_free()
		
		sequence_finished.emit(false)
		return
	
	if keyPressedList.size() == total_qtes:
		sequence_finished.emit(true)

func start_sequence() -> void:
	count = 0
	keyPressedList.clear()
	
	for child in get_children():
		if child != timer:
			child.queue_free()
			
	timer.start()
