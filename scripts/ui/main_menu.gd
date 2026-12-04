extends Control

@onready var title: Label = %Title
@onready var subtitle: Label = %Subtitle
@onready var play_btn: Button = %PlayButton
@onready var quit_btn: Button = %QuitButton


func _ready() -> void:
	title.text = "PANGU WORLD"
	subtitle.text = "Ação · Fantasia · Android"
	play_btn.pressed.connect(_on_play)
	quit_btn.pressed.connect(_on_quit)
	# Subtle title motion
	var tw := create_tween().set_loops()
	tw.tween_property(title, "modulate", Color(1.05, 0.95, 0.7, 1.0), 1.6)
	tw.tween_property(title, "modulate", Color(1, 1, 1, 1), 1.6)


func _on_play() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/character_create.tscn")


func _on_quit() -> void:
	get_tree().quit()
