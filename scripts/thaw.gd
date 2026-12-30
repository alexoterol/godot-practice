extends "res://scripts/island.gd"
## Thaw. A boy waits for a boat that is due tomorrow.

const BOAT_COMES_AT = 480.0 # The boat sets off once the player is left of this.

var boat_sailing := false

@onready var boat: Node2D = $Boat
@onready var boat_stop: Marker2D = $BoatStop
@onready var guard: Node2D = $Enemies/Dunmore
@onready var tunnel_door: Node2D = $TunnelDoor

func _ready() -> void:
	super()
	guard.woken.connect(tunnel_door.queue_free)

func _process(_delta: float) -> void:
	if Progress.has_eaten(month) and not boat_sailing and player.position.x < BOAT_COMES_AT:
		boat_sailing = true
		create_tween().tween_property(boat, "position", boat_stop.position, 4.0) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
