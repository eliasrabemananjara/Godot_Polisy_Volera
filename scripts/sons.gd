extends Node
## Sons et musique (autoload « Son »). Chaque son est un noeud de sons.tscn :
## pour le changer, glissez un autre fichier dans son « Stream ».

func jouer(nom: String, hauteur: float = 1.0) -> void:
	var lecteur: AudioStreamPlayer = get_node("Effets/" + nom)
	lecteur.pitch_scale = hauteur
	lecteur.play()


func musique(nom: String) -> void:
	for lecteur in $Musiques.get_children():
		if lecteur.name != nom:
			lecteur.stop()
		elif not lecteur.playing:
			lecteur.play()
