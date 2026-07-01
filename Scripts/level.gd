@tool
extends Node2D

var offsetMap = Vector2(100,130)
#SUN 
@onready var sun_meter: Label = $Labels/Sun_meter
@export var sun : int:
	set(new_sun):
		sun = new_sun
		if is_node_ready():
			update_ui()
	get:
		return sun
@export var sun_scene : PackedScene = load("res://Scenes/sun.tscn")

#PLANTS AND ZOMBIES
@export var zombie_scene : PackedScene = load("res://Scenes/zombie.tscn")
var fields = {}
var field_size = 80
var won = 0

#MOUSE DRAGGING
var is_dragging = false
var drag_sprite = null
var drag_plant_scene = null



func _ready() -> void:
	update_ui()

func _draw():
	for x in range(10):
		for y in range(5):
			if (x+y)%2==0:
				draw_rect(Rect2(x*field_size+offsetMap.x,y*field_size+offsetMap.y,field_size,field_size),Color.from_rgba8(120, 212, 100, 121))
			else:
				draw_rect(Rect2(x*field_size+offsetMap.x,y*field_size+offsetMap.y,field_size,field_size),Color.from_rgba8(101, 181, 84, 141))
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if won==1:
		if !get_tree().has_group("zombies"):
			you_won()
			won=0
	if is_dragging and drag_sprite!=null:
		drag_sprite.position=get_global_mouse_position()

func you_won():
	$Labels/GameOVER.text="YOU WON"
	$Labels/GameOVER.show()

func planting_plant():
	var plant = drag_plant_scene.instantiate()
	if sun>=plant.sun_cost:
		var mouse_pos = get_global_mouse_position() - offsetMap
		var field = Vector2(int(mouse_pos.x)/field_size,int(mouse_pos.y)/field_size)*field_size+Vector2(field_size,field_size)/2+offsetMap
		if field.x>field_size*10+offsetMap.x || field.y>field_size*5+offsetMap.y || fields.has(field) || mouse_pos.x<0 || mouse_pos.y<0:
			plant.queue_free()
			return
		else:
			fields[field] = plant
		sun-=plant.sun_cost
		#Adding plant
		add_child(plant)
		plant.position = field
		#Plant dead
		plant.connect("dead",func(): fields.erase(field))
		#If sunflower
		if plant.has_signal("sun_produced"):
			plant.connect("sun_produced",generate_sun)
	else: 
		plant.queue_free()


func generate_sun(amount):
	sun+=amount

func update_ui():
	sun_meter.text = "SUN: "+str(sun)



#BUTTONS
func _on_sunflower_button_button_down() -> void:
	is_dragging = true
	drag_sprite = Sprite2D.new()
	drag_sprite.texture = load("res://Sprites/sunflower.png")
	drag_sprite.hframes = 4
	add_child(drag_sprite)
	drag_plant_scene = load("res://Scenes/sunflower.tscn")


func _on_peashooter_button_button_down() -> void:
	is_dragging = true
	drag_sprite = Sprite2D.new()
	drag_sprite.texture = load("res://Sprites/peashooter.png")
	drag_sprite.hframes = 6
	add_child(drag_sprite)
	drag_plant_scene = load("res://Scenes/peashooter.tscn")

func _on_shovel_button_button_down() -> void:
	is_dragging = true
	drag_sprite = Sprite2D.new()
	drag_sprite.texture = load("res://Sprites/shovel.png")
	drag_sprite.hframes = 6
	add_child(drag_sprite)

func _on_peashooter_button_button_up() -> void:
	is_dragging = false
	drag_sprite.queue_free()
	planting_plant()


func _on_sunflower_button_button_up() -> void:
	is_dragging = false
	drag_sprite.queue_free()
	planting_plant()

func _on_shovel_button_button_up() -> void:
	is_dragging = false
	print(fields)
	drag_sprite.queue_free()
	var mouse_pos = (get_global_mouse_position()-offsetMap)
	mouse_pos = Vector2(int(mouse_pos.x)/field_size,int(mouse_pos.y)/field_size)*field_size+Vector2(field_size,field_size)/2+offsetMap
	
	if fields.get(mouse_pos):
		fields.get(mouse_pos).take_damage(1000)




#TIMERS
func _on_sun_spawn_timeout() -> void:
	var sun = sun_scene.instantiate()
	Global.connect("sun_produced",generate_sun)
	add_child(sun)
	sun.move_down = true
	sun.position.y=-30
	sun.position.x=Global.right_edge*randf_range(0.05,0.40)
	
func spawn_zombie():
	var zombie = zombie_scene.instantiate()
	add_child(zombie)
	zombie.position = Vector2(Global.right_edge,randi()%5)
	zombie.position.y = zombie.position.y*field_size+offsetMap.y + field_size/2 

#GAMEOVER
func _on_game_over_zone_area_entered(area: Area2D) -> void:
	if area.is_in_group("zombies"):
		$Labels/GameOVER.show()
		await get_tree().create_timer(2.0).timeout
		get_tree().reload_current_scene()



func _on_wave_generator_zombie_spawn_signal() -> void:
	spawn_zombie()


func _on_wave_generator_win() -> void:
	won+=1


func _on_button_button_down() -> void:
	get_tree().reload_current_scene()
	
