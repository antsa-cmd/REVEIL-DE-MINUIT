extends Lieu

const FOND_CHAMBRE := preload("res://images/fond/chambre.png")

func _ready() -> void:
	couleur_fond = Color("172238")
	super._ready()
	_ajouter_obstacle(Vector2(640, 250), Vector2(310, 280)) # lit
	_ajouter_obstacle(Vector2(393, 80), Vector2(110, 92)) # table de chevet gauche
	_ajouter_obstacle(Vector2(887, 80), Vector2(110, 92)) # table de chevet droite
	_ajouter_obstacle(Vector2(125, 545), Vector2(180, 230)) # armoire
	_ajouter_obstacle(Vector2(1200, 500), Vector2(90, 180)) # meuble droit
	_ajouter_obstacle(Vector2(980, 90), Vector2(50, 50)) # phonographe


func _ajouter_obstacle(position_obstacle: Vector2, taille: Vector2) -> void:
	var obstacle := StaticBody2D.new()
	obstacle.position = position_obstacle
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = taille
	forme.shape = rectangle
	obstacle.add_child(forme)
	add_child(obstacle)


func _draw() -> void:
	draw_texture_rect(FOND_CHAMBRE, Rect2(0, 0, 1280, 720), false)
