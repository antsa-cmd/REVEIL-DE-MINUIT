extends Lieu

const FOND_CHAMBRE := preload("res://images/fond/chambre.png")
const SON_AMBIANCE: AudioStreamMP3 = preload("res://son/chambre.mp3")
const POSITIONS_BOITE := [
	Vector2(980, 90), Vector2(1015, 105), Vector2(980, 135), Vector2(1030, 85),
]
const FICHIER_POSITION_BOITE := "user://position_boite_musique.save"

func _ready() -> void:
	couleur_fond = Color("172238")
	_creer_ambiance()
	if GameState.position_boite_musique.x < 0.0:
		GameState.position_boite_musique = _choisir_position_boite()
	var position_boite := GameState.position_boite_musique
	var boite := get_node("Borne") as Area2D
	boite.position = position_boite
	super._ready()
	_ajouter_obstacle(Vector2(640, 250), Vector2(310, 280)) # lit
	_ajouter_obstacle(Vector2(393, 80), Vector2(110, 92)) # table de chevet gauche
	_ajouter_obstacle(Vector2(887, 80), Vector2(110, 92)) # table de chevet droite
	_ajouter_obstacle(Vector2(125, 545), Vector2(180, 230)) # armoire
	_ajouter_obstacle(Vector2(1200, 500), Vector2(90, 180)) # meuble droit
	_ajouter_obstacle(position_boite, Vector2(50, 50)) # phonographe


func _creer_ambiance() -> void:
	var lecteur := AudioStreamPlayer.new()
	lecteur.name = "AmbianceChambre"
	var piste := SON_AMBIANCE.duplicate() as AudioStreamMP3
	piste.loop = true
	lecteur.stream = piste
	lecteur.volume_db = -10.0
	add_child(lecteur)
	lecteur.play()


func _choisir_position_boite() -> Vector2:
	var sauvegarde := ConfigFile.new()
	var dernier_index := -1
	if sauvegarde.load(FICHIER_POSITION_BOITE) == OK:
		dernier_index = int(sauvegarde.get_value("boite", "position", -1))
	var index := randi_range(0, POSITIONS_BOITE.size() - 2)
	if dernier_index >= 0 and index >= dernier_index:
		index += 1
	sauvegarde.set_value("boite", "position", index)
	sauvegarde.save(FICHIER_POSITION_BOITE)
	return POSITIONS_BOITE[index]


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
