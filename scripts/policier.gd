extends Node2D
## Policier : avance vers une cible, puis finit trempé.

var touche := false


func avancer(cible: Vector2, pas: float) -> void:
	position = position.move_toward(cible, pas)
	$Sprite.play("marche_gauche" if cible.x < position.x else "marche_droite")


func mouiller() -> void:
	touche = true
	$Sprite.stop()
	$Eclaboussures.emitting = true
	var t := create_tween()
	t.tween_property($Sprite, "modulate", Color(0.45, 0.7, 1.0), 0.1)
	t.tween_property(self, "scale", Vector2(0.45, 0.45), 0.5)
	t.tween_property(self, "modulate:a", 0.0, 0.25)
	t.tween_callback(queue_free)
