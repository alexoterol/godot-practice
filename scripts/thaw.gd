extends Node2D
## The island of Thaw. It is the ninth, over and over, until somebody eats the apple.

const BOAT_COMES_AT = 480.0 # The boat sets off once the player is left of this.

var boat_sailing := false

@onready var player: CharacterBody2D = $Player
@onready var fruit: Area2D = $Fruit
@onready var dream: CanvasLayer = $Dream
@onready var bell: AudioStreamPlayer = $Bell
@onready var boat: Node2D = $Boat
@onready var boat_stop: Marker2D = $BoatStop
@onready var day_label: Label = $DayLabel
@onready var guard: Node2D = $Enemies/Dunmore
@onready var tunnel_door: Node2D = $TunnelDoor

func _ready() -> void:
	fruit.eaten.connect(_on_fruit_eaten)
	guard.woken.connect(tunnel_door.queue_free)
	if Progress.has_eaten("thaw"):
		fruit.queue_free()
		turn_the_day()

func _process(_delta: float) -> void:
	if Progress.has_eaten("thaw") and not boat_sailing and player.position.x < BOAT_COMES_AT:
		boat_sailing = true
		create_tween().tween_property(boat, "position", boat_stop.position, 4.0) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_fruit_eaten() -> void:
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	player.animated_sprite.play("idle")
	dream.play()
	await dream.finished
	Progress.eat("thaw")
	turn_the_day()
	bell.play()
	player.set_physics_process(true)

func turn_the_day() -> void:
	$SkyNinth.hide()
	$SkyTenth.show()
	day_label.text = "The 10th of Thaw"
	get_tree().call_group("villagers", "set_tomorrow")
