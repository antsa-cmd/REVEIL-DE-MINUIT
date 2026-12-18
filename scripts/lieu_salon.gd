extends Lieu

func _ready() -> void:
	couleur_fond = Color("46566B")
	super._ready()


func _draw() -> void:
	draw_rect(Rect2(80, 130, 1120, 470), Color("725A45"))
	draw_rect(Rect2(120, 160, 1040, 410), Color("D8C7A5"))
	draw_rect(Rect2(180, 210, 180, 260), Color("46566B"))
	draw_rect(Rect2(920, 210, 180, 260), Color("46566B"))
	draw_circle(Vector2(640, 290), 110, Color("725A45"))
	draw_arc(Vector2(640, 290), 88, 0, TAU, 64, Color("725A45"), 8)
	draw_line(Vector2(640, 290), Vector2(640, 235), Color("172238"), 8)
	draw_line(Vector2(640, 290), Vector2(680, 290), Color("172238"), 5)
	draw_rect(Rect2(540, 500, 200, 40), Color("172238"))
