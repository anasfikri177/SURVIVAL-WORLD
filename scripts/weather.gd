extends Node3D

const WEATHER_DURATION_MIN := 75.0
const WEATHER_DURATION_MAX := 135.0
const RAIN_AMOUNT := 700

var rng := RandomNumberGenerator.new()
var weather_timer := 0.0
var weather_duration := 100.0
var weather_state := "clear"
var rain: CPUParticles3D
var sun: DirectionalLight3D
var environment: Environment
var player: Node3D
var storm_flash_timer := 0.0
var base_sun_energy := 1.0
var wet_terrain: MeshInstance3D
var dry_ground_color := Color(0.23, 0.34, 0.18)

func _ready() -> void:
	rng.randomize()
	player = get_parent().get_node_or_null("Player")
	var wet_surfaces := get_tree().get_nodes_in_group("weather_wettable")
	if not wet_surfaces.is_empty():
		wet_terrain = wet_surfaces[0] as MeshInstance3D
	var world_environment := get_parent().get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_environment:
		environment = world_environment.environment
	sun = get_parent().get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun:
		base_sun_energy = sun.light_energy
	_create_rain()
	weather_duration = rng.randf_range(WEATHER_DURATION_MIN, WEATHER_DURATION_MAX)
	_set_weather("clear")

func _create_rain() -> void:
	rain = CPUParticles3D.new()
	rain.name = "RainParticles"
	rain.amount = RAIN_AMOUNT
	rain.lifetime = 1.4
	rain.explosiveness = 0.0
	rain.emitting = false
	rain.visibility_aabb = AABB(Vector3(-22, -18, -22), Vector3(44, 38, 44))

	var particle_material := ParticleProcessMaterial.new()
	particle_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	particle_material.emission_box_extents = Vector3(18.0, 1.0, 18.0)
	particle_material.direction = Vector3(0.08, -1.0, 0.02)
	particle_material.spread = 5.0
	particle_material.initial_velocity_min = 17.0
	particle_material.initial_velocity_max = 23.0
	particle_material.gravity = Vector3(0.0, -9.8, 0.0)
	particle_material.scale_min = 0.65
	particle_material.scale_max = 1.0
	rain.process_material = particle_material

	var drop := BoxMesh.new()
	drop.size = Vector3(0.025, 0.42, 0.025)
	var drop_material := StandardMaterial3D.new()
	drop_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop_material.albedo_color = Color(0.66, 0.79, 0.9, 0.72)
	drop_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	drop.material = drop_material
	rain.mesh = drop
	add_child(rain)

func _process(delta: float) -> void:
	weather_timer += delta
	if player and is_instance_valid(player):
		rain.global_position = player.global_position + Vector3(0.0, 13.0, 0.0)
	if weather_timer >= weather_duration:
		weather_timer = 0.0
		weather_duration = rng.randf_range(WEATHER_DURATION_MIN, WEATHER_DURATION_MAX)
		_choose_next_weather()
	if weather_state == "storm" and storm_flash_timer <= 0.0 and rng.randf() < delta * 0.025:
		storm_flash_timer = 0.24
	if storm_flash_timer > 0.0:
		storm_flash_timer -= delta
		if sun:
			sun.light_energy = base_sun_energy * 2.8 if storm_flash_timer > 0.08 else base_sun_energy * 0.65

func _choose_next_weather() -> void:
	var roll := rng.randf()
	if weather_state == "storm":
		_set_weather("clear" if roll < 0.55 else "fog")
	elif weather_state == "rain":
		_set_weather("storm" if roll < 0.22 else ("clear" if roll < 0.7 else "fog"))
	elif weather_state == "fog":
		_set_weather("rain" if roll < 0.45 else "clear")
	else:
		_set_weather("rain" if roll < 0.42 else ("fog" if roll < 0.72 else "storm"))

func _set_weather(next_state: String) -> void:
	weather_state = next_state
	if not rain:
		return
	rain.emitting = next_state == "rain" or next_state == "storm"
	var is_wet := next_state == "rain" or next_state == "storm"
	for puddle in get_tree().get_nodes_in_group("rain_puddles"):
		puddle.visible = is_wet
	if wet_terrain and wet_terrain.material_override is StandardMaterial3D:
		var ground_material := wet_terrain.material_override as StandardMaterial3D
		ground_material.albedo_color = Color(0.12, 0.22, 0.14) if is_wet else dry_ground_color
		ground_material.roughness = 0.62 if is_wet else 1.0
	if environment:
		match next_state:
			"clear":
				environment.fog_density = 0.006
				environment.fog_light_color = Color(0.56, 0.66, 0.69)
			"fog":
				environment.fog_density = 0.025
				environment.fog_light_color = Color(0.67, 0.72, 0.73)
			"rain":
				environment.fog_density = 0.012
				environment.fog_light_color = Color(0.34, 0.42, 0.48)
			"storm":
				environment.fog_density = 0.018
				environment.fog_light_color = Color(0.22, 0.29, 0.36)
	if sun:
		match next_state:
			"clear":
				sun.light_energy = base_sun_energy
			"fog":
				sun.light_energy = base_sun_energy * 0.72
			"rain":
				sun.light_energy = base_sun_energy * 0.58
			"storm":
				sun.light_energy = base_sun_energy * 0.32
