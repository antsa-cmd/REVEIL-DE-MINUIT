extends Lieu

const FOND_GRENIER: Texture2D = preload("res://images/fond-mini-jeux-3/grnier.jpeg")

func _ready() -> void:
	couleur_fond = Color("725A45")
	super._ready()


func _draw() -> void:
	draw_texture_rect(FOND_GRENIER, Rect2(0, 0, 1280, 720), false)
