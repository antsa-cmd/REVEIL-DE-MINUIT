extends Lieu

func _ready() -> void:
	couleur_fond = Color("725A45")
	super._ready()


func _draw() -> void:
	draw_rect(Rect2(60, 110, 1160, 500), Color("46566B"))
	for i in range(5):
		draw_rect(Rect2(100 + i * 210, 160 + (i % 2) * 70, 160, 110), Color("D8C7A5"))
		draw_rect(Rect2(120 + i * 210, 180 + (i % 2) * 70, 120, 70), Color("725A45"), false, 4)
	draw_rect(Rect2(510, 390, 260, 180), Color("725A45"))
	draw_rect(Rect2(530, 410, 220, 140), Color("172238"), false, 6)
	draw_circle(Vector2(720, 480), 16, Color("E8B96B"))
