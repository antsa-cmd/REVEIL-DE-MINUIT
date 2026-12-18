class_name Interactif
extends Area2D
## Objet avec lequel le joueur interagit en appuyant sur E.
## Le signal « active » permet de brancher n'importe quelle action
## (la borne d'un minijeu, par exemple).

signal active
signal proximite_changee(proche: bool)

@export var libelle := "Borne"
@export var image_objet: Texture2D
@export var detourer_fond_blanc := false
@export var taille_image := 69.0

## Vrai quand le joueur est à portée (mis à jour par le joueur).
var proche := false
var _temps := 0.0


func _ready() -> void:
	if not image_objet or not detourer_fond_blanc:
		return
	var sprite := Sprite2D.new()
	sprite.texture = image_objet
	var taille_max := maxi(image_objet.get_width(), image_objet.get_height())
	sprite.scale = Vector2.ONE * (taille_image / float(taille_max))
	var materiau := ShaderMaterial.new()
	materiau.shader = preload("res://shaders/fond_blanc_transparent.gdshader")
	sprite.material = materiau
	add_child(sprite)


func _process(delta: float) -> void:
	_temps += delta
	queue_redraw()


func interagir() -> void:
	active.emit()


func set_proche(valeur: bool) -> void:
	if proche == valeur:
		return
	proche = valeur
	proximite_changee.emit(proche)
	queue_redraw()


func _draw() -> void:
	var pulsation := sin(_temps * 2.4) * 2.0
	draw_circle(Vector2(0, 4), 36 + pulsation, Color(0.91, 0.73, 0.42, 0.10 if not proche else 0.22))
	if image_objet:
		var taille_originale := Vector2(image_objet.get_width(), image_objet.get_height())
		var taille_max := maxi(image_objet.get_width(), image_objet.get_height())
		var taille_affichee := taille_originale * (taille_image / float(taille_max))
		if not detourer_fond_blanc:
			draw_set_transform(Vector2.ZERO, PI / 2.0, Vector2(0.72, 0.72))
			draw_texture_rect(image_objet, Rect2(-48, -48, 96, 96), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if proche and detourer_fond_blanc:
			var rayon_halo := (taille_affichee + Vector2(16, 16)) / 2.0
			draw_set_transform(
				Vector2.ZERO, 0.0, Vector2(rayon_halo.x / 40.0, rayon_halo.y / 40.0)
			)
			draw_arc(
				Vector2.ZERO, 40.0 + pulsation, 0.0, TAU, 48,
				Color(0.91, 0.73, 0.42, 0.68), 2.0
			)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if detourer_fond_blanc:
			var ratio_image := taille_originale.x / taille_originale.y
			var position_texte := Vector2(0, 86) if ratio_image > 1.6 else Vector2(0, -taille_affichee.y / 2.0 - 18.0)
			_dessiner_texte(libelle, position_texte)
			_dessiner_invite(Vector2(taille_affichee.x / 2.0 + 16.0, 0))
		else:
			_dessiner_texte(libelle, Vector2(0, -55))
			_dessiner_invite()
		return
	draw_circle(Vector2(0, 2), 27, Color("201914"))
	draw_rect(Rect2(-21, -14, 42, 34), Color("725A45"))
	draw_rect(Rect2(-21, -14, 42, 34), Color("E8B96B"), false, 2)
	draw_rect(Rect2(-17, -10, 34, 26), Color("956943"))
	draw_rect(Rect2(-21, -20, 42, 8), Color("A77B52"))
	draw_circle(Vector2(0, -2 + pulsation * 0.3), 8, Color("E8B96B"))
	draw_circle(Vector2(0, -2 + pulsation * 0.3), 4, Color("FFF0C2"))
	for rayon in [29.0, 33.0]:
		draw_arc(Vector2.ZERO, rayon + pulsation * 0.25, 0, TAU, 40,
			Color(0.91, 0.73, 0.42, 0.58 if proche else 0.22), 1.5)
	_dessiner_texte(libelle, Vector2(0, -37))
	_dessiner_invite()


func _dessiner_texte(texte: String, position_texte: Vector2) -> void:
	draw_string(ThemeDB.fallback_font, position_texte - Vector2(60, 0), texte,
			HORIZONTAL_ALIGNMENT_CENTER, 120, 18, Color("222E76"))


func _dessiner_invite(position_invite := Vector2(0, -65)) -> void:
	if proche:
		draw_circle(position_invite, 14, Color("172238"))
		draw_arc(position_invite, 14, 0, TAU, 32, Color("E8B96B"), 2)
		draw_string(ThemeDB.fallback_font, position_invite + Vector2(-14, 6), "E",
				HORIZONTAL_ALIGNMENT_CENTER, 28, 18, Color("FFF0C2"))
