extends Node2D
## Fait clignoter un gyrophare.


func _ready() -> void:
	var t := create_tween().set_loops()
	t.tween_property(self, "modulate", Color(1.8, 0.7, 0.7), 0.25)
	t.tween_property(self, "modulate", Color(0.7, 0.9, 1.8), 0.25)
