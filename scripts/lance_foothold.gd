extends StaticBody2D

const LIFETIME = 5.0

var facing := 1.0 # Which way the point goes. The shaft sticks out the other way.

func _ready() -> void:
	$Sprite2D.flip_h = facing < 0
	$Sprite2D.position.x = -facing * 8
	$CollisionShape2D.position.x = -facing * 9
	var tween := create_tween()
	tween.tween_interval(LIFETIME - 1.0)
	# Blink before it comes loose.
	for i in 5:
		tween.tween_property(self, "modulate:a", 0.3, 0.1)
		tween.tween_property(self, "modulate:a", 1.0, 0.1)
	tween.tween_callback(queue_free)
