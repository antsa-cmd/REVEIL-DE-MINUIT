extends Node
## État global du jeu (autoload « GameState »).
## Il mémorise l'avancement : drapeaux, objets, résultats des minijeux.
## Il définit aussi les touches du jeu (voir _creer_actions).

signal drapeau_pose(nom: String)
signal objet_ajoute(nom: String)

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
## Relique choisie dans le hall avant de commencer l'exploration.
var relique_equipee := ""
var sablier_recupere := false

const FICHIER_SAUVEGARDE := "user://minuit.save"

func _ready() -> void:
	_creer_actions()
	_charger()


# --- Drapeaux ---------------------------------------------------------------

func poser_drapeau(nom: String, valeur: bool = true) -> void:
	drapeaux[nom] = valeur
	drapeau_pose.emit(nom)
	sauvegarder()


func a_drapeau(nom: String) -> bool:
	return drapeaux.get(nom, false)


# --- Objets -----------------------------------------------------------------

func ajouter_objet(nom: String) -> void:
	if nom in inventaire:
		return
	inventaire.append(nom)
	objet_ajoute.emit(nom)
	sauvegarder()


func a_objet(nom: String) -> bool:
	return nom in inventaire


func choisir_relique(nom: String) -> void:
	relique_equipee = nom
	if nom == "Sablier de Mara":
		sablier_recupere = true
	sauvegarder()


# --- Minijeux ---------------------------------------------------------------

## Appelée par un minijeu à sa fin. Pose aussi le drapeau
## "minijeu_<nom>_reussi" quand le défi est réussi.
func enregistrer_minijeu(nom: String, reussi: bool, score: int) -> void:
	var deja_reussi := minijeu_reussi(nom)
	minijeux[nom] = {"reussi": reussi or deja_reussi, "score": score}
	if reussi:
		poser_drapeau(drapeau_minijeu(nom))
	sauvegarder()


func minijeu_tente(nom: String) -> bool:
	return minijeux.has(nom)


func minijeu_reussi(nom: String) -> bool:
	if not minijeux.has(nom):
		return false
	return minijeux[nom]["reussi"]


func drapeau_minijeu(nom: String) -> String:
	return "minijeu_" + nom + "_reussi"


# --- Divers -----------------------------------------------------------------

func reinitialiser() -> void:
	drapeaux.clear()
	inventaire.clear()
	minijeux.clear()
	point_arrivee = ""
	lieu_retour = ""
	minijeu_en_cours = ""
	relique_equipee = ""
	sablier_recupere = false
	_effacer_sauvegarde()


func sauvegarder() -> void:
	var sauvegarde := ConfigFile.new()
	sauvegarde.set_value("partie", "drapeaux", drapeaux)
	sauvegarde.set_value("partie", "inventaire", inventaire)
	sauvegarde.set_value("partie", "minijeux", minijeux)
	sauvegarde.set_value("partie", "relique_equipee", relique_equipee)
	sauvegarde.set_value("partie", "sablier_recupere", sablier_recupere)
	var erreur := sauvegarde.save(FICHIER_SAUVEGARDE)
	if erreur != OK:
		push_error("Impossible de sauvegarder la partie.")


func _charger() -> void:
	var sauvegarde := ConfigFile.new()
	if sauvegarde.load(FICHIER_SAUVEGARDE) != OK:
		return
	var valeurs = sauvegarde.get_value("partie", "drapeaux", {})
	if valeurs is Dictionary:
		drapeaux = valeurs
	valeurs = sauvegarde.get_value("partie", "inventaire", [])
	if valeurs is Array:
		inventaire.assign(valeurs)
	valeurs = sauvegarde.get_value("partie", "minijeux", {})
	if valeurs is Dictionary:
		minijeux = valeurs
	relique_equipee = str(sauvegarde.get_value("partie", "relique_equipee", ""))
	sablier_recupere = bool(sauvegarde.get_value("partie", "sablier_recupere", false))
	# Les anciennes sauvegardes avaient un bouton d'équipement dans le HUD :
	# on les fait migrer vers le vrai ramassage dans le hall.
	if not sauvegarde.has_section_key("partie", "sablier_recupere") and relique_equipee == "Sablier de Mara":
		relique_equipee = ""


func _effacer_sauvegarde() -> void:
	if FileAccess.file_exists(FICHIER_SAUVEGARDE):
		DirAccess.remove_absolute(FICHIER_SAUVEGARDE)


## Définit les touches par code : flèches, ZQSD/WASD (position physique des
## touches, donc valable en AZERTY et en QWERTY), E / Espace / Entrée.
func _creer_actions() -> void:
	var touches := {
		"haut": [KEY_UP, KEY_W],
		"bas": [KEY_DOWN, KEY_S],
		"gauche": [KEY_LEFT, KEY_A],
		"droite": [KEY_RIGHT, KEY_D],
		"interagir": [KEY_E, KEY_SPACE, KEY_ENTER],
	}
	for action in touches:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for code in touches[action]:
			var evenement := InputEventKey.new()
			evenement.physical_keycode = code as Key
			InputMap.action_add_event(action, evenement)
