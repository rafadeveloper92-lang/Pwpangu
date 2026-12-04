extends Control

@onready var label: Label = $Center/Label


func _ready() -> void:
	label.text = "PANGU"
	var tw := create_tween()
	tw.tween_property(label, "modulate:a", 1.0, 0.35).from(0.0)
	tw.tween_interval(0.55)
	tw.tween_property(label, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func() -> void:
		get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
	)
