extends Area2D

signal eaten

func _on_body_entered(_body: Node2D) -> void:
	set_deferred("monitoring", false)
	hide()
	eaten.emit()
