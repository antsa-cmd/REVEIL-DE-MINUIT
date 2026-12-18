extends Lieu

const FOND_SALON := preload("res://images/le salon/Descargar salón interior vista superior sofá, tv, sillones gratis(1).jpeg")
const TAILLE_FOND := Vector2(736.0, 523.0)
const ECHELLE_FOND := 1280.0 / TAILLE_FOND.x
const DECALAGE_FOND_Y := (720.0 - TAILLE_FOND.y * ECHELLE_FOND) / 2.0

var _lueur_ambiante: GradientTexture2D
var _lueur_lunaire: GradientTexture2D
var _ombre_meubles: GradientTexture2D
var _temps_lumiere := 0.0


func _ready() -> void:
	couleur_fond = Color("46566B")
	_creer_lueurs()
	_creer_collisions_meubles()
	super._ready()


func _process(delta: float) -> void:
	_temps_lumiere += delta
	queue_redraw()


func _draw() -> void:
	draw_texture_rect(
		FOND_SALON,
		Rect2(0, DECALAGE_FOND_Y, 1280, TAILLE_FOND.y * ECHELLE_FOND),
		false
	)
	draw_texture_rect(_ombre_meubles, Rect2(355, 88, 510, 46), false)
	draw_texture_rect(_ombre_meubles, Rect2(175, 280, 250, 48), false)
	draw_texture_rect(_ombre_meubles, Rect2(790, 280, 260, 48), false)
	draw_texture_rect(_ombre_meubles, Rect2(465, 307, 280, 42), false)
	draw_texture_rect(_lueur_lunaire, Rect2(-100, 20, 500, 620), false)
	draw_texture_rect(_lueur_lunaire, Rect2(880, 20, 500, 620), false)
	var intensite := 0.94 + sin(_temps_lumiere * 2.3) * 0.03 + sin(_temps_lumiere * 4.9) * 0.015
	draw_texture_rect(
		_lueur_ambiante,
		Rect2(335, 30, 540, 480),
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
	_ajouter_obstacle_rect("DecorationHautGauche", Rect2(12, 38, 91, 52))
	_ajouter_obstacle_rect("EtagereGauche", Rect2(12, 112, 99, 245))
	_ajouter_obstacle_rect("DecorationBasGauche", Rect2(8, 365, 94, 74))
	_ajouter_obstacle_rect("CanapeGauche", Rect2(124, 98, 124, 309))
	_ajouter_obstacle_rect("BureauEtChaise", Rect2(292, 27, 178, 98))
	_ajouter_obstacle_rect("PlanteHaut", Rect2(469, 8, 82, 105))
	_ajouter_obstacle_rect("PlanteHautDroite", Rect2(666, 38, 65, 40))
	_ajouter_obstacle_rect("CanapeHautDroite", Rect2(511, 31, 169, 181))
	_ajouter_obstacle_rect("TableDroite", Rect2(652, 155, 73, 78))
	_ajouter_obstacle_rect("PlanteDroite", Rect2(674, 211, 57, 72))
	_ajouter_obstacle_cercle("TableBasse", Vector2(405, 272), 76.0)
	_ajouter_obstacle_rect("CanapeBasDroite", Rect2(516, 281, 164, 159))
	_ajouter_obstacle_rect("PlanteBasDroite", Rect2(641, 401, 69, 74))


func _ajouter_obstacle_rect(nom: String, zone_image: Rect2) -> void:
	var corps := StaticBody2D.new()
	corps.name = "Obstacle" + nom
	corps.position = _position_image_vers_scene(zone_image.get_center())
	add_child(corps)

	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = zone_image.size * ECHELLE_FOND
	collision.shape = rectangle
	corps.add_child(collision)


func _ajouter_obstacle_cercle(nom: String, centre_image: Vector2, rayon_image: float) -> void:
	var corps := StaticBody2D.new()
	corps.name = "Obstacle" + nom
	corps.position = _position_image_vers_scene(centre_image)
	add_child(corps)

	var collision := CollisionShape2D.new()
	var cercle := CircleShape2D.new()
	cercle.radius = rayon_image * ECHELLE_FOND
	collision.shape = cercle
	corps.add_child(collision)


func _position_image_vers_scene(position_image: Vector2) -> Vector2:
	return Vector2(position_image.x * ECHELLE_FOND, position_image.y * ECHELLE_FOND + DECALAGE_FOND_Y)
