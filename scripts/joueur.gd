class_name Joueur
extends CharacterBody2D
## Personnage contrôlé par le joueur (vue de dessus).
## Déplacement : flèches ou ZQSD. Interaction : E, Espace ou Entrée.
## Le personnage est dessiné en couches et animé selon son déplacement.

@export var vitesse := 240.0
@export var couleur := Color("34485C")

var _direction := Vector2.DOWN
var _pas := 0.0
var _sprite: AnimatedSprite2D
var _animation_actuelle := ""


func _ready() -> void:
	add_to_group("joueur")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var zone: Area2D = $ZoneInteraction
	zone.area_entered.connect(_on_zone_area_entered)
	zone.area_exited.connect(_on_zone_area_exited)
	_creer_sprite()


func _physics_process(_delta: float) -> void:
	if Dialogue.actif or Transition.occupe:
		velocity = Vector2.ZERO
	else:
		velocity = Input.get_vector("gauche", "droite", "haut", "bas") * vitesse
		if velocity.length_squared() > 1.0:
			_direction = velocity.normalized()
	move_and_slide()
	if velocity.length_squared() > 1.0:
		_pas += _delta * 11.0
		_actualiser_sprite(true)
	else:
		_pas = 0.0
		_actualiser_sprite(false)
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if Dialogue.actif or Transition.occupe:
		return
	if event.is_action_pressed("interagir"):
		var zone: Area2D = $ZoneInteraction
		for cible in zone.get_overlapping_areas():
			if cible.has_method("interagir"):
				get_viewport().set_input_as_handled()
				cible.interagir()
				return


func _on_zone_area_entered(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(true)


func _on_zone_area_exited(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(false)


func _draw() -> void:
	var ombre := Color(0.04, 0.06, 0.09, 0.32)
	_dessiner_ovale(Vector2(0, 13), Vector2(20, 8), ombre)
	draw_arc(Vector2.ZERO, 26, 0, TAU, 40, Color(0.91, 0.73, 0.42, 0.34), 1.5)


func _creer_sprite() -> void:
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "SpritePersonnage"
	_sprite.position = Vector2(0, -1)
	_sprite.scale = Vector2(3.0, 3.0)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var images := {
		"face": ["hero1.png", "hero9.png"],
		"dos": ["hero10.png", "hero12.png"],
		"profil": ["hero2.png", "hero15.png"],
	}
	var cadres := SpriteFrames.new()
	cadres.remove_animation("default")
	for animation in images:
		cadres.add_animation(animation)
		cadres.set_animation_loop(animation, true)
		cadres.set_animation_speed(animation, 5.0)
		for fichier in images[animation]:
			var texture := load("res://images/personnages/player/" + str(fichier)) as Texture2D
			if texture:
				cadres.add_frame(animation, texture)
	_sprite.sprite_frames = cadres
	add_child(_sprite)
	_sprite.play("face")


func _actualiser_sprite(en_marche: bool) -> void:
	var animation := "face"
	if absf(_direction.x) > absf(_direction.y):
		animation = "profil"
		_sprite.flip_h = _direction.x > 0.0
	else:
		_sprite.flip_h = false
		animation = "face" if _direction.y >= 0.0 else "dos"
	if animation != _animation_actuelle:
		_animation_actuelle = animation
		_sprite.play(animation)
	if en_marche:
		if not _sprite.is_playing():
			_sprite.play(animation)
	else:
		_sprite.stop()
		_sprite.frame = 0


func _dessiner_ovale(centre: Vector2, rayons: Vector2, teinte: Color) -> void:
	var points := PackedVector2Array()
	for i in range(20):
		var angle := TAU * float(i) / 20.0
		points.append(centre + Vector2(cos(angle) * rayons.x, sin(angle) * rayons.y))
	draw_colored_polygon(points, teinte)
