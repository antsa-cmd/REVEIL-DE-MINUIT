extends Lieu

const FOND_SALON := preload("res://images/le salon/Pared de la casa con piso de madera _ Vector Premium.jpeg")
const HORLOGE := preload("res://images/le salon/IjO2OcXA.jpeg")
const MASQUE_FOND_BLANC := preload("res://shaders/fond_blanc_transparent.gdshader")


func _ready() -> void:
	couleur_fond = Color("46566B")
	var horloge := Sprite2D.new()
	horloge.texture = HORLOGE
	horloge.position = Vector2(640, 160)
	horloge.scale = Vector2(0.24, 0.24)
	var materiau := ShaderMaterial.new()
	materiau.shader = MASQUE_FOND_BLANC
	horloge.material = materiau
	add_child(horloge)
	super._ready()


func _draw() -> void:
	draw_texture_rect(FOND_SALON, Rect2(0, -280, 1280, 1000), false)
