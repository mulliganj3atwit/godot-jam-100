extends Area2D

signal collected

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
var player_in_spot: bool = false

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		player_in_spot = true

func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		player_in_spot = false

func _unhandled_input(event: InputEvent) -> void:
	if player_in_spot and event.is_action_pressed("Action"):
		collected.emit()
