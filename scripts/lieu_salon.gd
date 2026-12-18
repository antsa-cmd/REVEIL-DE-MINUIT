extends Lieu

const FOND_SALON := preload("res://images/le salon/Gemini_Generated_Image_8ced68f75c6130f5.jpeg")
<<<<<<< Updated upstream
const MUSIQUE_AMBIANCE := preload("res://son/chambre-grenier.mp3")
const TIC_TAC_HORLOGE := preload("res://son/montre.mp3")    
=======
const MUSIQUE_AMBIANCE: AudioStreamMP3 = preload("res://son/chambre-montre.mp3")
const TIC_TAC_HORLOGE: AudioStreamMP3 = preload("res://son/montre.mp3")
>>>>>>> Stashed changes

var _lueur_ambiante: GradientTexture2D
var _lueur_lunaire: GradientTexture2D
var _ombre_meubles: GradientTexture2D
var _lecteur_tic_tac: AudioStreamPlayer
var _temps_lumiere := 0.0


func _ready() -> void:
	couleur_fond = Color("46566B")
	_creer_lueurs()
	_creer_collisions_meubles()
	_creer_audio()
	var horloge := get_node_or_null("Borne") as Interactif
	if horloge != null:
		horloge.proximite_changee.connect(_on_horloge_proche)
	super._ready()


func _creer_audio() -> void:
	var musique := AudioStreamPlayer.new()
	musique.name = "MusiqueAmbiance"
	var flux_musique := MUSIQUE_AMBIANCE as AudioStreamMP3
	flux_musique.loop = true
	musique.stream = flux_musique
	musique.volume_db = -10.0
	musique.autoplay = true
	add_child(musique)
	musique.call_deferred("play")

	_lecteur_tic_tac = AudioStreamPlayer.new()
	_lecteur_tic_tac.name = "TicTacHorloge"
	var flux_tic_tac := TIC_TAC_HORLOGE as AudioStreamMP3
	flux_tic_tac.loop = true
	_lecteur_tic_tac.stream = flux_tic_tac
	_lecteur_tic_tac.volume_db = -10.0
	add_child(_lecteur_tic_tac)


func _on_horloge_proche(est_proche: bool) -> void:
	if est_proche:
		_lecteur_tic_tac.play()
	else:
		_lecteur_tic_tac.stop()


func _process(delta: float) -> void:
	_temps_lumiere += delta
	queue_redraw()


func _draw() -> void:
	draw_texture_rect(
		FOND_SALON,
		Rect2(0, 0, 1280, 720),
		false
	)
	draw_texture_rect(_ombre_meubles, Rect2(350, 185, 550, 48), false)
	draw_texture_rect(_ombre_meubles, Rect2(175, 370, 255, 40), false)
	draw_texture_rect(_ombre_meubles, Rect2(790, 370, 260, 40), false)
	draw_texture_rect(_ombre_meubles, Rect2(455, 398, 300, 42), false)
	draw_texture_rect(_lueur_lunaire, Rect2(-100, 20, 500, 620), false)
	draw_texture_rect(_lueur_lunaire, Rect2(880, 20, 500, 620), false)
	var intensite := 0.94 + sin(_temps_lumiere * 2.3) * 0.03 + sin(_temps_lumiere * 4.9) * 0.015
	draw_texture_rect(
		_lueur_ambiante,
		Rect2(335, 110, 540, 480),
		false,
		Color(1.0, 1.0, 1.0, intensite)
	)


func _creer_lueurs() -> void:
	_lueur_ambiante = _creer_degrade_radial(Color(1.0, 0.76, 0.45, 0.14))
	_lueur_lunaire = _creer_degrade_radial(Color(0.55, 0.73, 1.0, 0.08))
	_ombre_meubles = _creer_degrade_radial(Color(0.04, 0.05, 0.07, 0.14))


func _creer_degrade_radial(couleur_centre: Color) -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, couleur_centre)
	gradient.set_color(1, Color(couleur_centre.r, couleur_centre.g, couleur_centre.b, 0.0))

	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 512
	texture.height = 512
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture


func _creer_collisions_meubles() -> void:
	_ajouter_obstacle_rect("CanapeHaut", Rect2(376, 38, 444, 164))
	_ajouter_obstacle_rect("FauteuilGauche", Rect2(200, 190, 207, 200))
	_ajouter_obstacle_rect("FauteuilDroit", Rect2(830, 195, 205, 198))
	_ajouter_obstacle_rect("TableBasse", Rect2(470, 284, 310, 152))
	_ajouter_obstacle_rect("PlanteHautGauche", Rect2(123, 48, 145, 120))
	_ajouter_obstacle_rect("PlanteHautDroite", Rect2(1074, 48, 150, 124))
	_ajouter_obstacle_rect("EtagereGauche", Rect2(40, 493, 130, 205))
	_ajouter_obstacle_rect("PlanteBasGauche", Rect2(260, 590, 95, 93))
	_ajouter_obstacle_rect("MeubleTelevision", Rect2(430, 642, 430, 78))
	_ajouter_obstacle_rect("RideauGauche", Rect2(28, 48, 36, 420))
	_ajouter_obstacle_rect("RideauDroit", Rect2(1216, 52, 36, 520))
	_ajouter_obstacle_cercle("HorlogeMurale", Vector2(950, 45), 31.0)


func _ajouter_obstacle_rect(nom: String, zone_image: Rect2) -> void:
	var corps := StaticBody2D.new()
	corps.name = "Obstacle" + nom
	corps.position = zone_image.get_center()
	add_child(corps)

	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = zone_image.size
	collision.shape = rectangle
	corps.add_child(collision)


func _ajouter_obstacle_cercle(nom: String, centre_image: Vector2, rayon_image: float) -> void:
	var corps := StaticBody2D.new()
	corps.name = "Obstacle" + nom
	corps.position = centre_image
	add_child(corps)

	var collision := CollisionShape2D.new()
	var cercle := CircleShape2D.new()
	cercle.radius = rayon_image
	collision.shape = cercle
	corps.add_child(collision)
