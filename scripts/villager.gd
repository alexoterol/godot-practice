@tool
extends Node2D
## Someone (or something) that talks when the player stands close.

const LINE_TIME = 2.6

## Which part of the tileset to draw. Leave the size at zero to draw nothing.
@export var region := Rect2(0, 0, 0, 0):
	set(value):
		region = value
		if is_node_ready():
			update_sprite()
@export var lines_before: PackedStringArray = []
## Said once tomorrow has come. If empty, they keep the lines above.
@export var lines_after: PackedStringArray = []
@export var talk_distance := 22.0

var tomorrow := false
var near := false
var line_index := 0
var line_timer := 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var speech: Label = $Speech

func _ready() -> void:
	update_sprite()

func update_sprite() -> void:
	sprite.visible = region.has_area()
	sprite.region_rect = region

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var is_near := global_position.distance_to(player.global_position) < talk_distance
	if is_near and not near:
		line_index = 0
		line_timer = LINE_TIME
	near = is_near

	var lines := lines_after if tomorrow and not lines_after.is_empty() else lines_before
	if not near or line_index >= lines.size():
		speech.text = ""
		return
	speech.text = lines[line_index]
	line_timer -= delta
	if line_timer <= 0:
		line_index += 1
		line_timer = LINE_TIME

func set_tomorrow() -> void:
	tomorrow = true
	line_index = 0
	line_timer = LINE_TIME
