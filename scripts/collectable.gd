extends Area2D

signal collected

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		collected.emit()
		set_deferred("monitoring", false)
		visible = false 
		print("Collected")
		queue_free()
