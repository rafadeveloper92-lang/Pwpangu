extends Node3D
## Spawns a small open zone with roaming mobs.

@export var mob_scene: PackedScene
@export var mob_count: int = 8

@onready var spawn_root: Node3D = $Mobs


func _ready() -> void:
	GameState.mark_world_entered()
	if mob_scene == null:
		mob_scene = load("res://scenes/enemies/mob.tscn")
	_spawn_mobs()
	GameState.toast.emit("Bem-vindo a Vale Jade. Toque para mover e lutar.")


func _spawn_mobs() -> void:
	for i in mob_count:
		var mob: Node3D = mob_scene.instantiate()
		if mob is WorldMob:
			mob.display_name = ["Lobo", "Javali", "Espectro", "Serpente"][i % 4]
			mob.max_hp = 50.0 + float(i) * 8.0
			mob.xp_reward = 10 + i * 2
		var angle := TAU * float(i) / float(mob_count)
		var radius := 12.0 + float(i % 3) * 6.0
		spawn_root.add_child(mob)
		mob.global_position = Vector3(cos(angle) * radius, 1.0, sin(angle) * radius)
