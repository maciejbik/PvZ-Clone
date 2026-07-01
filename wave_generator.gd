extends Node

@onready var spawn_delay: Timer = $Spawn_delay
signal win
signal zombie_spawn_signal
var waves = [
	{"count": 2,  "start": 20,  "delay": 2.0}, 
	
	{"count": 8,  "start": 20, "delay": 1.5},
	
	{"count": 15, "start": 20, "delay": 0.8},
	
	{"count": 30, "start": 25, "delay": 0.5},
	
	{"count": 50, "start": 5, "delay": 0.3}
]
var zombies_to_spawn = 0
@onready var zombie_spawn: Timer = $Zombie_spawn

func _ready() -> void:
	zombie_spawn.wait_time = waves.get(0)["start"]
	zombies_to_spawn = waves.get(0)["count"]
	spawn_delay.wait_time = waves.get(0)["delay"]
	waves.remove_at(0)
	zombie_spawn.start()

func _process(delta):
	#print(zombies_to_spawn)
	pass
	
func _on_zombie_spawn_timeout() -> void:
	print("z")
	spawn_delay.start()


func _on_spawn_delay_timeout() -> void:
	print("xd")
	if zombies_to_spawn>0:
		zombie_spawn_signal.emit()
	zombies_to_spawn-=1
	if zombies_to_spawn==0 && waves.size()!=0:
		zombie_spawn.wait_time = waves.get(0)["start"]
		zombies_to_spawn = waves.get(0)["count"]
		spawn_delay.wait_time = waves.get(0)["delay"]
		waves.remove_at(0)
		zombie_spawn.start()
		spawn_delay.stop()
	if zombies_to_spawn==0 && waves.size()==0:
		win.emit()
		zombie_spawn.stop()
		spawn_delay.stop()
