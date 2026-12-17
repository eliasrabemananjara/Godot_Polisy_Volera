class_name Interactif
extends Area2D
## Objet avec lequel le joueur interagit en appuyant sur E.
## Le noeud « Invite » (touche E) apparaît quand le joueur est à portée.

signal active

## Vrai quand le joueur est à portée (mis à jour par le joueur).
var proche := false


func _ready() -> void:
	$Invite.visible = false


func interagir() -> void:
	active.emit()


func set_proche(valeur: bool) -> void:
	proche = valeur
	$Invite.visible = valeur
