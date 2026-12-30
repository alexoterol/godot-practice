extends Node
## Autoload. What Odd has gained so far. It survives deaths and level changes,
## but is not saved to disk yet.

var eaten: Array[String] = []

func eat(month: String) -> void:
	if not has_eaten(month):
		eaten.append(month)

func has_eaten(month: String) -> bool:
	return eaten.has(month)

# The green apple of Thaw teaches the second jump.
func can_double_jump() -> bool:
	return has_eaten("thaw")

# The green pear of Sprig wakes the Pintle as a lance.
func can_use_lance() -> bool:
	return has_eaten("sprig")
