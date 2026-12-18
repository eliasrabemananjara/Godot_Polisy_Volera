class_name Lieu
extends Node2D
## Script commun à tous les lieux. Le décor, les murs et les personnages sont des
## noeuds de la scène : on les déplace directement dans l'éditeur.

@export var titre := "Lieu"
@export var musique := "Ville"
@export var son_arrivee := ""
## Dialogue joué à la première arrivée.
@export var dialogue_arrivee := ""
@export var minijeu_nom := ""
@export_file("*.tscn") var minijeu_scene := ""
## Lance le minijeu juste après le dialogue d'arrivée (sinon : parler au PNJ).
@export var minijeu_auto := false
## Dialogue joué avant le minijeu quand on parle au PNJ.
@export var dialogue_pnj := ""
## Dialogue joué au retour, une fois le minijeu réussi.
@export var dialogue_victoire := ""
## Scène rejointe après la victoire (vide : on revient dans ce lieu).
@export_file("*.tscn") var scene_apres_victoire := ""
## Scène rejointe après le dialogue d'arrivée (utilisé par la cachette).
@export_file("*.tscn") var scene_apres_arrivee := ""


func _ready() -> void:
	Son.musique(musique)
	$Hud.definir_titre(titre)
	_placer_joueur_reprise()
	var pnj := get_node_or_null("Pnj")
	if pnj:
		pnj.active.connect(_parler)
		# Booby s'est déjà échappé.
		if GameState.a_drapeau("vu_" + dialogue_victoire):
			pnj.queue_free()
	_sequence_arrivee()


## Après « Continuer », le joueur reprend à la position sauvegardée.
func _placer_joueur_reprise() -> void:
	if GameState.position_reprise == null:
		return
	var joueur := get_node_or_null("Joueur") as Node2D
	if joueur:
		joueur.position = GameState.position_reprise
	GameState.position_reprise = null


func _sequence_arrivee() -> void:
	await get_tree().process_frame
	while Transition.occupe:
		await get_tree().process_frame
	if son_arrivee != "":
		Son.jouer(son_arrivee)
	if GameState.minijeu_reussi(minijeu_nom):
		var polices := get_node_or_null("Polices")
		if polices:
			polices.queue_free()
		await _jouer_une_fois(dialogue_victoire)
		var pnj := get_node_or_null("Pnj")
		if pnj:
			_faire_partir(pnj)
		return
	await _jouer_une_fois(dialogue_arrivee)
	if scene_apres_arrivee != "":
		Transition.aller_vers(scene_apres_arrivee)
	elif minijeu_auto:
		lancer_minijeu()


func _jouer_une_fois(id: String) -> void:
	if id == "" or GameState.a_drapeau("vu_" + id):
		return
	GameState.poser_drapeau("vu_" + id)
	await Dialogue.jouer(id)


func _parler() -> void:
	if GameState.minijeu_reussi(minijeu_nom) or Dialogue.actif:
		return
	await _jouer_une_fois(dialogue_pnj)
	lancer_minijeu()


func lancer_minijeu() -> void:
	GameState.minijeu_en_cours = minijeu_nom
	GameState.lieu_retour = scene_apres_victoire if scene_apres_victoire != "" else scene_file_path
	Transition.aller_vers(minijeu_scene)


## Le PNJ s'échappe en courant.
func _faire_partir(pnj: Node2D) -> void:
	pnj.set_deferred("monitorable", false)
	pnj.get_node("Sprite").play("marche_droite")
	var fuite := create_tween()
	fuite.tween_property(pnj, "position:x", 1400.0, 1.4)
	fuite.tween_callback(pnj.queue_free)
