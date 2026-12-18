extends Node2D

const COULEUR_NUIT := Color("172238")
const COULEUR_BOIS := Color("725A45")
const COULEUR_BOIS_CLAIR := Color("A77B52")
const COULEUR_OR := Color("E8B96B")
const COULEUR_BEIGE := Color("D8C7A5")

var _joueur: CharacterBody2D
var _portails: Array[Dictionary] = []
var _label_inventaire: Label
var _label_invite: Label
var _label_relique: Label
var _popup_relique: PanelContainer
var _position_relique := Vector2(640, 465)


func _ready() -> void:
	RenderingServer.set_default_clear_color(COULEUR_NUIT)
	_creer_portails()
	_creer_interface()
	var scene_joueur := load("res://scenes/joueur.tscn") as PackedScene
	_joueur = scene_joueur.instantiate() as CharacterBody2D
	_joueur.position = Vector2(640, 585)
	add_child(_joueur)
	if not GameState.a_drapeau("vu_carte"):
		GameState.poser_drapeau("vu_carte")
		await Dialogue.jouer("titre_intro")
	elif GameState.a_drapeau("minijeu_grenier_reussi") and not GameState.a_drapeau("fin_jeu"):
		await _jouer_fin_sur_carte()


func _jouer_fin_sur_carte() -> void:
	GameState.poser_drapeau("fin_jeu")
	_joueur.set_physics_process(false)
	_afficher_fenetre_fin()


func _afficher_fenetre_fin() -> void:
	var couche := CanvasLayer.new()
	couche.layer = 30
	add_child(couche)
	var voile := ColorRect.new()
	voile.color = Color(0.02, 0.03, 0.07, 0.78)
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	couche.add_child(voile)
	var fenetre := PanelContainer.new()
	fenetre.position = Vector2(250, 175)
	fenetre.size = Vector2(780, 370)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("172238")
	style.border_color = COULEUR_OR
	style.set_border_width_all(4)
	style.set_corner_radius_all(18)
	style.set_content_margin_all(28)
	fenetre.add_theme_stylebox_override("panel", style)
	couche.add_child(fenetre)
	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 18)
	fenetre.add_child(colonne)
	var titre := Label.new()
	titre.text = "LE DERNIER SOUVENIR"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 32)
	titre.add_theme_color_override("font_color", COULEUR_OR)
	colonne.add_child(titre)
	var histoire := Label.new()
	histoire.text = "L'horloge se remet à battre. La lumière revient dans le hall. Noé te tend la photo retrouvée.\n\n« Maintenant, tu te souviens de moi », dit-il. Dehors, le jour se lève. Ensemble, vous franchissez la porte et laissez la maison derrière vous, enfin en paix."
	histoire.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	histoire.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	histoire.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	histoire.custom_minimum_size = Vector2(700, 190)
	histoire.add_theme_font_size_override("font_size", 22)
	histoire.add_theme_color_override("font_color", COULEUR_BEIGE)
	colonne.add_child(histoire)
	var fermer := Button.new()
	fermer.text = "CONTINUER"
	fermer.custom_minimum_size = Vector2(220, 48)
	fermer.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fermer.pressed.connect(func():
		couche.queue_free()
		_joueur.set_physics_process(true)
	)
	colonne.add_child(fermer)


func _creer_portails() -> void:
	var photo_trouvee := GameState.a_objet("Photographie souvenir")
	_portails = [
		{
			"nom": "CHAMBRE",
			"sous_titre": "L'aiguille disparue",
			"position": Vector2(255, 265),
			"destination": "res://scenes/lieu_1_chambre.tscn",
			"objet_requis": "",
			"message": "",
			"termine": GameState.a_drapeau("minijeu_chambre_reussi"),
		},
		{
			"nom": "SALON",
			"sous_titre": "L'heure arrêtée",
			"position": Vector2(640, 265),
			"destination": "res://scenes/lieu_2_salon.tscn",
			"objet_requis": "Aiguille d'horloge",
			"message": "Il manque l'aiguille trouvée dans la chambre.",
			"termine": GameState.a_drapeau("minijeu_salon_reussi"),
		},
		{
			"nom": "GRENIER" if not photo_trouvee else "SOUVENIR FINAL",
			"sous_titre": "Le dernier souvenir",
			"position": Vector2(1025, 265),
			"destination": "res://scenes/fin.tscn" if photo_trouvee else "res://scenes/lieu_3_grenier.tscn",
			"objet_requis": "Petite clé ancienne",
			"message": "Le coffre du grenier est fermé. Trouve d'abord la petite clé dans le salon.",
			"termine": GameState.a_drapeau("minijeu_grenier_reussi"),
		},
	]
	queue_redraw()


func _creer_interface() -> void:
	var couche := CanvasLayer.new()
	couche.layer = 5
	add_child(couche)

	var bandeau := ColorRect.new()
	bandeau.color = Color(0.06, 0.08, 0.13, 0.68)
	bandeau.position = Vector2.ZERO
	bandeau.size = Vector2(1280, 100)
	couche.add_child(bandeau)

	var titre := Label.new()
	titre.text = "LE HALL — La maison à minuit"
	titre.position = Vector2(32, 14)
	titre.size = Vector2(760, 42)
	titre.add_theme_font_size_override("font_size", 32)
	titre.add_theme_color_override("font_color", COULEUR_OR)
	couche.add_child(titre)

	var sous_titre := Label.new()
	sous_titre.text = "Approche-toi d'une porte et appuie sur E pour entrer."
	sous_titre.position = Vector2(34, 57)
	sous_titre.size = Vector2(755, 28)
	sous_titre.add_theme_font_size_override("font_size", 18)
	sous_titre.add_theme_color_override("font_color", COULEUR_BEIGE)
	couche.add_child(sous_titre)

	var recommencer := Button.new()
	recommencer.text = "RECOMMENCER"
	recommencer.position = Vector2(1060, 28)
	recommencer.size = Vector2(180, 44)
	recommencer.pressed.connect(_recommencer)
	couche.add_child(recommencer)

	_label_relique = Label.new()
	_label_relique.position = Vector2(805, 26)
	_label_relique.size = Vector2(245, 48)
	_label_relique.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label_relique.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label_relique.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label_relique.add_theme_font_size_override("font_size", 15)
	_label_relique.add_theme_color_override("font_color", COULEUR_OR)
	couche.add_child(_label_relique)
	_maj_etat_relique()

	var bas := ColorRect.new()
	bas.color = Color(0.06, 0.08, 0.13, 0.9)
	bas.position = Vector2(0, 644)
	bas.size = Vector2(1280, 76)
	couche.add_child(bas)

	_label_inventaire = Label.new()
	_label_inventaire.position = Vector2(32, 654)
	_label_inventaire.size = Vector2(460, 54)
	_label_inventaire.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label_inventaire.add_theme_font_size_override("font_size", 17)
	_label_inventaire.add_theme_color_override("font_color", COULEUR_BEIGE)
	couche.add_child(_label_inventaire)
	_actualiser_inventaire()

	_label_invite = Label.new()
	_label_invite.position = Vector2(500, 654)
	_label_invite.size = Vector2(748, 48)
	_label_invite.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label_invite.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label_invite.add_theme_font_size_override("font_size", 19)
	_label_invite.add_theme_color_override("font_color", COULEUR_OR)
	couche.add_child(_label_invite)
	_creer_popup_relique(couche)


func _creer_popup_relique(couche: CanvasLayer) -> void:
	_popup_relique = PanelContainer.new()
	_popup_relique.position = Vector2(300, 220)
	_popup_relique.size = Vector2(680, 280)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("172238")
	style.border_color = COULEUR_OR
	style.set_border_width_all(3)
	style.set_corner_radius_all(16)
	style.set_content_margin_all(24)
	_popup_relique.add_theme_stylebox_override("panel", style)
	_popup_relique.visible = false
	couche.add_child(_popup_relique)
	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 12)
	_popup_relique.add_child(colonne)
	var titre := Label.new()
	titre.text = "LE SABLIER DE MARA"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 30)
	titre.add_theme_color_override("font_color", COULEUR_OR)
	colonne.add_child(titre)
	var description := Label.new()
	description.text = "Le sable ralentit le mécanisme de l'horloge. Si tu l'emportes, tu auras 30 secondes de plus et 4 réglages supplémentaires pour trouver minuit. Veux-tu l'emporter ?"
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.custom_minimum_size = Vector2(620, 90)
	description.add_theme_font_size_override("font_size", 20)
	description.add_theme_color_override("font_color", COULEUR_BEIGE)
	colonne.add_child(description)
	var rangee := HBoxContainer.new()
	rangee.alignment = BoxContainer.ALIGNMENT_CENTER
	rangee.add_theme_constant_override("separation", 20)
	colonne.add_child(rangee)
	var prendre := Button.new()
	prendre.text = "L'emporter"
	prendre.custom_minimum_size = Vector2(220, 54)
	prendre.pressed.connect(_prendre_sablier)
	rangee.add_child(prendre)
	var laisser := Button.new()
	laisser.text = "Le laisser ici"
	laisser.custom_minimum_size = Vector2(220, 54)
	laisser.pressed.connect(_laisser_sablier)
	rangee.add_child(laisser)


func _process(_delta: float) -> void:
	if not is_instance_valid(_joueur):
		return
	var index := _portail_proche()
	if _popup_relique.visible:
		_label_invite.text = "Choisis si tu veux emporter le sablier."
	elif _relique_proche():
		_label_invite.text = "E — Examiner le sablier de Mara"
	elif index == -1:
		_label_invite.text = "Flèches / ZQSD : se déplacer"
	elif _porte_est_ouverte(_portails[index]):
		_label_invite.text = "E — Entrer : " + str(_portails[index]["nom"])
	else:
		_label_invite.text = "E — " + str(_portails[index]["message"])
	queue_redraw()


func _physics_process(_delta: float) -> void:
	if is_instance_valid(_joueur):
		_joueur.position.x = clampf(_joueur.position.x, 28.0, 1252.0)
		_joueur.position.y = clampf(_joueur.position.y, 122.0, 620.0)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interagir") or Dialogue.actif or Transition.occupe or _popup_relique.visible:
		return
	if _relique_proche():
		get_viewport().set_input_as_handled()
		_ouvrir_choix_relique()
		return
	var index := _portail_proche()
	if index == -1:
		return
	get_viewport().set_input_as_handled()
	var portail: Dictionary = _portails[index]
	if not _porte_est_ouverte(portail):
		Dialogue.dire("Porte", str(portail["message"]))
		return
	Transition.aller_vers(str(portail["destination"]))


func _portail_proche() -> int:
	if not is_instance_valid(_joueur):
		return -1
	var meilleur_index := -1
	var meilleure_distance := 92.0
	for i in range(_portails.size()):
		var distance: float = _joueur.position.distance_to(_portails[i]["position"])
		if distance < meilleure_distance:
			meilleure_distance = distance
			meilleur_index = i
	return meilleur_index


func _porte_est_ouverte(portail: Dictionary) -> bool:
	var objet_requis := str(portail["objet_requis"])
	return objet_requis == "" or GameState.a_objet(objet_requis)


func _actualiser_inventaire() -> void:
	var objets := ", ".join(PackedStringArray(GameState.inventaire))
	_label_inventaire.text = "Inventaire : " + (objets if objets != "" else "vide")


func _relique_proche() -> bool:
	return is_instance_valid(_joueur) and not GameState.sablier_recupere and _joueur.position.distance_to(_position_relique) < 78.0


func _maj_etat_relique() -> void:
	if not is_instance_valid(_label_relique):
		return
	_label_relique.text = "Sablier choisi : +30 s et 4 réglages" if GameState.relique_equipee == "Sablier de Mara" else "Un souvenir attend dans le hall"


func _ouvrir_choix_relique() -> void:
	_popup_relique.visible = true
	_joueur.velocity = Vector2.ZERO
	_joueur.set_physics_process(false)


func _prendre_sablier() -> void:
	GameState.choisir_relique("Sablier de Mara")
	_fermer_choix_relique()
	_maj_etat_relique()


func _laisser_sablier() -> void:
	_fermer_choix_relique()


func _fermer_choix_relique() -> void:
	_popup_relique.visible = false
	_joueur.set_physics_process(true)
	queue_redraw()


func _recommencer() -> void:
	GameState.reinitialiser()
	Transition.aller_vers("res://scenes/carte.tscn")


func _draw() -> void:
	_dessiner_salle()
	for portail in _portails:
		_dessiner_porte(portail)
	var index_proche := _portail_proche()
	if index_proche != -1:
		_dessiner_invite(_portails[index_proche]["position"])
	if not GameState.sablier_recupere:
		_dessiner_sablier(_position_relique)


func _dessiner_salle() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("101827"))
	draw_rect(Rect2(28, 22, 1224, 626), COULEUR_BOIS)
	draw_rect(Rect2(40, 100, 1200, 544), Color("8C684A"))
	draw_rect(Rect2(40, 100, 1200, 34), Color("3D3028"))
	draw_rect(Rect2(40, 128, 1200, 10), Color("C29A6A"))
	# Lambris et panneaux muraux pour donner une vraie profondeur au vestibule.
	for x in range(58, 1240, 118):
		draw_rect(Rect2(x, 104, 106, 26), Color(0.18, 0.13, 0.11, 0.16), false, 2)
	draw_rect(Rect2(40, 612, 1200, 22), Color("3D3028"))
	draw_rect(Rect2(40, 634, 1200, 10), Color("C29A6A"))

	for y in range(148, 644, 48):
		draw_line(Vector2(40, y), Vector2(1240, y), Color(0.18, 0.12, 0.08, 0.22), 2)
		var decalage := 80 if int(y / 48) % 2 == 0 else 0
		for x in range(40 + decalage, 1240, 160):
			draw_line(Vector2(x, y), Vector2(x, y + 48), Color(0.18, 0.12, 0.08, 0.18), 1)

	_dessiner_tapis()

	_dessiner_applique(Vector2(112, 82))
	_dessiner_applique(Vector2(1168, 82))
	_dessiner_cadre(Vector2(440, 76))
	_dessiner_horloge_murale(Vector2(640, 75))
	_dessiner_cadre(Vector2(840, 76))
	_dessiner_plante(Vector2(92, 520))
	_dessiner_plante(Vector2(1188, 520))
	_dessiner_console(Vector2(155, 325))
	_dessiner_console(Vector2(1125, 325))


func _dessiner_porte(portail: Dictionary) -> void:
	var position: Vector2 = portail["position"]
	var ouverte := _porte_est_ouverte(portail)
	var termine: bool = portail["termine"]
	if ouverte:
		for halo in range(4):
			var rayon := 62.0 + float(halo) * 15.0
			draw_circle(position + Vector2(0, -22), rayon,
				Color(0.91, 0.73, 0.42, 0.025 - float(halo) * 0.004))
	var cadre := Rect2(position + Vector2(-72, -112), Vector2(144, 192))
	draw_rect(cadre.grow(7), Color("201914"))
	draw_rect(cadre, COULEUR_BOIS_CLAIR)
	draw_rect(cadre.grow(-8), Color("493526"))
	var porte := cadre.grow(-15)
	draw_rect(porte, Color("80583C") if ouverte else Color("4B3A32"))
	draw_rect(porte.grow(-8), Color("956943") if ouverte else Color("59463A"), false, 3)
	draw_rect(Rect2(porte.position + Vector2(16, 16), Vector2(porte.size.x - 32, 62)), Color(0.13, 0.09, 0.07, 0.18), false, 3)
	draw_rect(Rect2(porte.position + Vector2(16, 90), Vector2(porte.size.x - 32, 56)), Color(0.13, 0.09, 0.07, 0.18), false, 3)
	draw_line(porte.position + Vector2(24, 20), porte.position + Vector2(24, porte.size.y - 20), Color(0.9, 0.72, 0.48, 0.24), 2)
	draw_circle(position + Vector2(48, 4), 7, COULEUR_OR if ouverte else Color("6B6256"))
	draw_circle(position + Vector2(48, 4), 3, Color("F5D99D"))

	var plaque := Rect2(position + Vector2(-64, 87), Vector2(128, 36))
	draw_rect(plaque, Color("30261F"))
	draw_rect(plaque, COULEUR_OR if ouverte else Color("6B6256"), false, 2)
	draw_string(ThemeDB.fallback_font, position + Vector2(-58, 111), str(portail["nom"]),
			HORIZONTAL_ALIGNMENT_CENTER, 116, 17, COULEUR_BEIGE)
	var etat := "RÉUSSI" if termine else ("DISPONIBLE" if ouverte else "VERROUILLÉ")
	var couleur_etat := COULEUR_OR if ouverte else Color("AAA09A")
	draw_string(ThemeDB.fallback_font, position + Vector2(-68, 138), etat,
			HORIZONTAL_ALIGNMENT_CENTER, 136, 14, couleur_etat)


func _dessiner_invite(position: Vector2) -> void:
	var centre := position + Vector2(0, 112)
	draw_circle(centre, 19, Color("172238"))
	draw_circle(centre, 19, COULEUR_OR, false, 2)
	draw_string(ThemeDB.fallback_font, centre + Vector2(-8, 7), "E",
			HORIZONTAL_ALIGNMENT_CENTER, 16, 18, Color.WHITE)


func _dessiner_applique(position: Vector2) -> void:
	draw_circle(position + Vector2(0, 5), 28, Color(0.91, 0.73, 0.42, 0.13))
	draw_rect(Rect2(position + Vector2(-12, -16), Vector2(24, 32)), Color("B08A5E"))
	draw_circle(position, 12, Color("F2D79A"))
	draw_circle(position, 8, Color(1.0, 0.88, 0.62, 0.45))


func _dessiner_cadre(position: Vector2) -> void:
	draw_rect(Rect2(position + Vector2(-48, -30), Vector2(96, 62)), Color("30261F"))
	draw_rect(Rect2(position + Vector2(-43, -25), Vector2(86, 52)), Color("C29A6A"))
	draw_rect(Rect2(position + Vector2(-36, -18), Vector2(72, 38)), Color("46566B"))
	draw_line(position + Vector2(-32, 13), position + Vector2(28, -12), Color("D8C7A5"), 2)
	draw_circle(position + Vector2(16, -7), 5, COULEUR_OR)


func _dessiner_horloge_murale(position: Vector2) -> void:
	draw_circle(position + Vector2(0, 4), 30, Color("241C17"))
	draw_circle(position, 27, COULEUR_OR)
	draw_circle(position, 22, Color("F3EFE6"))
	draw_line(position, position + Vector2(0, -13), Color("172238"), 3)
	draw_line(position, position + Vector2(10, 4), Color("172238"), 2)
	draw_circle(position, 3, Color("172238"))


func _dessiner_plante(position: Vector2) -> void:
	_dessiner_ellipse(position + Vector2(0, 15), Vector2(28, 10), Color("201914"))
	draw_colored_polygon(
		PackedVector2Array([
			position + Vector2(-22, 0), position + Vector2(22, 0),
			position + Vector2(16, 28), position + Vector2(-16, 28),
		]),
		Color("725A45")
	)
	for i in range(5):
		var angle := -PI / 2.0 + float(i - 2) * 0.42
		var fin := position + Vector2(cos(angle), sin(angle)) * 36
		draw_line(position, fin, Color("53664B"), 5)
		_dessiner_ellipse(fin, Vector2(8, 16), Color("657C58"))


func _dessiner_tapis() -> void:
	var tapis := Rect2(418, 402, 444, 208)
	draw_rect(tapis.grow(9), Color("201914"))
	draw_rect(tapis, Color("3E3542"))
	draw_rect(tapis.grow(-9), Color("6E4547"))
	draw_rect(tapis.grow(-20), Color("9B6953"), false, 3)
	draw_rect(tapis.grow(-31), Color("E8B96B").darkened(0.42), false, 2)
	for i in range(7):
		var x := tapis.position.x + 42 + i * 60
		draw_diamond(Vector2(x, tapis.position.y + 32), 8, COULEUR_OR)
		draw_diamond(Vector2(x, tapis.position.y + tapis.size.y - 32), 8, COULEUR_OR)
	draw_circle(tapis.get_center(), 34, Color("725A45"))
	draw_arc(tapis.get_center(), 26, 0, TAU, 48, COULEUR_OR, 2)
	draw_diamond(tapis.get_center(), 16, Color("D8C7A5"))


func _dessiner_console(centre: Vector2) -> void:
	var meuble := Rect2(centre + Vector2(-47, -22), Vector2(94, 48))
	draw_rect(meuble.grow(5), Color("201914"))
	draw_rect(meuble, Color("725A45"))
	draw_rect(Rect2(meuble.position + Vector2(6, 5), Vector2(meuble.size.x - 12, 10)), Color("A77B52"))
	draw_rect(Rect2(meuble.position + Vector2(9, 20), Vector2(meuble.size.x - 18, 17)), Color("493526"))
	for x in [centre.x - 20, centre.x, centre.x + 20]:
		draw_circle(Vector2(x, centre.y + 28), 4, Color("30261F"))
		draw_circle(Vector2(x, centre.y + 28), 2, COULEUR_OR)


func _dessiner_sablier(centre: Vector2) -> void:
	var lueur := 0.12 + (sin(float(Time.get_ticks_msec()) / 450.0) + 1.0) * 0.05
	draw_circle(centre + Vector2(0, 28), 58, Color(0.91, 0.73, 0.42, lueur))
	# Petit présentoir en bois : le joueur voit bien qu'il s'agit d'un objet à ramasser.
	draw_rect(Rect2(centre + Vector2(-45, 42), Vector2(90, 12)), Color("30261F"))
	draw_rect(Rect2(centre + Vector2(-39, 33), Vector2(78, 9)), COULEUR_BOIS_CLAIR)
	draw_rect(Rect2(centre + Vector2(-30, 45), Vector2(60, 18)), Color("725A45"))
	draw_rect(Rect2(centre + Vector2(-38, 61), Vector2(76, 8)), Color("493526"))
	draw_rect(Rect2(centre + Vector2(-32, 63), Vector2(64, 3)), COULEUR_OR)
	# Verre et armature du sablier.
	draw_rect(Rect2(centre + Vector2(-31, -34), Vector2(62, 8)), COULEUR_BOIS_CLAIR)
	draw_rect(Rect2(centre + Vector2(-31, 20), Vector2(62, 8)), COULEUR_BOIS_CLAIR)
	draw_line(centre + Vector2(-22, -28), centre + Vector2(-10, 21), COULEUR_OR, 4)
	draw_line(centre + Vector2(22, -28), centre + Vector2(10, 21), COULEUR_OR, 4)
	draw_line(centre + Vector2(-22, 24), centre + Vector2(-10, -25), COULEUR_OR, 4)
	draw_line(centre + Vector2(22, 24), centre + Vector2(10, -25), COULEUR_OR, 4)
	draw_colored_polygon(PackedVector2Array([
		centre + Vector2(-12, -24), centre + Vector2(12, -24),
		centre + Vector2(5, -3), centre + Vector2(-5, -3),
	]), Color(0.82, 0.77, 0.66, 0.70))
	draw_colored_polygon(PackedVector2Array([
		centre + Vector2(-5, 2), centre + Vector2(5, 2),
		centre + Vector2(12, 23), centre + Vector2(-12, 23),
	]), Color(0.82, 0.77, 0.66, 0.70))
	draw_colored_polygon(PackedVector2Array([
		centre + Vector2(-5, 2), centre + Vector2(5, 2),
		centre + Vector2(0, 17),
	]), Color("E8B96B"))
	draw_colored_polygon(PackedVector2Array([
		centre + Vector2(-4, -4), centre + Vector2(4, -4),
		centre + Vector2(0, 2),
	]), Color("E8B96B"))
	draw_circle(centre + Vector2(0, -41), 3, Color("FFF0C2"))
	draw_string(ThemeDB.fallback_font, centre + Vector2(-55, -54), "SABLIER",
		HORIZONTAL_ALIGNMENT_CENTER, 110, 15, Color("FFF0C2"))


func draw_diamond(centre: Vector2, rayon: float, couleur: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		centre + Vector2(0, -rayon), centre + Vector2(rayon, 0),
		centre + Vector2(0, rayon), centre + Vector2(-rayon, 0),
	]), couleur)


func _dessiner_ellipse(centre: Vector2, rayons: Vector2, couleur: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := float(i) * TAU / 24.0
		points.append(centre + Vector2(cos(angle) * rayons.x, sin(angle) * rayons.y))
	draw_colored_polygon(points, couleur)
