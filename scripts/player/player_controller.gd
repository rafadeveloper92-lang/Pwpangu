extends CharacterBody3D
class_name PlayerController
## Third-person mobile controller with flight (Perfect World style).

const SPEED := 7.0
const SPRINT := 11.0
const JUMP_VELOCITY := 6.5
const FLY_SPEED := 10.0
const TURN_SPEED := 10.0
const MOUSE_SENS := 0.0035
const TOUCH_LOOK_SENS := 0.0045

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D
@onready var mesh: MeshInstance3D = $Body
@onready var attack_area: Area3D = $AttackArea
@onready var name_label: Label3D = $NameLabel

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var flying: bool = false
var yaw: float = 0.0
var pitch: float = -12.0
var attack_cooldown: float = 0.0
var skill_cd: Array[float] = [0.0, 0.0]
var target_enemy: Node3D = null


func _ready() -> void:
	add_to_group("player")
	InputRouter.attack_pressed.connect(_on_attack)
	InputRouter.skill_pressed.connect(_on_skill)
	InputRouter.fly_toggled.connect(_toggle_fly)
	InputRouter.jump_pressed.connect(_on_jump)
	_apply_profile(GameState.export_profile())
	GameState.character_ready.connect(_apply_profile)


func _apply_profile(profile: Dictionary) -> void:
	name_label.text = "%s  Lv.%d" % [profile.get("name", "Hero"), GameState.level]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = profile.get("color", Color(0.7, 0.5, 0.3))
	mat.roughness = 0.55
	mesh.material_override = mat
	if profile.get("can_fly_early", false):
		flying = true


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_orbit(event.relative * MOUSE_SENS)


func _orbit(delta_look: Vector2) -> void:
	yaw -= delta_look.x
	pitch = clampf(pitch - delta_look.y, -70.0, 45.0)
	camera_pivot.rotation_degrees = Vector3(pitch, rad_to_deg(yaw), 0.0)


func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	for i in skill_cd.size():
		skill_cd[i] = maxf(0.0, skill_cd[i] - delta)

	if InputRouter.look_delta != Vector2.ZERO:
		_orbit(InputRouter.look_delta * TOUCH_LOOK_SENS)

	var input_dir := InputRouter.move_vector
	var cam_basis := camera_pivot.global_transform.basis
	var forward := -cam_basis.z
	var right := cam_basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()
	var wish := (right * input_dir.x + forward * -input_dir.y)
	if wish.length_squared() > 1.0:
		wish = wish.normalized()

	if flying:
		var vertical := InputRouter.fly_up
		if Input.is_action_pressed("jump"):
			vertical = 1.0
		velocity.x = wish.x * FLY_SPEED
		velocity.z = wish.z * FLY_SPEED
		velocity.y = vertical * FLY_SPEED
	else:
		if not is_on_floor():
			velocity.y -= gravity * delta
		var speed := SPEED
		if input_dir.length() > 0.85:
			speed = SPRINT
		velocity.x = wish.x * speed
		velocity.z = wish.z * speed

	if wish.length_squared() > 0.01:
		var target_yaw := atan2(wish.x, wish.z)
		mesh.rotation.y = lerp_angle(mesh.rotation.y, target_yaw, TURN_SPEED * delta)
		attack_area.rotation.y = mesh.rotation.y

	move_and_slide()
	GameState.regen(delta * 0.25)
	_update_target()


func _on_jump() -> void:
	if flying:
		return
	if is_on_floor():
		velocity.y = JUMP_VELOCITY


func _toggle_fly() -> void:
	# Flight unlock: Skyborn early, others from level 5.
	var race := GameState.get_race()
	var unlocked := bool(race.get("can_fly_early", false)) or GameState.level >= 5
	if not unlocked:
		GameState.toast.emit("Voo liberado no nível 5 (Alados já voam).")
		return
	flying = not flying
	if flying:
		velocity.y = 2.0
		GameState.toast.emit("Voo ativado")
	else:
		GameState.toast.emit("Voo desativado")


func _update_target() -> void:
	target_enemy = null
	var best := 999.0
	for body in attack_area.get_overlapping_bodies():
		if body.is_in_group("enemy"):
			var d := global_position.distance_to(body.global_position)
			if d < best:
				best = d
				target_enemy = body


func _on_attack() -> void:
	if attack_cooldown > 0.0 or GameState.hp <= 0.0:
		return
	attack_cooldown = 0.35
	var dmg := 8.0 + float(GameState.stats.str) * 1.4
	_deal_to_target(dmg, false)


func _on_skill(slot: int) -> void:
	if GameState.hp <= 0.0:
		return
	var idx := slot - 1
	if idx < 0 or idx >= skill_cd.size():
		return
	if skill_cd[idx] > 0.0:
		return
	match slot:
		1:
			if not GameState.spend_mp(12.0):
				GameState.toast.emit("MP insuficiente")
				return
			skill_cd[idx] = 2.5
			var dmg := 16.0 + float(GameState.stats.get(GameState.get_job().primary, 5)) * 2.2
			_deal_to_target(dmg, true)
		2:
			if not GameState.spend_mp(18.0):
				GameState.toast.emit("MP insuficiente")
				return
			skill_cd[idx] = 6.0
			GameState.heal(20.0 + float(GameState.stats.vit) * 1.5)
			GameState.toast.emit("Cura interior!")


func _deal_to_target(damage: float, aoe: bool) -> void:
	if aoe:
		for body in attack_area.get_overlapping_bodies():
			if body.is_in_group("enemy") and body.has_method("take_damage"):
				body.take_damage(damage, self)
		return
	if target_enemy and target_enemy.has_method("take_damage"):
		target_enemy.take_damage(damage, self)
