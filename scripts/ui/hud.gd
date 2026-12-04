extends CanvasLayer

@onready var hp_bar: ProgressBar = %HpBar
@onready var mp_bar: ProgressBar = %MpBar
@onready var xp_bar: ProgressBar = %XpBar
@onready var info: Label = %InfoLabel
@onready var toast: Label = %ToastLabel
@onready var toast_timer: Timer = %ToastTimer


func _ready() -> void:
	GameState.hp_changed.connect(_on_hp)
	GameState.mp_changed.connect(_on_mp)
	GameState.xp_changed.connect(_on_xp)
	GameState.toast.connect(_on_toast)
	toast_timer.timeout.connect(func() -> void: toast.visible = false)
	_on_hp(GameState.hp, GameState.max_hp)
	_on_mp(GameState.mp, GameState.max_mp)
	_on_xp(GameState.xp, GameState.xp_to_next(), GameState.level)
	_refresh_info()


func _process(_delta: float) -> void:
	_refresh_info()


func _refresh_info() -> void:
	info.text = "%s · %s/%s · Ouro %d" % [
		GameState.player_name,
		GameState.get_race().name,
		GameState.get_job().name,
		GameState.gold,
	]


func _on_hp(cur: float, mx: float) -> void:
	hp_bar.max_value = mx
	hp_bar.value = cur


func _on_mp(cur: float, mx: float) -> void:
	mp_bar.max_value = mx
	mp_bar.value = cur


func _on_xp(cur: int, needed: int, level: int) -> void:
	xp_bar.max_value = needed
	xp_bar.value = cur
	xp_bar.get_node("Label").text = "Nv.%d  %d/%d" % [level, cur, needed]


func _on_toast(message: String) -> void:
	toast.text = message
	toast.visible = true
	toast_timer.start(2.0)
