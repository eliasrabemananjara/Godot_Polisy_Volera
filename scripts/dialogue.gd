extends CanvasLayer
## Boîte de dialogue (autoload « Dialogue », scène boite_dialogue.tscn).
## Les textes se modifient dans dialogues/dialogues.json.

signal dialogue_fini

const FICHIER := "res://dialogues/dialogues.json"

## Un portrait par personnage (réglable dans l'Inspecteur).
@export var portraits: Dictionary[String, Texture2D] = {}
@export var lettres_par_seconde := 45.0

var actif := false

var _donnees: Dictionary = {}
var _lignes: Array = []
var _effets: Dictionary = {}
var _index := 0
var _avance := 0.0

@onready var _racine: Control = $Racine
@onready var _texte: Label = $Racine/Texte


func _ready() -> void:
	_racine.visible = false
	var donnees = JSON.parse_string(FileAccess.get_file_as_string(FICHIER))
	if donnees is Dictionary:
		_donnees = donnees
	else:
		push_error("dialogues.json est introuvable ou invalide.")


func jouer(id: String) -> void:
	if not _donnees.has(id):
		push_warning("Dialogue introuvable : " + id)
		return
	var d: Dictionary = _donnees[id]
	await _demarrer(d.get("nom", ""), d.get("lignes", []), d)


func dire(nom: String, texte: String) -> void:
	await _demarrer(nom, [texte], {})


func _demarrer(nom: String, lignes: Array, effets: Dictionary) -> void:
	if actif or lignes.is_empty():
		return
	actif = true
	_lignes = lignes
	_effets = effets
	_index = 0
	$Racine/Nom.text = nom
	$Racine/Portrait.texture = portraits.get(nom)
	_racine.visible = true
	# Petit rebond à l'ouverture.
	_racine.position.y = 60
	create_tween().tween_property(_racine, "position:y", 0.0, 0.35) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_afficher_ligne()
	await dialogue_fini


func _afficher_ligne() -> void:
	_texte.text = str(_lignes[_index])
	_texte.visible_characters = 0
	_avance = 0.0
	$Racine/Suite.visible = false


func _process(delta: float) -> void:
	if not actif or $Racine/Suite.visible:
		return
	_avance += delta * lettres_par_seconde
	var nombre := mini(int(_avance), _texte.text.length())
	if nombre > _texte.visible_characters:
		_texte.visible_characters = nombre
		if _texte.text[nombre - 1] != " ":
			Son.jouer("bip", randf_range(0.9, 1.15))
	if nombre >= _texte.text.length():
		_fin_de_ligne()


func _fin_de_ligne() -> void:
	_texte.visible_characters = -1
	$Racine/Suite.visible = true


func _input(event: InputEvent) -> void:
	if not actif:
		return
	var clic: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if not clic and not event.is_action_pressed("interagir"):
		return
	get_viewport().set_input_as_handled()
	if not $Racine/Suite.visible:
		_fin_de_ligne()
		return
	Son.jouer("clic")
	_index += 1
	if _index < _lignes.size():
		_afficher_ligne()
		return
	_racine.visible = false
	actif = false
	if _effets.has("pose_drapeau"):
		GameState.poser_drapeau(str(_effets["pose_drapeau"]))
	if _effets.has("donne_objet"):
		GameState.ajouter_objet(str(_effets["donne_objet"]))
	dialogue_fini.emit()
