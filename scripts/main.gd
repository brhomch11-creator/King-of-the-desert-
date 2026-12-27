extends Node3D

# First playable greybox for King of the Desert.
# Placeholder meshes are temporary; detailed licensed character models
# and animation rigs will be integrated in a later art pass.

var hero: CharacterBody3D
var companion: Node3D
var guard: Node3D
var camera_pivot: Node3D
var move_id := -1
var look_id := -1
var move_origin := Vector2.ZERO
var move_axis := Vector2.ZERO
var last_look := Vector2.ZERO
var yaw := 0.0
var pitch := -0.16
var guard_hits := 3
var attack_timer := 0.0
var info: Label

func _ready() -> void:
	_make_environment()
	_make_arena()
	_make_hero()
	_make_companion()
	_make_guard()
	_make_hud()

func _make_environment() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.58, 0.69, 0.75)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.74, 0.61)
	env.ambient_light_energy = 0.75
	env_node.environment = env
	add_child(env_node)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -30, 0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)

func _make_material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.88
	return m

func _box(label: String, position: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = position
	var mesh_node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.material_override = _make_material(color)
	body.add_child(mesh_node)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _make_arena() -> void:
	_box("Sand courtyard", Vector3(0, -0.35, 0), Vector3(34, 0.7, 34), Color(0.67, 0.49, 0.30))
	_box("Temple rear wall", Vector3(0, 2.0, -11), Vector3(17, 4, 1), Color(0.72, 0.62, 0.47))
	_box("Left column", Vector3(-5.2, 2.0, -7.5), Vector3(1.1, 4, 1.1), Color(0.83, 0.73, 0.57))
	_box("Right column", Vector3(5.2, 2.0, -7.5), Vector3(1.1, 4, 1.1), Color(0.83, 0.73, 0.57))
	_box("Temple lintel", Vector3(0, 4.2, -7.5), Vector3(11.5, 0.7, 1.5), Color(0.77, 0.66, 0.49))
	_box("Fallen stone", Vector3(-8, 0.45, -2), Vector3(2.4, 0.9, 1.8), Color(0.55, 0.45, 0.34))
	_box("Fallen stone 2", Vector3(8, 0.3, 2), Vector3(2, 0.6, 2), Color(0.59, 0.47, 0.34))

func _capsule(parent: Node3D, label: String, pos: Vector3, radius: float, height: float, color: Color) -> void:
	var part := MeshInstance3D.new()
	part.name = label
	part.position = pos
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	part.mesh = mesh
	part.material_override = _make_material(color)
	parent.add_child(part)

func _make_hero() -> void:
	hero = CharacterBody3D.new()
	hero.name = "Masked Desert Warrior"
	hero.position = Vector3(0, 0.1, 3)
	add_child(hero)
	var hitbox := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.36
	capsule.height = 1.8
	hitbox.shape = capsule
	hitbox.position.y = 0.9
	hero.add_child(hitbox)
	var model := Node3D.new()
	model.name = "Temporary hero model"
	hero.add_child(model)
	_capsule(model, "Dark robe", Vector3(0, 1.0, 0), 0.34, 1.05, Color(0.18, 0.20, 0.22))
	_capsule(model, "Head", Vector3(0, 1.78, 0), 0.22, 0.42, Color(0.48, 0.32, 0.22))
	_capsule(model, "Shoulder mantle", Vector3(0, 1.38, -0.03), 0.39, 0.34, Color(0.42, 0.30, 0.20))
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	hero.add_child(camera_pivot)
	var spring := SpringArm3D.new()
	spring.spring_length = 5.0
	spring.margin = 0.2
	camera_pivot.add_child(spring)
	var cam := Camera3D.new()
	cam.current = true
	spring.add_child(cam)

func _make_companion() -> void:
	companion = Node3D.new()
	companion.name = "Nefertiti companion"
	companion.position = Vector3(-1.4, 0.1, 4.2)
	add_child(companion)
	_capsule(companion, "Ivory and gold outfit", Vector3(0, 0.95, 0), 0.31, 1.0, Color(0.83, 0.78, 0.63))
	_capsule(companion, "Head", Vector3(0, 1.72, 0), 0.21, 0.4, Color(0.58, 0.39, 0.27))
	_capsule(companion, "Dark hair", Vector3(0, 1.88, -0.06), 0.24, 0.35, Color(0.12, 0.09, 0.07))
	_capsule(companion, "Gold belt", Vector3(0, 0.78, 0), 0.33, 0.12, Color(0.78, 0.57, 0.17))

func _make_guard() -> void:
	guard = Node3D.new()
	guard.name = "Temple guard"
	guard.position = Vector3(2.5, 0.1, -3.5)
	add_child(guard)
	_capsule(guard, "Leather armor", Vector3(0, 0.95, 0), 0.35, 1.0, Color(0.39, 0.24, 0.15))
	_capsule(guard, "Head", Vector3(0, 1.72, 0), 0.21, 0.4, Color(0.53, 0.35, 0.24))
	_capsule(guard, "Bronze helmet", Vector3(0, 1.94, 0), 0.24, 0.18, Color(0.67, 0.49, 0.19))

func _make_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(14, 12)
	panel.size = Vector2(355, 66)
	layer.add_child(panel)
	info = Label.new()
	info.text = "KING OF THE DESERT  |  DEMO\nيسار الشاشة: حركة — يمين الشاشة: كاميرا"
	info.add_theme_font_size_override("font_size", 17)
	panel.add_child(info)
	var jump := Button.new()
	jump.text = "قفز"
	jump.position = Vector2(780, 315)
	jump.size = Vector2(145, 75)
	jump.add_theme_font_size_override("font_size", 23)
	jump.pressed.connect(_jump)
	layer.add_child(jump)
	var attack := Button.new()
	attack.text = "هجوم"
	attack.position = Vector2(780, 410)
	attack.size = Vector2(145, 75)
	attack.add_theme_font_size_override("font_size", 23)
	attack.pressed.connect(_attack)
	layer.add_child(attack)

func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	var forward := -camera_pivot.global_basis.z
	forward.y = 0
	forward = forward.normalized()
	var right := camera_pivot.global_basis.x
	right.y = 0
	right = right.normalized()
	var dir := (right * move_axis.x + forward * -move_axis.y).normalized()
	var speed := 6.2 if move_axis.length() > 0.72 else 3.0
	if dir.length() > 0.05:
		hero.velocity.x = dir.x * speed
		hero.velocity.z = dir.z * speed
		hero.rotation.y = lerp_angle(hero.rotation.y, atan2(-dir.x, -dir.z), delta * 9.0)
	else:
		hero.velocity.x = move_toward(hero.velocity.x, 0.0, 18.0 * delta)
		hero.velocity.z = move_toward(hero.velocity.z, 0.0, 18.0 * delta)
	if not hero.is_on_floor():
		hero.velocity.y -= 19.0 * delta
	else:
		hero.velocity.y = -0.1
	hero.move_and_slide()
	# Nefertiti follows calmly and never attacks without the player's command.
	var follow_target := hero.global_position + hero.global_basis.x * -1.2 + hero.global_basis.z * 1.4
	companion.global_position = companion.global_position.move_toward(follow_target, delta * 2.8)
	companion.look_at(Vector3(hero.global_position.x, companion.global_position.y, hero.global_position.z), Vector3.UP)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport().get_visible_rect().size.x * 0.48 and move_id == -1:
				move_id = event.index
				move_origin = event.position
				move_axis = Vector2.ZERO
			elif event.position.x >= get_viewport().get_visible_rect().size.x * 0.48:
				look_id = event.index
				last_look = event.position
		else:
			if event.index == move_id:
				move_id = -1
				move_axis = Vector2.ZERO
			if event.index == look_id:
				look_id = -1
	elif event is InputEventScreenDrag:
		if event.index == move_id:
			move_axis = ((event.position - move_origin) / 82.0).limit_length(1.0)
		elif event.index == look_id:
			var drag_delta: Vector2 = event.position - last_look
			yaw -= drag_delta.x * 0.006
			pitch = clampf(pitch - drag_delta.y * 0.003, -0.65, 0.18)
			camera_pivot.rotation = Vector3(pitch, yaw, 0)
			last_look = event.position

func _jump() -> void:
	if hero.is_on_floor():
		hero.velocity.y = 7.0

func _attack() -> void:
	if attack_timer > 0.0:
		return
	attack_timer = 0.55
	if is_instance_valid(guard) and hero.global_position.distance_to(guard.global_position) < 3.0:
		guard_hits -= 1
		if guard_hits <= 0:
			guard.queue_free()
			info.text = "هُزم الحارس!  |  DEMO"
		else:
			info.text = "أصبت الحارس — المتبقي: %d" % guard_hits
	else:
		info.text = "اقترب من الحارس ثم اضغط هجوم"
