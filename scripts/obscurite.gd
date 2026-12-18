extends Node2D
## Assombrit le décor et suit le joueur avec une lumière douce.

@export var actif := true
@export var chemin_joueur: NodePath
@export var couleur_obscurite := Color(0.09, 0.11, 0.18, 1.0)
@export_range(32.0, 512.0, 8.0, "or_greater", "suffix:px") var rayon_lampe := 240.0
@export_range(0.0, 5.0, 0.1) var energie_lampe := 1.8
@export var couleur_lampe := Color(1.0, 0.8, 0.55, 1.0)

@onready var _modulation: CanvasModulate = $Modulation
@onready var _lampe: PointLight2D = $LampeJoueur

var _joueur: Node2D


func _ready() -> void:
	_modulation.color = couleur_obscurite if actif else Color.WHITE
	_lampe.color = couleur_lampe
	_lampe.energy = energie_lampe
	_lampe.texture_scale = rayon_lampe * 2.0 / _lampe.texture.get_width()
	_lampe.enabled = actif

	if not actif:
		_desactiver_lumieres()
		set_process(false)
		return

	var joueur := get_node_or_null(chemin_joueur)
	if not joueur is Node2D:
		push_error("Obscurite: le chemin du joueur doit pointer vers un Node2D.")
		set_process(false)
		return
	_joueur = joueur as Node2D
	_lampe.global_position = _joueur.global_position

	var minijeu := get_parent()
	if minijeu.has_signal("fini"):
		minijeu.connect("fini", _desactiver_lumieres)


func _process(_delta: float) -> void:
	if is_instance_valid(_joueur):
		_lampe.global_position = _joueur.global_position


func _desactiver_lumieres(_reussi: bool = false, _score: int = 0) -> void:
	for lumiere in get_tree().get_nodes_in_group("lumieres_minijeu"):
		if lumiere is PointLight2D:
			lumiere.enabled = false
