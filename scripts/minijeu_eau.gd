extends Minijeu
## « Bataille d'eau » : cliquer sur les policiers avant qu'ils n'atteignent Bob.

const POLICIER := preload("res://scenes/personnages/policier.tscn")
const GOUTTE := preload("res://scenes/objets/goutte.tscn")
const LUMIERE_PERSONNAGE := preload("res://scenes/objets/lumiere_personnage.tscn")

@export var objectif := 15
@export var duree := 60.0
@export var vitesse := 115.0

var _touches := 0
var _passes := 0
var _temps := 0.0
var _prochain := 0.5
var _recharge := 0.0


func _ready() -> void:
	super()
	_temps = duree
	_maj()


func _process(delta: float) -> void:
	$Pistolet.look_at(get_global_mouse_position())
	if not en_jeu:
		return
	_temps -= delta
	_recharge -= delta
	_prochain -= delta
	if _prochain <= 0.0:
		_prochain = randf_range(1.3, 2.1)
		_apparaitre()
	for policier in $Policiers.get_children():
		if policier.touche:
			continue
		policier.avancer($Bob.position, vitesse * delta)
		if policier.position.distance_to($Bob.position) < 60.0:
			_passes += 1
			Son.jouer("choc")
			secouer()
			policier.queue_free()
			policier.touche = true
	_maj()
	if _passes >= 3 or _temps <= 0.0:
		terminer(false, _touches)


func _apparaitre() -> void:
	var policier := POLICIER.instantiate()
	policier.position = Vector2(1340, randf_range(230, 650))
	if $Obscurite.actif:
		var lumiere := LUMIERE_PERSONNAGE.instantiate() as PointLight2D
		lumiere.color = Color(0.5, 0.7, 1.0, 1.0)
		lumiere.energy = 1.8
		lumiere.texture_scale = 6.0
		policier.add_child(lumiere)
	$Policiers.add_child(policier)


func _unhandled_input(event: InputEvent) -> void:
	if not en_jeu or _recharge > 0.0:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_tirer(event.position)


func _tirer(cible: Vector2) -> void:
	_recharge = 0.25
	Son.jouer("tir")
	var goutte := GOUTTE.instantiate()
	var depart: Vector2 = get_viewport().get_canvas_transform() * $Pistolet.global_position
	goutte.position = depart
	goutte.rotation = depart.angle_to_point(cible) + PI / 2
	$Projectiles.add_child(goutte)
	var vol := create_tween()
	vol.tween_property(goutte, "position", cible, 0.12)
	vol.tween_callback(goutte.queue_free)
	# Le policier le plus proche du clic est touché.
	var choisi: Node2D = null
	for policier in $Policiers.get_children():
		var ecart: float = policier.position.distance_to(cible)
		if not policier.touche and ecart < 55.0:
			if choisi == null or ecart < choisi.position.distance_to(cible):
				choisi = policier
	if choisi:
		_touches += 1
		Son.jouer("splash")
		choisi.mouiller()
		_maj()
		if _touches >= objectif:
			terminer(true, _touches)


func _maj() -> void:
	$Infos/Texte.text = "Trempés : %d / %d     Temps : %d     Passés : %d / 3" % [_touches, objectif, ceili(maxf(_temps, 0.0)), _passes]
