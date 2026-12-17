extends CanvasLayer
## Panneau « une seule consigne » affiché avant chaque minijeu.

signal commencer

@export var titre := "Minijeu"
@export_multiline var texte := "Consigne"


func _ready() -> void:
	$Panneau/Titre.text = titre
	$Panneau/Texte.text = texte
	$Panneau/Jouer.pressed.connect(_on_jouer)
	$Panneau/Jouer.grab_focus()


func _on_jouer() -> void:
	Son.jouer("clic")
	visible = false
	commencer.emit()
