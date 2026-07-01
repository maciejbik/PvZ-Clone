extends Area2D

@export var hp : int = 3
@export var sun_cost : int
signal dead
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func take_damage(amount):
	hp-=amount
	modulate.a-=0.2
	modulate.g-=0.3
	modulate.b-=0.3
	if hp<=0:
		dead.emit()
		queue_free()
