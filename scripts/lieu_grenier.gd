extends Lieu

const FOND_GRENIER: Texture2D = preload("res://images/fond-mini-jeux-3/grnier.jpeg")
const SON_AMBIANCE: AudioStreamMP3 = preload("res://son/chambre-grenier.mp3")

func _ready() -> void:
	couleur_fond = Color("725A45")
	_creer_ambiance()
	super._ready()


func _creer_ambiance() -> void:
	var lecteur := AudioStreamPlayer.new()
	lecteur.name = "AmbianceGrenier"
	var piste := SON_AMBIANCE.duplicate() as AudioStreamMP3
	piste.loop = true
	lecteur.stream = piste
	lecteur.volume_db = -10.0
	add_child(lecteur)
	lecteur.play()


func _draw() -> void:
	draw_texture_rect(FOND_GRENIER, Rect2(0, 0, 1280, 720), false)
