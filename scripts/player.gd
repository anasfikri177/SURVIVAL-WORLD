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
var outfit_names := ["رحّالة", "تمويه الغابة", "ناجي صحراوي"]
var body_material: StandardMaterial3D
var vest_material: StandardMaterial3D

func _ready() -> void:
	add_to_group("player")
	_create_body()
	_create_camera()
	_create_hud()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _create_body() -> void:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collider.shape = capsule
	collider.position.y = 0.9
	add_child(collider)

	var body_mesh := MeshInstance3D.new()
	var capsule_mesh := CapsuleMesh.new()
	capsule_mesh.radius = 0.42
	capsule_mesh.height = 1.8
	body_mesh.mesh = capsule_mesh
	body_mesh.position.y = 0.9
	body_material = StandardMaterial3D.new()
	body_material.albedo_color = Color(0.22, 0.34, 0.42)
	body_mesh.material_override = body_material
	add_child(body_mesh)

	var vest_mesh := MeshInstance3D.new()
	var vest_shape := BoxMesh.new()
	vest_shape.size = Vector3(0.72, 0.72, 0.48)
	vest_mesh.mesh = vest_shape
	vest_mesh.position = Vector3(0.0, 1.12, -0.015)
	vest_material = StandardMaterial3D.new()
	vest_material.roughness = 0.95
	vest_mesh.material_override = vest_material
	add_child(vest_mesh)
	_apply_outfit()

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
	hint_label.text = "WASD حركة | Space قفز | V كاميرا | E جمع | C صناعة فأس | X صناعة رمح | M تعدين | F هجوم | 1-5 اختيار خانة | R استعمال | Q أكل سريع | I الحقيبة | G تغيير الملابس | B مأوى"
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

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera_pitch = clamp(camera_pitch - event.relative.y * MOUSE_SENSITIVITY, -1.15, 1.15)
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

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_key_pressed(KEY_SPACE):
		velocity.y = JUMP_VELOCITY

	var input_vector := Vector2.ZERO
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

func _apply_outfit() -> void:
	var body_colors := [Color(0.22, 0.34, 0.42), Color(0.16, 0.28, 0.17), Color(0.48, 0.34, 0.20)]
	var vest_colors := [Color(0.12, 0.16, 0.20), Color(0.10, 0.20, 0.11), Color(0.34, 0.25, 0.14)]
	body_material.albedo_color = body_colors[outfit_index]
	vest_material.albedo_color = vest_colors[outfit_index]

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
