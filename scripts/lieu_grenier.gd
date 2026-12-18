extends Lieu

const FOND_GRENIER: Texture2D = preload("res://images/fond-mini-jeux-3/grnier.jpeg")

func _ready() -> void:
	couleur_fond = Color("725A45")
	_creer_obstacles()
	super._ready()


func _draw() -> void:
	draw_texture_rect(FOND_GRENIER, Rect2(0, 0, 1280, 720), false)


func _creer_obstacles() -> void:
	var obstacles := StaticBody2D.new()
	obstacles.name = "ObstaclesMeubles"
	add_child(obstacles)
	var definitions := [
		[Vector2(175, 195), Vector2(180, 160)],
		[Vector2(375, 270), Vector2(160, 150)],
		[Vector2(590, 250), Vector2(110, 110)],
		[Vector2(688, 250), Vector2(55, 100)],
		[Vector2(640, 190), Vector2(26, 300)],
		[Vector2(1000, 230), Vector2(95, 115)],
		[Vector2(1190, 420), Vector2(180, 300)],
		[Vector2(1040, 405), Vector2(90, 80)],
		[Vector2(280, 465), Vector2(100, 75)],
		[Vector2(170, 580), Vector2(130, 120)],
		[Vector2(390, 620), Vector2(145, 85)],
		[Vector2(535, 620), Vector2(100, 75)],
		[Vector2(640, 545), Vector2(30, 180)],
		[Vector2(1110, 610), Vector2(140, 125)],
	]
	for definition in definitions:
		var forme := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = definition[1]
		forme.shape = rectangle
		forme.position = definition[0]
		obstacles.add_child(forme)
