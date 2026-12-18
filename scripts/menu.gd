extends Node2D
## Écran titre et écran de fin.

const PREMIER_LIEU := "res://scenes/lieux/banque.tscn"
## Position verticale du premier bouton et écart entre deux boutons.
const Y_PREMIER_BOUTON := 360.0
const ECART_BOUTONS := 90.0

@export var musique := "Ville"
@export var son := ""

var _continuer: Button
var _nouvelle_partie: Button
var _quitter: Button
var _confirmation: ConfirmationDialog


func _ready() -> void:
	Son.musique(musique)
	if son != "":
		Son.jouer(son)
	# L'écran de fin (fin.tscn) réutilise ce script sans bouton « Continuer ».
	_continuer = get_node_or_null("Interface/Continuer")
	_nouvelle_partie = $Interface/Jouer
	_quitter = get_node_or_null("Interface/Quitter")

	_nouvelle_partie.pressed.connect(_demander_nouvelle_partie)
	if _continuer:
		_continuer.pressed.connect(_reprendre)
	if _quitter:
		_quitter.visible = not OS.has_feature("web")
		_quitter.pressed.connect(get_tree().quit)

	_confirmation = ConfirmationDialog.new()
	_confirmation.title = "Nouvelle partie"
	_confirmation.dialog_text = "Une sauvegarde existe déjà. La remplacer par une nouvelle partie ?"
	_confirmation.ok_button_text = "Oui, recommencer"
	_confirmation.cancel_button_text = "Non"
	_confirmation.confirmed.connect(_commencer_nouvelle_partie)
	add_child(_confirmation)

	_actualiser_boutons()


## Affiche « Continuer » seulement si une sauvegarde valide existe, puis
## range les boutons visibles les uns sous les autres (menu titre seulement).
func _actualiser_boutons() -> void:
	if _continuer == null:
		_nouvelle_partie.grab_focus()
		return
	_continuer.visible = GameState.sauvegarde_valide()
	var visibles: Array[Button] = []
	if _continuer.visible:
		visibles.append(_continuer)
	visibles.append(_nouvelle_partie)
	if _quitter and _quitter.visible:
		visibles.append(_quitter)
	for i in visibles.size():
		var bouton := visibles[i]
		bouton.offset_top = Y_PREMIER_BOUTON + i * ECART_BOUTONS
		bouton.offset_bottom = bouton.offset_top + 80.0
	visibles[0].grab_focus()


func _reprendre() -> void:
	Son.jouer("clic")
	if GameState.charger_sauvegarde():
		Transition.aller_vers(GameState.lieu_actuel)
	else:
		# La sauvegarde a disparu ou est devenue invalide entre-temps.
		_actualiser_boutons()


func _demander_nouvelle_partie() -> void:
	Son.jouer("clic")
	if GameState.sauvegarde_valide():
		_confirmation.popup_centered()
	else:
		_commencer_nouvelle_partie()


func _commencer_nouvelle_partie() -> void:
	GameState.nouvelle_partie()
	Transition.aller_vers(PREMIER_LIEU)
