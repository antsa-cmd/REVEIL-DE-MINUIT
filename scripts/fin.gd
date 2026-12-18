extends Node2D


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("172238"))
	_creer_interface()
	await get_tree().create_timer(0.5).timeout
	await Dialogue.jouer("fin_scene_arrivee")
	await Dialogue.jouer("fin_scene_noe")
	await Dialogue.jouer("fin_scene_mara")
	GameState.poser_drapeau("fin_jeu")


func _creer_interface() -> void:
	var couche := CanvasLayer.new()
	add_child(couche)
	var fond := ColorRect.new()
	fond.color = Color("172238")
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	couche.add_child(fond)
	var horloge := Label.new()
	horloge.name = "Horloge"
	horloge.text = "12:00"
	horloge.position = Vector2(440, 120)
	horloge.size = Vector2(400, 180)
	horloge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	horloge.add_theme_font_size_override("font_size", 84)
	horloge.add_theme_color_override("font_color", Color("E8B96B"))
	couche.add_child(horloge)
	var tween := create_tween()
	tween.set_loops()
	tween.tween_property(horloge, "scale", Vector2(1.04, 1.04), 0.8)
	tween.tween_property(horloge, "scale", Vector2.ONE, 0.8)
	var titre := Label.new()
	titre.text = "MINUIT"
	titre.position = Vector2(0, 300)
	titre.size = Vector2(1280, 90)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 58)
	titre.add_theme_color_override("font_color", Color("D8C7A5"))
	couche.add_child(titre)
	var bouton := Button.new()
	bouton.text = "REVENIR À LA CARTE"
	bouton.position = Vector2(540, 560)
	bouton.size = Vector2(200, 48)
	bouton.pressed.connect(func(): Transition.aller_vers("res://scenes/carte.tscn"))
	couche.add_child(bouton)
