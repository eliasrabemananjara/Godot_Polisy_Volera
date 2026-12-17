extends CanvasLayer
## Titre du lieu et inventaire.


func _ready() -> void:
	$Inventaire.visible = GameState.a_objet("pistolet_eau")
	GameState.objet_ajoute.connect(_on_objet_ajoute)


func definir_titre(titre: String) -> void:
	$Titre/Texte.text = titre


## L'objet brille au centre puis rejoint l'inventaire.
func _on_objet_ajoute(_nom: String) -> void:
	Son.jouer("ding")
	var objet: Node2D = $ObjetObtenu
	objet.visible = true
	objet.position = Vector2(640, 280)
	objet.scale = Vector2.ZERO
	var t := create_tween()
	t.tween_property(objet, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK)
	t.tween_property(objet, "modulate", Color(2, 2, 2), 0.25)
	t.tween_property(objet, "modulate", Color.WHITE, 0.25)
	t.tween_property(objet, "position", Vector2(1210, 64), 0.5).set_trans(Tween.TRANS_CUBIC)
	t.parallel().tween_property(objet, "scale", Vector2(0.45, 0.45), 0.5)
	t.tween_callback(func():
		objet.visible = false
		$Inventaire.visible = true)
