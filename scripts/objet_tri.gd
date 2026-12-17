extends Node2D
## Objet à trier (billet ou faux papier).

@export var est_billet := true

var actif := true
var origine := Vector2.ZERO


func revenir() -> void:
	create_tween().tween_property(self, "position", origine, 0.25).set_trans(Tween.TRANS_BACK)


func ranger(cible: Vector2) -> void:
	actif = false
	var t := create_tween()
	t.tween_property(self, "position", cible, 0.2)
	t.parallel().tween_property(self, "scale", Vector2(0.2, 0.2), 0.25)
	t.tween_callback(hide)
