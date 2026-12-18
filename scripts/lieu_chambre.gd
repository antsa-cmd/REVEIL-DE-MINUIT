extends Lieu

func _ready() -> void:
	couleur_fond = Color("172238")
	super._ready()


func _draw() -> void:
	draw_rect(Rect2(90, 180, 1100, 420), Color("46566B"))
	draw_rect(Rect2(120, 410, 330, 150), Color("725A45"))
	draw_rect(Rect2(150, 380, 270, 80), Color("D8C7A5"))
	draw_rect(Rect2(750, 260, 240, 210), Color("725A45"))
	draw_rect(Rect2(770, 280, 200, 170), Color("172238"), false, 5)
	draw_circle(Vector2(870, 365), 52, Color("D8C7A5"))
	draw_line(Vector2(870, 365), Vector2(870, 330), Color("172238"), 5)
	draw_line(Vector2(870, 365), Vector2(895, 365), Color("172238"), 5)
	draw_rect(Rect2(480, 350, 180, 120), Color("725A45"))
