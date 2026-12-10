extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const WILDLIFE_SCRIPT = preload("res://scripts/wildlife.gd")
const WEATHER_SCRIPT = preload("res://scripts/weather.gd")
const WIND_SHADER = preload("res://shaders/wind.gdshader")
const RIVER_WATER_SHADER = preload("res://shaders/river_water.gdshader")

var world_environment: Environment
var sun_light: DirectionalLight3D
var day_clock := 0.0
const DAY_LENGTH := 300.0

func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_puddles()
	_build_mountains()
	_build_cave()
	_build_river()
	_build_forest()
	_build_ground_cover()
	_build_forest_floor_detail()
	_build_rock_scatter()
	_build_resources()
	_spawn_player()
	_spawn_wildlife()
	_spawn_berries()
	_build_weather()

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.12, 0.27, 0.48)
	sky_material.sky_horizon_color = Color(0.66, 0.76, 0.82)
	sky_material.ground_bottom_color = Color(0.08, 0.11, 0.08)
	sky_material.ground_horizon_color = Color(0.30, 0.38, 0.29)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.62, 0.70, 0.76)
	environment.ambient_light_energy = 0.7
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.56, 0.66, 0.69)
	environment.fog_density = 0.006
	environment.fog_sky_affect = 0.35
	world_environment = environment
	world_env.name = "WorldEnvironment"
	world_env.environment = environment
	add_child(world_env)

	sun_light = DirectionalLight3D.new()
	sun_light.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun_light.light_energy = 1.15
	sun_light.shadow_enabled = true
	sun_light.directional_shadow_max_distance = 90.0
	add_child(sun_light)

func _process(delta: float) -> void:
	day_clock = fmod(day_clock + delta, DAY_LENGTH)
	var phase := day_clock / DAY_LENGTH * TAU
	var daylight := maxf(0.0, sin(phase - PI * 0.25))
	sun_light.rotation_degrees.x = -20.0 - sin(phase) * 65.0
	sun_light.rotation_degrees.y = -32.0 + cos(phase) * 18.0
	sun_light.light_energy = 0.08 + daylight * 1.15
	world_environment.ambient_light_energy = 0.18 + daylight * 0.52
	world_environment.fog_light_color = Color(0.20, 0.27, 0.34).lerp(Color(0.62, 0.72, 0.74), daylight)

func _terrain_height(x: float, z: float) -> float:
	var broad_hills := sin(x * 0.045) * 1.35 + cos(z * 0.052) * 1.1
	var rolling_ground := sin((x + z) * 0.085) * 0.42 + cos((x - z) * 0.07) * 0.32
	var river_cut := exp(-pow((x - 24.0) / 6.0, 2.0)) * 1.45
	return broad_hills + rolling_ground - river_cut

func _build_ground() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var divisions := 90
	var step := 2.0
	for z_index in range(divisions):
		for x_index in range(divisions):
			var x0 := -90.0 + float(x_index) * step
			var x1 := x0 + step
			var z0 := -90.0 + float(z_index) * step
			var z1 := z0 + step
			var p00 := Vector3(x0, _terrain_height(x0, z0), z0)
			var p10 := Vector3(x1, _terrain_height(x1, z0), z0)
			var p01 := Vector3(x0, _terrain_height(x0, z1), z1)
			var p11 := Vector3(x1, _terrain_height(x1, z1), z1)
			surface.add_vertex(p00)
			surface.add_vertex(p01)
			surface.add_vertex(p10)
			surface.add_vertex(p10)
			surface.add_vertex(p01)
			surface.add_vertex(p11)
	surface.generate_normals()
	var terrain_mesh := surface.commit()
	var terrain := MeshInstance3D.new()
	terrain.name = "UnevenForestTerrain"
	terrain.add_to_group("weather_wettable")
	terrain.mesh = terrain_mesh
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.23, 0.34, 0.18)
	ground_material.roughness = 1.0
	ground_material.vertex_color_use_as_albedo = false
	terrain.material_override = ground_material
	add_child(terrain)

	var ground_body := StaticBody3D.new()
	ground_body.name = "TerrainCollision"
	var collision := CollisionShape3D.new()
	var collision_mesh := ConcavePolygonShape3D.new()
	collision_mesh.set_faces(terrain_mesh.get_faces())
	collision.shape = collision_mesh
	ground_body.add_child(collision)
	add_child(ground_body)


func _build_puddles() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7112026
	var puddle_mesh := SphereMesh.new()
	puddle_mesh.radius = 1.0
	puddle_mesh.height = 0.06
	puddle_mesh.radial_segments = 16
	puddle_mesh.rings = 4
	var puddle_material := StandardMaterial3D.new()
	puddle_material.albedo_color = Color(0.16, 0.27, 0.31, 0.72)
	puddle_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	puddle_material.roughness = 0.12
	puddle_material.metallic = 0.12
	for i in range(24):
		var x := rng.randf_range(-78.0, 78.0)
		var z := rng.randf_range(-78.0, 78.0)
		if absf(x - 24.0) < 8.0 or Vector2(x, z).length() < 10.0:
			x -= 16.0
		var puddle := MeshInstance3D.new()
		puddle.name = "RainPuddle_%02d" % i
		puddle.add_to_group("rain_puddles")
		puddle.mesh = puddle_mesh
		puddle.material_override = puddle_material
		puddle.scale = Vector3(rng.randf_range(0.65, 1.5), 1.0, rng.randf_range(0.55, 1.2))
		puddle.position = Vector3(x, _terrain_height(x, z) + 0.045, z)
		puddle.visible = false
		add_child(puddle)

func _build_mountains() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4182
	var rock_palette := [
		Color(0.16, 0.20, 0.20),
		Color(0.22, 0.25, 0.24),
		Color(0.29, 0.30, 0.27),
		Color(0.34, 0.34, 0.30)
	]

	for mountain_index in range(12):
		var mountain := Node3D.new()
		mountain.name = "DistantMountain_%02d" % mountain_index
		var mountain_x := rng.randf_range(-112.0, 112.0)
		var mountain_z := rng.randf_range(-112.0, 112.0)
		mountain.position = Vector3(mountain_x, 0.0, mountain_z)
		mountain.rotation.y = rng.randf_range(0.0, TAU)

		var width := rng.randf_range(13.0, 21.0)
		var height := rng.randf_range(25.0, 42.0)
		var depth := rng.randf_range(12.0, 19.0)
		var stone: Color = rock_palette[rng.randi_range(0, rock_palette.size() - 1)]

		# Broad irregular massif forms the mountain's lower silhouette.
		var massif := MeshInstance3D.new()
		var massif_mesh := SphereMesh.new()
		massif_mesh.radial_segments = 9
		massif_mesh.rings = 5
		massif_mesh.radius = 1.0
		massif_mesh.height = 1.7
		massif.mesh = massif_mesh
		massif.position.y = height * 0.25
		massif.scale = Vector3(width, height * 0.42, depth)
		massif.material_override = _make_rock_material(stone)
		mountain.add_child(massif)

		# Several angular shoulders prevent the range reading as a row of cones.
		for shoulder_index in range(3):
			var shoulder := MeshInstance3D.new()
			var shoulder_mesh := SphereMesh.new()
			shoulder_mesh.radial_segments = 7
			shoulder_mesh.rings = 4
			shoulder_mesh.radius = 1.0
			shoulder_mesh.height = 1.4
			shoulder.mesh = shoulder_mesh
			var shoulder_angle := float(shoulder_index) * TAU / 3.0 + rng.randf_range(-0.25, 0.25)
			var shoulder_size := rng.randf_range(0.42, 0.68)
			shoulder.position = Vector3(cos(shoulder_angle) * width * 0.48, height * rng.randf_range(0.28, 0.43), sin(shoulder_angle) * depth * 0.48)
			shoulder.scale = Vector3(width * shoulder_size, height * shoulder_size * 0.72, depth * shoulder_size)
			shoulder.material_override = _make_rock_material(stone.lightened(rng.randf_range(-0.04, 0.08)))
			mountain.add_child(shoulder)

		# A faceted summit gives each mountain a distinct high point.
		var summit := MeshInstance3D.new()
		var summit_mesh := ConeMesh.new()
		summit_mesh.bottom_radius = rng.randf_range(5.0, 8.5)
		summit_mesh.top_radius = rng.randf_range(0.15, 0.65)
		summit_mesh.height = height * rng.randf_range(0.48, 0.66)
		summit_mesh.radial_segments = 7
		summit.mesh = summit_mesh
		summit.position.y = height * 0.55
		summit.rotation.y = rng.randf_range(0.0, TAU)
		summit.material_override = _make_rock_material(stone.darkened(0.08))
		mountain.add_child(summit)

		add_child(mountain)


func _make_rock_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.96
	material.metallic = 0.0
	return material


func _build_cave() -> void:
	var cave_x := -52.0
	var cave_z := 34.0
	var floor_y := _terrain_height(cave_x, cave_z)
	var cave_root := Node3D.new()
	cave_root.name = "RockyCave"
	cave_root.position = Vector3(cave_x, floor_y, cave_z)
	add_child(cave_root)

	var dark_material := StandardMaterial3D.new()
	dark_material.albedo_color = Color(0.012, 0.018, 0.016)
	dark_material.roughness = 1.0
	var interior := MeshInstance3D.new()
	interior.name = "CaveDarkness"
	var interior_mesh := SphereMesh.new()
	interior_mesh.radius = 1.0
	interior_mesh.height = 2.0
	interior.mesh = interior_mesh
	interior.scale = Vector3(4.0, 2.8, 8.0)
	interior.position = Vector3(0.0, 1.7, 5.5)
	interior.material_override = dark_material
	cave_root.add_child(interior)

	var rock_material := StandardMaterial3D.new()
	rock_material.albedo_color = Color(0.22, 0.24, 0.22)
	rock_material.roughness = 1.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 51234
	var rock_positions := [
		Vector3(-3.2, 1.0, 0.0), Vector3(3.2, 1.0, 0.0),
		Vector3(-2.4, 2.5, 0.0), Vector3(0.0, 3.2, 0.0),
		Vector3(2.4, 2.5, 0.0), Vector3(-4.2, 0.4, 2.0),
		Vector3(4.2, 0.4, 2.0)
	]
	for rock_position in rock_positions:
		var rock := MeshInstance3D.new()
		var rock_mesh := SphereMesh.new()
		rock_mesh.radius = rng.randf_range(1.0, 1.7)
		rock_mesh.height = rock_mesh.radius * 1.7
		rock.mesh = rock_mesh
		rock.position = rock_position
		rock.scale = Vector3(rng.randf_range(0.85, 1.25), 1.0, 1.0)
		rock.material_override = rock_material
		cave_root.add_child(rock)

	var floor := MeshInstance3D.new()
	floor.name = "CaveFloor"
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(7.0, 18.0)
	floor.mesh = floor_mesh
	floor.position = Vector3(0.0, 0.04, 7.0)
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.16, 0.17, 0.15)
	floor_material.roughness = 1.0
	floor.material_override = floor_material
	cave_root.add_child(floor)

	var cave_light := OmniLight3D.new()
	cave_light.name = "CaveAmbientGlow"
	cave_light.position = Vector3(0.0, 2.0, 7.0)
	cave_light.light_color = Color(0.28, 0.52, 0.62)
	cave_light.light_energy = 0.65
	cave_light.omni_range = 11.0
	cave_root.add_child(cave_light)

	for i in range(5):
		var ore := StaticBody3D.new()
		ore.name = "CaveOre_%02d" % i
		ore.add_to_group("collectible")
		ore.set_meta("resource_name", "خام")
		ore.set_meta("amount", 1)
		var ore_mesh := MeshInstance3D.new()
		var crystal := PrismMesh.new()
		crystal.size = Vector3(0.35, 0.8, 0.35)
		ore_mesh.mesh = crystal
		var ore_material := StandardMaterial3D.new()
		ore_material.albedo_color = Color(0.12, 0.55, 0.68)
		ore_material.emission_enabled = true
		ore_material.emission = Color(0.04, 0.22, 0.3)
		ore_material.roughness = 0.3
		ore_mesh.material_override = ore_material
		ore.add_child(ore_mesh)
		var ore_collision := CollisionShape3D.new()
		var ore_shape := BoxShape3D.new()
		ore_shape.size = Vector3(0.45, 0.9, 0.45)
		ore_collision.shape = ore_shape
		ore.add_child(ore_collision)
		ore.position = Vector3(cave_x + rng.randf_range(-2.2, 2.2), floor_y + 0.48, cave_z + rng.randf_range(4.0, 11.0))
		add_child(ore)

	for i in range(3):
		var deposit := StaticBody3D.new()
		deposit.name = "MineableOreVein_%02d" % i
		deposit.add_to_group("mineable")
		deposit.set_meta("mine_health", 3)
		var deposit_mesh := MeshInstance3D.new()
		var deposit_shape := SphereMesh.new()
		deposit_shape.radius = 0.72
		deposit_shape.height = 1.1
		deposit_mesh.mesh = deposit_shape
		var deposit_material := StandardMaterial3D.new()
		deposit_material.albedo_color = Color(0.16, 0.25, 0.28)
		deposit_material.roughness = 0.85
		deposit_mesh.material_override = deposit_material
		deposit.add_child(deposit_mesh)
		var deposit_collision := CollisionShape3D.new()
		var deposit_hitbox := SphereShape3D.new()
		deposit_hitbox.radius = 0.78
		deposit_collision.shape = deposit_hitbox
		deposit.add_child(deposit_collision)
		deposit.position = Vector3(cave_x + [-2.8, 2.8, 0.0][i], floor_y + 0.75, cave_z + [6.0, 8.0, 12.0][i])
		add_child(deposit)

func _river_center_x(z: float) -> float:
	return 24.0 + sin(z * 0.043) * 3.1 + sin(z * 0.105 + 0.7) * 0.85


func _river_width(z: float) -> float:
	return 4.25 + sin(z * 0.071 + 1.2) * 0.48 + cos(z * 0.137) * 0.22


func _river_vertex(z: float, across: float) -> Vector3:
	var center_x := _river_center_x(z)
	var x := center_x + across * _river_width(z)
	var water_level := _terrain_height(center_x, z) + 0.78
	return Vector3(x, water_level + (1.0 - absf(across)) * 0.025, z)


func _build_river() -> void:
	var river_root := Node3D.new()
	river_root.name = "ForestRiver"
	add_child(river_root)

	# Curved ribbon mesh with gently changing width and valley-following height.
	var river_surface := SurfaceTool.new()
	river_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var length_steps := 120
	var width_steps := 18
	for z_index in range(length_steps):
		var z0 := -75.0 + float(z_index) * 150.0 / float(length_steps)
		var z1 := -75.0 + float(z_index + 1) * 150.0 / float(length_steps)
		for x_index in range(width_steps):
			var across0 := -1.0 + 2.0 * float(x_index) / float(width_steps)
			var across1 := -1.0 + 2.0 * float(x_index + 1) / float(width_steps)
			var p00 := _river_vertex(z0, across0)
			var p10 := _river_vertex(z1, across0)
			var p01 := _river_vertex(z0, across1)
			var p11 := _river_vertex(z1, across1)
			river_surface.set_uv(Vector2(float(x_index) / width_steps, float(z_index) / length_steps))
			river_surface.add_vertex(p00)
			river_surface.set_uv(Vector2(float(x_index) / width_steps, float(z_index + 1) / length_steps))
			river_surface.add_vertex(p10)
			river_surface.set_uv(Vector2(float(x_index + 1) / width_steps, float(z_index) / length_steps))
			river_surface.add_vertex(p01)
			river_surface.set_uv(Vector2(float(x_index + 1) / width_steps, float(z_index) / length_steps))
			river_surface.add_vertex(p01)
			river_surface.set_uv(Vector2(float(x_index) / width_steps, float(z_index + 1) / length_steps))
			river_surface.add_vertex(p10)
			river_surface.set_uv(Vector2(float(x_index + 1) / width_steps, float(z_index + 1) / length_steps))
			river_surface.add_vertex(p11)
	river_surface.generate_normals()

	var water := MeshInstance3D.new()
	water.name = "AnimatedCurvedWater"
	water.mesh = river_surface.commit()
	var water_material := ShaderMaterial.new()
	water_material.shader = RIVER_WATER_SHADER
	water_material.set_shader_parameter("shallow_color", Color(0.24, 0.55, 0.58, 0.94))
	water_material.set_shader_parameter("deep_color", Color(0.025, 0.16, 0.23, 0.96))
	water_material.set_shader_parameter("foam_color", Color(0.72, 0.86, 0.82, 0.82))
	water_material.set_shader_parameter("wave_strength", 0.035)
	water.material_override = water_material
	river_root.add_child(water)

	# Rounded stones and gravel make both banks irregular; pebbles are visible in shallows.
	var palette := [
		Color(0.25, 0.27, 0.24),
		Color(0.36, 0.34, 0.28),
		Color(0.20, 0.23, 0.22),
		Color(0.43, 0.40, 0.33)
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 6251
	for side in [-1.0, 1.0]:
		for i in range(54):
			var z := rng.randf_range(-73.0, 73.0)
			var rock_x := _river_center_x(z) + side * (_river_width(z) + rng.randf_range(0.25, 2.2))
			var rock := MeshInstance3D.new()
			var rock_mesh := SphereMesh.new()
			rock_mesh.radial_segments = 9
			rock_mesh.rings = 5
			rock_mesh.radius = rng.randf_range(0.22, 0.72)
			rock_mesh.height = rock_mesh.radius * rng.randf_range(0.65, 1.15)
			rock.mesh = rock_mesh
			rock.position = Vector3(rock_x, _terrain_height(rock_x, z) + rock_mesh.radius * 0.24, z)
			rock.scale = Vector3(rng.randf_range(1.0, 1.8), 0.72, rng.randf_range(0.8, 1.35))
			var stone_material := StandardMaterial3D.new()
			stone_material.albedo_color = palette[rng.randi_range(0, palette.size() - 1)]
			stone_material.roughness = 0.94
			rock.material_override = stone_material
			river_root.add_child(rock)

	for i in range(34):
		var z := rng.randf_range(-70.0, 70.0)
		var across := rng.randf_range(-0.78, 0.78)
		var center_x := _river_center_x(z)
		var pebble := MeshInstance3D.new()
		var pebble_mesh := SphereMesh.new()
		pebble_mesh.radial_segments = 8
		pebble_mesh.rings = 4
		pebble_mesh.radius = rng.randf_range(0.16, 0.38)
		pebble_mesh.height = pebble_mesh.radius * 0.55
		pebble.mesh = pebble_mesh
		pebble.position = Vector3(center_x + across * _river_width(z), _terrain_height(center_x, z) + 0.40, z)
		pebble.scale = Vector3(1.5, 0.55, 1.0)
		var pebble_material := StandardMaterial3D.new()
		pebble_material.albedo_color = Color(0.30, 0.34, 0.32)
		pebble_material.roughness = 0.72
		pebble.material_override = pebble_material
		river_root.add_child(pebble)

func _make_wind_material(color: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = WIND_SHADER
	material.set_shader_parameter("foliage_color", color)
	material.set_shader_parameter("wind_strength", 0.075)
	material.set_shader_parameter("wind_speed", 1.25)
	return material

func _build_forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261210
	for i in range(65):
		var x := rng.randf_range(-78.0, 78.0)
		var z := rng.randf_range(-78.0, 78.0)
		if Vector2(x, z).length() < 9.0:
			continue
		_create_tree(Vector3(x, _terrain_height(x, z), z), rng.randf_range(0.8, 1.35))

func _create_tree(pos: Vector3, scale_factor: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(absf(pos.x * 7919.0 + pos.z * 104729.0)) + 20261210

	var tree := Node3D.new()
	tree.name = "ForestTree"
	tree.position = pos
	tree.scale = Vector3.ONE * scale_factor

	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.22, 0.13, 0.075)
	bark.roughness = 0.98
	var bark_light := StandardMaterial3D.new()
	bark_light.albedo_color = Color(0.31, 0.19, 0.11)
	bark_light.roughness = 1.0
	var leaf_palette := [
		Color(0.055, 0.17, 0.065),
		Color(0.075, 0.22, 0.075),
		Color(0.11, 0.27, 0.085),
		Color(0.16, 0.30, 0.10)
	]

	# Tapered trunk with exposed buttress roots.
	var trunk_height := rng.randf_range(4.2, 5.4)
	var trunk_radius := rng.randf_range(0.24, 0.34)
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = trunk_radius * 0.58
	trunk_mesh.bottom_radius = trunk_radius
	trunk_mesh.height = trunk_height
	trunk_mesh.radial_segments = 9
	trunk.mesh = trunk_mesh
	trunk.position.y = trunk_height * 0.5
	trunk.material_override = bark
	tree.add_child(trunk)

	for root_index in range(5):
		var angle := TAU * float(root_index) / 5.0 + rng.randf_range(-0.18, 0.18)
		var root := MeshInstance3D.new()
		var root_mesh := CylinderMesh.new()
		root_mesh.top_radius = 0.055
		root_mesh.bottom_radius = 0.16
		root_mesh.height = 0.95
		root_mesh.radial_segments = 6
		root.mesh = root_mesh
		root.position = Vector3(cos(angle) * 0.34, 0.22, sin(angle) * 0.34)
		root.rotation.z = cos(angle) * 0.55
		root.rotation.x = sin(angle) * 0.55
		root.material_override = bark
		tree.add_child(root)

	# Subtle raised bark ridges break up the perfectly smooth trunk.
	for ridge_index in range(7):
		var ridge := MeshInstance3D.new()
		var ridge_mesh := CylinderMesh.new()
		ridge_mesh.top_radius = 0.012
		ridge_mesh.bottom_radius = 0.025
		ridge_mesh.height = rng.randf_range(0.7, 1.45)
		ridge_mesh.radial_segments = 5
		ridge.mesh = ridge_mesh
		var ridge_angle := rng.randf_range(0.0, TAU)
		ridge.position = Vector3(cos(ridge_angle) * trunk_radius * 0.78, rng.randf_range(0.65, trunk_height - 0.45), sin(ridge_angle) * trunk_radius * 0.78)
		ridge.material_override = bark_light if ridge_index % 2 == 0 else bark
		tree.add_child(ridge)

	# Branches are real tapered meshes, not painted-on silhouettes.
	for branch_index in range(6):
		var branch_height := trunk_height * (0.48 + float(branch_index) * 0.065)
		var angle := float(branch_index) * 2.399 + rng.randf_range(-0.25, 0.25)
		var branch_length := rng.randf_range(1.05, 1.75)
		var branch_direction := Vector3(cos(angle) * 0.78, rng.randf_range(0.28, 0.55), sin(angle) * 0.78).normalized()
		_add_tree_branch(tree, Vector3(0.0, branch_height, 0.0), branch_direction * branch_length, trunk_radius * 0.34, bark_light)

	# Layered foliage clusters create a fuller canopy and varied tree silhouettes.
	var crown_center := trunk_height + 0.25
	for cluster_index in range(7):
		var angle := float(cluster_index) * TAU / 7.0 + rng.randf_range(-0.22, 0.22)
		var ring_radius := rng.randf_range(0.35, 0.95)
		var cluster := MeshInstance3D.new()
		cluster.name = "LeafCluster_%02d" % cluster_index
		var foliage_mesh := SphereMesh.new()
		foliage_mesh.radial_segments = 12
		foliage_mesh.rings = 7
		foliage_mesh.radius = rng.randf_range(1.05, 1.48)
		foliage_mesh.height = foliage_mesh.radius * rng.randf_range(1.45, 1.85)
		cluster.mesh = foliage_mesh
		cluster.position = Vector3(cos(angle) * ring_radius, crown_center + rng.randf_range(-0.45, 0.75), sin(angle) * ring_radius)
		cluster.scale = Vector3(rng.randf_range(0.82, 1.18), 1.0, rng.randf_range(0.82, 1.18))
		var leaf_color: Color = leaf_palette[rng.randi_range(0, leaf_palette.size() - 1)]
		cluster.material_override = _make_wind_material(leaf_color)
		tree.add_child(cluster)

	add_child(tree)

func _add_tree_branch(parent: Node3D, origin: Vector3, offset: Vector3, radius: float, material: Material) -> void:
	var branch := MeshInstance3D.new()
	var branch_mesh := CylinderMesh.new()
	branch_mesh.top_radius = radius * 0.28
	branch_mesh.bottom_radius = radius
	branch_mesh.height = offset.length()
	branch_mesh.radial_segments = 6
	branch.mesh = branch_mesh
	branch.position = origin + offset * 0.5
	branch.basis = Basis(Vector3.UP, offset.normalized())
	branch.material_override = material
	parent.add_child(branch)

func _build_ground_cover() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 90217

	var grass_multimesh := MultiMesh.new()
	grass_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	var blade := BoxMesh.new()
	blade.size = Vector3(0.09, 0.62, 0.09)
	grass_multimesh.mesh = blade
	grass_multimesh.instance_count = 1800

	for i in range(grass_multimesh.instance_count):
		var x := rng.randf_range(-86.0, 86.0)
		var z := rng.randf_range(-86.0, 86.0)
		if Vector2(x, z).length() < 8.0 or absf(x - 24.0) < 6.0:
			x = rng.randf_range(-86.0, 86.0)
			z = rng.randf_range(-86.0, 86.0)
		var blade_height := rng.randf_range(0.55, 1.15)
		var blade_width := rng.randf_range(0.65, 1.25)
		var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(blade_width, blade_height, blade_width))
		var position := Vector3(x, _terrain_height(x, z) + blade_height * 0.3, z)
		grass_multimesh.set_instance_transform(i, Transform3D(basis, position))

	var grass_instance := MultiMeshInstance3D.new()
	grass_instance.name = "ForestGrass"
	grass_instance.multimesh = grass_multimesh
	var grass_material := StandardMaterial3D.new()
	grass_material.albedo_color = Color(0.25, 0.39, 0.16)
	grass_material.roughness = 1.0
	grass_instance.material_override = _make_wind_material(Color(0.25, 0.39, 0.16))
	add_child(grass_instance)

	var shrub_multimesh := MultiMesh.new()
	shrub_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	var shrub_mesh := SphereMesh.new()
	shrub_mesh.radius = 0.55
	shrub_mesh.height = 0.8
	shrub_multimesh.mesh = shrub_mesh
	shrub_multimesh.instance_count = 95
	for i in range(shrub_multimesh.instance_count):
		var x := rng.randf_range(-82.0, 82.0)
		var z := rng.randf_range(-82.0, 82.0)
		var size := rng.randf_range(0.65, 1.5)
		var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(size, size, size))
		shrub_multimesh.set_instance_transform(i, Transform3D(basis, Vector3(x, _terrain_height(x, z) + 0.35 * size, z)))

	var shrub_instance := MultiMeshInstance3D.new()
	shrub_instance.name = "ForestShrubs"
	shrub_instance.multimesh = shrub_multimesh
	var shrub_material := StandardMaterial3D.new()
	shrub_material.albedo_color = Color(0.12, 0.28, 0.10)
	shrub_material.roughness = 1.0
	shrub_instance.material_override = _make_wind_material(Color(0.12, 0.28, 0.10))
	add_child(shrub_instance)

func _build_forest_floor_detail() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 440218

	# Fallen leaves: three restrained color groups keep the forest floor varied.
	var leaf_colors := [
		Color(0.30, 0.20, 0.10),
		Color(0.39, 0.29, 0.13),
		Color(0.20, 0.25, 0.12)
	]
	for color_index in range(leaf_colors.size()):
		var leaf_mesh := BoxMesh.new()
		leaf_mesh.size = Vector3(0.24, 0.025, 0.11)
		var leaves := MultiMesh.new()
		leaves.transform_format = MultiMesh.TRANSFORM_3D
		leaves.mesh = leaf_mesh
		leaves.instance_count = 260
		for leaf_index in range(leaves.instance_count):
			var x := rng.randf_range(-86.0, 86.0)
			var z := rng.randf_range(-86.0, 86.0)
			var attempts := 0
			while (Vector2(x, z).length() < 9.0 or absf(x - 24.0) < 7.0) and attempts < 8:
				x = rng.randf_range(-86.0, 86.0)
				z = rng.randf_range(-86.0, 86.0)
				attempts += 1
			var size := rng.randf_range(0.55, 1.45)
			var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(size, 1.0, size))
			var position := Vector3(x, _terrain_height(x, z) + 0.035, z)
			leaves.set_instance_transform(leaf_index, Transform3D(basis, position))
		var leaf_instance := MultiMeshInstance3D.new()
		leaf_instance.name = "ForestLeafLitter_%02d" % color_index
		leaf_instance.multimesh = leaves
		var leaf_material := StandardMaterial3D.new()
		leaf_material.albedo_color = leaf_colors[color_index]
		leaf_material.roughness = 1.0
		leaf_instance.material_override = leaf_material
		add_child(leaf_instance)

	# Low fern-like plants use crossed tapered blades and remain inexpensive to draw.
	var fern_mesh := PrismMesh.new()
	fern_mesh.size = Vector3(0.12, 0.72, 0.22)
	var fern_instances := MultiMesh.new()
	fern_instances.transform_format = MultiMesh.TRANSFORM_3D
	fern_instances.mesh = fern_mesh
	fern_instances.instance_count = 240
	for fern_index in range(fern_instances.instance_count):
		var x := rng.randf_range(-84.0, 84.0)
		var z := rng.randf_range(-84.0, 84.0)
		var fern_size := rng.randf_range(0.55, 1.25)
		var fern_angle := rng.randf_range(0.0, TAU)
		var fern_basis := Basis(Vector3.UP, fern_angle).scaled(Vector3(fern_size, fern_size, fern_size))
		var fern_position := Vector3(x, _terrain_height(x, z) + 0.28 * fern_size, z)
		fern_instances.set_instance_transform(fern_index, Transform3D(fern_basis, fern_position))
	var fern_node := MultiMeshInstance3D.new()
	fern_node.name = "ForestFernClusters"
	fern_node.multimesh = fern_instances
	var fern_material := _make_wind_material(Color(0.12, 0.25, 0.09))
	fern_node.material_override = fern_material
	add_child(fern_node)

	# Fallen trunks are placed as separate low-poly meshes with dark cut ends.
	var log_material := StandardMaterial3D.new()
	log_material.albedo_color = Color(0.20, 0.13, 0.075)
	log_material.roughness = 1.0
	var cut_material := StandardMaterial3D.new()
	cut_material.albedo_color = Color(0.43, 0.31, 0.18)
	cut_material.roughness = 1.0
	for log_index in range(16):
		var x := rng.randf_range(-78.0, 78.0)
		var z := rng.randf_range(-78.0, 78.0)
		if Vector2(x, z).length() < 12.0 or absf(x - 24.0) < 9.0:
			continue
		var length := rng.randf_range(2.2, 5.2)
		var radius := rng.randf_range(0.16, 0.31)
		var direction := Vector3(cos(rng.randf_range(0.0, TAU)), 0.0, sin(rng.randf_range(0.0, TAU))).normalized()
		var log_root := Node3D.new()
		log_root.name = "FallenLog_%02d" % log_index
		log_root.position = Vector3(x, _terrain_height(x, z) + radius * 0.65, z)
		var log_body := MeshInstance3D.new()
		var log_mesh := CylinderMesh.new()
		log_mesh.top_radius = radius * 0.88
		log_mesh.bottom_radius = radius
		log_mesh.height = length
		log_mesh.radial_segments = 7
		log_body.mesh = log_mesh
		log_body.position = direction * (length * 0.5)
		log_body.basis = Basis(Vector3.UP, direction)
		log_body.material_override = log_material
		log_root.add_child(log_body)
		for end_sign in [-1.0, 1.0]:
			var cut_end := MeshInstance3D.new()
			var cut_mesh := CylinderMesh.new()
			cut_mesh.top_radius = radius * 0.86
			cut_mesh.bottom_radius = radius * 0.86
			cut_mesh.height = 0.035
			cut_mesh.radial_segments = 7
			cut_end.mesh = cut_mesh
			cut_end.position = direction * (length * (0.5 + end_sign * 0.004))
			cut_end.basis = Basis(Vector3.UP, direction)
			cut_end.material_override = cut_material
			log_root.add_child(cut_end)
		add_child(log_root)

func _build_rock_scatter() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 731904
	var rock_sizes := [
		{"count": 28, "base": 1.25, "spread": 0.7, "color": Color(0.25, 0.28, 0.27)},
		{"count": 58, "base": 0.62, "spread": 0.42, "color": Color(0.31, 0.32, 0.29)},
		{"count": 110, "base": 0.22, "spread": 0.18, "color": Color(0.36, 0.35, 0.31)}
	]

	for batch_index in range(rock_sizes.size()):
		var settings: Dictionary = rock_sizes[batch_index]
		var rock_mesh := SphereMesh.new()
		rock_mesh.radial_segments = 7 if batch_index == 0 else 6
		rock_mesh.rings = 4
		rock_mesh.radius = 1.0
		rock_mesh.height = 1.65
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = rock_mesh
		var count: int = settings["count"]
		multimesh.instance_count = count

		for instance_index in range(count):
			var x := rng.randf_range(-86.0, 86.0)
			var z := rng.randf_range(-86.0, 86.0)
			var tries := 0
			while (Vector2(x, z).length() < 11.0 or absf(x - 24.0) < 7.5) and tries < 8:
				x = rng.randf_range(-86.0, 86.0)
				z = rng.randf_range(-86.0, 86.0)
				tries += 1

			var size := float(settings["base"]) + rng.randf_range(-float(settings["spread"]), float(settings["spread"]))
			size = maxf(0.12, size)
			var rock_scale := Vector3(size * rng.randf_range(0.85, 1.3), size * rng.randf_range(0.55, 0.9), size * rng.randf_range(0.8, 1.25))
			var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(rock_scale)
			var position := Vector3(x, _terrain_height(x, z) + rock_scale.y * 0.38, z)
			multimesh.set_instance_transform(instance_index, Transform3D(basis, position))

		var rock_instance := MultiMeshInstance3D.new()
		rock_instance.name = ["LargeForestBoulders", "ScatteredStones", "GroundPebbles"][batch_index]
		rock_instance.multimesh = multimesh
		var material := _make_rock_material(settings["color"])
		rock_instance.material_override = material
		add_child(rock_instance)

func _build_resources() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9042
	for i in range(18):
		var node := StaticBody3D.new()
		node.name = "Resource_Stone"
		node.add_to_group("collectible")
		node.set_meta("resource_name", "حجر")
		node.set_meta("amount", 1)

		var mesh := MeshInstance3D.new()
		var rock := SphereMesh.new()
		rock.radius = 0.48
		rock.height = 0.7
		mesh.mesh = rock
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.38, 0.40, 0.42)
		mesh.material_override = mat
		node.add_child(mesh)

		var collision := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = 0.5
		collision.shape = shape
		node.add_child(collision)

		var stone_x := rng.randf_range(-35.0, 35.0)
		var stone_z := rng.randf_range(-35.0, 35.0)
		node.position = Vector3(stone_x, _terrain_height(stone_x, stone_z) + 0.4, stone_z)
		add_child(node)

	for i in range(22):
		var wood_node := StaticBody3D.new()
		wood_node.name = "Resource_Wood"
		wood_node.add_to_group("collectible")
		wood_node.set_meta("resource_name", "خشب")
		wood_node.set_meta("amount", 1)

		var wood_mesh := MeshInstance3D.new()
		var stump := CylinderMesh.new()
		stump.top_radius = 0.28
		stump.bottom_radius = 0.34
		stump.height = 0.85
		wood_mesh.mesh = stump
		var wood_mat := StandardMaterial3D.new()
		wood_mat.albedo_color = Color(0.36, 0.20, 0.09)
		wood_mesh.material_override = wood_mat
		wood_node.add_child(wood_mesh)

		var wood_collision := CollisionShape3D.new()
		var wood_shape := CylinderShape3D.new()
		wood_shape.radius = 0.35
		wood_shape.height = 0.9
		wood_collision.shape = wood_shape
		wood_node.add_child(wood_collision)

		var wood_x := rng.randf_range(-42.0, 42.0)
		var wood_z := rng.randf_range(-42.0, 42.0)
		wood_node.position = Vector3(wood_x, _terrain_height(wood_x, wood_z) + 0.45, wood_z)
		add_child(wood_node)

func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0.0, _terrain_height(0.0, 0.0) + 1.2, 0.0)
	add_child(player)

func _spawn_wildlife() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7712
	for i in range(5):
		var deer := CharacterBody3D.new()
		deer.name = "WildDeer_%d" % i
		deer.set_script(WILDLIFE_SCRIPT)
		var deer_x := rng.randf_range(-38.0, 38.0)
		var deer_z := rng.randf_range(-38.0, 38.0)
		deer.position = Vector3(deer_x, _terrain_height(deer_x, deer_z) + 0.1, deer_z)
		add_child(deer)

func _spawn_berries() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3351
	for i in range(16):
		var berry := StaticBody3D.new()
		berry.name = "WildBerries"
		berry.add_to_group("collectible")
		berry.set_meta("resource_name", "توت")
		berry.set_meta("amount", 1)

		var mesh := MeshInstance3D.new()
		var berry_mesh := SphereMesh.new()
		berry_mesh.radius = 0.25
		berry_mesh.height = 0.3
		mesh.mesh = berry_mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.42, 0.08, 0.22)
		mesh.material_override = material
		berry.add_child(mesh)

		var collision := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = 0.3
		collision.shape = shape
		berry.add_child(collision)

		var berry_x := rng.randf_range(-48.0, 48.0)
		var berry_z := rng.randf_range(-48.0, 48.0)
		berry.position = Vector3(berry_x, _terrain_height(berry_x, berry_z) + 0.3, berry_z)
		add_child(berry)

func _build_weather() -> void:
	var weather := Node3D.new()
	weather.name = "DynamicWeather"
	weather.set_script(WEATHER_SCRIPT)
	add_child(weather)
