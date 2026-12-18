extends Lieu

const FOND_SALON := preload("res://images/le salon/Living room with desk, sofa and other furniture view from above_ Casual interior top vie.jpeg")
const TAILLE_FOND := Vector2(735.0, 490.0)
const ECHELLE_FOND := 1280.0 / TAILLE_FOND.x
const DECALAGE_FOND_Y := (720.0 - TAILLE_FOND.y * ECHELLE_FOND) / 2.0


func _ready() -> void:
	couleur_fond = Color("46566B")
	_creer_collisions_meubles()
	super._ready()


func _draw() -> void:
	draw_texture_rect(
		FOND_SALON,
		Rect2(0, DECALAGE_FOND_Y, 1280, TAILLE_FOND.y * ECHELLE_FOND),
		false
	)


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
