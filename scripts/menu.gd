extends Node2D
## Écran titre et écran de fin.

@export var musique := "Ville"
@export var son := ""


func _ready() -> void:
	Son.musique(musique)
	if son != "":
		Son.jouer(son)
	$Interface/Jouer.pressed.connect(_jouer)
	$Interface/Jouer.grab_focus()
	var quitter := get_node_or_null("Interface/Quitter")
	if quitter:
		quitter.visible = not OS.has_feature("web")
		quitter.pressed.connect(get_tree().quit)


func _jouer() -> void:
	Son.jouer("clic")
	GameState.reinitialiser()
	Transition.aller_vers("res://scenes/lieux/banque.tscn")
