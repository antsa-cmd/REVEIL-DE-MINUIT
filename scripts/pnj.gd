class_name Pnj
extends Interactif
signal dialogue_termine
## Personnage non joueur. Une pression sur E lance son dialogue.
##
## dialogue_id    : dialogue joué par défaut (identifiant dans dialogues.json)
## dialogue_apres : dialogue joué quand le drapeau « drapeau_apres » est posé
##                  (par exemple après la réussite d'un minijeu)

@export var nom_affiche := "PNJ"
@export var dialogue_id := ""
@export var dialogue_apres := ""
@export var drapeau_apres := ""
@export var couleur := Color("E4572E")
@export var se_deplace := false
@export var zone_deplacement := Rect2(220, 430, 850, 180)
@export var vitesse_deplacement := 48.0

var _sprite: AnimatedSprite2D
var _destination := Vector2.ZERO
var _rng := RandomNumberGenerator.new()
var _dialogue_auto_lance := false


func _process(delta: float) -> void:
	_temps += delta
	queue_redraw()
	if is_instance_valid(_sprite) and not _sprite.is_playing():
		_sprite.play()
	if proche:
		if not _dialogue_auto_lance and not Dialogue.actif and not Transition.occupe:
			_dialogue_auto_lance = true
			interagir()
		return
	_dialogue_auto_lance = false
	if se_deplace and not Dialogue.actif and not Transition.occupe:
		if position.distance_to(_destination) < 8.0:
			_choisir_destination()
		position = position.move_toward(_destination, vitesse_deplacement * delta)


func _ready() -> void:
	_rng.randomize()
	_choisir_destination()
	_creer_sprite()


func _choisir_destination() -> void:
	_destination = Vector2(
		_rng.randf_range(zone_deplacement.position.x, zone_deplacement.end.x),
		_rng.randf_range(zone_deplacement.position.y, zone_deplacement.end.y)
	)


func _creer_sprite() -> void:
	var dossier := "Girl"
	if nom_affiche == "Mara":
		dossier = "OldWoman"
	elif nom_affiche == "Noé":
		dossier = "kid"
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("idle")
	frames.set_animation_loop("idle", true)
	frames.set_animation_speed("idle", 2.5)
	for numero in [1, 2]:
		var chemin := "res://images/personnages/npc/%s/%d.png" % [dossier, numero]
		var texture := load(chemin) as Texture2D
		if texture:
			frames.add_frame("idle", texture)
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "SpritePNJ"
	_sprite.sprite_frames = frames
	_sprite.scale = Vector2(3.0, 3.0)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	_sprite.play("idle")


func interagir() -> void:
	var id := dialogue_id
	if dialogue_apres != "" and GameState.a_drapeau(drapeau_apres):
		id = dialogue_apres
	if id != "":
		await Dialogue.jouer(id)
		dialogue_termine.emit()


func _draw() -> void:
	var respiration := sin(_temps * 2.1) * 1.5
	draw_circle(Vector2(0, 12), 20, Color(0.04, 0.05, 0.08, 0.25))
	draw_arc(Vector2.ZERO, 25 + sin(_temps * 2.0) * 1.0, 0, TAU, 40,
		Color(0.91, 0.73, 0.42, 0.48 if proche else 0.18), 2.0)
	_dessiner_texte(nom_affiche, Vector2(0, -39 + respiration))
	_dessiner_invite()
