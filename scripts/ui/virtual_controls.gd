extends Control
## On-screen joystick + action buttons for Android.

@onready var stick_base: Control = $StickBase
@onready var stick_knob: Control = $StickBase/Knob
@onready var look_zone: Control = $LookZone

var _stick_touch_index: int = -1
var _look_touch_index: int = -1
var _stick_center: Vector2 = Vector2.ZERO
var _stick_radius: float = 90.0


func _ready() -> void:
	_stick_center = stick_base.size * 0.5
	stick_base.resized.connect(func() -> void: _stick_center = stick_base.size * 0.5)
	_center_knob()
	# Desktop: hide big pads a bit, still usable with mouse.
	if DisplayServer.is_touchscreen_available() == false:
		modulate.a = 0.55


func _center_knob() -> void:
	stick_knob.position = _stick_center - stick_knob.size * 0.5


func _gui_input(event: InputEvent) -> void:
	# Root catches nothing; children handle.
	pass


func _on_stick_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _stick_touch_index == -1:
			_stick_touch_index = event.index
			_update_stick(event.position)
		elif not event.pressed and event.index == _stick_touch_index:
			_stick_touch_index = -1
			InputRouter.set_touch_move(Vector2.ZERO)
			_center_knob()
	elif event is InputEventScreenDrag and event.index == _stick_touch_index:
		_update_stick(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_stick_touch_index = 0
			_update_stick(event.position)
		else:
			_stick_touch_index = -1
			InputRouter.set_touch_move(Vector2.ZERO)
			_center_knob()
	elif event is InputEventMouseMotion and _stick_touch_index != -1 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_update_stick(event.position)


func _update_stick(local_pos: Vector2) -> void:
	var offset := local_pos - _stick_center
	if offset.length() > _stick_radius:
		offset = offset.normalized() * _stick_radius
	stick_knob.position = _stick_center + offset - stick_knob.size * 0.5
	# UI Y down → game forward is -Y in get_vector style
	InputRouter.set_touch_move(Vector2(offset.x / _stick_radius, offset.y / _stick_radius))


func _on_look_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _look_touch_index == -1:
			_look_touch_index = event.index
		elif not event.pressed and event.index == _look_touch_index:
			_look_touch_index = -1
	elif event is InputEventScreenDrag and event.index == _look_touch_index:
		InputRouter.add_touch_look(event.relative)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_look_touch_index = 0
		else:
			_look_touch_index = -1
	elif event is InputEventMouseMotion and _look_touch_index != -1 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		InputRouter.add_touch_look(event.relative)


func _on_attack_pressed() -> void:
	InputRouter.emit_attack()


func _on_skill1_pressed() -> void:
	InputRouter.emit_skill(1)


func _on_skill2_pressed() -> void:
	InputRouter.emit_skill(2)


func _on_fly_pressed() -> void:
	InputRouter.emit_fly_toggle()


func _on_jump_pressed() -> void:
	InputRouter.emit_jump()


func _on_fly_up_button_down() -> void:
	InputRouter.set_fly_axis(1.0)


func _on_fly_up_button_up() -> void:
	InputRouter.set_fly_axis(0.0)


func _on_fly_down_button_down() -> void:
	InputRouter.set_fly_axis(-1.0)


func _on_fly_down_button_up() -> void:
	InputRouter.set_fly_axis(0.0)
