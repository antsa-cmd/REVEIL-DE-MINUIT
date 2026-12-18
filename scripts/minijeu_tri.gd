extends Minijeu
## Minijeu modèle : le Tri.
## Dix objets arrivent un par un au centre. Flèche gauche (ou Q) : bac de gauche.
## Flèche droite (ou D) : bac de droite. Il faut au moins SEUIL bons tris.
##
## À adapter : libellés et couleurs (panneau Inspecteur), images des objets,
## nombre d'objets, seuil de réussite, retours visuels et sonores.

const TOTAL := 10
const SEUIL := 7
const CENTRE := Vector2(640, 250)

@export var libelle_gauche := "Mûrs"
@export var libelle_droite := "Abîmés"
@export var couleur_gauche := Color("76B729")
@export var couleur_droite := Color("C0392B")

var _numero := 0
var _score := 0
var _categorie := 0
var _actif := false
var _label_info: Label
var _retour_couleur := Color.TRANSPARENT
var _retour_temps := 0.0
var _objet_echelle := 1.0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("F3EFE6"))
	_label_info = Label.new()
	_label_info.position = Vector2(24, 16)
	_label_info.add_theme_font_size_override("font_size", 26)
	_label_info.add_theme_color_override("font_color", Color("222E76"))
	add_child(_label_info)
	_nouvel_objet()
	_actif = true


func _unhandled_input(event: InputEvent) -> void:
	if not _actif:
		return
	if event.is_action_pressed("gauche"):
		_trier(0)
	elif event.is_action_pressed("droite"):
		_trier(1)


func _trier(cote: int) -> void:
	if cote == _categorie:
		_score += 1
		retour_succes()
	else:
		retour_echec()
	_numero += 1
	if _numero >= TOTAL:
		_actif = false
		_label_info.text = "Terminé"
		terminer(_score >= SEUIL, _score)
	else:
		_nouvel_objet()


func _nouvel_objet() -> void:
	_categorie = randi() % 2
	_label_info.text = "Objet %d / %d     Score : %d" % [_numero + 1, TOTAL, _score]
	queue_redraw()


func retour_succes() -> void:
	_retour_couleur = Color("76B729")
	_retour_temps = 0.22
	_animer_objet()


func retour_echec() -> void:
	_retour_couleur = Color("C0392B")
	_retour_temps = 0.28
	_animer_objet()


func _animer_objet() -> void:
	var tween := create_tween()
	tween.tween_property(self, "_objet_echelle", 1.16, 0.08)
	tween.tween_property(self, "_objet_echelle", 1.0, 0.16)
	queue_redraw()


func _process(delta: float) -> void:
	if _retour_temps > 0.0:
		_retour_temps = maxf(0.0, _retour_temps - delta)
		queue_redraw()


func _draw() -> void:
	var police := ThemeDB.fallback_font
	draw_rect(Rect2(0, 0, 1280, 720), Color("172238"))
	draw_rect(Rect2(90, 380, 360, 260), Color("101827"))
	draw_rect(Rect2(830, 380, 360, 260), Color("101827"))
	draw_rect(Rect2(120, 400, 320, 240), couleur_gauche)
	draw_rect(Rect2(840, 400, 320, 240), couleur_droite)
	draw_rect(Rect2(120, 400, 320, 240), Color("F3EFE6"), false, 4)
	draw_rect(Rect2(840, 400, 320, 240), Color("F3EFE6"), false, 4)
	draw_string(police, Vector2(120, 530), libelle_gauche, HORIZONTAL_ALIGNMENT_CENTER, 320, 32, Color.WHITE)
	draw_string(police, Vector2(840, 530), libelle_droite, HORIZONTAL_ALIGNMENT_CENTER, 320, 32, Color.WHITE)
	var couleur := couleur_gauche if _categorie == 0 else couleur_droite
	if _retour_temps > 0.0:
		draw_rect(Rect2(0, 0, 1280, 720), Color(_retour_couleur, _retour_temps * 0.32))
	draw_circle(CENTRE + Vector2(0, 8), 96 * _objet_echelle, Color("101827"))
	draw_circle(CENTRE, 90 * _objet_echelle, couleur)
	draw_arc(CENTRE, 90 * _objet_echelle, 0, TAU, 64, Color.WHITE, 4)
	if _categorie == 1:
		draw_circle(CENTRE + Vector2(26, -20), 22 * _objet_echelle, couleur.darkened(0.45))
	draw_string(police, Vector2(0, 690), "Gauche / droite  (ou Q / D)", HORIZONTAL_ALIGNMENT_CENTER, 1280, 24, Color("D8C7A5"))
