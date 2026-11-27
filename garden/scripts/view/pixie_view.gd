@tool
class_name PixieView
extends Node3D
## Placeholder pixie made only from primitive shapes. Visuals only, with no behavior.
## Each element gets its own color and a small head feature, so the four types read apart
## by silhouette as well as color. The model's front is +Z.

enum Element { EARTH, WATER, WIND, FIRE }

const BODY_COLORS := {
	Element.EARTH: Color(0.80, 0.62, 0.42),
	Element.WATER: Color(0.48, 0.72, 0.96),
	Element.WIND: Color(0.72, 0.92, 0.66),
	Element.FIRE: Color(1.00, 0.62, 0.32),
}

@export var element: Element = Element.WATER:
	set(value):
		element = value
		if is_inside_tree():
			_build()

@export_group("Motion")
@export_range(0.0, 0.3) var bob_height := 0.05
@export_range(0.1, 5.0) var bob_speed := 1.6
@export_range(1.0, 30.0) var flap_speed := 12.0
@export_range(0.0, 1.0) var flap_amount := 0.45

const HOVER_HEIGHT := 0.45

var _pivot: Node3D
var _wings: Array[Node3D] = []
var _time := 0.0


func _ready() -> void:
	# Offset the animation phase by position so pixies side by side don't bob in sync.
	# Deterministic on purpose: the view never touches the sim's random numbers.
	_time = global_position.x * 1.7 + global_position.z * 0.9
	_build()


func _process(delta: float) -> void:
	if _pivot == null:
		return
	_time += delta
	_pivot.position.y = HOVER_HEIGHT + sin(_time * bob_speed) * bob_height
	var flap := sin(_time * flap_speed) * flap_amount
	for wing in _wings:
		var side: float = wing.get_meta("side")
		wing.rotation.z = side * (0.25 + flap)


func _build() -> void:
	if _pivot != null:
		_pivot.queue_free()
	var old_shadow := get_node_or_null("Shadow")
	if old_shadow != null:
		old_shadow.queue_free()
	_wings.clear()

	_pivot = Node3D.new()
	_pivot.name = "Pivot"
	_pivot.position.y = HOVER_HEIGHT
	add_child(_pivot)

	var color: Color = BODY_COLORS[element]

	# Body: a slightly tall egg with a soft rim light and a faint glow.
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = color
	body_mat.roughness = 0.55
	body_mat.rim_enabled = true
	body_mat.rim = 0.6
	body_mat.emission_enabled = true
	body_mat.emission = color
	body_mat.emission_energy_multiplier = 0.15
	_add_mesh(_pivot, _sphere(0.25, 0.52), body_mat, Vector3.ZERO)

	# Eyes with a tiny highlight each.
	var eye_mat := _flat(Color(0.08, 0.07, 0.1))
	var shine_mat := _flat(Color.WHITE, true)
	for side in [-1.0, 1.0]:
		var eye := _add_mesh(_pivot, _sphere(0.045, 0.09), eye_mat, Vector3(side * 0.08, 0.04, 0.215))
		_add_mesh(eye, _sphere(0.014, 0.028), shine_mat, Vector3(0.014, 0.02, 0.036))

	# Wings: thin see-through ovals hinged on the back, flapping up and down.
	var wing_mat := StandardMaterial3D.new()
	wing_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wing_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	wing_mat.albedo_color = Color(1, 1, 1, 0.4)
	wing_mat.emission_enabled = true
	wing_mat.emission = color.lightened(0.5)
	wing_mat.emission_energy_multiplier = 0.4
	wing_mat.roughness = 0.2
	for side in [-1.0, 1.0]:
		var hinge := Node3D.new()
		hinge.position = Vector3(side * 0.08, 0.08, -0.13)
		hinge.set_meta("side", side)
		_pivot.add_child(hinge)
		var wing := _add_mesh(hinge, _sphere(0.5, 1.0), wing_mat, Vector3(side * 0.15, 0.05, -0.04))
		wing.scale = Vector3(0.3, 0.2, 0.012)
		wing.rotation.y = side * 0.35
		_wings.append(hinge)

	_add_head_feature(color)

	# Soft round shadow on the ground, so the pixie reads as floating.
	var shadow_mat := _flat(Color(0, 0, 0, 0.22), true)
	shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var shadow_mesh := CylinderMesh.new()
	shadow_mesh.top_radius = 0.2
	shadow_mesh.bottom_radius = 0.2
	shadow_mesh.height = 0.002
	var shadow := _add_mesh(self, shadow_mesh, shadow_mat, Vector3(0, 0.005, 0))
	shadow.name = "Shadow"
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _add_head_feature(color: Color) -> void:
	match element:
		Element.EARTH:
			# A little sprout: short stem and one leaf.
			var green := _lit(Color(0.42, 0.68, 0.32))
			_add_mesh(_pivot, _cylinder(0.012, 0.012, 0.08), green, Vector3(0, 0.29, 0))
			var leaf := _add_mesh(_pivot, _sphere(0.5, 1.0), green, Vector3(0.03, 0.34, 0))
			leaf.scale = Vector3(0.12, 0.025, 0.07)
			leaf.rotation.z = 0.5
		Element.WATER:
			# A droplet: round bottom, pointed top.
			var drop := _lit(color.lightened(0.35), 0.3)
			_add_mesh(_pivot, _sphere(0.055, 0.11), drop, Vector3(0, 0.31, 0))
			_add_mesh(_pivot, _cylinder(0.0, 0.052, 0.09), drop, Vector3(0, 0.375, 0))
		Element.WIND:
			# Two springy antennae with round tips.
			var stalk := _lit(color.darkened(0.25))
			for side in [-1.0, 1.0]:
				var antenna := _add_mesh(_pivot, _cylinder(0.008, 0.008, 0.16), stalk, Vector3(side * 0.045, 0.32, 0))
				antenna.rotation.z = -side * 0.4
				_add_mesh(_pivot, _sphere(0.026, 0.052), _lit(color.lightened(0.3), 0.3), Vector3(side * 0.08, 0.4, 0))
		Element.FIRE:
			# A small flame: an orange cone with a yellow core.
			_add_mesh(_pivot, _cylinder(0.0, 0.07, 0.18), _lit(Color(1.0, 0.45, 0.15), 1.2), Vector3(0, 0.33, 0))
			_add_mesh(_pivot, _cylinder(0.0, 0.04, 0.11), _lit(Color(1.0, 0.85, 0.3), 1.6), Vector3(0, 0.31, 0.02))


func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	# The round blob under the pixie is its shadow, so the meshes cast none.
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _sphere(radius: float, height: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = height
	return m


func _cylinder(top: float, bottom: float, height: float) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = height
	return m


func _lit(color: Color, glow := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.6
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = glow
	return m


func _flat(color: Color, unshaded := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.3
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m
