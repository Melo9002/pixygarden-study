extends SceneTree
## Builds res://scenes/gardens/riverside.tscn from Kenney Nature Kit pieces and primitives.
## Layout is my own: a stream leaves a lake in the distance, winds across a raised meadow
## slab and spills off its front edge. Tall forest frames the sides, misty hills fill the back.
## Scatter uses a fixed seed, so every run builds the same scene.
##
## Run:  godot --headless --path garden --script res://scripts/tools/build_riverside.gd

const KIT := "res://assets/kenney/nature-kit/Models/GLTF format/"
const MOTE := "res://assets/kenney/particle-pack/PNG (Transparent)/light_01.png"
const OUT := "res://scenes/gardens/riverside.tscn"
const PIXIE := preload("res://scripts/view/pixie_view.gd")
const KIT_MATERIALS := preload("res://scripts/view/kit_materials.gd")
const TS := 2.0  # metres per tile (Nature Kit tiles are 1 m, scaled up)

# Stage grid: columns 0..W-1 (x, left to right), rows 0..D-1 (z, back to front).
# Terrain carries on behind and beside the stage; the front edge is the slab's cut.
const W := 11
const D := 8
const SIDE := 9      # terrain columns beyond the stage on each side
const BACK := 12     # terrain rows behind the stage
const LAKE_ROW := -BACK - 1

const GROUND_Y := -0.05 * TS  # top of a grass tile

var rng := RandomNumberGenerator.new()
var scene_root: Node3D
var groups := {}
var river := {}  # Vector2i -> [model, quarter turns]
var kit := KIT_MATERIALS.new()  # used only to compute graded colors for our own meshes


func _initialize() -> void:
	rng.seed = 20261126
	scene_root = Node3D.new()
	scene_root.name = "Riverside"
	scene_root.set_script(KIT_MATERIALS)
	for g in ["Ground", "River", "Hills", "Forest", "Plants", "Rocks", "Props", "Pixies", "Effects"]:
		var n := Node3D.new()
		n.name = g
		_add(scene_root, n)
		groups[g] = n

	_plan_river()
	_environment()
	_ground()
	_slab()
	_river()
	_hills()
	_forest()
	_meadow()
	_motes()
	_pixies()
	_camera()

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT.get_base_dir()))
	var packed := PackedScene.new()
	var err := packed.pack(scene_root)
	if err == OK:
		err = ResourceSaver.save(packed, OUT)
	print("saved ", OUT, " -> ", error_string(err))
	scene_root.free()
	kit.free()
	quit()


# --- helpers ---------------------------------------------------------------------------

func _add(parent: Node, child: Node) -> void:
	parent.add_child(child)
	child.owner = scene_root


func _cell(c: Vector2i) -> Vector3:
	return Vector3((c.x - (W - 1) / 2.0) * TS, 0, (c.y - (D - 1) / 2.0) * TS)


func _front_z() -> float:
	return _cell(Vector2i(0, D - 1)).z + TS / 2


func _model(group: String, model: String, pos: Vector3, yaw := 0.0, scale := 1.0) -> Node3D:
	var n: Node3D = load(KIT + model + ".glb").instantiate()
	n.position = pos
	n.rotation.y = yaw
	n.scale = Vector3.ONE * TS * scale
	_add(groups[group], n)
	return n


func _mesh(group: String, mesh: Mesh, color: Color, pos: Vector3, scale := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.95
	mi.material_override = m
	mi.position = pos
	mi.scale = scale
	_add(groups[group], mi)
	return mi


func _jitter(c: Vector2i, amount := 0.35) -> Vector3:
	return _cell(c) + Vector3(rng.randf_range(-amount, amount), 0, rng.randf_range(-amount, amount)) * TS


func _pick(list: Array) -> String:
	return list[rng.randi_range(0, list.size() - 1)]


func _near_river(c: Vector2i, reach := 1) -> bool:
	for dx in range(-reach, reach + 1):
		for dy in range(-reach, reach + 1):
			if river.has(c + Vector2i(dx, dy)):
				return true
	return false


func _on_stage(c: Vector2i) -> bool:
	return c.x >= 0 and c.x < W and c.y >= 0 and c.y < D


## The grass color the kit's tiles end up with after grading, for our own meshes to match.
func _grass_color() -> Color:
	var kit_grass := Color(0.4523, 0.9295, 0.8659)
	return Color.from_hsv(kit.green_hue, kit_grass.s * kit.green_saturation, kit_grass.v * kit.green_value)


# --- river -----------------------------------------------------------------------------

func _plan_river() -> void:
	# Straight: joins N-S at 0 turns. Bend: joins E-S at 0 turns. Each quarter turn maps S->E->N->W.
	for y in range(LAKE_ROW + 1, 2):
		river[Vector2i(3, y)] = ["ground_riverStraight", 0]
	river[Vector2i(3, 2)] = ["ground_riverBend", 1]      # N-E
	river[Vector2i(4, 2)] = ["ground_riverStraight", 1]  # E-W
	river[Vector2i(5, 2)] = ["ground_riverStraight", 1]
	river[Vector2i(6, 2)] = ["ground_riverBend", 3]      # W-S
	river[Vector2i(6, 3)] = ["ground_riverStraight", 0]
	river[Vector2i(6, 4)] = ["ground_riverStraight", 0]
	river[Vector2i(6, 5)] = ["ground_riverBend", 1]      # N-E
	river[Vector2i(7, 5)] = ["ground_riverStraight", 1]
	river[Vector2i(8, 5)] = ["ground_riverBend", 3]      # W-S
	river[Vector2i(8, 6)] = ["ground_riverStraight", 0]
	river[Vector2i(8, 7)] = ["ground_riverStraight", 0]  # spills off the front edge


func _river() -> void:
	for c in river:
		var t: Array = river[c]
		_model("River", t[0], _cell(c), t[1] * PI / 2)
	for c in [Vector2i(5, 2), Vector2i(6, 4), Vector2i(3, -3)]:
		_model("River", _pick(["lily_large", "lily_small"]), _jitter(c, 0.15) + Vector3(0, -0.08, 0), rng.randf() * TAU)
	_model("Props", "bridge_wood", _cell(Vector2i(6, 3)))

	# The lake: a long strip of still water far behind the stage.
	var lake := PlaneMesh.new()
	lake.size = Vector2((W + SIDE * 2 + 40) * TS, 6 * TS)
	_mesh("River", lake, kit.water_color.darkened(0.1), Vector3(0, -0.15, _cell(Vector2i(0, LAKE_ROW)).z - 2 * TS))

	# Where the stream leaves the slab, a thin sheet of water runs down the soil face.
	var fall := BoxMesh.new()
	fall.size = Vector3(TS * 0.62, 3.0, 0.06)
	var sheet := _mesh("River", fall, kit.water_color.lightened(0.15), Vector3(_cell(Vector2i(8, 0)).x, -1.6, _front_z() + 0.04))
	var mat: StandardMaterial3D = sheet.material_override
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.8
	mat.emission_enabled = true
	mat.emission = kit.water_color
	mat.emission_energy_multiplier = 0.25


# --- world -----------------------------------------------------------------------------

func _environment() -> void:
	# Overcast and misty: soft lavender sky, weak sun, depth fog that layers the distance.
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.58, 0.58, 0.68)
	sky_mat.sky_horizon_color = Color(0.78, 0.77, 0.84)
	sky_mat.ground_horizon_color = Color(0.78, 0.77, 0.84)
	sky_mat.ground_bottom_color = Color(0.4, 0.42, 0.42)
	sky_mat.sun_angle_max = 1.0
	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color(0.74, 0.74, 0.8)
	env.fog_depth_begin = 8.0
	env.fog_depth_end = 120.0
	env.fog_depth_curve = 1.4
	env.fog_density = 0.92
	env.fog_sky_affect = 0.6
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.05
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.05
	env.adjustment_saturation = 0.9
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = env
	_add(scene_root, we)

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation = Vector3(deg_to_rad(-55), deg_to_rad(25), 0)
	sun.light_color = Color(0.96, 0.94, 1.0)
	sun.light_energy = 0.55
	sun.shadow_enabled = true
	sun.shadow_blur = 2.5
	sun.directional_shadow_max_distance = 70.0
	_add(scene_root, sun)


func _ground() -> void:
	for x in range(-SIDE, W + SIDE):
		for y in range(LAKE_ROW + 1, D):
			var c := Vector2i(x, y)
			if not river.has(c):
				_model("Ground", "ground_grass", _cell(c))


func _slab() -> void:
	# The meadow is a cut slab: dark soil under the front edge, a grass fringe along the lip.
	var width := (W + SIDE * 2) * TS
	var soil := BoxMesh.new()
	soil.size = Vector3(width, 3.2, TS)
	# Top sits under the stream bed, so it never shows through the water or flickers with the grass.
	_mesh("Ground", soil, Color(0.2, 0.16, 0.14), Vector3(0, GROUND_Y - 0.15 - 1.6, _front_z() - TS / 2))
	var root_band := BoxMesh.new()
	root_band.size = Vector3(width, 0.35, 0.05)
	_mesh("Ground", root_band, _grass_color().darkened(0.45), Vector3(0, GROUND_Y - 0.17, _front_z() + 0.01))
	var x := -width / 2
	while x < width / 2:
		var fringe := _model("Ground", _pick(["grass", "grass_leafs"]), Vector3(x, GROUND_Y - 0.12, _front_z() - 0.05), rng.randf() * TAU, 0.7)
		fringe.rotation.x = 0.5  # leaning out over the edge
		x += rng.randf_range(0.25, 0.45)


func _hills() -> void:
	var grass := _grass_color()
	var dome := SphereMesh.new()
	dome.radial_segments = 24
	dome.rings = 12
	# Rolling mounds on the terrain behind and beside the stage.
	var mounds := [
		[Vector2i(-4, -1), Vector3(9, 2.2, 7)], [Vector2i(13, 0), Vector3(10, 2.6, 8)],
		[Vector2i(0, -6), Vector3(12, 3.0, 8)], [Vector2i(9, -5), Vector3(11, 2.4, 9)],
		[Vector2i(-6, -8), Vector3(14, 3.6, 10)], [Vector2i(14, -9), Vector3(14, 3.4, 10)],
		[Vector2i(1, 1), Vector3(5, 0.9, 4)], [Vector2i(10, 2), Vector3(6, 1.1, 5)],
	]
	for m in mounds:
		var size: Vector3 = m[1]
		_mesh("Hills", dome, grass.darkened(rng.randf_range(0.0, 0.1)), _cell(m[0]) + Vector3(0, -size.y * 0.45, 0), size)
	# Far hills in two misty layers: wide, soft domes that the fog turns to lavender.
	var layers := [[-50.0, 26.0, 18.0, 8], [-85.0, 48.0, 34.0, 7]]
	for layer in layers:
		var count: int = layer[3]
		for i in count:
			var x := lerpf(-110.0, 110.0, (i + rng.randf_range(-0.25, 0.25)) / float(count - 1))
			var size := Vector3(layer[1] * rng.randf_range(0.7, 1.3), layer[2] * rng.randf_range(0.6, 1.2), layer[1] * 0.5)
			_mesh("Hills", dome, Color(0.36, 0.42, 0.38), Vector3(x, -size.y * 0.25, layer[0] + rng.randf_range(-8, 8)), size)


func _forest() -> void:
	var tall := ["tree_thin_dark", "tree_tall_dark", "tree_thin", "tree_tall", "tree_pineTallA_detailed", "tree_pineTallB_detailed", "tree_pineTallD_detailed"]
	for x in range(-SIDE, W + SIDE):
		for y in range(LAKE_ROW + 1, D):
			var c := Vector2i(x, y)
			if _on_stage(c) or _near_river(c):
				continue
			var side := x < 0 or x >= W
			var back_belt := y <= -6
			var chance := 0.0
			if side:
				chance = 0.75
			elif back_belt:
				chance = 0.35
			elif y < 0:
				chance = 0.12
			for i in (2 if side else 1):
				if rng.randf() < chance:
					_model("Forest", _pick(tall), _jitter(c, 0.45), rng.randf() * TAU, rng.randf_range(1.7, 2.6))


func _meadow() -> void:
	var grasses := ["grass", "grass_large", "grass_leafs", "grass_leafsLarge"]
	var flowers := ["flower_purpleA", "flower_purpleB", "flower_yellowA", "flower_redA"]
	for x in range(-SIDE, W + SIDE):
		for y in range(LAKE_ROW + 1, D):
			var c := Vector2i(x, y)
			if river.has(c):
				continue
			var stage := _on_stage(c)
			for i in rng.randi_range(1, 3) if stage else rng.randi_range(0, 1):
				_model("Plants", _pick(grasses), _jitter(c, 0.45), rng.randf() * TAU, rng.randf_range(1.0, 1.5))
			if not stage:
				continue
			if _near_river(c) and rng.randf() < 0.35:
				_model("Rocks", _pick(["rock_smallA", "rock_smallC", "rock_smallFlatA", "stone_smallB"]), _jitter(c), rng.randf() * TAU)
			if rng.randf() < 0.14:
				var f := _pick(flowers)
				for i in rng.randi_range(2, 3):
					_model("Plants", f, _jitter(c, 0.3), rng.randf() * TAU)
			if rng.randf() < 0.06:
				_model("Plants", _pick(["mushroom_tanGroup", "mushroom_redGroup"]), _jitter(c), rng.randf() * TAU)
	# A few landmarks of my own.
	_model("Props", "log_large", _cell(Vector2i(2, 4)), 0.4)
	_model("Props", "stump_oldTall", _cell(Vector2i(10, 4)), 0.0)
	_model("Rocks", "rock_largeB", _cell(Vector2i(1, 1)), 1.2)
	_model("Forest", "tree_tall_dark", _cell(Vector2i(0, 0)), 0.3, 2.4)
	_model("Forest", "tree_thin_dark", _cell(Vector2i(10, 1)), 1.1, 2.2)


func _motes() -> void:
	# Soft lights drifting over the meadow.
	var p := GPUParticles3D.new()
	p.name = "Motes"
	p.amount = 36
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.position = Vector3(0, 1.8, 0)
	p.visibility_aabb = AABB(Vector3(-16, -3, -12), Vector3(32, 8, 24))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(W * TS / 2, 1.3, D * TS / 2)
	pm.gravity = Vector3.ZERO
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 180.0
	pm.initial_velocity_min = 0.05
	pm.initial_velocity_max = 0.25
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.4
	pm.turbulence_noise_scale = 4.0
	pm.scale_min = 0.6
	pm.scale_max = 1.2
	var tints := Gradient.new()
	tints.set_color(0, Color(1.0, 0.8, 0.95))
	tints.set_color(1, Color(0.8, 1.0, 0.9))
	tints.add_point(0.5, Color(1.0, 1.0, 0.85))
	var tint_tex := GradientTexture1D.new()
	tint_tex.gradient = tints
	pm.color_initial_ramp = tint_tex
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0))
	fade.set_color(1, Color(1, 1, 1, 0))
	fade.add_point(0.3, Color(1, 1, 1, 0.9))
	fade.add_point(0.7, Color(1, 1, 1, 0.9))
	var fade_tex := GradientTexture1D.new()
	fade_tex.gradient = fade
	pm.color_ramp = fade_tex
	p.process_material = pm
	var quad := QuadMesh.new()
	quad.size = Vector2(0.35, 0.35)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = load(MOTE)
	quad.material = mat
	p.draw_pass_1 = quad
	_add(groups["Effects"], p)


func _pixies() -> void:
	var spots := [
		[Vector2i(2, 5), 0],  # earth, by the log
		[Vector2i(5, 3), 1],  # water, at the river bend
		[Vector2i(4, 6), 2],  # wind, in the open meadow
		[Vector2i(9, 3), 3],  # fire, near the stump
	]
	for s in spots:
		var p := Node3D.new()
		p.set_script(PIXIE)
		p.name = ["Earth", "Water", "Wind", "Fire"][s[1]]
		p.set("element", s[1])
		p.position = _cell(s[0]) + Vector3(0.3, 0, 0.2)
		p.rotation.y = rng.randf_range(-0.4, 0.4)
		p.scale = Vector3.ONE * 1.6
		_add(groups["Pixies"], p)


func _camera() -> void:
	# Low, near eye level, looking across the slab: the front edge sits at the bottom of frame.
	var cam := Camera3D.new()
	cam.name = "Camera3D"
	cam.fov = 50.0
	cam.position = Vector3(0, 3.4, _front_z() + 7.0)
	cam.rotation = Vector3(deg_to_rad(-11), 0, 0)
	cam.current = true
	_add(scene_root, cam)
