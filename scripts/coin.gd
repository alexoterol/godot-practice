extends Area2D

const NAME_FONT = preload("res://assets/fonts/PixelOperator8.ttf")

## The knight whose name is written round the rim of this coin.
@export var knight_name := ""

@onready var game_manager: Node = %GameManager
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _on_body_entered(_body: Node2D) -> void:
	game_manager.add_point(knight_name)
	animation_player.play("pickup")
	if knight_name != "":
		show_name()


# The label is a child of the level, not of the coin, so it outlives the coin.
func show_name() -> void:
	var label := Label.new()
	label.text = knight_name
	label.add_theme_font_override("font", NAME_FONT)
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_outline_color", Color(0.1, 0.08, 0.15))
	label.add_theme_constant_override("outline_size", 4)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size = Vector2(120, 10)
	label.z_index = 20
	get_parent().add_child(label)
	label.global_position = global_position + Vector2(-60, -20)

	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y - 14, 1.8)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.6).set_delay(1.2)
	tween.tween_callback(label.queue_free)
