extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const WILDLIFE_SCRIPT = preload("res://scripts/wildlife.gd")

func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_forest()
	_build_resources()
	_spawn_player()
	_spawn_wildlife()
	_spawn_berries()

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.62, 0.70, 0.76)
	environment.ambient_light_energy = 0.7
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _build_ground() -> void:
	var ground := StaticBody3D.new()
	ground.name = "ForestGround"
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(180.0, 180.0)
	mesh.mesh = plane
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.19, 0.31, 0.16)
	material.roughness = 1.0
	mesh.material_override = material
	ground.add_child(mesh)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(180.0, 0.5, 180.0)
	collision.shape = shape
	collision.position.y = -0.25
	ground.add_child(collision)
	add_child(ground)

func _build_forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261210
	for i in range(65):
		var x := rng.randf_range(-78.0, 78.0)
		var z := rng.randf_range(-78.0, 78.0)
		if Vector2(x, z).length() < 9.0:
			continue
		_create_tree(Vector3(x, 0.0, z), rng.randf_range(0.8, 1.35))

func _create_tree(pos: Vector3, scale_factor: float) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * scale_factor

	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.28
	trunk_mesh.bottom_radius = 0.42
	trunk_mesh.height = 3.2
	trunk.mesh = trunk_mesh
	trunk.position.y = 1.6
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.25, 0.15, 0.09)
	trunk.material_override = bark
	tree.add_child(trunk)

	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.55
	crown_mesh.height = 3.0
	crown.mesh = crown_mesh
	crown.position.y = 3.8
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = Color(0.10, 0.25, 0.10)
	crown.material_override = leaves
	tree.add_child(crown)
	add_child(tree)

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

		node.position = Vector3(rng.randf_range(-35.0, 35.0), 0.4, rng.randf_range(-35.0, 35.0))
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

		wood_node.position = Vector3(rng.randf_range(-42.0, 42.0), 0.45, rng.randf_range(-42.0, 42.0))
		add_child(wood_node)

func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0.0, 1.2, 0.0)
	add_child(player)

func _spawn_wildlife() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7712
	for i in range(5):
		var deer := CharacterBody3D.new()
		deer.name = "WildDeer_%d" % i
		deer.set_script(WILDLIFE_SCRIPT)
		deer.position = Vector3(rng.randf_range(-38.0, 38.0), 0.1, rng.randf_range(-38.0, 38.0))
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

		berry.position = Vector3(rng.randf_range(-48.0, 48.0), 0.3, rng.randf_range(-48.0, 48.0))
		add_child(berry)
