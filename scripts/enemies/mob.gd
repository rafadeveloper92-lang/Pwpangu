extends CharacterBody3D
class_name WorldMob

@export var display_name: String = "Fera"
@export var max_hp: float = 60.0
@export var damage: float = 8.0
@export var move_speed: float = 3.2
@export var xp_reward: int = 12
@export var aggro_range: float = 12.0
@export var attack_range: float = 2.2
@export var attack_cooldown: float = 1.2

@onready var mesh: MeshInstance3D = $Mesh
@onready var label: Label3D = $Label

var hp: float
var _cd: float = 0.0
var _player: Node3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	add_to_group("enemy")
	hp = max_hp
	_refresh_label()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.18, 0.16)
	mat.roughness = 0.7
	mesh.material_override = mat


func _physics_process(delta: float) -> void:
	_cd = maxf(0.0, _cd - delta)
	if not is_on_floor():
		velocity.y -= gravity * delta

	_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player == null or GameState.hp <= 0.0:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	var to_player := _player.global_position - global_position
	var dist := to_player.length()
	if dist <= aggro_range:
		var flat := Vector3(to_player.x, 0.0, to_player.z)
		if flat.length() > attack_range:
			var dir := flat.normalized()
			velocity.x = dir.x * move_speed
			velocity.z = dir.z * move_speed
			mesh.rotation.y = atan2(dir.x, dir.z)
		else:
			velocity.x = 0.0
			velocity.z = 0.0
			if _cd <= 0.0:
				_cd = attack_cooldown
				GameState.apply_damage(damage)
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	move_and_slide()


func take_damage(amount: float, _source: Node = null) -> void:
	hp -= amount
	_refresh_label()
	if hp <= 0.0:
		GameState.add_xp(xp_reward)
		GameState.gold += randi_range(1, 4)
		GameState.toast.emit("+%d XP" % xp_reward)
		queue_free()


func _refresh_label() -> void:
	label.text = "%s  %d/%d" % [display_name, int(ceil(hp)), int(max_hp)]
