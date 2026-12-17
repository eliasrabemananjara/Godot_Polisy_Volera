class_name Sortie
extends Area2D
## Passage vers une autre scène, déclenché quand le joueur entre dans la zone.

@export_file("*.tscn") var destination := ""
@export var libelle := "Sortie"
@export var drapeau_requis := ""
@export var message_bloque := "Pas tout de suite !"


func _ready() -> void:
	$Libelle.text = libelle
	body_entered.connect(_on_body_entered)
	GameState.drapeau_pose.connect(func(_nom): _maj())
	_maj()
	var rebond := create_tween().set_loops()
	rebond.tween_property($Fleche, "position:y", -14.0, 0.4).as_relative()
	rebond.tween_property($Fleche, "position:y", 14.0, 0.4).as_relative()


func ouverte() -> bool:
	return drapeau_requis == "" or GameState.a_drapeau(drapeau_requis)


func _maj() -> void:
	$Fleche.visible = ouverte()
	$Libelle.visible = ouverte()


func _on_body_entered(corps: Node2D) -> void:
	if not corps.is_in_group("joueur"):
		return
	if not ouverte():
		Dialogue.dire("Bob", message_bloque)
		return
	Transition.aller_vers(destination)
