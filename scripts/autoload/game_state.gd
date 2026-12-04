extends Node
## Global session state for Pangu World (mobile-first).

signal character_ready(profile: Dictionary)
signal entered_world
signal hp_changed(current: float, maximum: float)
signal mp_changed(current: float, maximum: float)
signal xp_changed(current: int, needed: int, level: int)
signal toast(message: String)

const RACES := [
	{
		"id": "mortal",
		"name": "Mortal",
		"desc": "Adaptáveis e versáteis. Bônus em atributos base.",
		"color": Color(0.75, 0.55, 0.35),
		"can_fly_early": false,
		"stat_bonus": {"str": 2, "agi": 1, "int": 1, "vit": 2},
	},
	{
		"id": "skyborn",
		"name": "Alado",
		"desc": "Nascidos com asas. Voo liberado cedo e agilidade alta.",
		"color": Color(0.55, 0.78, 0.95),
		"can_fly_early": true,
		"stat_bonus": {"str": 0, "agi": 3, "int": 2, "vit": 1},
	},
	{
		"id": "tidefolk",
		"name": "Maré",
		"desc": "Povo das águas. Força mágica e regeneração.",
		"color": Color(0.25, 0.55, 0.85),
		"can_fly_early": false,
		"stat_bonus": {"str": 1, "agi": 1, "int": 3, "vit": 1},
	},
	{
		"id": "stoneguard",
		"name": "Guarda-Pedra",
		"desc": "Defensores da terra. Alta vitalidade e força.",
		"color": Color(0.55, 0.45, 0.30),
		"can_fly_early": false,
		"stat_bonus": {"str": 3, "agi": 0, "int": 0, "vit": 3},
	},
	{
		"id": "shade",
		"name": "Sombra",
		"desc": "Caçadores noturnos. Crítico e furtividade.",
		"color": Color(0.45, 0.30, 0.55),
		"can_fly_early": false,
		"stat_bonus": {"str": 1, "agi": 3, "int": 1, "vit": 1},
	},
]

const CLASSES := [
	{
		"id": "blademaster",
		"name": "Espadachim",
		"desc": "Corte rápido corpo-a-corpo. Combo e fúria.",
		"primary": "str",
		"weapon": "blade",
	},
	{
		"id": "mage",
		"name": "Mago",
		"desc": "Magia elemental à distância. Área e controle.",
		"primary": "int",
		"weapon": "staff",
	},
	{
		"id": "archer",
		"name": "Arqueiro",
		"desc": "Projéteis precisos. Kite e veneno.",
		"primary": "agi",
		"weapon": "bow",
	},
	{
		"id": "cleric",
		"name": "Clérigo",
		"desc": "Cura e suporte. Sustenta o grupo.",
		"primary": "int",
		"weapon": "orb",
	},
	{
		"id": "barbarian",
		"name": "Bárbaro",
		"desc": "Impacto bruto. Tanque ofensivo.",
		"primary": "str",
		"weapon": "axe",
	},
]

var player_name: String = "Aventureiro"
var race_id: String = "mortal"
var class_id: String = "blademaster"
var level: int = 1
var xp: int = 0
var hp: float = 100.0
var max_hp: float = 100.0
var mp: float = 50.0
var max_mp: float = 50.0
var gold: int = 0
var in_world: bool = false
var stats: Dictionary = {"str": 5, "agi": 5, "int": 5, "vit": 5}


func _ready() -> void:
	_recalc_vitals()


func get_race() -> Dictionary:
	for race in RACES:
		if race.id == race_id:
			return race
	return RACES[0]


func get_job() -> Dictionary:
	for klass in CLASSES:
		if klass.id == class_id:
			return klass
	return CLASSES[0]


func set_character(p_name: String, p_race: String, p_class: String) -> void:
	player_name = p_name.strip_edges()
	if player_name.is_empty():
		player_name = "Aventureiro"
	race_id = p_race
	class_id = p_class
	level = 1
	xp = 0
	gold = 10
	_apply_starting_stats()
	_recalc_vitals()
	hp = max_hp
	mp = max_mp
	character_ready.emit(export_profile())


func _apply_starting_stats() -> void:
	stats = {"str": 5, "agi": 5, "int": 5, "vit": 5}
	var race := get_race()
	var bonus: Dictionary = race.get("stat_bonus", {})
	for key in bonus.keys():
		stats[key] = int(stats.get(key, 0)) + int(bonus[key])


func _recalc_vitals() -> void:
	max_hp = 80.0 + float(stats.vit) * 12.0 + float(level) * 8.0
	max_mp = 30.0 + float(stats.get("int", 5)) * 8.0 + float(level) * 4.0
	hp = clampf(hp, 0.0, max_hp)
	mp = clampf(mp, 0.0, max_mp)
	hp_changed.emit(hp, max_hp)
	mp_changed.emit(mp, max_mp)
	xp_changed.emit(xp, xp_to_next(), level)


func xp_to_next() -> int:
	return 40 + level * 35


func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_to_next():
		xp -= xp_to_next()
		level += 1
		stats.str += 1
		stats.agi += 1
		stats.int += 1
		stats.vit += 1
		_recalc_vitals()
		hp = max_hp
		mp = max_mp
		toast.emit("Nível %d!" % level)
	xp_changed.emit(xp, xp_to_next(), level)


func apply_damage(amount: float) -> void:
	hp = maxf(0.0, hp - amount)
	hp_changed.emit(hp, max_hp)


func heal(amount: float) -> void:
	hp = minf(max_hp, hp + amount)
	hp_changed.emit(hp, max_hp)


func spend_mp(amount: float) -> bool:
	if mp < amount:
		return false
	mp -= amount
	mp_changed.emit(mp, max_mp)
	return true


func regen(delta: float) -> void:
	if hp <= 0.0:
		return
	heal(max_hp * 0.02 * delta)
	mp = minf(max_mp, mp + max_mp * 0.03 * delta)
	mp_changed.emit(mp, max_mp)


func export_profile() -> Dictionary:
	return {
		"name": player_name,
		"race": race_id,
		"class": class_id,
		"level": level,
		"stats": stats.duplicate(),
		"color": get_race().color,
		"can_fly_early": bool(get_race().get("can_fly_early", false)),
	}


func mark_world_entered() -> void:
	in_world = true
	entered_world.emit()
