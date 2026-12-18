extends Minijeu

const ORDRE_CORRECT: Array[String] = [
	"Dessin d'enfant", "Train miniature", "Boîte rouge", "Photographie", "Lettre de Noé",
]
const CENTRES_CARTES := [Vector2(155, 350), Vector2(391, 350), Vector2(627, 350), Vector2(863, 350), Vector2(1099, 350)]
const IMAGES_SOUVENIRS := {
	"Dessin d'enfant": preload("res://images/fond-mini-jeux-3/dessin.jpg"),
	"Train miniature": preload("res://images/fond-mini-jeux-3/train.jpg"),
	"Boîte rouge": preload("res://images/fond-mini-jeux-3/boite.jpg"),
	"Photographie": preload("res://images/fond-mini-jeux-3/photographie.jpg"),
	"Lettre de Noé": preload("res://images/fond-mini-jeux-3/lettre.jpg"),
}
const FOND_GRENIER: Texture2D = preload("res://images/fond-mini-jeux-3/grnier.jpeg")

var _ordre: Array[String] = [
	"Photographie", "Lettre de Noé", "Train miniature", "Dessin d'enfant", "Boîte rouge",
]
var _cartes: Array[Button] = []
var _images: Array[TextureRect] = []
var _etiquettes: Array[Label] = []
var _numeros: Array[Label] = []
var _selection := -1
var _carte_selectionnee: Button
var _resolu := false
var _label_etat: Label
var _positions_cartes: Array[Vector2] = []


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("172238"))
	if GameState.lieu_retour != "" and not GameState.a_objet("Petite clé ancienne"):
		await Dialogue.dire("Mara", "La petite clé est nécessaire pour ouvrir le coffre.")
		retour()
		return
	_creer_interface()


func _creer_interface() -> void:
	var couche := CanvasLayer.new()
	add_child(couche)

	var titre := Label.new()
	titre.text = "LE GRENIER — Replace les souvenirs"
	titre.position = Vector2(0, 24)
	titre.size = Vector2(1280, 50)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 34)
	titre.add_theme_color_override("font_color", Color("E8B96B"))
	couche.add_child(titre)

	var indices := Label.new()
	indices.text = "Du plus ancien au plus récent : le dessin précède le train, puis la boîte; la photo précède la lettre."
	indices.position = Vector2(90, 90)
	indices.size = Vector2(1100, 72)
	indices.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	indices.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	indices.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	indices.add_theme_font_size_override("font_size", 21)
	indices.add_theme_color_override("font_color", Color("F3E4C4"))
	couche.add_child(indices)

	var aide := Label.new()
	aide.text = "Sélectionne une carte, puis déplace-la d'une place avec les flèches."
	aide.position = Vector2(0, 170)
	aide.size = Vector2(1280, 32)
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aide.add_theme_font_size_override("font_size", 19)
	aide.add_theme_color_override("font_color", Color("D8C7A5"))
	couche.add_child(aide)

	for i in range(ORDRE_CORRECT.size()):
		var position := Vector2(50 + i * 236, 250)
		var carte := Button.new()
		carte.position = position
		carte.size = Vector2(210, 200)
		carte.pressed.connect(_selectionner.bind(i))
		carte.z_index = 1
		couche.add_child(carte)
		_cartes.append(carte)
		_positions_cartes.append(position)
		var image := TextureRect.new()
		image.name = "ImageSouvenir"
		image.position = Vector2(25, 38)
		image.size = Vector2(160, 105)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		carte.add_child(image)
		_images.append(image)

		var numero := Label.new()
		numero.position = Vector2(10, 8)
		numero.size = Vector2(32, 30)
		numero.add_theme_font_size_override("font_size", 20)
		numero.add_theme_color_override("font_color", Color("725A45"))
		numero.mouse_filter = Control.MOUSE_FILTER_IGNORE
		carte.add_child(numero)
		_numeros.append(numero)

		var etiquette := Label.new()
		etiquette.position = Vector2(5, 151)
		etiquette.size = Vector2(200, 42)
		etiquette.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		etiquette.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		etiquette.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		etiquette.add_theme_font_size_override("font_size", 18)
		etiquette.add_theme_color_override("font_color", Color("30261F"))
		etiquette.mouse_filter = Control.MOUSE_FILTER_IGNORE
		carte.add_child(etiquette)
		_etiquettes.append(etiquette)

	_creer_bouton(couche, "← Déplacer", Vector2(430, 480), _deplacer_gauche)
	_creer_bouton(couche, "Déplacer →", Vector2(650, 480), _deplacer_droite)
	_creer_bouton(couche, "VALIDER L'ORDRE", Vector2(510, 555), _valider)

	_label_etat = Label.new()
	_label_etat.position = Vector2(100, 635)
	_label_etat.size = Vector2(1080, 38)
	_label_etat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label_etat.add_theme_font_size_override("font_size", 20)
	_label_etat.add_theme_color_override("font_color", Color("F3E4C4"))
	couche.add_child(_label_etat)
	_actualiser_cartes()


func _creer_bouton(couche: CanvasLayer, texte: String, position: Vector2, action: Callable) -> void:
	var bouton := Button.new()
	bouton.text = texte
	bouton.position = position
	bouton.size = Vector2(200, 58)
	bouton.add_theme_font_size_override("font_size", 19)
	bouton.pressed.connect(action)
	couche.add_child(bouton)


func _selectionner(index: int) -> void:
	if _resolu:
		return
	if is_instance_valid(_carte_selectionnee):
		_carte_selectionnee.z_index = 1
		_animer_carte(_selection, false)
	_selection = index
	_carte_selectionnee = _cartes[index]
	_carte_selectionnee.z_index = 2
	_animer_carte(index, true)
	_label_etat.text = "Souvenir sélectionné : " + _ordre[index]
	_actualiser_cartes()


func _deplacer_gauche() -> void:
	_deplacer(-1)


func _deplacer_droite() -> void:
	_deplacer(1)


func _deplacer(direction: int) -> void:
	if _resolu or _selection < 0:
		return
	var destination := _selection + direction
	if destination < 0 or destination >= _ordre.size():
		_label_etat.text = "Cette carte est déjà au bord."
		return
	var souvenir := _ordre[_selection]
	_ordre[_selection] = _ordre[destination]
	_ordre[destination] = souvenir
	var image_active := _images[_selection]
	var image_voisine := _images[destination]
	var depart_active := image_active.position
	var depart_voisine := image_voisine.position
	var etiquette_active := _etiquettes[_selection].position
	var etiquette_voisine := _etiquettes[destination].position
	var numero_active := _numeros[_selection].position
	var numero_voisin := _numeros[destination].position
	var texture_active := image_active.texture
	var texture_voisine := image_voisine.texture
	var texte_active := _etiquettes[_selection].text
	var texte_voisin := _etiquettes[destination].text
	var nombre_active := _numeros[_selection].text
	var nombre_voisin := _numeros[destination].text
	# Les cases restent fixes. Seuls les contenus échangés glissent entre elles.
	image_active.texture = texture_voisine
	image_voisine.texture = texture_active
	_etiquettes[_selection].text = texte_voisin
	_etiquettes[destination].text = texte_active
	_numeros[_selection].text = nombre_voisin
	_numeros[destination].text = nombre_active
	_etiquettes[_selection].position = etiquette_voisine
	_etiquettes[destination].position = etiquette_active
	_numeros[_selection].position = numero_voisin
	_numeros[destination].position = numero_active
	_selection = destination
	_carte_selectionnee = _cartes[_selection]
	for i in range(_cartes.size()):
		_cartes[i].z_index = 2 if i == _selection else 1
		_styler_carte(_cartes[i], i == _selection)
	_animer_contenu(image_active, depart_active, Vector2(25, 38))
	_animer_contenu(image_voisine, depart_voisine, Vector2(25, 38))
	_actualiser_cartes()


func _actualiser_cartes() -> void:
	for i in range(_cartes.size()):
		_images[i].texture = IMAGES_SOUVENIRS[_ordre[i]]
		_etiquettes[i].text = _ordre[i]
		_numeros[i].text = str(i + 1)
		_styler_carte(_cartes[i], _cartes[i] == _carte_selectionnee)
	queue_redraw()


func _styler_carte(carte: Button, selectionnee: bool) -> void:
	var fond := Color(0.84, 0.77, 0.62, 0.68)
	var bordure := Color("FFF0C2") if selectionnee else Color("725A45")
	for etat in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = fond
		style.bg_color.a = 0.48 if selectionnee else 0.68
		style.border_color = bordure
		style.set_border_width_all(3 if selectionnee else 2)
		style.set_corner_radius_all(8)
		carte.add_theme_stylebox_override(etat, style)
	carte.add_theme_color_override("font_hover_color", Color("30261F"))
	carte.add_theme_color_override("font_pressed_color", Color("30261F"))


func _animer_carte(index: int, selectionnee: bool) -> void:
	var carte := _cartes[index]
	var image := _images[index]
	var etiquette := _etiquettes[index]
	var numero := _numeros[index]
	var decalage := Vector2(0, -8) if selectionnee else Vector2.ZERO
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(image, "position", Vector2(25, 38) + decalage, 0.12)
	tween.tween_property(etiquette, "position", Vector2(5, 151) + decalage, 0.12)
	tween.tween_property(numero, "position", Vector2(10, 8) + decalage, 0.12)


func _animer_contenu(contenu: Control, origine: Vector2, destination: Vector2) -> void:
	contenu.position = origine + Vector2(0, -12)
	var tween := create_tween()
	tween.tween_property(contenu, "position", destination, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _valider() -> void:
	if _resolu:
		return
	if _ordre != ORDRE_CORRECT:
		_label_etat.text = "Pas encore : vérifie les indices et ajuste l'ordre des cartes."
		return

	_resolu = true
	for carte in _cartes:
		carte.disabled = true
	GameState.ajouter_objet("Photographie souvenir")
	await Dialogue.jouer("grenier_apres")
	await Dialogue.jouer("fin_decouverte")
	await Dialogue.jouer("fin_noe")
	await Dialogue.jouer("fin_message")
	GameState.enregistrer_minijeu("grenier", true, 1)
	terminer(true, 1)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("30261F"))
	draw_rect(Rect2(0, 0, 1280, 155), Color("3D3028"))
	for x in range(0, 1280, 130):
		draw_line(Vector2(x, 0), Vector2(x, 150), Color(0.82, 0.76, 0.65, 0.06), 1)
	draw_rect(Rect2(0, 145, 1280, 14), Color("A77B52"))
	draw_rect(Rect2(0, 159, 1280, 561), Color("725A45"))
	for y in range(180, 720, 52):
		draw_line(Vector2(0, y), Vector2(1280, y), Color(0.15, 0.09, 0.06, 0.3), 2)
		var decalage := 0 if int(y / 52) % 2 == 0 else 90
		for x in range(decalage, 1280, 180):
			draw_line(Vector2(x, y), Vector2(x, y + 52), Color(0.15, 0.09, 0.06, 0.22), 1)
	draw_rect(Rect2(28, 230, 1224, 244), Color("4A3528"))
	draw_rect(Rect2(38, 240, 1204, 224), Color("624832"), false, 3)
	_dessiner_caisse(Vector2(64, 558), Vector2(140, 110))
	_dessiner_caisse(Vector2(1180, 548), Vector2(150, 128))


func _dessiner_caisse(position: Vector2, taille: Vector2) -> void:
	draw_rect(Rect2(position + Vector2(-taille.x / 2.0 + 5, -taille.y / 2.0 + 9), taille), Color("201914"))
	draw_rect(Rect2(position - taille / 2.0, taille), Color("80583C"))
	draw_rect(Rect2(position - taille / 2.0 + Vector2(8, 8), taille - Vector2(16, 16)), Color("956943"), false, 3)
	draw_line(position + Vector2(-taille.x / 2.0 + 20, 0), position + Vector2(taille.x / 2.0 - 20, 0), Color("493526"), 4)
	draw_rect(Rect2(position + Vector2(-6, -8), Vector2(12, 16)), Color("C29A6A"))


func _dessiner_dessin(centre: Vector2) -> void:
	draw_rect(Rect2(centre + Vector2(-47, -58), Vector2(94, 112)), Color("493526"))
	draw_rect(Rect2(centre + Vector2(-51, -62), Vector2(94, 112)), Color("F0E7D5"))
	draw_line(centre + Vector2(-38, 34), centre + Vector2(30, 34), Color("B9A17A"), 2)
	draw_line(centre + Vector2(-34, 20), centre + Vector2(23, 20), Color("B9A17A"), 2)
	draw_circle(centre + Vector2(-14, -20), 12, Color("D8C7A5"))
	draw_line(centre + Vector2(-14, -7), centre + Vector2(-14, 14), Color("725A45"), 4)
	draw_line(centre + Vector2(-14, 2), centre + Vector2(-29, 11), Color("725A45"), 3)
	draw_line(centre + Vector2(-14, 2), centre + Vector2(1, 11), Color("725A45"), 3)


func _dessiner_train(centre: Vector2) -> void:
	draw_rect(Rect2(centre + Vector2(-60, 2), Vector2(120, 35)), Color("30261F"))
	draw_rect(Rect2(centre + Vector2(-52, -18), Vector2(76, 40)), Color("A74F3D"))
	draw_rect(Rect2(centre + Vector2(4, -40), Vector2(28, 62)), Color("725A45"))
	draw_rect(Rect2(centre + Vector2(12, -32), Vector2(14, 18)), Color("D8C7A5"))
	draw_circle(centre + Vector2(-30, 27), 12, Color("172238"))
	draw_circle(centre + Vector2(18, 27), 12, Color("172238"))
	draw_circle(centre + Vector2(-30, 27), 5, Color("E8B96B"))
	draw_circle(centre + Vector2(18, 27), 5, Color("E8B96B"))


func _dessiner_boite(centre: Vector2) -> void:
	draw_rect(Rect2(centre + Vector2(-54, -24), Vector2(108, 72)), Color("493526"))
	draw_rect(Rect2(centre + Vector2(-50, -27), Vector2(100, 66)), Color("9B4135"))
	draw_rect(Rect2(centre + Vector2(-50, -47), Vector2(100, 25)), Color("B95141"))
	draw_line(centre + Vector2(-42, -39), centre + Vector2(42, -39), Color("D88A62"), 3)
	draw_rect(Rect2(centre + Vector2(-7, -8), Vector2(14, 24)), Color("E8B96B"))


func _dessiner_photo(centre: Vector2) -> void:
	draw_rect(Rect2(centre + Vector2(-58, -51), Vector2(116, 102)), Color("30261F"))
	draw_rect(Rect2(centre + Vector2(-54, -55), Vector2(108, 102)), Color("F0E7D5"))
	draw_rect(Rect2(centre + Vector2(-44, -45), Vector2(88, 76)), Color("708493"))
	draw_colored_polygon(PackedVector2Array([
		centre + Vector2(-44, 18), centre + Vector2(-8, -16),
		centre + Vector2(6, 1), centre + Vector2(25, -24),
		centre + Vector2(44, 18),
	]), Color("53664B"))
	draw_circle(centre + Vector2(-14, -4), 8, Color("E8C99A"))
	draw_circle(centre + Vector2(14, -4), 8, Color("D8B58A"))


func _dessiner_lettre(centre: Vector2) -> void:
	draw_rect(Rect2(centre + Vector2(-57, -43), Vector2(114, 88)), Color("30261F"))
	draw_rect(Rect2(centre + Vector2(-53, -47), Vector2(106, 88)), Color("F0E7D5"))
	draw_line(centre + Vector2(-38, -28), centre + Vector2(34, -28), Color("A58D69"), 2)
	draw_line(centre + Vector2(-38, -15), centre + Vector2(34, -15), Color("A58D69"), 2)
	draw_line(centre + Vector2(-38, -2), centre + Vector2(22, -2), Color("A58D69"), 2)
	draw_colored_polygon(PackedVector2Array([
		centre + Vector2(-53, 5), centre, centre + Vector2(53, 5),
		centre + Vector2(0, 41),
	]), Color("D8C7A5"))
