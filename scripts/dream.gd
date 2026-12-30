extends CanvasLayer
## Shows a dream line by line, then lets it be forgotten.
## Jump hurries to the next step.

signal finished

const FONT = preload("res://assets/fonts/PixelOperator8.ttf")

## The dream itself. These lines fade away again.
@export var dream_lines: PackedStringArray = []
## The line that waits for the player to press jump. -1 for none.
@export var jump_line := -1
## What is said after waking.
@export var waking_lines: PackedStringArray = []

@onready var background: ColorRect = $Background
@onready var lines_box: VBoxContainer = $Lines

func _ready() -> void:
	hide()

func play() -> void:
	background.modulate.a = 0.0
	show()
	await fade(background, 1.0, 0.8)
	for i in dream_lines.size():
		await fade(add_line(dream_lines[i]), 1.0, 0.4)
		# Given long enough, the dream goes on without a jump.
		await pause(8.0 if i == jump_line else 1.6)
	await pause(1.0)
	# Noon. It goes out of him from the first word to the last.
	for label in lines_box.get_children():
		await fade(label, 0.0, 0.5)
	clear()
	for line in waking_lines:
		await fade(add_line(line), 1.0, 0.3)
		await pause(1.8)
	await pause(0.6)
	clear()
	await fade(background, 0.0, 0.8)
	hide()
	finished.emit()

func add_line(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", 24)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.modulate.a = 0.0
	lines_box.add_child(label)
	return label

func clear() -> void:
	for label in lines_box.get_children():
		label.free()

func fade(item: CanvasItem, alpha: float, time: float) -> void:
	var tween := create_tween()
	tween.tween_property(item, "modulate:a", alpha, time)
	await tween.finished

func pause(time: float) -> void:
	var left := time
	while left > 0:
		await get_tree().process_frame
		left -= get_process_delta_time()
		if Input.is_action_just_pressed("jump"):
			return
