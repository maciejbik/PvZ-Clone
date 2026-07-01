extends "res://Scripts/plant.gd"

@export var pea_scene : PackedScene = load("res://Scenes/pea.tscn")
@onready var color_rect: ColorRect = $ColorRect
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var state = "idle"
var raycast

func _init() -> void:
	sun_cost = 100
func _ready() -> void:
	animation_player.play(state)
	raycast = RayCast2D.new()
	raycast.position = position
	raycast.target_position = Vector2(Global.right_edge,0)
	raycast.collide_with_areas = true
	raycast.collision_mask=2
	add_child(raycast)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	match state:
		"shoot":
			if not raycast.is_colliding():
					state="idle"
					animation_player.play("idle")
			pass
		"idle":
			if raycast.is_colliding():
				if raycast.get_collider().is_in_group("zombies"):
					state="shoot"
					animation_player.play("shoot")
			pass
	pass

func shoot():
	var pea = pea_scene.instantiate()
	get_parent().add_child(pea)
	pea.position = position
