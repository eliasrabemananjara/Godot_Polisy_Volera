extends Node
## État global du jeu (autoload « GameState »).
## Il mémorise l'avancement : drapeaux, objets, résultats des minijeux.
## Il définit aussi les touches du jeu (voir _creer_actions).
## Il sauvegarde la partie automatiquement dans user:// (voir « Sauvegarde »).

signal drapeau_pose(nom: String)
signal objet_ajoute(nom: String)

## Fichier de sauvegarde, dans le dossier user:// (propre à chaque utilisateur).
const SAUVEGARDE := "user://sauvegarde.json"
const NOM_SAUVEGARDE := "sauvegarde.json"
const NOM_SAUVEGARDE_TMP := "sauvegarde.json.tmp"
## Numéro de format : à augmenter si la structure de la sauvegarde change.
const VERSION_SAUVEGARDE := 1
## Délai entre deux vérifications automatiques (secondes).
const INTERVALLE_SAUVEGARDE := 2.0

## Drapeaux : petites informations vrai/faux (ex. "parle_rado").
var drapeaux: Dictionary = {}
## Objets collectés, dans l'ordre d'obtention.
var inventaire: Array[String] = []
## Résultats des minijeux : nom -> { "reussi": bool, "score": int }
var minijeux: Dictionary = {}

## Repère (Marker2D) où le joueur apparaît dans la prochaine scène.
var point_arrivee := ""
## Scène à rejoindre à la fin d'un minijeu.
var lieu_retour := ""
## Nom du minijeu en cours (fixé par le lieu avant le lancement).
var minijeu_en_cours := ""

## Dernier lieu visité (chemin de scène) et position du joueur dedans.
var lieu_actuel := ""
var position_joueur := Vector2.ZERO
## Position à restaurer dans le lieu après « Continuer » (null = aucune).
var position_reprise: Variant = null

## Contenu écrit en dernier : sert à ne pas réécrire le fichier sans raison.
var _derniere_ecriture := ""
var _minuteur: Timer


func _ready() -> void:
	_creer_actions()
	_minuteur = Timer.new()
	_minuteur.wait_time = INTERVALLE_SAUVEGARDE
	_minuteur.timeout.connect(sauvegarder)
	add_child(_minuteur)
	_minuteur.start()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		sauvegarder()


# --- Drapeaux ---------------------------------------------------------------

func poser_drapeau(nom: String, valeur: bool = true) -> void:
	drapeaux[nom] = valeur
	drapeau_pose.emit(nom)


func a_drapeau(nom: String) -> bool:
	return drapeaux.get(nom, false)


# --- Objets -----------------------------------------------------------------

func ajouter_objet(nom: String) -> void:
	if nom in inventaire:
		return
	inventaire.append(nom)
	objet_ajoute.emit(nom)


func a_objet(nom: String) -> bool:
	return nom in inventaire


# --- Minijeux ---------------------------------------------------------------

## Appelée par un minijeu à sa fin. Pose aussi le drapeau
## "minijeu_<nom>_reussi" quand le défi est réussi.
func enregistrer_minijeu(nom: String, reussi: bool, score: int) -> void:
	var deja_reussi := minijeu_reussi(nom)
	minijeux[nom] = {"reussi": reussi or deja_reussi, "score": score}
	if reussi:
		poser_drapeau(drapeau_minijeu(nom))


func minijeu_tente(nom: String) -> bool:
	return minijeux.has(nom)


func minijeu_reussi(nom: String) -> bool:
	if not minijeux.has(nom):
		return false
	return minijeux[nom]["reussi"]


func drapeau_minijeu(nom: String) -> String:
	return "minijeu_" + nom + "_reussi"


# --- Sauvegarde -------------------------------------------------------------

## Vrai si une sauvegarde lisible et valide existe (sert à afficher « Continuer »).
func sauvegarde_valide() -> bool:
	return not _lire_sauvegarde().is_empty()


## Écrit la partie dans le fichier si elle a changé depuis la dernière écriture.
## Appelée toutes les deux secondes et à la fermeture de la fenêtre.
func sauvegarder() -> void:
	_memoriser_position()
	if lieu_actuel == "":
		return
	var texte := JSON.stringify(_construire_sauvegarde(), "\t", true)
	if texte == _derniere_ecriture:
		return
	if _ecrire(texte):
		_derniere_ecriture = texte


## Recharge la sauvegarde dans GameState. Renvoie false si elle est absente
## ou invalide (dans ce cas, rien n'est modifié).
func charger_sauvegarde() -> bool:
	var donnees := _lire_sauvegarde()
	if donnees.is_empty():
		return false
	lieu_actuel = donnees["lieu"]
	var pos: Array = donnees["position"]
	position_reprise = Vector2(pos[0], pos[1])
	drapeaux = donnees["drapeaux"]
	inventaire.clear()
	for objet in donnees["inventaire"]:
		inventaire.append(objet)
	minijeux.clear()
	for nom in donnees["minijeux"]:
		var resultat: Dictionary = donnees["minijeux"][nom]
		minijeux[nom] = {"reussi": resultat["reussi"], "score": int(resultat["score"])}
	_derniere_ecriture = ""
	return true


## Efface la sauvegarde du disque (utilisé par « Nouvelle partie »).
func supprimer_sauvegarde() -> void:
	var dossier := DirAccess.open("user://")
	if dossier != null and dossier.file_exists(NOM_SAUVEGARDE):
		dossier.remove(NOM_SAUVEGARDE)
	_derniere_ecriture = ""


## Met le jeu à zéro et supprime la sauvegarde.
func nouvelle_partie() -> void:
	reinitialiser()
	supprimer_sauvegarde()


## Retient le lieu et la position du joueur, seulement quand le joueur est
## réellement dans un lieu libre (pas de fondu, pas de dialogue en cours).
func _memoriser_position() -> void:
	var scene := get_tree().current_scene
	if not (scene is Lieu) or scene.scene_file_path == "":
		return
	if Transition.occupe or Dialogue.actif:
		return
	lieu_actuel = scene.scene_file_path
	var joueur := get_tree().get_first_node_in_group("joueur") as Node2D
	position_joueur = joueur.position if joueur != null else Vector2.ZERO


func _construire_sauvegarde() -> Dictionary:
	return {
		"version": VERSION_SAUVEGARDE,
		"lieu": lieu_actuel,
		"position": [position_joueur.x, position_joueur.y],
		"drapeaux": drapeaux,
		"inventaire": inventaire,
		"minijeux": minijeux,
	}


## Écrit d'abord dans un fichier temporaire, puis le remplace : une coupure
## pendant l'écriture ne détruit pas l'ancienne sauvegarde.
func _ecrire(texte: String) -> bool:
	var dossier := DirAccess.open("user://")
	if dossier == null:
		push_warning("Sauvegarde impossible : dossier user:// inaccessible.")
		return false
	var fichier := FileAccess.open(SAUVEGARDE + ".tmp", FileAccess.WRITE)
	if fichier == null:
		push_warning("Sauvegarde impossible : " + error_string(FileAccess.get_open_error()))
		return false
	fichier.store_string(texte)
	fichier.close()
	if dossier.file_exists(NOM_SAUVEGARDE):
		dossier.remove(NOM_SAUVEGARDE)
	return dossier.rename(NOM_SAUVEGARDE_TMP, NOM_SAUVEGARDE) == OK


## Lit et valide la sauvegarde. Renvoie un dictionnaire vide si le fichier
## est absent, illisible ou invalide.
func _lire_sauvegarde() -> Dictionary:
	if not FileAccess.file_exists(SAUVEGARDE):
		return {}
	var fichier := FileAccess.open(SAUVEGARDE, FileAccess.READ)
	if fichier == null:
		push_warning("Sauvegarde illisible : " + error_string(FileAccess.get_open_error()))
		return {}
	var lecteur := JSON.new()
	var donnees: Variant = null
	if lecteur.parse(fichier.get_as_text()) == OK:
		donnees = lecteur.data
	fichier.close()
	if not _est_valide(donnees):
		push_warning("Sauvegarde invalide ou corrompue : ignorée.")
		return {}
	return donnees


## Vérifie la forme complète de la sauvegarde avant de l'utiliser.
func _est_valide(d: Variant) -> bool:
	if not (d is Dictionary) or d.get("version") != VERSION_SAUVEGARDE:
		return false
	var lieu: Variant = d.get("lieu")
	if not (lieu is String) or lieu == "" or not ResourceLoader.exists(lieu):
		return false
	var pos: Variant = d.get("position")
	if not (pos is Array) or pos.size() != 2 or not _est_nombre(pos[0]) or not _est_nombre(pos[1]):
		return false
	var flags: Variant = d.get("drapeaux")
	if not (flags is Dictionary):
		return false
	for valeur in flags.values():
		if not (valeur is bool):
			return false
	var objets: Variant = d.get("inventaire")
	if not (objets is Array):
		return false
	for objet in objets:
		if not (objet is String):
			return false
	var resultats: Variant = d.get("minijeux")
	if not (resultats is Dictionary):
		return false
	for resultat in resultats.values():
		if not (resultat is Dictionary) or not (resultat.get("reussi") is bool) or not _est_nombre(resultat.get("score")):
			return false
	return true


func _est_nombre(valeur: Variant) -> bool:
	return valeur is float or valeur is int


# --- Divers -----------------------------------------------------------------

func reinitialiser() -> void:
	drapeaux.clear()
	inventaire.clear()
	minijeux.clear()
	point_arrivee = ""
	lieu_retour = ""
	minijeu_en_cours = ""
	lieu_actuel = ""
	position_joueur = Vector2.ZERO
	position_reprise = null


## Définit les touches par code : flèches, ZQSD/WASD (position physique des
## touches, donc valable en AZERTY et en QWERTY), E / Espace / Entrée.
func _creer_actions() -> void:
	var touches := {
		"haut": [KEY_UP, KEY_W],
		"bas": [KEY_DOWN, KEY_S],
		"gauche": [KEY_LEFT, KEY_A],
		"droite": [KEY_RIGHT, KEY_D],
		"interagir": [KEY_E, KEY_SPACE, KEY_ENTER],
		"sauter": [KEY_SPACE, KEY_UP, KEY_W],
	}
	for action in touches:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for code in touches[action]:
			var evenement := InputEventKey.new()
			evenement.physical_keycode = code as Key
			InputMap.action_add_event(action, evenement)
