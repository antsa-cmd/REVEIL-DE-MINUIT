extends Minijeu

const MOTIF: Array[int] = [1, 3, 0, 2]
const NOMS := ["Livre ancien", "Boîte à musique", "Tiroir fermé", "Coffret blanc"]
const COULEUR_OR := Color("E8B96B")

var _manche := 0
var _position_saisie := 0
var _saisie_active := false
var _boutons: Array[Button] = []
var _label_etat: Label


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("172238"))
	_creer_interface()
	await _montrer_manche()


func _creer_interface() -> void:
	var couche := CanvasLayer.new()
	add_child(couche)

	var titre := Label.new()
	titre.text = "LA CHAMBRE — Retrouve le motif"
	titre.position = Vector2(0, 28)
	titre.size = Vector2(1280, 50)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 36)
	titre.add_theme_color_override("font_color", Color("E8B96B"))
	couche.add_child(titre)

	_label_etat = Label.new()
	_label_etat.position = Vector2(100, 105)
	_label_etat.size = Vector2(1080, 60)
	_label_etat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label_etat.add_theme_font_size_override("font_size", 24)
	_label_etat.add_theme_color_override("font_color", Color("D8C7A5"))
	couche.add_child(_label_etat)

	var positions := [
		Vector2(330, 235), Vector2(650, 235),
		Vector2(330, 405), Vector2(650, 405),
	]
	for i in range(NOMS.size()):
		var bouton := Button.new()
		bouton.position = positions[i]
		bouton.size = Vector2(300, 130)
		bouton.add_theme_color_override("font_pressed_color", Color("172238"))
		_appliquer_style(bouton, Color(0.10, 0.15, 0.22, 0.58), Color("D8C7A5"))
		bouton.pressed.connect(_choisir.bind(i))
		couche.add_child(bouton)
		_boutons.append(bouton)
		var etiquette := Label.new()
		etiquette.text = NOMS[i]
		etiquette.position = positions[i] + Vector2(0, 94)
		etiquette.size = Vector2(300, 30)
		etiquette.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		etiquette.add_theme_font_size_override("font_size", 22)
		etiquette.add_theme_color_override("font_color", Color.WHITE)
		etiquette.mouse_filter = Control.MOUSE_FILTER_IGNORE
		couche.add_child(etiquette)

	var aide := Label.new()
	aide.text = "Les objets clignotent en jaune, un par un. Attends la fin, puis clique-les dans le même ordre."
	aide.position = Vector2(80, 590)
	aide.size = Vector2(1120, 60)
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aide.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	aide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aide.add_theme_font_size_override("font_size", 22)
	aide.add_theme_color_override("font_color", Color("D8C7A5"))
	couche.add_child(aide)


func _montrer_manche() -> void:
	_saisie_active = false
	_position_saisie = 0
	_label_etat.text = "Manche %d / 3 : regarde les boutons qui s'allument." % [_manche + 1]
	await get_tree().create_timer(0.8).timeout
	for i in range(_manche + 2):
		var index := MOTIF[i]
		_appliquer_style(_boutons[index], Color("FFD54F"), Color.WHITE)
		await get_tree().create_timer(0.8).timeout
		_appliquer_style(_boutons[index], Color(0.10, 0.15, 0.22, 0.58), Color("D8C7A5"))
		await get_tree().create_timer(0.4).timeout
	_label_etat.text = "À toi : clique les %d objets dans le même ordre." % [_manche + 2]
	_saisie_active = true


func _appliquer_style(bouton: Button, fond: Color, bordure: Color) -> void:
	for etat in ["normal", "hover", "pressed", "disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = fond
		style.border_color = bordure
		style.set_border_width_all(4)
		style.set_corner_radius_all(12)
		style.set_content_margin_all(12)
		bouton.add_theme_stylebox_override(etat, style)
	bouton.add_theme_color_override("font_color", Color("172238") if fond == Color("FFD54F") else Color.WHITE)
	bouton.add_theme_color_override("font_hover_color", Color("172238") if fond == Color("FFD54F") else Color.WHITE)
	bouton.add_theme_color_override("font_pressed_color", Color("172238"))


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("263447"))
	draw_rect(Rect2(0, 0, 1280, 150), Color("344153"))
	for x in range(28, 1280, 58):
		draw_line(Vector2(x, 0), Vector2(x, 148), Color(0.82, 0.76, 0.65, 0.08), 1)
	draw_rect(Rect2(0, 144, 1280, 14), Color("D8C7A5"))
	draw_rect(Rect2(0, 158, 1280, 562), Color("725A45"))
	for y in range(180, 720, 54):
		draw_line(Vector2(0, y), Vector2(1280, y), Color(0.16, 0.10, 0.07, 0.28), 2)
		var offset := 0 if (y / 54) % 2 == 0 else 96
		for x in range(offset, 1280, 192):
			draw_line(Vector2(x, y), Vector2(x, y + 54), Color(0.16, 0.10, 0.07, 0.22), 1)
	draw_rect(Rect2(95, 190, 1090, 390), Color("39414D"))
	draw_rect(Rect2(108, 203, 1064, 364), Color("46505D"), false, 3)
	draw_rect(Rect2(95, 190, 1090, 390), Color("D8C7A5"), false, 3)
	_dessiner_livre(Vector2(480, 286))
	_dessiner_boite_musique(Vector2(800, 286))
	_dessiner_tiroir(Vector2(480, 456))
	_dessiner_coffret(Vector2(800, 456))


func _dessiner_livre(centre: Vector2) -> void:
	draw_rect(Rect2(centre + Vector2(-51, -29), Vector2(102, 62)), Color("30261F"))
	draw_rect(Rect2(centre + Vector2(-47, -34), Vector2(94, 58)), Color("725A45"))
	draw_rect(Rect2(centre + Vector2(-39, -28), Vector2(78, 46)), Color("D8C7A5"))
	draw_line(centre + Vector2(0, -27), centre + Vector2(0, 16), Color("9A7850"), 3)
	draw_line(centre + Vector2(-32, -16), centre + Vector2(-8, -16), Color("A58D69"), 2)
	draw_line(centre + Vector2(8, -16), centre + Vector2(31, -16), Color("A58D69"), 2)
	draw_line(centre + Vector2(-32, -7), centre + Vector2(-8, -7), Color("A58D69"), 2)
	draw_line(centre + Vector2(8, -7), centre + Vector2(29, -7), Color("A58D69"), 2)


func _dessiner_boite_musique(centre: Vector2) -> void:
	draw_rect(Rect2(centre + Vector2(-54, -19), Vector2(108, 50)), Color("30261F"))
	draw_rect(Rect2(centre + Vector2(-50, -23), Vector2(100, 46)), Color("A77B52"))
	draw_rect(Rect2(centre + Vector2(-50, -43), Vector2(100, 22)), Color("725A45"))
	draw_rect(Rect2(centre + Vector2(-43, -37), Vector2(86, 8)), Color("C29A6A"))
	draw_rect(Rect2(centre + Vector2(-43, -15), Vector2(86, 30)), Color("956943"), false, 2)
	draw_circle(centre, 9, COULEUR_OR)
	draw_circle(centre, 4, Color("F3EFE6"))


func _dessiner_tiroir(centre: Vector2) -> void:
	draw_rect(Rect2(centre + Vector2(-52, -31), Vector2(104, 67)), Color("30261F"))
	draw_rect(Rect2(centre + Vector2(-48, -35), Vector2(96, 62)), Color("725A45"))
	draw_rect(Rect2(centre + Vector2(-37, -23), Vector2(74, 40)), Color("956943"))
	draw_rect(Rect2(centre + Vector2(-30, -17), Vector2(60, 28)), Color("80583C"), false, 2)
	draw_circle(centre + Vector2(0, -3), 5, COULEUR_OR)


func _dessiner_coffret(centre: Vector2) -> void:
	draw_rect(Rect2(centre + Vector2(-53, -22), Vector2(106, 54)), Color("30261F"))
	draw_rect(Rect2(centre + Vector2(-49, -26), Vector2(98, 48)), Color("D8C7A5"))
	draw_rect(Rect2(centre + Vector2(-49, -42), Vector2(98, 20)), Color("F0E7D5"))
	draw_line(centre + Vector2(-39, -36), centre + Vector2(39, -36), Color.WHITE, 2)
	draw_rect(Rect2(centre + Vector2(-5, -12), Vector2(10, 18)), Color("B08A5E"))
	draw_circle(centre, 3, Color("725A45"))


func _choisir(index: int) -> void:
	if not _saisie_active:
		return
	_animer_bouton(_boutons[index])
	if index != MOTIF[_position_saisie]:
		_label_etat.text = "Pas tout à fait. Le motif recommence : regarde les boutons jaunes."
		await _montrer_manche()
		return

	_position_saisie += 1
	if _position_saisie < _manche + 2:
		_label_etat.text = "Correct : %d / %d. Continue." % [_position_saisie, _manche + 2]
		return

	_saisie_active = false
	_manche += 1
	if _manche < 3:
		_label_etat.text = "Parfait ! Le motif s'allonge..."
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
