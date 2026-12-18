extends Minijeu

const NOMS := [
	"Balai", "Chaise", "Fer à repasser", "Lampe", "Lit",
	"Livre", "Boîte à musique", "Table", "Tiroir", "Verre",
]
const IMAGES: Array[Texture2D] = [
	preload("res://images/motif/balaie.png"),
	preload("res://images/motif/chaise.png"),
	preload("res://images/motif/fer.png"),
	preload("res://images/motif/lampe.png"),
	preload("res://images/motif/lit.png"),
	preload("res://images/motif/livre.png"),
	preload("res://images/motif/music.png"),
	preload("res://images/motif/table.png"),
	preload("res://images/motif/tiroir.png"),
	preload("res://images/motif/ver.png"),
]
const COULEUR_OR := Color("E8B96B")
const COULEUR_BOUTON := Color(0.10, 0.15, 0.22, 0.72)
const LONGUEURS_MANCHES := [3, 4, 6]
const SON_BON_CHOIX: AudioStreamMP3 = preload("res://son/pris.mp3")
const SON_ECHEC: AudioStreamMP3 = preload("res://son/echec.mp3")

var _manche := 0
var _erreurs := 0
const ERREURS_MAX := 3
var _position_saisie := 0
var _saisie_active := false
var _boutons: Array[Button] = []
var _label_etat: Label
var _sequence: Array[int] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("172238"))
	_rng.randomize()
	_creer_interface()
	await _montrer_manche()


func _creer_interface() -> void:
	var couche := CanvasLayer.new()
	add_child(couche)

	var titre := Label.new()
	titre.text = "LA CHAMBRE — Retrouve le motif"
	titre.position = Vector2(0, 20)
	titre.size = Vector2(1280, 48)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 34)
	titre.add_theme_color_override("font_color", COULEUR_OR)
	couche.add_child(titre)

	_label_etat = Label.new()
	_label_etat.position = Vector2(100, 78)
	_label_etat.size = Vector2(1080, 54)
	_label_etat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label_etat.add_theme_font_size_override("font_size", 22)
	_label_etat.add_theme_color_override("font_color", Color("D8C7A5"))
	couche.add_child(_label_etat)

	for i in range(NOMS.size()):
		var colonne := i % 5
		var rangee := int(i / 5)
		var position := Vector2(50 + colonne * 240, 150 + rangee * 190)
		var bouton := Button.new()
		bouton.position = position
		bouton.size = Vector2(220, 170)
		bouton.pressed.connect(_choisir.bind(i))
		_appliquer_style(bouton, COULEUR_BOUTON, Color("D8C7A5"))
		couche.add_child(bouton)
		_boutons.append(bouton)

		var image := TextureRect.new()
		image.texture = IMAGES[i]
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.position = position + Vector2(12, 8)
		image.size = Vector2(196, 112)
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		couche.add_child(image)

		var etiquette := Label.new()
		etiquette.text = NOMS[i]
		etiquette.position = position + Vector2(6, 123)
		etiquette.size = Vector2(208, 38)
		etiquette.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		etiquette.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		etiquette.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		etiquette.add_theme_font_size_override("font_size", 17)
		etiquette.add_theme_color_override("font_color", Color.WHITE)
		etiquette.mouse_filter = Control.MOUSE_FILTER_IGNORE
		couche.add_child(etiquette)

	var aide := Label.new()
	aide.text = "Observe les photos qui clignotent en jaune, puis clique-les dans le même ordre."
	aide.position = Vector2(80, 555)
	aide.size = Vector2(1120, 58)
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aide.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	aide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aide.add_theme_font_size_override("font_size", 20)
	aide.add_theme_color_override("font_color", Color("D8C7A5"))
	couche.add_child(aide)


func _montrer_manche() -> void:
	_saisie_active = false
	_position_saisie = 0
	var longueur_sequence: int = LONGUEURS_MANCHES[_manche]
	while _sequence.size() < longueur_sequence:
		var nouvel_index := _rng.randi_range(0, NOMS.size() - 1)
		while not _sequence.is_empty() and nouvel_index == _sequence.back():
			nouvel_index = _rng.randi_range(0, NOMS.size() - 1)
		_sequence.append(nouvel_index)
	_label_etat.text = "Manche %d / 3 : mémorise les %d photos." % [_manche + 1, longueur_sequence]
	if _manche == 0 and _sequence.size() == longueur_sequence:
		await get_tree().create_timer(3.0).timeout
	else:
		await get_tree().create_timer(0.8).timeout
	for i in range(longueur_sequence):
		var index := _sequence[i]
		_appliquer_style(_boutons[index], Color("FFD54F"), Color.WHITE)
		await get_tree().create_timer(0.75).timeout
		_appliquer_style(_boutons[index], COULEUR_BOUTON, Color("D8C7A5"))
		await get_tree().create_timer(0.3).timeout
	_label_etat.text = "À toi : clique les %d photos dans le même ordre." % longueur_sequence
	_saisie_active = true


func _appliquer_style(bouton: Button, fond: Color, bordure: Color) -> void:
	for etat in ["normal", "hover", "pressed", "disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = fond
		style.border_color = bordure
		style.set_border_width_all(4)
		style.set_corner_radius_all(12)
		style.set_content_margin_all(8)
		bouton.add_theme_stylebox_override(etat, style)
	bouton.add_theme_color_override("font_color", Color("172238"))
	bouton.add_theme_color_override("font_hover_color", Color("172238"))
	bouton.add_theme_color_override("font_pressed_color", Color("172238"))


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("263447"))
	draw_rect(Rect2(0, 0, 1280, 140), Color("344153"))
	for x in range(28, 1280, 58):
		draw_line(Vector2(x, 0), Vector2(x, 138), Color(0.82, 0.76, 0.65, 0.08), 1)
	draw_rect(Rect2(0, 136, 1280, 14), Color("D8C7A5"))
	draw_rect(Rect2(0, 150, 1280, 570), Color("725A45"))
	for y in range(170, 720, 54):
		draw_line(Vector2(0, y), Vector2(1280, y), Color(0.16, 0.10, 0.07, 0.28), 2)
		var decalage := 0 if (y / 54) % 2 == 0 else 96
		for x in range(decalage, 1280, 192):
			draw_line(Vector2(x, y), Vector2(x, y + 54), Color(0.16, 0.10, 0.07, 0.22), 1)
	draw_rect(Rect2(28, 145, 1224, 400), Color("39414D"))
	draw_rect(Rect2(38, 155, 1204, 380), Color("46505D"), false, 3)
	draw_rect(Rect2(28, 145, 1224, 400), Color("D8C7A5"), false, 3)


func _choisir(index: int) -> void:
	if not _saisie_active:
		return
	_animer_bouton(_boutons[index])
	if index != _sequence[_position_saisie]:
<<<<<<< Updated upstream
		_erreurs += 1
		if _erreurs >= ERREURS_MAX:
			_saisie_active = false
			_label_etat.text = "3 erreurs : défi raté !"
			for bouton in _boutons:
				bouton.disabled = true
			terminer(false, _manche)
			return
		_label_etat.text = "Mauvaise photo (%d/%d erreurs). Observe à nouveau la séquence." % [_erreurs, ERREURS_MAX]
		await get_tree().create_timer(0.8).timeout
		await _montrer_manche()
=======
		_jouer_effet(SON_ECHEC)
		_saisie_active = false
		_label_etat.text = "Mauvaise photo : défi raté !"
		for bouton in _boutons:
			bouton.disabled = true
		terminer(false, _manche)
>>>>>>> Stashed changes
		return

	_jouer_effet(SON_BON_CHOIX)
	_position_saisie += 1
	var longueur_sequence: int = LONGUEURS_MANCHES[_manche]
	if _position_saisie < longueur_sequence:
		_label_etat.text = "Correct : %d / %d. Continue." % [_position_saisie, longueur_sequence]
		return

	_saisie_active = false
	_manche += 1
	if _manche < 3:
		_label_etat.text = "Parfait ! Une nouvelle séquence arrive..."
		_sequence.clear()
		await get_tree().create_timer(0.7).timeout
		await _montrer_manche()
		return

	for bouton in _boutons:
		bouton.disabled = true
	GameState.ajouter_objet("Aiguille d'horloge")
	await Dialogue.dire("Mara", "La boîte s'ouvre. L'aiguille ira dans l'horloge du salon.")
	terminer(true, 1)


func _animer_bouton(bouton: Button) -> void:
	bouton.pivot_offset = bouton.size / 2.0
	var tween := create_tween()
	tween.tween_property(bouton, "scale", Vector2(1.04, 1.04), 0.08)
	tween.tween_property(bouton, "scale", Vector2.ONE, 0.16)


func _jouer_effet(son: AudioStreamMP3) -> void:
	var lecteur := AudioStreamPlayer.new()
	lecteur.stream = son
	lecteur.volume_db = -4.0
	add_child(lecteur)
	lecteur.finished.connect(lecteur.queue_free)
	lecteur.play()
