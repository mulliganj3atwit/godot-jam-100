extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


const SPEED = 200.0
var can_move = true

func get_input():
	if not can_move:
		velocity = Vector2.ZERO
		return
	var input_direction = Input.get_vector("Left", "Right", "Up", "Down")
	velocity = input_direction * SPEED
	update_animation(input_direction)

func update_animation(direction: Vector2):
	if abs(direction.x) > abs(direction.y):
		if direction.x > 0:
			animated_sprite_2d.play("SideWalk")
			animated_sprite_2d.flip_h = false
		else:
			animated_sprite_2d.play("SideWalk")
			animated_sprite_2d.flip_h = true
	else:
		if direction.y > 0:
			animated_sprite_2d.play("FrontWalk")
	if direction.x == 0 and direction.y == 0:
		if animated_sprite_2d.animation == "FrontWalk":
			animated_sprite_2d.play("Front")
		elif animated_sprite_2d.animation == "SideWalk":
			animated_sprite_2d.play("Side")
		

func _physics_process(delta: float) -> void:
	get_input()
	move_and_slide()
