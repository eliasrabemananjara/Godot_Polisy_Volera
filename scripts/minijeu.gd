class_name Minijeu
extends Node2D
## Base de tous les minijeux : consigne, puis partie, puis terminer(reussi, score).
## Pour tester un minijeu seul : ouvrez sa scène et appuyez sur F6.

signal fini(reussi: bool, score: int)

const RESULTAT := preload("res://scenes/ui/resultat.tscn")

@export var nom_minijeu := "minijeu"
@export var musique := "Ville"

## Vrai entre le bouton « Jouer » et la fin de la partie.
var en_jeu := false
var _termine := false


func _ready() -> void:
	Son.musique(musique)
	$Consigne.commencer.connect(_commencer)


func _commencer() -> void:
	en_jeu = true


func terminer(reussi: bool, score: int) -> void:
	if _termine:
		return
	_termine = true
	en_jeu = false
	var nom := GameState.minijeu_en_cours if GameState.minijeu_en_cours != "" else nom_minijeu
	GameState.enregistrer_minijeu(nom, reussi, score)
	fini.emit(reussi, score)
	if not reussi:
		secouer(18.0, 12)
	var ecran := RESULTAT.instantiate()
	add_child(ecran)
	ecran.continuer.connect(retour)
	ecran.afficher(reussi, score)


## Fait trembler tout l'écran.
func secouer(force: float = 10.0, coups: int = 6) -> void:
	var t := create_tween()
	for i in coups:
		t.tween_property(self, "position", Vector2(randf_range(-force, force), randf_range(-force, force)), 0.04)
	t.tween_property(self, "position", Vector2.ZERO, 0.04)


func retour() -> void:
	GameState.minijeu_en_cours = ""
	if GameState.lieu_retour != "":
		Transition.aller_vers(GameState.lieu_retour)
	else:
		get_tree().reload_current_scene()
