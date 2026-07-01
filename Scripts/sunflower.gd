extends "res://Scripts/plant.gd"

@onready var color_rect: ColorRect = $ColorRect
@onready var sun_scene : PackedScene = load("res://Scenes/sun.tscn")
@onready var animation_player: AnimationPlayer = $AnimationPlayer
signal sun_produced(amount)
var state = "idle"

# Called when the node enters the scene tree for the first time.
func _init():
	sun_cost = 50

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	match state:
		"idle":
			pass
		"produce":
			pass


func _on_timer_timeout() -> void:
	animation_player.play("produce_sun")
	state = "produce"

func produce_sun():
	var sun = sun_scene.instantiate()
	get_parent().add_child(sun)
	sun.position = position+Vector2(sign(randi_range(-1,1))*randi()%50,randi()%10)+Vector2(0,-40)


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "produce_sun":
		state = "idle"
		animation_player.play("idle")
