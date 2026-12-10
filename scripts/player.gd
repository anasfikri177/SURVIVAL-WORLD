extends CharacterBody3D

const WALK_SPEED := 6.0
const JUMP_VELOCITY := 4.5
const MOUSE_SENSITIVITY := 0.0025
const INTERACT_DISTANCE := 3.2

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pitch := 0.0
var first_person := false
var inventory := {"حجر": 0, "خشب": 0, "خام": 0, "توت": 0, "لحم نيء": 0}
var has_pickaxe := false
var has_spear := false
var selected_slot := 0
var quickbar_items := ["خشب", "حجر", "خام", "توت", "لحم نيء"]
var health := 100.0
var hunger := 100.0
var thirst := 100.0
var survival_clock := 0.0

var camera_pivot: Node3D
var camera: Camera3D
var status_label: Label
var hint_label: Label
var inventory_panel: PanelContainer
var inventory_details: Label
var outfit_index := 0
var hair_style_index := 0
var hair_style_names := ["قصير", "جانبي", "ذيل خلفي"]
var hair_style_nodes: Array[Node3D] = []
var headgear_node: Node3D
var outfit_names := ["رحّالة", "تمويه الغابة", "ناجي صحراوي"]
var body_material: StandardMaterial3D
var vest_material: StandardMaterial3D
var trouser_material: StandardMaterial3D
var boot_material: StandardMaterial3D
var gear_material: StandardMaterial3D
var accent_material: StandardMaterial3D
var cloth_detail_material: StandardMaterial3D
var character_visual: Node3D
var animated_limbs: Array[Node3D] = []
var character_animation_clock := 0.0
var touch_directions := {"left": false, "right": false, "forward": false, "back": false}
var touch_controls_root: Control

func _ready() -> void:
	add_to_group("player")
	_create_body()
	_create_camera()
	_create_hud()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _create_body() -> void:
	# The collider remains simple for stable movement; the visible survivor is a separate detailed model.
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.82
	collider.shape = capsule
	collider.position.y = 0.91
	add_child(collider)

	character_visual = Node3D.new()
	character_visual.name = "SurvivorCharacterVisual"
	add_child(character_visual)

	body_material = _make_character_material(Color(0.22, 0.34, 0.42), 0.92)
	vest_material = _make_character_material(Color(0.12, 0.16, 0.20), 0.98)
	trouser_material = _make_character_material(Color(0.13, 0.16, 0.17), 1.0)
	boot_material = _make_character_material(Color(0.055, 0.045, 0.035), 0.95)
	gear_material = _make_character_material(Color(0.20, 0.15, 0.09), 1.0)
	accent_material = _make_character_material(Color(0.48, 0.34, 0.16), 0.82)
	cloth_detail_material = _make_character_material(Color(0.075, 0.085, 0.078), 0.98)
	var skin_material := _make_character_material(Color(0.56, 0.39, 0.27), 0.88)
	var dark_material := _make_character_material(Color(0.045, 0.052, 0.05), 0.9)
	var metal_material := _make_character_material(Color(0.22, 0.24, 0.23), 0.55)

	_add_capsule_part(character_visual, 0.285, 0.82, Vector3(0.0, 1.16, 0.0), body_material)
	_add_capsule_part(character_visual, 0.105, 0.20, Vector3(0.0, 1.68, 0.0), skin_material)
	_add_sphere_part(character_visual, Vector3(0.0, 1.78, 0.0), Vector3(0.235, 0.285, 0.22), skin_material)
	_add_sphere_part(character_visual, Vector3(0.0, 1.96, -0.015), Vector3(0.24, 0.12, 0.225), dark_material)

	# Three simple, independently selectable hair silhouettes.
	var short_hair := Node3D.new()
	short_hair.name = "HairShort"
	character_visual.add_child(short_hair)
	_add_sphere_part(short_hair, Vector3(0.0, 1.975, 0.025), Vector3(0.235, 0.095, 0.22), dark_material)
	_add_box_part(short_hair, Vector3(0.42, 0.055, 0.12), Vector3(0.0, 1.90, 0.105), dark_material)
	hair_style_nodes.append(short_hair)

	var side_hair := Node3D.new()
	side_hair.name = "HairSide"
	character_visual.add_child(side_hair)
	_add_sphere_part(side_hair, Vector3(0.0, 1.98, 0.035), Vector3(0.235, 0.10, 0.22), dark_material)
	_add_capsule_part(side_hair, 0.055, 0.25, Vector3(-0.205, 1.82, 0.005), dark_material)
	_add_capsule_part(side_hair, 0.055, 0.25, Vector3(0.205, 1.82, 0.005), dark_material)
	hair_style_nodes.append(side_hair)

	var tied_hair := Node3D.new()
	tied_hair.name = "HairTiedBack"
	character_visual.add_child(tied_hair)
	_add_sphere_part(tied_hair, Vector3(0.0, 1.98, 0.035), Vector3(0.23, 0.10, 0.22), dark_material)
	_add_capsule_part(tied_hair, 0.065, 0.30, Vector3(0.0, 1.82, 0.22), dark_material)
	hair_style_nodes.append(tied_hair)
	_apply_hair_style()

	# Field cap and brim are grouped so headgear can be equipped independently.
	headgear_node = Node3D.new()
	headgear_node.name = "FieldCap"
	character_visual.add_child(headgear_node)
	_add_sphere_part(headgear_node, Vector3(0.0, 2.015, 0.005), Vector3(0.245, 0.115, 0.235), gear_material)
	_add_box_part(headgear_node, Vector3(0.30, 0.035, 0.25), Vector3(0.0, 1.985, -0.16), accent_material)
	_add_sphere_part(character_visual, Vector3(-0.238, 1.79, 0.0), Vector3(0.055, 0.085, 0.065), skin_material)
	_add_sphere_part(character_visual, Vector3(0.238, 1.79, 0.0), Vector3(0.055, 0.085, 0.065), skin_material)
	_add_sphere_part(character_visual, Vector3(-0.085, 1.825, -0.194), Vector3(0.025, 0.018, 0.012), dark_material)
	_add_sphere_part(character_visual, Vector3(0.085, 1.825, -0.194), Vector3(0.025, 0.018, 0.012), dark_material)
	_add_sphere_part(character_visual, Vector3(0.0, 1.765, -0.222), Vector3(0.035, 0.045, 0.035), skin_material)

	# Neck gaiter, chest webbing, reinforced seams, and compact survival equipment.
	_add_capsule_part(character_visual, 0.125, 0.16, Vector3(0.0, 1.625, -0.005), cloth_detail_material)
	_add_box_part(character_visual, Vector3(0.045, 0.48, 0.035), Vector3(-0.105, 1.27, -0.207), accent_material)
	_add_box_part(character_visual, Vector3(0.045, 0.48, 0.035), Vector3(0.105, 1.27, -0.207), accent_material)
	_add_box_part(character_visual, Vector3(0.22, 0.035, 0.035), Vector3(0.0, 1.42, -0.218), cloth_detail_material)
	_add_box_part(character_visual, Vector3(0.22, 0.035, 0.035), Vector3(0.0, 1.12, -0.218), cloth_detail_material)
	_add_box_part(character_visual, Vector3(0.12, 0.16, 0.06), Vector3(-0.34, 1.48, 0.0), gear_material)
	_add_box_part(character_visual, Vector3(0.12, 0.18, 0.08), Vector3(0.34, 1.40, 0.02), accent_material)
	_add_box_part(character_visual, Vector3(0.14, 0.22, 0.12), Vector3(-0.34, 1.10, 0.01), gear_material)
	_add_box_part(character_visual, Vector3(0.14, 0.22, 0.12), Vector3(0.34, 1.10, 0.01), gear_material)
	_add_box_part(character_visual, Vector3(0.18, 0.25, 0.16), Vector3(0.0, 1.30, 0.385), accent_material)
	_add_box_part(character_visual, Vector3(0.09, 0.18, 0.10), Vector3(0.0, 1.30, 0.48), cloth_detail_material)
	_add_capsule_part(character_visual, 0.065, 0.22, Vector3(-0.34, 0.98, 0.02), metal_material)
	_add_box_part(character_visual, Vector3(0.16, 0.12, 0.12), Vector3(0.34, 0.96, 0.02), gear_material)

	# Layered field vest, front panels, shoulder straps, belt and utility pouches.
	_add_box_part(character_visual, Vector3(0.64, 0.57, 0.36), Vector3(0.0, 1.22, -0.015), vest_material)
	_add_box_part(character_visual, Vector3(0.075, 0.66, 0.09), Vector3(-0.205, 1.27, -0.205), gear_material)
	_add_box_part(character_visual, Vector3(0.075, 0.66, 0.09), Vector3(0.205, 1.27, -0.205), gear_material)
	_add_box_part(character_visual, Vector3(0.62, 0.105, 0.39), Vector3(0.0, 0.91, 0.0), gear_material)
	_add_box_part(character_visual, Vector3(0.12, 0.10, 0.035), Vector3(0.0, 0.91, -0.215), metal_material)
	_add_box_part(character_visual, Vector3(0.17, 0.22, 0.13), Vector3(-0.22, 1.04, -0.23), gear_material)
	_add_box_part(character_visual, Vector3(0.17, 0.22, 0.13), Vector3(0.22, 1.04, -0.23), gear_material)
	_add_box_part(character_visual, Vector3(0.12, 0.18, 0.10), Vector3(0.0, 1.10, -0.235), metal_material)

	# Compact expedition backpack with rolled bedroll and side pockets.
	_add_box_part(character_visual, Vector3(0.48, 0.62, 0.24), Vector3(0.0, 1.28, 0.245), gear_material)
	_add_capsule_part(character_visual, 0.075, 0.52, Vector3(0.0, 1.67, 0.28), dark_material)
	_add_box_part(character_visual, Vector3(0.12, 0.28, 0.15), Vector3(-0.29, 1.20, 0.22), gear_material)
	_add_box_part(character_visual, Vector3(0.12, 0.28, 0.15), Vector3(0.29, 1.20, 0.22), gear_material)

	# Articulated limbs allow a lightweight procedural walk cycle.
	var left_arm := _create_limb(Vector3(-0.37, 1.43, 0.0), 0.105, 0.62, body_material, character_visual)
	var right_arm := _create_limb(Vector3(0.37, 1.43, 0.0), 0.105, 0.62, body_material, character_visual)
	var left_leg := _create_limb(Vector3(-0.16, 0.78, 0.0), 0.135, 0.72, trouser_material, character_visual)
	var right_leg := _create_limb(Vector3(0.16, 0.78, 0.0), 0.135, 0.72, trouser_material, character_visual)
	animated_limbs = [left_arm, right_arm, left_leg, right_leg]
	_add_box_part(left_arm, Vector3(0.22, 0.18, 0.23), Vector3(0.0, -0.53, -0.015), gear_material)
	_add_box_part(right_arm, Vector3(0.22, 0.18, 0.23), Vector3(0.0, -0.53, -0.015), gear_material)
	_add_box_part(left_leg, Vector3(0.29, 0.20, 0.43), Vector3(0.0, -0.39, -0.075), boot_material)
	_add_box_part(right_leg, Vector3(0.29, 0.20, 0.43), Vector3(0.0, -0.39, -0.075), boot_material)

	# Knee guards, boot soles, toe caps, and glove cuffs.
	_add_box_part(left_leg, Vector3(0.28, 0.19, 0.10), Vector3(0.0, -0.13, -0.145), accent_material)
	_add_box_part(right_leg, Vector3(0.28, 0.19, 0.10), Vector3(0.0, -0.13, -0.145), accent_material)
	_add_box_part(left_leg, Vector3(0.30, 0.055, 0.44), Vector3(0.0, -0.50, -0.07), cloth_detail_material)
	_add_box_part(right_leg, Vector3(0.30, 0.055, 0.44), Vector3(0.0, -0.50, -0.07), cloth_detail_material)
	_add_box_part(left_arm, Vector3(0.22, 0.09, 0.24), Vector3(0.0, -0.43, -0.01), accent_material)
	_add_box_part(right_arm, Vector3(0.22, 0.09, 0.24), Vector3(0.0, -0.43, -0.01), accent_material)

	_apply_outfit()

func _make_character_material(color: Color, roughness_value: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness_value
	return material

func _add_box_part(parent: Node3D, part_size: Vector3, part_position: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = part_size
	part.mesh = mesh
	part.position = part_position
	part.material_override = material
	parent.add_child(part)
	return part

func _add_capsule_part(parent: Node3D, radius: float, height: float, part_position: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh.rings = 6
	part.mesh = mesh
	part.position = part_position
	part.material_override = material
	parent.add_child(part)
	return part

func _add_sphere_part(parent: Node3D, part_position: Vector3, part_scale: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radial_segments = 16
	mesh.rings = 8
	part.mesh = mesh
	part.position = part_position
	part.scale = part_scale
	part.material_override = material
	parent.add_child(part)
	return part

func _create_limb(pivot_position: Vector3, radius: float, length: float, material: Material, parent: Node3D) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pivot_position
	parent.add_child(pivot)
	_add_capsule_part(pivot, radius, length, Vector3(0.0, -length * 0.5, 0.0), material)
	return pivot

func _animate_character(delta: float) -> void:
	character_animation_clock += delta
	var movement := Vector2(velocity.x, velocity.z).length()
	var walk_amount := clampf(movement / WALK_SPEED, 0.0, 1.0)
	var gait_phase := character_animation_clock * 9.0
	var swing := sin(gait_phase) * 0.48 * walk_amount
	if animated_limbs.size() == 4:
		animated_limbs[0].rotation.x = -swing
		animated_limbs[1].rotation.x = swing
		animated_limbs[2].rotation.x = swing
		animated_limbs[3].rotation.x = -swing
		# A small counter-swing keeps the upper body from looking completely rigid.
		animated_limbs[0].rotation.z = -0.035 * walk_amount
		animated_limbs[1].rotation.z = 0.035 * walk_amount
	if character_visual != null:
		character_visual.position.y = absf(sin(character_animation_clock * 18.0)) * 0.035 * walk_amount
		character_visual.rotation.z = sin(gait_phase * 0.5) * 0.018 * walk_amount
	# Subtle idle breathing and movement bob are applied to the camera pivot,
	# not the collider, so the player's collision remains stable.
	if camera_pivot != null:
		var breathing := sin(character_animation_clock * 1.7) * 0.012
		var step_bob := absf(sin(gait_phase * 2.0)) * 0.025 * walk_amount
		camera_pivot.position.y = 1.55 + breathing + step_bob

func _create_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.55
	add_child(camera_pivot)

	camera = Camera3D.new()
	camera.current = true
	camera_pivot.add_child(camera)
	_update_camera_mode()

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	status_label = Label.new()
	status_label.position = Vector2(18, 16)
	status_label.add_theme_font_size_override("font_size", 20)
	layer.add_child(status_label)

	hint_label = Label.new()
	hint_label.anchor_left = 0.5
	hint_label.anchor_top = 1.0
	hint_label.anchor_right = 0.5
	hint_label.anchor_bottom = 1.0
	hint_label.offset_left = -260
	hint_label.offset_top = -58
	hint_label.offset_right = 260
	hint_label.offset_bottom = -20
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 17)
	hint_label.text = "WASD حركة | Space قفز | V كاميرا | E جمع | C صناعة فأس | X صناعة رمح | M تعدين | F هجوم | 1-5 اختيار خانة | R استعمال | Q أكل سريع | I الحقيبة | G تغيير الملابس | H تسريحة الشعر | N القبعة | B مأوى"
	layer.add_child(hint_label)

	inventory_panel = PanelContainer.new()
	inventory_panel.anchor_left = 0.5
	inventory_panel.anchor_top = 0.5
	inventory_panel.anchor_right = 0.5
	inventory_panel.anchor_bottom = 0.5
	inventory_panel.offset_left = -190
	inventory_panel.offset_top = -155
	inventory_panel.offset_right = 190
	inventory_panel.offset_bottom = 155
	inventory_panel.visible = false
	layer.add_child(inventory_panel)

	var inventory_box := VBoxContainer.new()
	inventory_box.add_theme_constant_override("separation", 10)
	inventory_panel.add_child(inventory_box)

	var inventory_title := Label.new()
	inventory_title.text = "حقيبة الناجي"
	inventory_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inventory_title.add_theme_font_size_override("font_size", 23)
	inventory_box.add_child(inventory_title)

	inventory_details = Label.new()
	inventory_details.add_theme_font_size_override("font_size", 17)
	inventory_box.add_child(inventory_details)

	_create_touch_controls(layer)

func _create_touch_controls(layer: CanvasLayer) -> void:
	touch_controls_root = Control.new()
	touch_controls_root.name = "MobileTouchControls"
	touch_controls_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_controls_root.mouse_filter = Control.MOUSE_FILTER_PASS
	touch_controls_root.visible = OS.has_feature("mobile")
	layer.add_child(touch_controls_root)

	_add_touch_button("▲", Vector2(112, -190), Vector2(66, 66), "forward", true)
	_add_touch_button("▼", Vector2(112, -54), Vector2(66, 54), "back", true)
	_add_touch_button("◀", Vector2(42, -122), Vector2(66, 66), "left", true)
	_add_touch_button("▶", Vector2(182, -122), Vector2(66, 66), "right", true)
	_add_touch_button("قفز", Vector2(-106, -204), Vector2(88, 66), "jump")
	_add_touch_button("جمع", Vector2(-202, -126), Vector2(88, 66), "collect")
	_add_touch_button("هجوم", Vector2(-106, -126), Vector2(88, 66), "attack")
	_add_touch_button("حقيبة", Vector2(-202, -48), Vector2(88, 58), "inventory")


func _add_touch_button(caption: String, offset: Vector2, button_size: Vector2, action: String, movement := false) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = button_size
	button.size = button_size
	button.anchor_left = 1.0 if offset.x < 0.0 else 0.0
	button.anchor_right = button.anchor_left
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_right = offset.x + button_size.x
	button.offset_top = offset.y
	button.offset_bottom = offset.y + button_size.y
	button.add_theme_font_size_override("font_size", 19)
	button.modulate = Color(1.0, 1.0, 1.0, 0.86)
	touch_controls_root.add_child(button)
	if movement:
		button.button_down.connect(func(): touch_directions[action] = true)
		button.button_up.connect(func(): touch_directions[action] = false)
	else:
		button.pressed.connect(func(): _run_touch_action(action))


func _run_touch_action(action: String) -> void:
	match action:
		"jump":
			if is_on_floor():
				velocity.y = JUMP_VELOCITY
		"collect":
			_try_collect()
		"attack":
			_try_attack_wildlife()
		"inventory":
			_toggle_inventory()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera_pitch = clamp(camera_pitch - event.relative.y * MOUSE_SENSITIVITY, -1.15, 1.15)
		camera_pivot.rotation.x = camera_pitch

	if event is InputEventScreenDrag:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY * 1.35)
		camera_pitch = clamp(camera_pitch - event.relative.y * MOUSE_SENSITIVITY * 1.35, -1.15, 1.15)
		camera_pivot.rotation.x = camera_pitch

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		elif event.keycode == KEY_V:
			first_person = not first_person
			_update_camera_mode()
		elif event.keycode == KEY_E:
			_try_collect()
		elif event.keycode == KEY_B:
			_try_build_shelter()
		elif event.keycode == KEY_F:
			_try_attack_wildlife()
		elif event.keycode == KEY_Q:
			_eat_food()
		elif event.keycode == KEY_C:
			_try_craft_pickaxe()
		elif event.keycode == KEY_M:
			_try_mine()
		elif event.keycode == KEY_X:
			_try_craft_spear()
		elif event.keycode >= KEY_1 and event.keycode <= KEY_5:
			_select_inventory_slot(event.keycode - KEY_1)
		elif event.keycode == KEY_R:
			_use_selected_item()
		elif event.keycode == KEY_I:
			_toggle_inventory()
		elif event.keycode == KEY_G:
			_cycle_outfit()
		elif event.keycode == KEY_H:
			_cycle_hair_style()
		elif event.keycode == KEY_N:
			_toggle_headgear()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_key_pressed(KEY_SPACE):
		velocity.y = JUMP_VELOCITY

	var input_vector := Vector2.ZERO
	input_vector.x = float(touch_directions["right"]) - float(touch_directions["left"])
	input_vector.y = float(touch_directions["back"]) - float(touch_directions["forward"])
	if Input.is_key_pressed(KEY_A):
		input_vector.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		input_vector.x += 1.0
	if Input.is_key_pressed(KEY_W):
		input_vector.y -= 1.0
	if Input.is_key_pressed(KEY_S):
		input_vector.y += 1.0

	var direction := (transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	if direction.length() > 0.0:
		velocity.x = direction.x * WALK_SPEED
		velocity.z = direction.z * WALK_SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED)
		velocity.z = move_toward(velocity.z, 0.0, WALK_SPEED)

	move_and_slide()
	_animate_character(delta)

	survival_clock += delta
	if survival_clock >= 12.0:
		survival_clock = 0.0
		hunger = maxf(0.0, hunger - 1.0)
		thirst = maxf(0.0, thirst - 1.5)
		if hunger <= 0.0 or thirst <= 0.0:
			health = maxf(0.0, health - 3.0)
		if health <= 0.0:
			hint_label.text = "انهارت قواك! انتهت هذه المحاولة التجريبية."
	_update_hud()

func _update_camera_mode() -> void:
	if first_person:
		camera.position = Vector3.ZERO
		camera.rotation = Vector3.ZERO
	else:
		camera.position = Vector3(0.0, 0.35, 4.2)
		camera.rotation = Vector3(0.0, PI, 0.0)

func _try_collect() -> void:
	var origin := camera.global_position
	var direction := -camera.global_transform.basis.z
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * INTERACT_DISTANCE)
	query.exclude = [get_rid()]
	var result := get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		hint_label.text = "ما كاين حتى مورد قريب. قرب من الخشب أو الحجر واضغط E."
		return

	var target = result.get("collider")
	if target is Node and target.is_in_group("collectible"):
		var resource_name: String = str(target.get_meta("resource_name", "مورد"))
		var amount: int = int(target.get_meta("amount", 1))
		inventory[resource_name] = int(inventory.get(resource_name, 0)) + amount
		target.queue_free()
		hint_label.text = "جمعت %s × %d" % [resource_name, amount]
	else:
		hint_label.text = "هذا الشيء غير قابل للجمع حالياً."


func _try_craft_pickaxe() -> void:
	if has_pickaxe:
		hint_label.text = "عندك فأس تعدين بالفعل."
		return
	var wood_count := int(inventory.get("خشب", 0))
	var stone_count := int(inventory.get("حجر", 0))
	var ore_count := int(inventory.get("خام", 0))
	if wood_count < 2 or stone_count < 3 or ore_count < 2:
		hint_label.text = "صناعة فأس التعدين تحتاج 2 خشب و3 حجارة و2 خام."
		return
	inventory["خشب"] = wood_count - 2
	inventory["حجر"] = stone_count - 3
	inventory["خام"] = ore_count - 2
	has_pickaxe = true
	hint_label.text = "صنعت فأس التعدين! اقترب من عرق الخام واضغط M."

func _try_mine() -> void:
	if not has_pickaxe:
		hint_label.text = "خاصك تصنع فأس التعدين أولاً بالضغط على C."
		return
	var origin := camera.global_position
	var direction := -camera.global_transform.basis.z
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * INTERACT_DISTANCE)
	query.exclude = [get_rid()]
	var result := get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		hint_label.text = "وجه نظرك نحو عرق الخام داخل الكهف."
		return
	var target = result.get("collider")
	if target is Node and target.is_in_group("mineable"):
		var remaining := int(target.get_meta("mine_health", 3)) - 1
		target.set_meta("mine_health", remaining)
		if remaining <= 0:
			inventory["خام"] = int(inventory.get("خام", 0)) + 2
			target.queue_free()
			hint_label.text = "استخرجت خاماً × 2!"
		else:
			hint_label.text = "تضرب عرق الخام... بقيت %d ضربات." % remaining
	else:
		hint_label.text = "هذا ليس عرق خام قابل للتعدين."


func _try_craft_spear() -> void:
	if has_spear:
		hint_label.text = "عندك رمح حجري بالفعل."
		return
	var wood_count := int(inventory.get("خشب", 0))
	var stone_count := int(inventory.get("حجر", 0))
	var ore_count := int(inventory.get("خام", 0))
	if wood_count < 3 or stone_count < 2 or ore_count < 1:
		hint_label.text = "صناعة الرمح تحتاج 3 خشب و2 حجارة و1 خام."
		return
	inventory["خشب"] = wood_count - 3
	inventory["حجر"] = stone_count - 2
	inventory["خام"] = ore_count - 1
	has_spear = true
	hint_label.text = "صنعت رمحاً حجرياً! الهجوم به أقوى."

func _try_attack_wildlife() -> void:
	var origin := camera.global_position
	var direction := -camera.global_transform.basis.z
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 3.8)
	query.exclude = [get_rid()]
	var result := get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		hint_label.text = "ما كاين حتى حيوان أمامك."
		return
	var target = result.get("collider")
	if target is Node and target.is_in_group("wildlife"):
		target.take_damage(2 if has_spear else 1)
		hint_label.text = "هاجمت الحيوان بالرمح!" if has_spear else "ضربت الحيوان بيديك! اصنع رمحاً لضرر أكبر."
	else:
		hint_label.text = "ما كاين حتى هدف صالح للضرب."


func _cycle_outfit() -> void:
	outfit_index = (outfit_index + 1) % outfit_names.size()
	_apply_outfit()
	hint_label.text = "المظهر الجديد: %s" % outfit_names[outfit_index]
	_update_hud()

func _cycle_hair_style() -> void:
	hair_style_index = (hair_style_index + 1) % hair_style_names.size()
	_apply_hair_style()
	hint_label.text = "تسريحة الشعر: %s" % hair_style_names[hair_style_index]

func _apply_hair_style() -> void:
	for index in range(hair_style_nodes.size()):
		hair_style_nodes[index].visible = index == hair_style_index

func _toggle_headgear() -> void:
	if headgear_node == null:
		return
	headgear_node.visible = not headgear_node.visible
	hint_label.text = "القبعة: %s" % ("مجهزة" if headgear_node.visible else "منزوعة")

func _apply_outfit() -> void:
	var body_colors := [Color(0.22, 0.34, 0.42), Color(0.16, 0.28, 0.17), Color(0.48, 0.34, 0.20)]
	var vest_colors := [Color(0.12, 0.16, 0.20), Color(0.10, 0.20, 0.11), Color(0.34, 0.25, 0.14)]
	var trouser_colors := [Color(0.13, 0.16, 0.17), Color(0.12, 0.20, 0.12), Color(0.35, 0.27, 0.17)]
	body_material.albedo_color = body_colors[outfit_index]
	vest_material.albedo_color = vest_colors[outfit_index]
	trouser_material.albedo_color = trouser_colors[outfit_index]

func _toggle_inventory() -> void:
	inventory_panel.visible = not inventory_panel.visible
	if inventory_panel.visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		hint_label.text = "الحقيبة مفتوحة. اضغط I لإغلاقها."
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		hint_label.text = "عدت إلى الاستكشاف."

func _select_inventory_slot(slot_index: int) -> void:
	selected_slot = clampi(slot_index, 0, quickbar_items.size() - 1)
	var item_name: String = quickbar_items[selected_slot]
	var amount := int(inventory.get(item_name, 0))
	hint_label.text = "الخانة %d: %s × %d" % [selected_slot + 1, item_name, amount]

func _use_selected_item() -> void:
	var item_name: String = quickbar_items[selected_slot]
	if int(inventory.get(item_name, 0)) <= 0:
		hint_label.text = "الخانة فارغة: %s." % item_name
		return
	if item_name == "توت":
		inventory[item_name] = int(inventory[item_name]) - 1
		hunger = minf(100.0, hunger + 15.0)
		thirst = minf(100.0, thirst + 10.0)
		hint_label.text = "استعملت التوت من الخانة %d." % [selected_slot + 1]
	elif item_name == "لحم نيء":
		inventory[item_name] = int(inventory[item_name]) - 1
		hunger = minf(100.0, hunger + 30.0)
		health = maxf(0.0, health - 4.0)
		hint_label.text = "أكلت لحماً نيئاً؛ استعدت الجوع لكن صحتك تضررت."
	else:
		hint_label.text = "%s مورد للتصنيع وليس للاستعمال المباشر." % item_name
	_update_hud()

func _eat_food() -> void:
	if int(inventory.get("توت", 0)) > 0:
		inventory["توت"] = int(inventory["توت"]) - 1
		hunger = minf(100.0, hunger + 15.0)
		thirst = minf(100.0, thirst + 10.0)
		hint_label.text = "أكلت التوت واستعدت بعض الجوع والعطش."
	elif int(inventory.get("لحم نيء", 0)) > 0:
		inventory["لحم نيء"] = int(inventory["لحم نيء"]) - 1
		hunger = minf(100.0, hunger + 30.0)
		health = maxf(0.0, health - 4.0)
		hint_label.text = "أكلت لحماً نيئاً. أشبعك لكنه أضر بصحتك قليلاً."
	else:
		hint_label.text = "ما عندك حتى طعام. جمع التوت أو اصطد حيواناً."
	_update_hud()

func _try_build_shelter() -> void:
	var wood_count := int(inventory.get("خشب", 0))
	var stone_count := int(inventory.get("حجر", 0))
	if wood_count < 6 or stone_count < 4:
		hint_label.text = "لبناء مأوى تحتاج 6 خشب و4 حجارة. عندك %d خشب و%d حجارة." % [wood_count, stone_count]
		return

	inventory["خشب"] = wood_count - 6
	inventory["حجر"] = stone_count - 4
	_build_shelter()
	hint_label.text = "بنيت مأوى بسيطاً! استمر في جمع الموارد."

func _build_shelter() -> void:
	var shelter := Node3D.new()
	shelter.name = "PlayerShelter"
	var forward := -global_transform.basis.z
	shelter.global_position = global_position + forward * 4.0
	shelter.rotation.y = rotation.y
	get_tree().current_scene.add_child(shelter)

	_add_shelter_piece(shelter, Vector3(4.2, 0.18, 4.2), Vector3(0.0, 0.1, 0.0))
	_add_shelter_piece(shelter, Vector3(4.2, 2.2, 0.18), Vector3(0.0, 1.2, -2.0))
	_add_shelter_piece(shelter, Vector3(0.18, 2.2, 4.0), Vector3(-2.0, 1.2, 0.0))
	_add_shelter_piece(shelter, Vector3(0.18, 2.2, 4.0), Vector3(2.0, 1.2, 0.0))
	_add_shelter_piece(shelter, Vector3(4.5, 0.18, 4.5), Vector3(0.0, 2.35, 0.0))

func _add_shelter_piece(parent: Node3D, piece_size: Vector3, piece_position: Vector3) -> void:
	var piece := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = piece_size
	piece.mesh = box
	piece.position = piece_position
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.34, 0.20, 0.10)
	material.roughness = 1.0
	piece.material_override = material
	parent.add_child(piece)

func _update_hud() -> void:
	if inventory_details != null:
		inventory_details.text = "الموارد\nخشب: %d    حجر: %d    خام: %d\n\nالطعام\nتوت: %d    لحم نيء: %d\n\nالمعدات\nفأس التعدين: %s\nالرمح الحجري: %s\n\nالملابس: %s\n\nالخانة النشطة: %d - %s" % [
			int(inventory.get("خشب", 0)), int(inventory.get("حجر", 0)), int(inventory.get("خام", 0)),
			int(inventory.get("توت", 0)), int(inventory.get("لحم نيء", 0)),
			"مملوك" if has_pickaxe else "غير متوفر", "مملوك" if has_spear else "غير متوفر", outfit_names[outfit_index],
			selected_slot + 1, quickbar_items[selected_slot]
		]
	status_label.text = "SURVIVAL WORLD\nالصحة: %d%%   الجوع: %d%%   العطش: %d%%\nالخانة %d: %s × %d\nالخشب: %d   الحجارة: %d   الخام: %d\nالفأس: %s   الرمح: %s   التوت: %d   اللحم: %d" % [
		int(health), int(hunger), int(thirst),
		selected_slot + 1, quickbar_items[selected_slot], int(inventory.get(quickbar_items[selected_slot], 0)),
		int(inventory.get("خشب", 0)), int(inventory.get("حجر", 0)), int(inventory.get("خام", 0)),
		"نعم" if has_pickaxe else "لا", "نعم" if has_spear else "لا", int(inventory.get("توت", 0)), int(inventory.get("لحم نيء", 0))
	]
