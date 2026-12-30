extends "res://scripts/island.gd"
## Sprig. A wedding that never gets as far as the vows.

@onready var guard: Node2D = $Enemies/Wren
@onready var yard_gate: Node2D = $YardGate
@onready var rubble: Node2D = $Rubble
@onready var bride_digging: Node2D = $Villagers/BrideDigging
@onready var bride_at_altar: Node2D = $Villagers/BrideAtAltar

func _ready() -> void:
	set_rubble(false)
	bride_at_altar.hide()
	$ChalkLance.hide()
	bride_at_altar.process_mode = Node.PROCESS_MODE_DISABLED
	super()
	guard.woken.connect(yard_gate.queue_free)

# The bell brings the tunnel down behind the bride. The way out is up.
func turn_the_day() -> void:
	super()
	set_rubble(true)
	bride_digging.queue_free()
	bride_at_altar.show()
	$ChalkLance.show()
	bride_at_altar.process_mode = Node.PROCESS_MODE_INHERIT

func _on_fruit_eaten() -> void:
	await super()
	$Collapse.play()

func set_rubble(fallen: bool) -> void:
	rubble.visible = fallen
	for shape in rubble.find_children("*", "CollisionShape2D"):
		shape.set_deferred("disabled", not fallen)
