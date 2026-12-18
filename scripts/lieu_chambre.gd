extends Lieu

const FOND_CHAMBRE := preload("res://images/fond/chambre.png")

func _ready() -> void:
	couleur_fond = Color("172238")
	super._ready()


func _draw() -> void:
	draw_texture_rect(FOND_CHAMBRE, Rect2(0, 0, 1280, 720), false)
