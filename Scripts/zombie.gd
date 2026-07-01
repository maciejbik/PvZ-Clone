extends Area2D

@export var state = "walking"
@export var speed = 50
@export var hp = 7
var attacking_plant
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	match(state):
		"walking":
			position.x -= speed*delta
		"eating":
			pass
		_:
			print("Error: Zombie state undefined")

func take_damage(amount):
	hp-=amount
	sprite_2d.scale*=0.95
	if hp<=0: 
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("plants"):
		state="eating"
		animation_player.play("eating")
		attacking_plant = area
		attacking_plant.connect("dead",plant_killed)
		$EatTimer.start()

func plant_killed():
	$EatTimer.stop()
	attacking_plant=null
	state="walking"
	animation_player.play("walking")


func _on_eat_timer_timeout() -> void:
	if is_instance_valid(attacking_plant):
		attacking_plant.take_damage(1)
