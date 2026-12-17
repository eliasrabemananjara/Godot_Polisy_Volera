extends Minijeu
## « Remplis le sac » : glisser les billets dans le sac, les faux papiers à la poubelle.
## Les objets sont des noeuds (dossier Objets) : ajoutez-en ou déplacez-les à la souris.

const OBJECTIF := 10
const ERREURS_MAX := 3

var _billets := 0
var _erreurs := 0
var _porte: Node2D = null


func _ready() -> void:
	super()
	_melanger()
	_maj()


## Échange au hasard les places des objets posés sur la table.
func _melanger() -> void:
	var places: Array = $Objets.get_children().map(func(o): return o.position)
	places.shuffle()
	for i in places.size():
		var objet := $Objets.get_child(i)
		objet.position = places[i]
		objet.origine = places[i]


func _unhandled_input(event: InputEvent) -> void:
	if not en_jeu:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_prendre(event.position)
		elif _porte:
			_deposer(event.position)
	elif event is InputEventMouseMotion and _porte:
		_porte.position = event.position


func _prendre(point: Vector2) -> void:
	var objets := $Objets.get_children()
	objets.reverse()  # celui du dessus d'abord
	for objet in objets:
		if objet.actif and objet.position.distance_to(point) < 52.0:
			_porte = objet
			$Objets.move_child(objet, -1)
			objet.scale = Vector2(1.2, 1.2)
			Son.jouer("clic")
			return


func _deposer(point: Vector2) -> void:
	var objet := _porte
	_porte = null
	objet.scale = Vector2.ONE
	if point.distance_to($Sac.position) < 110.0:
		if objet.est_billet:
			_billets += 1
			Son.jouer("argent")
			objet.ranger($Sac.position)
			_rebondir($Sac)
		else:
			_erreurs += 1
			Son.jouer("echec")
			objet.ranger($Sac.position + Vector2(0, -200))
			secouer()
	elif point.distance_to($Poubelle.position) < 100.0 and not objet.est_billet:
		Son.jouer("poubelle")
		objet.ranger($Poubelle.position)
		_rebondir($Poubelle)
	else:
		objet.revenir()
	_maj()
	if _billets >= OBJECTIF:
		terminer(true, _billets)
	elif _erreurs >= ERREURS_MAX:
		terminer(false, _billets)


func _rebondir(noeud: Node2D) -> void:
	var t := create_tween()
	t.tween_property(noeud, "scale", Vector2(1.15, 0.85), 0.08)
	t.tween_property(noeud, "scale", Vector2.ONE, 0.12)


func _maj() -> void:
	$Infos/Texte.text = "Billets : %d / %d      Erreurs : %d / %d" % [_billets, OBJECTIF, _erreurs, ERREURS_MAX]
