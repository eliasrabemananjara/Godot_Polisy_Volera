extends CanvasLayer
## Changement de scène avec fondu au noir (autoload « Transition »).

## Vrai pendant le fondu : le joueur ne peut pas bouger.
var occupe := false


func aller_vers(chemin: String, duree: float = 0.5, son: String = "porte") -> void:
	if occupe:
		return
	occupe = true
	Son.jouer(son)
	var fermeture := create_tween()
	fermeture.tween_property($Rideau, "modulate:a", 1.0, duree)
	await fermeture.finished

	if get_tree().change_scene_to_file(chemin) != OK:
		push_error("Scène introuvable : " + chemin)
	await get_tree().process_frame
	await get_tree().process_frame

	var ouverture := create_tween()
	ouverture.tween_property($Rideau, "modulate:a", 0.0, duree)
	await ouverture.finished
	occupe = false
