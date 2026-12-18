extends Node2D
## Alterne les lumières rouge et bleue de la voiture de police.

@onready var _rouge: PointLight2D = $Rouge
@onready var _bleu: PointLight2D = $Bleu

var _clignotement: Tween


func _ready() -> void:
	var minijeu := get_parent()
	if minijeu.has_signal("fini"):
		minijeu.connect("fini", _arreter)
	_clignoter()


func _clignoter() -> void:
	_clignotement = create_tween().set_loops()
	_clignotement.tween_property(_rouge, "energy", 0.08, 0.24)
	_clignotement.parallel().tween_property(_bleu, "energy", 2.2, 0.24)
	_clignotement.tween_property(_rouge, "energy", 2.2, 0.24)
	_clignotement.parallel().tween_property(_bleu, "energy", 0.08, 0.24)


func _arreter(_reussi: bool, _score: int) -> void:
	if _clignotement and _clignotement.is_running():
		_clignotement.kill()
	_rouge.enabled = false
	_bleu.enabled = false
	$Sprite.visible = false
