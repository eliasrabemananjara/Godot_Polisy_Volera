extends CanvasLayer
## Écran « Bravo ! » ou « Raté ! ».

signal continuer


func afficher(reussi: bool, score: int) -> void:
	$Titre.text = "Bravo !" if reussi else "Raté !"
	$Titre.modulate = Color("FFC93C") if reussi else Color("E63946")
	$Score.text = "Score : %d" % score
	$Confettis.emitting = reussi
	$Billets.emitting = reussi
	$Grimace.visible = not reussi
	$Continuer.visible = false
	$Rejouer.visible = false
	$Menu.visible = false
	$Continuer.pressed.connect(func():
		$Continuer.disabled = true
		continuer.emit())
	$Rejouer.pressed.connect(func(): get_tree().reload_current_scene())
	$Menu.pressed.connect(func(): Transition.aller_vers("res://scenes/titre.tscn"))
	$Titre.scale = Vector2.ZERO
	create_tween().tween_property($Titre, "scale", Vector2.ONE, 0.5) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if reussi:
		Son.jouer("reussite")
		await get_tree().create_timer(1.0).timeout
		$Continuer.visible = true
		$Continuer.grab_focus()
	else:
		Son.jouer("alarme")
		await get_tree().create_timer(1.2).timeout
		await Dialogue.jouer("echec_minijeu")
		$Rejouer.visible = true
		$Menu.visible = true
		$Rejouer.grab_focus()
