extends Area2D

signal collected

@onready var timer: Timer = $Timer
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

const QTE = preload("res://scenes/qte.tscn")

var keyList = [
	{"keyString": "Q", "keyCode": KEY_Q},
	{"keyString": "E", "keyCode": KEY_E},
	{"keyString": "E", "keyCode": KEY_E},
	{"keyString": "Q", "keyCode": KEY_Q},
	{"keyString": "E", "keyCode": KEY_E},
	{"keyString": "Q", "keyCode": KEY_Q},
]

var count = 0
var keyPressedList = []

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		collected.emit()
		set_deferred("monitoring", false)
		visible = false 
		print("Collected")
		timer.start()

func _on_timer_timeout() -> void:
	if count == keyList.size():
		timer.stop()
		return
	
	var keyNode = QTE.instantiate()
	keyNode.finished.connect(_on_key_finished)
	keyNode.keyCode = keyList[count].keyCode
	keyNode.keyString = keyList[count].keyString
	
	var ui_layer = get_tree().current_scene.get_node("QTELayer")
	ui_layer.add_child(keyNode)
	count += 1

func _on_key_finished(keySuccess) -> void:
	keyPressedList.append(keySuccess)
	
	if keyPressedList.size() == keyList.size():
		queue_free()
