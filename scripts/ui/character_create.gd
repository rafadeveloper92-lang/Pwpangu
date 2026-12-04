extends Control

@onready var name_edit: LineEdit = %NameEdit
@onready var race_list: ItemList = %RaceList
@onready var class_list: ItemList = %ClassList
@onready var desc_label: RichTextLabel = %DescLabel
@onready var preview: ColorRect = %Preview
@onready var enter_btn: Button = %EnterButton
@onready var back_btn: Button = %BackButton


func _ready() -> void:
	for race in GameState.RACES:
		race_list.add_item(race.name)
	for klass in GameState.CLASSES:
		class_list.add_item(klass.name)
	race_list.select(0)
	class_list.select(0)
	race_list.item_selected.connect(_refresh_desc)
	class_list.item_selected.connect(_refresh_desc)
	enter_btn.pressed.connect(_on_enter)
	back_btn.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
	)
	_refresh_desc(0)


func _refresh_desc(_idx: int = 0) -> void:
	var r_idx := race_list.get_selected_items()
	var c_idx := class_list.get_selected_items()
	if r_idx.is_empty() or c_idx.is_empty():
		return
	var race: Dictionary = GameState.RACES[r_idx[0]]
	var klass: Dictionary = GameState.CLASSES[c_idx[0]]
	preview.color = race.color
	desc_label.text = "[b]%s[/b] — %s\n\n[b]%s[/b] — %s" % [
		race.name, race.desc, klass.name, klass.desc
	]


func _on_enter() -> void:
	var r_idx := race_list.get_selected_items()
	var c_idx := class_list.get_selected_items()
	if r_idx.is_empty() or c_idx.is_empty():
		return
	var race: Dictionary = GameState.RACES[r_idx[0]]
	var klass: Dictionary = GameState.CLASSES[c_idx[0]]
	GameState.set_character(name_edit.text, race.id, klass.id)
	get_tree().change_scene_to_file("res://scenes/world/world.tscn")
