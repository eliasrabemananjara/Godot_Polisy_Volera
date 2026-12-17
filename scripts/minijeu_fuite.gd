extends Minijeu
## « La grande fuite » : Bob court tout seul, on saute les obstacles.

@export var obstacles: Array[PackedScene] = []
@export var duree := 45.0

const SOL := 576.0
const GRAVITE := 2600.0
const IMPULSION := -950.0

var _temps := 0.0
var _prochain := 1.2
var _vitesse_y := 0.0
var _chocs := 0
var _invincible := 0.0


func _ready() -> void:
	super()
	$Bob/Sprite.play("repos_droite")
	$Police/Sprite.play("repos_droite")
	_defiler(0.0)
	_maj()


func _commencer() -> void:
	super()
	$Bob/Sprite.play("marche_droite")
	$Police/Sprite.play("marche_droite")
	_defiler(1.0)


func _defiler(facteur: float) -> void:
	$Decor/Ciel.autoscroll.x = -20.0 * facteur
	$Decor/Facades.autoscroll.x = -160.0 * facteur
	$Decor/Sol.autoscroll.x = -440.0 * facteur


func _unhandled_input(event: InputEvent) -> void:
	var clic: bool = event is InputEventMouseButton and event.pressed
	if en_jeu and $Bob.position.y >= SOL and (clic or event.is_action_pressed("sauter")):
		_vitesse_y = IMPULSION
		Son.jouer("saut")


func _process(delta: float) -> void:
	if not en_jeu:
		return
	_temps += delta
	_invincible -= delta
	_vitesse_y += GRAVITE * delta
	$Bob.position.y = minf($Bob.position.y + _vitesse_y * delta, SOL)
	if $Bob.position.y >= SOL:
		_vitesse_y = 0.0
	$Bob.modulate.a = 0.4 if _invincible > 0.0 and int(_temps * 12) % 2 == 0 else 1.0

	_prochain -= delta
	if _prochain <= 0.0 and _temps < duree - 3.5:
		_prochain = randf_range(1.15, 2.0)
		var obstacle: Node2D = obstacles.pick_random().instantiate()
		obstacle.position = Vector2(1360, SOL)
		$Obstacles.add_child(obstacle)

	var vitesse := 440.0 + _temps * 2.0
	for obstacle in $Obstacles.get_children():
		obstacle.position.x -= vitesse * delta
		if obstacle.position.x < -80:
			obstacle.queue_free()
		elif _invincible <= 0.0 and absf(obstacle.position.x - $Bob.position.x) < 46 and $Bob.position.y > SOL - 52:
			_heurter()
	# La cachette arrive à la fin.
	$Cachette.position.x = maxf(470.0, 470.0 + (duree - _temps) * vitesse)
	$Police.position.x = move_toward($Police.position.x, 90.0 + _chocs * 50.0, 120.0 * delta)
	_maj()
	if _chocs >= 3:
		terminer(false, int(_temps))
	elif _temps >= duree:
		terminer(true, 3 - _chocs)


func _heurter() -> void:
	_chocs += 1
	_invincible = 1.2
	Son.jouer("choc")
	secouer()


func terminer(reussi: bool, score: int) -> void:
	_defiler(0.0)
	$Bob/Sprite.play("repos_droite")
	$Police/Sprite.play("repos_droite")
	super(reussi, score)


func _maj() -> void:
	$Infos/Texte.text = "Cachette dans %d s      Chocs : %d / 3" % [ceili(maxf(duree - _temps, 0.0)), _chocs]
