extends CharacterBody3D

var health := 3
var wander_direction := Vector3.ZERO
var wander_timer := 0.0
var flee_timer := 0.0
var player: Node3D

func _ready() -> void:
	add_to_group("wildlife")
	_create_shape()
	_create_deer_look()
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		player = players[0]

func _create_shape() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.5
	collision.shape = capsule
	collision.position.y = 0.75
	add_child(collision)

func _create_deer_look() -> void:
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.42
	body_mesh.height = 1.25
	body.mesh = body_mesh
	body.position = Vector3(0.0, 0.85, 0.0)
	var brown := StandardMaterial3D.new()
	brown.albedo_color = Color(0.48, 0.29, 0.15)
	body.material_override = brown
	add_child(body)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.28
	head.mesh = head_mesh
	head.position = Vector3(0.0, 1.55, -0.48)
	head.material_override = brown
	add_child(head)

	var leg_material := StandardMaterial3D.new()
	leg_material.albedo_color = Color(0.22, 0.14, 0.09)
	for x in [-0.22, 0.22]:
		for z in [-0.35, 0.35]:
			var leg := MeshInstance3D.new()
			var leg_mesh := CylinderMesh.new()
			leg_mesh.top_radius = 0.07
			leg_mesh.bottom_radius = 0.09
			leg_mesh.height = 0.65
			leg.mesh = leg_mesh
			leg.position = Vector3(x, 0.35, z)
			leg.material_override = leg_material
			add_child(leg)

func _physics_process(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		var players := get_tree().get_nodes_in_group("player")
		if not players.is_empty():
			player = players[0]

	var move_speed := 1.3
	if player != null:
		var away := global_position - player.global_position
		if away.length() < 9.0:
			wander_direction = Vector3(away.x, 0.0, away.z).normalized()
			flee_timer = 1.8
	if flee_timer > 0.0:
		flee_timer -= delta
		move_speed = 4.2
	else:
		wander_timer -= delta
		if wander_timer <= 0.0:
			var angle := randf() * TAU
			wander_direction = Vector3(cos(angle), 0.0, sin(angle))
			wander_timer = randf_range(2.0, 5.0)

	velocity.x = wander_direction.x * move_speed
	velocity.z = wander_direction.z * move_speed
	move_and_slide()
	if wander_direction.length() > 0.1:
		look_at(global_position + wander_direction, Vector3.UP)

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		_drop_meat()
		queue_free()
	else:
		flee_timer = 2.5

func _drop_meat() -> void:
	var meat := StaticBody3D.new()
	meat.name = "RawMeat"
	meat.add_to_group("collectible")
	meat.set_meta("resource_name", "لحم نيء")
	meat.set_meta("amount", 1)
	var mesh := MeshInstance3D.new()
	var meat_mesh := SphereMesh.new()
	meat_mesh.radius = 0.22
	meat_mesh.height = 0.3
	mesh.mesh = meat_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.65, 0.18, 0.16)
	mesh.material_override = material
	meat.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.25
	collision.shape = shape
	meat.add_child(collision)
	meat.global_position = global_position + Vector3(0.0, 0.3, 0.0)
	get_tree().current_scene.add_child(meat)
