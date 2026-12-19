extends Control

@onready var color_rect: ColorRect = $ColorRect
@onready var key_label: Label = $ColorRect/KeyLabel
@onready var success_label: Label = $ColorRect/SuccessLabel


signal finished(success)

@export var keyString: String = "Q"
@export var keyCode: Key = KEY_Q
@export var eventDuration:= .8
@export var displayDuration:= .5

var tween: Tween
var success = false
var resolved: bool = false

func _ready() -> void:
	add_to_group("QTE")
	key_label.text = keyString
	
	tween = create_tween()
	tween.tween_property(color_rect, "material:shader_parameter/value", 0, eventDuration)
	await tween.finished
	
	if not resolved:
		_resolve_qte(false)
	
	await _animation()
	
	if not success:
		hide()

func _animation():
	tween.tween_property(color_rect, "material:shader_parameter/value", 0, eventDuration)
	await tween.finished

func _input(event: InputEvent) -> void:
	if resolved:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		
		if event.keycode == keyCode:
			_resolve_qte(true)
		else:
			_resolve_qte(false)
			
func _resolve_qte(was_successful: bool) -> void:
	resolved = true
	if tween and tween.is_valid():
		tween.kill()
	
	if was_successful:
		success_label.text = "Success!"
		success_label.show()
	else:
		success_label.text = "Miss!"
		success_label.show()
	
	finished.emit(was_successful)
	await get_tree().create_timer(displayDuration).timeout
	queue_free()
