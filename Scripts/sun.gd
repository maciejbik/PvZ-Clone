extends Area2D

@export var speed = 40
signal sun_produced(amount)
var move_down = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if move_down:
		if position.y < 360:
			position.y+=delta*speed


func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("LMB"):
		Global.sun_produced.emit(25)
		queue_free()


func _on_dead_timeout() -> void:
	queue_free()
