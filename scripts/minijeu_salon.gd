extends Minijeu

const CENTRE_CADRAN := Vector2(640, 290)
const RAYON_CADRAN := 150.0
const COULEUR_NUIT := Color("172238")
const COULEUR_OR := Color("E8B96B")
const COULEUR_FACE := Color("F3EFE6")

var heures := 4
var minutes := 35
var _valide := false
var _reglages := 0
var _limite_reglages := 12
var _temps_restant := 75.0
var _angle_heures := -PI / 2.0
var _angle_minutes := -PI / 2.0
var _angle_rouage_gauche := 0.0
var _angle_rouage_droit := 0.0
var _brillance := 0.0
var _label_heure: Label
var _label_compteurs: Label
var _boutons: Array[Button] = []
var _boutons_reglage: Array[Button] = []
var _tween_cadran: Tween


func _ready() -> void:
	RenderingServer.set_default_clear_color(COULEUR_NUIT)
	if GameState.lieu_retour != "" and not GameState.a_objet("Aiguille d'horloge"):
		await Dialogue.dire("Mara", "L'aiguille manque encore.")
		retour()
		return
	if GameState.relique_equipee == "Sablier de Mara":
		_limite_reglages = 16
		_temps_restant = 105.0
	_creer_interface()
	_actualiser()


func _process(delta: float) -> void:
	if not _valide and not Dialogue.actif:
		_temps_restant = maxf(0.0, _temps_restant - delta)
		_maj_compteurs()
		if _temps_restant <= 0.0:
			_echouer("Le ressort s'est détendu. Le mécanisme repartira après un nouvel essai.")
	queue_redraw()


func _creer_interface() -> void:
	var couche := CanvasLayer.new()
	add_child(couche)

	var titre := Label.new()
	titre.text = "LE SALON — Réveille l'horloge"
	titre.position = Vector2(0, 24)
	titre.size = Vector2(1280, 50)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 36)
	titre.add_theme_color_override("font_color", COULEUR_OR)
	couche.add_child(titre)

	var indice := Label.new()
	indice.text = "La radio grésille : règle les deux aiguilles sur minuit avant que le ressort ne lâche."
	indice.position = Vector2(0, 82)
	indice.size = Vector2(1280, 36)
	indice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	indice.add_theme_font_size_override("font_size", 22)
	indice.add_theme_color_override("font_color", Color("D8C7A5"))
	couche.add_child(indice)

	_label_compteurs = Label.new()
	_label_compteurs.position = Vector2(300, 130)
	_label_compteurs.size = Vector2(680, 34)
	_label_compteurs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label_compteurs.add_theme_font_size_override("font_size", 22)
	_label_compteurs.add_theme_color_override("font_color", Color("E8B96B"))
	couche.add_child(_label_compteurs)

	_label_heure = Label.new()
	_label_heure.text = "04:35"
	_label_heure.position = Vector2(520, 460)
	_label_heure.size = Vector2(240, 46)
	_label_heure.pivot_offset = Vector2(120, 23)
	_label_heure.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label_heure.add_theme_font_size_override("font_size", 38)
	_label_heure.add_theme_color_override("font_color", COULEUR_OR)
	couche.add_child(_label_heure)

	_creer_bouton(couche, "HEURE −1", Vector2(260, 530), func(): _changer_heures(-1), true)
	_creer_bouton(couche, "HEURE +1", Vector2(440, 530), func(): _changer_heures(1), true)
	_creer_bouton(couche, "MINUTES −5", Vector2(660, 530), func(): _changer_minutes(-5), true)
	_creer_bouton(couche, "MINUTES +5", Vector2(840, 530), func(): _changer_minutes(5), true)
	_creer_bouton(couche, "VALIDER MINUIT", Vector2(530, 605), _valider)

	var aide := Label.new()
	aide.text = "Chaque réglage ou validation fausse consomme un cran. Le Sablier ajoute 30 s et 4 crans."
	aide.position = Vector2(0, 670)
	aide.size = Vector2(1280, 32)
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aide.add_theme_font_size_override("font_size", 19)
	aide.add_theme_color_override("font_color", Color("D8C7A5"))
	couche.add_child(aide)
	_maj_compteurs()


func _creer_bouton(couche: CanvasLayer, texte: String, position: Vector2, action: Callable, reglage: bool = false) -> void:
	var bouton := Button.new()
	bouton.text = texte
	bouton.position = position
	bouton.size = Vector2(170, 52)
	bouton.add_theme_font_size_override("font_size", 19)
	bouton.add_theme_color_override("font_color", COULEUR_NUIT)
	bouton.add_theme_color_override("font_hover_color", COULEUR_NUIT)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("D8C7A5")
	normal.border_color = COULEUR_OR
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)
	bouton.add_theme_stylebox_override("normal", normal)
	var survol := StyleBoxFlat.new()
	survol.bg_color = Color("E8B96B")
	survol.border_color = Color.WHITE
	survol.set_border_width_all(3)
	survol.set_corner_radius_all(10)
	bouton.add_theme_stylebox_override("hover", survol)
	bouton.pressed.connect(action)
	couche.add_child(bouton)
	_boutons.append(bouton)
	if reglage:
		_boutons_reglage.append(bouton)


func _changer_heures(delta: int) -> void:
	if _valide or not _consommer_reglage():
		return
	heures = posmod(heures + delta, 24)
	_actualiser()


func _changer_minutes(delta: int) -> void:
	if _valide or not _consommer_reglage():
		return
	var total_minutes: int = posmod(heures * 60 + minutes + delta, 24 * 60)
	heures = int(total_minutes / 60.0)
	minutes = total_minutes % 60
	_actualiser()


func _consommer_reglage() -> bool:
	if _reglages >= _limite_reglages:
		return false
	_reglages += 1
	if _reglages >= _limite_reglages:
		for bouton in _boutons_reglage:
			bouton.disabled = true
	_maj_compteurs()
	return true


func _maj_compteurs() -> void:
	if not is_instance_valid(_label_compteurs):
		return
	var secondes := int(ceil(_temps_restant))
	_label_compteurs.text = "RESSORT  %d / %d réglages     •     TEMPS  %02d:%02d" % [
		_reglages, _limite_reglages, int(secondes / 60.0), secondes % 60,
	]
	_label_compteurs.add_theme_color_override(
		"font_color", Color("C0392B") if _temps_restant < 20.0 else COULEUR_OR)


func _actualiser() -> void:
	_label_heure.text = "%02d:%02d" % [heures, minutes]
	var cible_heures := _angle_le_plus_proche(
			_angle_heures, (float(heures % 12) + float(minutes) / 60.0) * TAU / 12.0 - PI / 2.0)
	var cible_minutes := _angle_le_plus_proche(
			_angle_minutes, float(minutes) * TAU / 60.0 - PI / 2.0)
	if _tween_cadran and _tween_cadran.is_running():
		_tween_cadran.kill()
	_tween_cadran = create_tween().set_parallel(true)
	_tween_cadran.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween_cadran.tween_property(self, "_angle_heures", cible_heures, 0.4)
	_tween_cadran.tween_property(self, "_angle_minutes", cible_minutes, 0.4)
	_tween_cadran.tween_property(self, "_angle_rouage_gauche", _angle_rouage_gauche + 0.7, 0.4)
	_tween_cadran.tween_property(self, "_angle_rouage_droit", _angle_rouage_droit - 0.7, 0.4)
	var pulsation := create_tween()
	pulsation.tween_property(_label_heure, "scale", Vector2(1.08, 1.08), 0.12)
	pulsation.tween_property(_label_heure, "scale", Vector2.ONE, 0.2)


func _angle_le_plus_proche(angle_actuel: float, angle_cible: float) -> float:
	while angle_cible - angle_actuel > PI:
		angle_cible -= TAU
	while angle_cible - angle_actuel < -PI:
		angle_cible += TAU
	return angle_cible


func _valider() -> void:
	if _valide:
		return
	if heures == 0 and minutes == 0:
		_valide = true
		for bouton in _boutons:
			bouton.disabled = true
		var celebration := create_tween()
		celebration.tween_property(self, "_brillance", 1.0, 0.2)
		celebration.tween_property(self, "_brillance", 0.0, 0.35)
		celebration.tween_property(self, "_brillance", 1.0, 0.2)
		celebration.tween_property(self, "_brillance", 0.0, 0.35)
		await celebration.finished
		GameState.ajouter_objet("Petite clé ancienne")
		await Dialogue.dire("Horloge", "Le mécanisme reprend. Un compartiment secret s'ouvre.")
		terminer(true, 1)
	else:
		_reglages = mini(_reglages + 1, _limite_reglages)
		_maj_compteurs()
		if _reglages >= _limite_reglages:
			_echouer("Le ressort est à bout. Il faudra réessayer le mécanisme.")
			return
		await Dialogue.dire("Radio", "Ce n'est pas encore minuit. Ajuste les aiguilles et réessaie.")


func _echouer(message: String) -> void:
	if _valide:
		return
	_valide = true
	for bouton in _boutons:
		bouton.disabled = true
	await Dialogue.dire("Horloge", message)
	terminer(false, _reglages)


func _draw() -> void:
	_dessiner_rouage(Vector2(440, 290), _angle_rouage_gauche)
	_dessiner_rouage(Vector2(840, 290), _angle_rouage_droit)

	var lueur := Color("E8B96B").lerp(Color.WHITE, _brillance)
	draw_circle(CENTRE_CADRAN + Vector2(0, 7), RAYON_CADRAN + 10, Color("101827"))
	draw_circle(CENTRE_CADRAN, RAYON_CADRAN + 8, lueur)
	draw_circle(CENTRE_CADRAN, RAYON_CADRAN, COULEUR_FACE)
	draw_arc(CENTRE_CADRAN, RAYON_CADRAN, 0, TAU, 96, Color("46566B"), 3)

	for graduation in range(60):
		var angle := float(graduation) * TAU / 60.0 - PI / 2.0
		var majeure := graduation % 5 == 0
		var rayon_interieur := RAYON_CADRAN - (21.0 if majeure else 10.0)
		var direction := Vector2(cos(angle), sin(angle))
		draw_line(
			CENTRE_CADRAN + direction * rayon_interieur,
			CENTRE_CADRAN + direction * (RAYON_CADRAN - 5),
			Color("46566B"),
			3.0 if majeure else 1.5
		)
		if majeure:
			var chiffre := "12" if graduation == 0 else str(int(graduation / 5))
			var position_chiffre := CENTRE_CADRAN + direction * (RAYON_CADRAN - 42)
			draw_string(
				ThemeDB.fallback_font,
				position_chiffre + Vector2(-14, 8),
				chiffre,
				HORIZONTAL_ALIGNMENT_CENTER,
				28,
				20,
				Color("172238")
			)

	var fin_heures := CENTRE_CADRAN + Vector2(cos(_angle_heures), sin(_angle_heures)) * 78
	var fin_minutes := CENTRE_CADRAN + Vector2(cos(_angle_minutes), sin(_angle_minutes)) * 112
	draw_line(CENTRE_CADRAN, fin_heures, Color("172238"), 9, true)
	draw_line(CENTRE_CADRAN, fin_minutes, Color("46566B"), 5, true)
	draw_circle(CENTRE_CADRAN, 12, COULEUR_OR)
	draw_circle(CENTRE_CADRAN, 5, Color("172238"))


func _dessiner_rouage(position: Vector2, angle: float) -> void:
	draw_circle(position, 34, Color("725A45"))
	draw_arc(position, 29, 0, TAU, 48, COULEUR_OR, 4)
	for dent in range(8):
		var direction := Vector2(cos(angle + float(dent) * TAU / 8.0), sin(angle + float(dent) * TAU / 8.0))
		draw_line(position + direction * 13, position + direction * 29, COULEUR_OR, 4)
	draw_circle(position, 8, COULEUR_FACE)
