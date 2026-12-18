extends CanvasLayer
## Changement de scène avec fondu (autoload « Transition »).
## Usage : Transition.aller_vers("res://scenes/lieu_1_marche.tscn")

## Vrai pendant le fondu : le joueur ne peut pas bouger.
var occupe := false

const SON_PORTE_OUVERTE := preload("res://son/porte-ouverte.mp3")
const SON_PORTE_FERMEE := preload("res://son/porte-ferme.mp3")

var _rideau: ColorRect
var _lecteur_porte: AudioStreamPlayer


func _ready() -> void:
	layer = 100
	_rideau = ColorRect.new()
	_rideau.color = Color("222E76")
	_rideau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rideau)
	_rideau.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rideau.modulate.a = 0.0
	_lecteur_porte = AudioStreamPlayer.new()
	add_child(_lecteur_porte)


func aller_vers(chemin: String, duree: float = 0.35, son_porte: String = "") -> void:
	if occupe:
		return
	occupe = true
	if son_porte == "fermer":
		_jouer_son_porte(SON_PORTE_FERMEE)
	var fermeture := create_tween()
	fermeture.tween_property(_rideau, "modulate:a", 1.0, duree)
	await fermeture.finished

	var erreur := get_tree().change_scene_to_file(chemin)
	if erreur != OK:
		push_error("Scène introuvable : " + chemin)
	await get_tree().process_frame
	await get_tree().process_frame
	if son_porte == "ouvrir":
		_jouer_son_porte(SON_PORTE_OUVERTE)

	var ouverture := create_tween()
	ouverture.tween_property(_rideau, "modulate:a", 0.0, duree)
	await ouverture.finished
	occupe = false


func _jouer_son_porte(son: AudioStreamMP3) -> void:
	_lecteur_porte.stop()
	_lecteur_porte.stream = son
	_lecteur_porte.volume_db = -4.0
	_lecteur_porte.play()
