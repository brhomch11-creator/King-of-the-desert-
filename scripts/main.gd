extends Node3D

# King of the Desert — first playable greybox.
# High-detail character assets will replace these temporary silhouettes.

var player: CharacterBody3D
var enemy: Node3D
var camera_pivot: Node3D
var camera: Camera3D
var move_touch := -1
var look_touch := -1
var move_origin := Vector2.ZERO
var move_vector := Vector2.ZERO
var last_look := Vector2.ZERO
var yaw := 0.0
var pitch := -0.18
var attack_cooldown := 0.0
var enemy_health := 3
var status_label: Label

func _ready() -> void:
	_build_world()
	_build_player()
	_build_enemy()
	_build_ui()

func _build_world() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.60, 0.70, 0.76)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.72, 0.60)
	env.ambient_light_energy = 0.7
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

	_make_box("Sand courtyard", Vector3(0, -0.35, 0), Vector3(32, 0.7, 32), Color(0.67, 0.48, 0.28))
	# Small temple entrance and broken columns.
	_make_box("Temple back wall", Vector3(0, 2.0, -10), Vector3(16, 4, 1.0), Color(0.72, 0.62, 0.45))
	_make_box("Left pillar", Vector3(-5, 2.0, -7), Vector3(1.1, 4, 1.1), Color(0.82, 0.72, 0.54))
	_make_box("Right pillar", Vector3(5, 2.0, -7), Vector3(1.1, 4, 1.1), Color(0.82, 0.72, 0.54))
	_make_box("Upper lintel", Vector3(0, 4.2, -7), Vector3(11, 0.8, 1.5), Color(0.78, 0.67, 0.49))
	_make_box("Broken stone", Vector3(-8, 0.5, -2), Vector3(2.4, 1, 1.8), Color(0.55, 0.45, 0.34))
	_make_box("Broken stone 2", Vector3(8, 0.35, 2), Vector3(2, 0.7, 2), Color(0.59, 0.47, 0.33))

func _make_box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 1.0
	mesh.material_override = mat
	body.add_child(mesh)
	var shape := CollisionShape3D.new()
	var collision := BoxShape3D.new()
	collision.size = size
	shape.shape = collision
	body.add_child(shape)
	add_child(body)

func _make_capsule(parent: Node3D, name: String, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = name
	part.position = pos
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	part.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.82
	part.material_override = mat
	parent.add_child(part)
	return part

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Desert Warrior"
	player.position = Vector3(0, 0.15, 3)
	add_child(player)

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	player.add_child(collision)

	var visual := Node3D.new()
	visual.name = "Temporary character model"
	player.add_child(visual)
	_make_capsule(visual, "Dark tunic", Vector3(0, 1.0, 0), 0.34, 1.05, Color(0.20, 0.22, 0.24))
	_make_capsule(visual, "Head", Vector3(0, 1.78, 0), 0.22, 0.42, Color(0.48, 0.32, 0.22))
	_make_capsule(visual, "Legs", Vector3(0, 0.35, 0), 0.25, 0.72, Color(0.16, 0.17, 0.18))
	_make_capsule(visual, "Shoulder mantle", Vector3(0, 1.38, -0.02), 0.39, 0.35, Color(0.42, 0.30, 0.20))

	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	player.add_child(camera_pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 5.0
	arm.margin = 0.2
	camera_pivot.add_child(arm)
	camera = Camera3D.new()
	camera.position = Vector3(0, 0, 0)
	camera.current = true
	arm.add_child(camera)

func _build_enemy() -> void:
	enemy = Node3D.new()
	enemy.name = "Temple guard"
	enemy.position = Vector3(2.5, 0.15, -3.5)
	add_child(enemy)
	_make_capsule(enemy, "Guard armor", Vector3(0, 0.95, 0), 0.36, 1.0, Color(0.40, 0.25, 0.16))
	_make_capsule(enemy, "Guard head", Vector3(0, 1.72, 0), 0.22, 0.4, Color(0.52, 0.35, 0.24))
	_make_capsule(enemy, "Guard helmet", Vector3(0, 1.95, 0), 0.25, 0.18, Color(0.68, 0.52, 0.20))

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 14)
	panel.size = Vector2(330, 72)
	layer.add_child(panel)
	status_label = Label.new()
	status_label.text = "KING OF THE DESERT  |  DEMO\nاسحب يسار الشاشة للحركة — اسحب يمينها للكاميرا"
	status_label.add_theme_font_size_override("font_size", 17)
	panel.add_child(status_label)
	var attack := Button.new()
	attack.text = "هجوم"
	attack.position = Vector2(800, 420)
	attack.size = Vector2(130, 90)
	attack.add_theme_font_size_override("font_size", 24)
	attack.pressed.connect(_attack)
	layer.add_child(attack)

func _physics_process(delta: float) -> void:
	if attack_cooldown > 0.0:
		attack_cooldown -= delta
	var input_dir := move_vector
	var forward := -camera_pivot.global_basis.z
	forward.y = 0
	forward = forward.normalized()
	var right := camera_pivot.global_basis.x
	right.y = 0
	right = right.normalized()
	var direction := (right * input_dir.x + forward * -input_dir.y).normalized()
	var speed := 6.0 if input_dir.length() > 0.72 else 3.0
	if direction.length() > 0.05:
		player.velocity.x = direction.x * speed
		player.velocity.z = direction.z * speed
		player.rotation.y = lerp_angle(player.rotation.y, atan2(-direction.x, -direction.z), delta * 10.0)
	else:
		player.velocity.x = move_toward(player.velocity.x, 0, 18.0 * delta)
		player.velocity.z = move_toward(player.velocity.z, 0, 18.0 * delta)
	if not player.is_on_floor():
		player.velocity.y -= 18.0 * delta
	else:
		player.velocity.y = -0.1
	player.move_and_slide()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport().get_visible_rect().size.x * 0.48 and move_touch == -1:
				move_touch = event.index
				move_origin = event.position
				move_vector = Vector2.ZERO
			elif event.position.x >= get_viewport().get_visible_rect().size.x * 0.48:
				look_touch = event.index
				last_look = event.position
		else:
			if event.index == move_touch:
				move_touch = -1
				move_vector = Vector2.ZERO
			if event.index == look_touch:
				look_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == move_touch:
			move_vector = ((event.position - move_origin) / 85.0).limit_length(1.0)
		elif event.index == look_touch:
			var delta := event.position - last_look
			yaw -= delta.x * 0.006
			pitch = clamp(pitch - delta.y * 0.003, -0.65, 0.15)
			camera_pivot.rotation = Vector3(pitch, yaw, 0)

func _attack() -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.55
	if is_instance_valid(enemy) and player.global_position.distance_to(enemy.global_position) < 3.2:
		enemy_health -= 1
		if enemy_health <= 0:
			enemy.queue_free()
			status_label.text = "تم إسقاط الحارس!  |  DEMO"
		else:
			status_label.text = "أصبت الحارس!  الضربات المتبقية: %d" % enemy_health
	else:
		status_label.text = "اقترب من الحارس ثم اضغط هجوم"
