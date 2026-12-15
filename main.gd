extends Node3D

var right_hand: XRController3D
var ray: MeshInstance3D
var clock_label: Label3D
var battery_label: Label3D
var buttons: Array = []

var boot_group: Node3D
var world_group: Node3D
var boot_mat: StandardMaterial3D
var boot_timer: float = 0.0
var booting: bool = true

func _ready():
	var xr = XRServer.find_interface("OpenXR")
	if xr and xr.initialize():
		get_viewport().use_xr = true

	build_environment()
	build_xr_rig()

	boot_group = Node3D.new()
	add_child(boot_group)
	build_oculus_boot_screen()

	world_group = Node3D.new()
	world_group.visible = false
	add_child(world_group)
	build_v44_room()
	build_v44_dock()

	play_startup_chime()

func build_environment():
	var env = WorldEnvironment.new()
	var environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.0, 0.0, 0.0)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.25, 0.30, 0.40)
	env.environment = environment
	add_child(env)

func build_xr_rig():
	var origin = XROrigin3D.new()
	add_child(origin)

	var cam = XRCamera3D.new()
	origin.add_child(cam)

	right_hand = XRController3D.new()
	right_hand.tracker = &"right_hand"
	right_hand.button_pressed.connect(_on_trigger_pressed)
	origin.add_child(right_hand)

	ray = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(0.005, 0.005, 3.0)
	ray.mesh = box
	var ray_mat = StandardMaterial3D.new()
	ray_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ray_mat.albedo_color = Color(0.09, 0.47, 0.95)
	ray.material_override = ray_mat
	ray.position = Vector3(0, 0, -1.5)
	right_hand.add_child(ray)

func build_oculus_boot_screen():
	# Classic White Oval Oculus Logo Ring built procedurally
	boot_mat = StandardMaterial3D.new()
	boot_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	boot_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	boot_mat.albedo_color = Color(1, 1, 1, 0)

	var segments = 48
	for i in range(segments):
		var a = (float(i) / segments) * TAU
		var dot = MeshInstance3D.new()
		var box = BoxMesh.new()
		box.size = Vector3(0.055, 0.055, 0.02)
		dot.mesh = box
		dot.material_override = boot_mat
		dot.position = Vector3(cos(a) * 0.34, 1.45 + sin(a) * 0.19, -2.0)
		dot.rotation.z = a
		boot_group.add_child(dot)

	var sub = Label3D.new()
	sub.text = "OCULUS"
	sub.font_size = 28
	sub.modulate = Color(0.75, 0.78, 0.85, 0.0)
	sub.position = Vector3(0, 1.12, -2.0)
	sub.name = "OculusLabel"
	boot_group.add_child(sub)

func play_startup_chime():
	var player = AudioStreamPlayer.new()
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = 22050
	gen.buffer_length = 1.6
	player.stream = gen
	add_child(player)
	player.play()
	var playback = player.get_stream_playback()
	if playback:
		var frames = int(22050 * 1.5)
		for i in range(frames):
			var t = float(i) / 22050.0
			var env = sin(min(t / 0.25, 1.0) * PI * 0.5) * exp(-t * 1.8)
			var wave = (sin(TAU * 261.63 * t) + 0.6 * sin(TAU * 392.0 * t) + 0.4 * sin(TAU * 523.25 * t)) * 0.18 * env
			playback.push_frame(Vector2(wave, wave))

func build_v44_room():
	var floor_mesh = MeshInstance3D.new()
	var cyl = CylinderMesh.new()
	cyl.top_radius = 8.0
	cyl.bottom_radius = 8.0
	cyl.height = 0.05
	floor_mesh.mesh = cyl
	var floor_mat = StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.06, 0.07, 0.09)
	floor_mesh.material_override = floor_mat
	floor_mesh.position = Vector3(0, -0.05, 0)
	world_group.add_child(floor_mesh)

	seed(44)
	for i in range(35):
		var bubble = MeshInstance3D.new()
		var sphere = SphereMesh.new()
		sphere.radius = randf_range(0.1, 0.35)
		sphere.height = sphere.radius * 2.0
		bubble.mesh = sphere
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.15, 0.38, 0.72, 0.7)
		bubble.material_override = mat
		var angle = randf() * TAU
		var dist = randf_range(3.5, 11.0)
		bubble.position = Vector3(cos(angle) * dist, randf_range(0.5, 5.0), sin(angle) * dist)
		world_group.add_child(bubble)

func build_v44_dock():
	make_card(Vector3(0, 1.4, -1.8), Vector3(1.5, 0.75, 0.03), Color(0.11, 0.12, 0.13), "Oculus Quest v44  •  App Library", "")

	make_card(Vector3(-0.45, 1.35, -1.76), Vector3(0.42, 0.22, 0.03), Color(0.18, 0.20, 0.24), "Gorilla Tag", "com.AnotherAxiom.GorillaTag")
	make_card(Vector3(0.0, 1.35, -1.76), Vector3(0.42, 0.22, 0.03), Color(0.18, 0.20, 0.24), "Quest Browser", "com.oculus.browser")
	make_card(Vector3(0.45, 1.35, -1.76), Vector3(0.42, 0.22, 0.03), Color(0.18, 0.20, 0.24), "Explore", "com.oculus.explore")

	make_card(Vector3(0, 0.92, -1.65), Vector3(1.3, 0.16, 0.03), Color(0.11, 0.12, 0.13), "", "")

	clock_label = Label3D.new()
	clock_label.position = Vector3(-0.48, 0.92, -1.62)
	clock_label.font_size = 36
	world_group.add_child(clock_label)

	battery_label = Label3D.new()
	battery_label.position = Vector3(0.48, 0.92, -1.62)
	battery_label.font_size = 32
	battery_label.modulate = Color(0.3, 0.85, 0.4)
	world_group.add_child(battery_label)

func make_card(pos: Vector3, size: Vector3, col: Color, title: String, pkg: String):
	var mesh_inst = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = size
	mesh_inst.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = col
	mesh_inst.material_override = mat
	mesh_inst.position = pos
	world_group.add_child(mesh_inst)

	if title != "":
		var lbl = Label3D.new()
		lbl.text = title
		lbl.font_size = 34
		lbl.position = pos + Vector3(0, 0, size.z * 0.6)
		world_group.add_child(lbl)

	if pkg != "":
		buttons.append({"pos": pos, "size": size, "pkg": pkg})

func _process(delta):
	if booting:
		boot_timer += delta
		var alpha = 0.0
		if boot_timer < 1.0:
			alpha = boot_timer
		elif boot_timer < 2.6:
			alpha = 1.0
		elif boot_timer < 3.4:
			alpha = 1.0 - ((boot_timer - 2.6) / 0.8)
		else:
			booting = false
			boot_group.visible = false
			world_group.visible = true
			return

		boot_mat.albedo_color = Color(1, 1, 1, alpha)
		var lbl = boot_group.get_node_or_null("OculusLabel")
		if lbl:
			lbl.modulate = Color(0.75, 0.78, 0.85, alpha)
		return

	var t = Time.get_time_dict_from_system()
	clock_label.text = "%02d:%02d" % [t.hour, t.minute]
	var pct = OS.get_power_percent_left()
	battery_label.text = str(pct if pct >= 0 else 100) + "%"

func _on_trigger_pressed(btn_name: String):
	if booting or btn_name != "trigger_click":
		return
	var origin = right_hand.global_position
	var dir = -right_hand.global_transform.basis.z
	for b in buttons:
		var to_btn = b.pos - origin
		var proj = to_btn.dot(dir)
		if proj > 0.2 and proj < 4.0:
			var closest = origin + dir * proj
			if abs(closest.x - b.pos.x) < b.size.x * 0.5 and abs(closest.y - b.pos.y) < b.size.y * 0.5:
				OS.shell_open("android-app://" + b.pkg)
