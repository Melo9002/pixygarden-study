@tool
class_name KitMaterials
extends Node3D
## Put this on the root of a scene built from Kenney Nature Kit models.
## The kit's glTF materials import as fully metallic, which makes them mirror the sky and look
## washed out. On ready, this swaps every kit material for a matte copy and grades the kit's
## bright mint palette toward the scene's own. Copies are shared: one material per color.

## The kit's greens lean mint/teal: saturated colors in this hue band count as "green".
const TEAL_HUE_MIN := 0.40
const TEAL_HUE_MAX := 0.56
const GREEN_MIN_SATURATION := 0.3
## Pale cyan in the same band is the kit's water.
const WATER_MIN_SATURATION := 0.12

@export var grade := true:
	set(value):
		grade = value
		_refresh()
@export_range(0.0, 1.0) var green_hue := 0.27:
	set(value):
		green_hue = value
		_refresh()
@export_range(0.0, 2.0) var green_saturation := 0.62:
	set(value):
		green_saturation = value
		_refresh()
@export_range(0.0, 2.0) var green_value := 0.62:
	set(value):
		green_value = value
		_refresh()
@export var water_color := Color(0.38, 0.52, 0.62):
	set(value):
		water_color = value
		_refresh()
## Applied to every other kit color (wood, rock, flowers).
@export_range(0.0, 2.0) var brightness := 0.66:
	set(value):
		brightness = value
		_refresh()
@export_range(0.0, 2.0) var saturation := 0.8:
	set(value):
		saturation = value
		_refresh()

## The kit's pinkish tan (tree trunks, logs, bridges, river banks) gets pulled toward brown.
@export_range(0.0, 1.0) var wood_hue := 0.07:
	set(value):
		wood_hue = value
		_refresh()

var _cache := {}


func _ready() -> void:
	_refresh()


func _refresh() -> void:
	if not is_inside_tree():
		return
	_cache.clear()
	_walk(self)


func _walk(n: Node) -> void:
	if n is MeshInstance3D and n.mesh != null:
		for i in n.mesh.get_surface_count():
			var src = n.mesh.surface_get_material(i)
			if src is BaseMaterial3D and src.metallic > 0.5:
				# Only the kit's imported materials are metallic; our own meshes are left alone.
				n.set_surface_override_material(i, _matte(src))
	for c in n.get_children():
		_walk(c)


func _matte(src: BaseMaterial3D) -> StandardMaterial3D:
	var color := src.albedo_color
	if grade:
		var teal := color.h > TEAL_HUE_MIN and color.h < TEAL_HUE_MAX
		if teal and color.s > GREEN_MIN_SATURATION:
			color = Color.from_hsv(green_hue, color.s * green_saturation, color.v * green_value, color.a)
		elif teal and color.s > WATER_MIN_SATURATION:
			color = Color(water_color, color.a)
		elif _is_wood(color):
			color = Color.from_hsv(wood_hue, color.s * 1.1, color.v * brightness * 0.75, color.a)
		else:
			color = Color.from_hsv(color.h, color.s * saturation, color.v * brightness, color.a)
	var key := color.to_html()
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.albedo_texture = src.albedo_texture
	m.metallic = 0.0
	m.roughness = 0.95
	m.transparency = src.transparency
	_cache[key] = m
	return m


func _is_wood(c: Color) -> bool:
	return (c.h < 0.1 or c.h > 0.95) and c.s > 0.2 and c.s < 0.5 and c.v > 0.6
