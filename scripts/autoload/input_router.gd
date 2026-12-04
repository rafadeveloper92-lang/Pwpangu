extends Node
## Merges keyboard/gamepad with on-screen mobile controls.

signal attack_pressed
signal skill_pressed(slot: int)
signal fly_toggled
signal jump_pressed

var move_vector: Vector2 = Vector2.ZERO
var look_delta: Vector2 = Vector2.ZERO
var fly_up: float = 0.0
var camera_drag_active: bool = false

var _touch_move: Vector2 = Vector2.ZERO
var _touch_look: Vector2 = Vector2.ZERO
var _want_fly_up: float = 0.0


func _process(_delta: float) -> void:
	var kb := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if _touch_move.length_squared() > 0.0001:
		move_vector = _touch_move
	else:
		move_vector = kb

	look_delta = _touch_look
	_touch_look = Vector2.ZERO
	fly_up = _want_fly_up

	if Input.is_action_just_pressed("attack"):
		attack_pressed.emit()
	if Input.is_action_just_pressed("skill_1"):
		skill_pressed.emit(1)
	if Input.is_action_just_pressed("skill_2"):
		skill_pressed.emit(2)
	if Input.is_action_just_pressed("fly_toggle"):
		fly_toggled.emit()
	if Input.is_action_just_pressed("jump"):
		jump_pressed.emit()


func set_touch_move(v: Vector2) -> void:
	_touch_move = v.limit_length(1.0)


func add_touch_look(v: Vector2) -> void:
	_touch_look += v


func set_fly_axis(v: float) -> void:
	_want_fly_up = clampf(v, -1.0, 1.0)


func emit_attack() -> void:
	attack_pressed.emit()


func emit_skill(slot: int) -> void:
	skill_pressed.emit(slot)


func emit_fly_toggle() -> void:
	fly_toggled.emit()


func emit_jump() -> void:
	jump_pressed.emit()
