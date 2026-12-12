extends Node3D

const N = [
	"Sun", "Mercury", "Venus", "Earth", "Mars", "Jupiter", "Saturn", "Uranus", "Neptune", "Moon", "Pluto"
]
const R = [109.2, 0.383, 0.95, 1.0, 0.532, 10.97, 9.14, 3.98, 3.86, 0.273, 0.187]
const AU = [0.0, 0.39, 0.72, 1.0, 1.52, 5.2, 9.58, 19.2, 30.07, 1.0, 39.48]
const TINT = [
	"ffae46",
	"c7b9ac",
	"ffbb67",
	"57bfff",
	"ff7346",
	"efaa78",
	"ffe2a1",
	"76efe9",
	"558aff",
	"d3dcf5", "f4c2a8"
]
const FACT = [
	"Sunlight takes about eight minutes to reach Earth.",
	"A year here lasts just 88 Earth days.",
	"Venus spins backward, slowly enough to outlast its year.",
	"The oceans cover about 71% of our home.",
	"Olympus Mons towers over 20 km above the plains.",
	"The Great Red Spot is a storm wider than Earth.",
	"Countless pieces of ice make up these rings.",
	"This ice giant spins almost on its side.",
	"Winds can whip past at over 2,000 km/h.",
	"The same side always faces Earth.", "Its heart-shaped region is called Tombaugh Regio."
]
const SIGNS = [
	"MY ICE CREAM!",
	"NEED SPF 9000",
	"WHO LEFT THE OVEN ON?",
	"TAKE ME TO YOUR PIZZA",
	"ROVER ATE MY HOMEWORK",
	"JUST PASSING GAS",
	"I PUT A RING ON IT",
	"THIS WAY UP?",
	"LOST MY HAT",
	"ZERO STARS. NO AIR.", "STILL A BIG DEAL!"
]
var cam = Camera3D.new()
var ship = Node3D.new()
var sky = MultiMeshInstance3D.new()
var hud = Control.new()
var worlds = []
var spots = []
var buttons = []
var flames = []
var visited = {}
var dest = 3
var clock = 0.0
var phase = 1.0
var origin = Vector3.ZERO
var start_rot = Quaternion.IDENTITY
var velocity = Vector3.ZERO
var orbit = true
var angle = 0.0
var saucer = Node3D.new()
var signpost = Label3D.new()
var pass_time = 0.0
var reply = 0.0
var show_ui = true
var compare = false
var ring_root = Node3D.new()
const CYAN = Color("7cf7ea")
const PALE = Color("c1d5ed")
const DARK = Color("07132bea")


func _ready():
	add_child(cam)
	cam.near = 0.065
	cam.far = 6000
	cam.fov = 60
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("04071a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a4b5ed")
	env.ambient_light_energy = 0.62
	cam.environment = env
	var light = DirectionalLight3D.new()
	cam.add_child(light)
	light.rotation_degrees = Vector3(-42, -32, 0)
	light.light_energy = 1.45
	seed(482)
	make_stars()
	for i in N.size():
		var a = [0, 1.6, 3.4, 0.0, 4.6, 2.4, 5.8, 0.9, 3.8, 0, 5.25][i]
		var p = Vector3(cos(a), 0, sin(a)) * (150 + AU[i] * 35)
		if i == 0:
			p = Vector3.ZERO
		if i == 9:
			p = spots[3] + Vector3(4, 0.7, -5)
		spots.append(p)
		var globe = MeshInstance3D.new()
		var ball = SphereMesh.new()
		ball.radial_segments = 128
		ball.rings = 64
		globe.mesh = ball
		globe.scale = Vector3.ONE * R[i] * 2
		globe.position = p
		var mat = ShaderMaterial.new()
		mat.shader = preload("res://planet.gdshader")
		var file = "venus_atmosphere" if i == 2 else N[i].to_lower()
		var img = Image.new()
		img.load_jpg_from_buffer(FileAccess.get_file_as_bytes("res://" + file + ".jpg"))
		img.generate_mipmaps()
		mat.set_shader_parameter("surface_map", ImageTexture.create_from_image(img))
		mat.set_shader_parameter("rim", Color(TINT[i]))
		mat.set_shader_parameter("star", i == 0)
		mat.set_shader_parameter("pluto", i == 10)
		globe.material_override = mat
		add_child(globe)
		worlds.append(globe)
	add_child(ring_root)
	ring_root.position = spots[6]
	ring_root.rotation_degrees = Vector3(22, 0, -14)
	for j in 49:
		if j in [7, 26, 27, 28, 44]:
			continue
		var tor = TorusMesh.new()
		tor.rings = 160
		tor.ring_segments = 6
		tor.outer_radius = 11.8 + j * 0.21
		tor.inner_radius = tor.outer_radius - 0.205
		part(
			ring_root,
			Vector3.ZERO,
			Vector3(1, 0.22, 1),
			Color("f9dcad") * randf_range(0.45, 1.0),
			tor,
			true
		)
	make_ship()
	make_visitor()
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.draw.connect(paint)
	for i in N.size():
		var b = Button.new()
		b.position = Vector2(39 + i * 110, 635)
		b.size = Vector2(102, 48)
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.pressed.connect(jump.bind(i))
		b.add_theme_font_size_override("font_size", 15)
		hud.add_child(b)
		buttons.append(b)
	arrive()


func part(parent, p, s, c, shape = null, lit = false):
	var m = MeshInstance3D.new()
	m.mesh = shape if shape else SphereMesh.new()
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(c)
	if lit:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material_override = mat
	m.position = p
	m.scale = s
	parent.add_child(m)
	return m


func make_stars():
	add_child(sky)
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var star = SphereMesh.new()
	star.radial_segments = 6
	star.rings = 3
	mm.mesh = star
	mm.instance_count = 12500
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	sky.material_override = m
	for i in mm.instance_count:
		var p = Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1))
		if i % 2 == 0:
			p.y = p.x * 0.37 + randfn(0, 0.14)
		var size = 2.1 + pow(randf(), 5) * 10
		mm.set_instance_transform(
			i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * size), p.normalized() * 3200)
		)
		mm.set_instance_color(
			i, Color(["b6cfff", "ffdfbd", "ffffff", "90b6ff"].pick_random()) * randf_range(0.4, 1)
		)
	sky.multimesh = mm


func make_ship():
	cam.add_child(ship)
	ship.position = Vector3(0, -0.055, -0.18)
	ship.scale = Vector3.ONE * 0.012
	var white = "f1f1e6"
	var red = "ff492b"
	var navy = "1b2947"
	part(ship, Vector3.ZERO, Vector3(1.33, 1.23, 4.4), white)
	part(ship, Vector3(0, 0.39, -0.46), Vector3(1, 0.91, 2.35), navy)
	part(ship, Vector3(0, 0.46, -0.51), Vector3(0.89, 0.88, 2.16), "228cb3")
	for side in [-1, 1]:
		var wing = part(
			ship, Vector3(side * 1.08, -0.08, 0.4), Vector3(2.32, 0.16, 0.92), white, BoxMesh.new()
		)
		wing.rotation.y = -side * 0.45
		part(ship, Vector3(side * 1.96, 0, 0.88), Vector3(0.43, 0.46, 2.13), red)
		part(ship, Vector3(side * 1.96, 0.19, 0.87), Vector3(0.09, 0.1, 0.92), CYAN, null, true)
		var fin = part(
			ship, Vector3(side * 0.72, 0.39, 1.08), Vector3(0.12, 1.23, 0.76), red, BoxMesh.new()
		)
		fin.rotation.z = -side * 0.35
		fin.rotation.x = 0.4
	for x in [-1.96, 0.0, 1.96]:
		var k = 1.0 if x == 0 else 0.43
		part(ship, Vector3(x, 0, 1.72), Vector3(k, k, 0.9), navy)
		part(ship, Vector3(x, 0, 1.94), Vector3(k * 0.82, k * 0.82, 0.6), CYAN, null, true)
		flames.append(
			part(ship, Vector3(x, 0, 2.12), Vector3(k * 0.57, k * 0.57, 1), "eaffff", null, true)
		)


func make_visitor():
	cam.add_child(saucer)
	saucer.scale = Vector3.ONE * 0.005
	part(saucer, Vector3.ZERO, Vector3(3.6, 0.72, 2.3), "9161dc")
	part(saucer, Vector3(0, 0.2, 0), Vector3(3, 0.57, 2), "d0d2fe")
	part(saucer, Vector3(0, 0.68, 0), Vector3(1.44, 1.51, 1.3), "86ff97", null, true)
	for x in [-1, 1]:
		part(saucer, Vector3(x * 0.29, 0.83, 0.56), Vector3(0.26, 0.46, 0.22), "131338").rotation.z = (
			-0.4 * x
		)
	for x in range(-3, 4):
		part(
			saucer,
			Vector3(x * 0.46, -0.03, 1.08 - 0.055 * x * x),
			Vector3.ONE * 0.18,
			"ffdc66",
			null,
			true
		)
	saucer.add_child(signpost)
	signpost.position = Vector3(0, -1.22, 0)
	signpost.font_size = 56
	signpost.pixel_size = 0.011
	signpost.outline_size = 18
	signpost.modulate = Color("ffea82")


func panel(color, border):
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	return style


func refresh():
	for i in N.size():
		var b = buttons[i]
		b.text = ("P" if i == 10 else str(i)) + "  " + N[i]
		var c = Color(TINT[i])
		b.add_theme_color_override("font_color", Color("07132b") if i == dest else PALE)
		b.add_theme_color_override("font_hover_color", Color.WHITE)
		b.add_theme_stylebox_override(
			"normal", panel(c if i == dest else DARK, c if visited.has(i) else Color("304364"))
		)
		for state in ["hover", "pressed"]:
			b.add_theme_stylebox_override(state, panel(Color("234365"), c))


func jump(i):
	compare = false
	dest = i
	phase = 0.0
	angle = 0
	origin = cam.position
	start_rot = cam.quaternion
	velocity = Vector3.ZERO
	orbit = true
	refresh()
	chime(240)


func arrive():
	phase = 1
	visited[dest] = true
	pass_time = 0.0
	if dest == 10:
		worlds[10].rotation.y = PI
	reply = 0
	refresh()
	chime(510)


func chime(hz):
	var player = AudioStreamPlayer.new()
	var wave = AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var data = PackedByteArray()
	data.resize(22050)
	for j in 11025:
		var t = j / 22050.0
		var v = sin(TAU * hz * t) * exp(-9 * t)
		if t > 0.12:
			v += sin(TAU * hz * 1.5 * (t - 0.12)) * exp(-10 * (t - 0.12))
		data.encode_s16(j * 2, int(v * 3800))
	wave.data = data
	player.stream = wave
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()


func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode >= KEY_0 and e.keycode <= KEY_9:
			jump(e.keycode - KEY_0)
		if e.keycode == KEY_P:
			jump(10)
		if e.keycode == KEY_SPACE:
			jump(dest)
		if e.keycode == KEY_M:
			compare = not compare
			show_ui = true
			hud.visible = true
		if e.keycode == KEY_H:
			chime(380)
			reply = 3
			if pass_time > 10 or pass_time < 2:
				pass_time = 4
		if e.keycode == KEY_TAB:
			show_ui = not show_ui
			hud.visible = show_ui
	if (
		e is InputEventMouseMotion
		and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
		and phase >= 1
	):
		orbit = false
		cam.rotation.y -= e.relative.x * 0.004
		cam.rotation.x = clampf(cam.rotation.x - e.relative.y * 0.004, -1.5, 1.5)


func held(k):
	return float(Input.is_key_pressed(k))


func _process(dt):
	clock += dt
	for i in N.size():
		worlds[i].rotate_y(dt * (-0.038 if i in [2, 7] else 0.038))
	var center: Vector3 = spots[dest]
	var r: float = R[dest]
	var steer = Vector2(held(KEY_LEFT) - held(KEY_RIGHT), held(KEY_UP) - held(KEY_DOWN))
	var thrust = Vector3(
		held(KEY_D) - held(KEY_A), held(KEY_E) - held(KEY_Q), held(KEY_S) - held(KEY_W)
	)
	var boost = Input.is_key_pressed(KEY_SHIFT)
	var dist = r * (4.95 if dest == 6 else 3.24)
	if phase < 1:
		phase = minf(1, phase + dt / 2.35)
		var u = smoothstep(0, 1, phase)
		var goal = center + Vector3(0, 0, dist)
		cam.position = (
			origin.lerp(goal, u) + Vector3.UP * sin(u * PI) * origin.distance_to(goal) * 0.38
		)
		cam.quaternion = start_rot.slerp(Quaternion.from_euler(Vector3(-0.066, 0.18, 0)), u)
		if phase >= 1:
			arrive()
	elif orbit and thrust == Vector3.ZERO and steer == Vector2.ZERO:
		angle += dt * 0.021
		cam.position = center + Vector3(sin(angle), 0, cos(angle)) * dist
		cam.rotation = Vector3(-0.066, angle + 0.18, 0)
	else:
		orbit = false
		cam.rotation.y += steer.x * dt * 1.36
		cam.rotation.x = clampf(cam.rotation.x + steer.y * dt * 1.2, -1.5, 1.5)
		var clearance = 1000.0
		for i in N.size():
			clearance = minf(clearance, cam.position.distance_to(spots[i]) - R[i])
		var speed = clampf(clearance * 0.72, 0.14, 25.0) * (4 if boost else 1)
		velocity = velocity.lerp(cam.basis * thrust.normalized() * speed, 1 - exp(-dt * 10))
		cam.position += velocity * minf(dt, 0.04)
		for i in N.size():
			var diff: Vector3 = cam.position - spots[i]
			var limit: float = R[i] * 1.05 + 0.26
			if diff.length() < limit:
				cam.position = spots[i] + diff.normalized() * limit
				velocity = Vector3.ZERO
	sky.position = cam.position
	ship.rotation.z = lerpf(ship.rotation.z, steer.x * 0.44 - thrust.x * 0.32, 1 - exp(-dt * 6))
	ship.rotation.x = 0.25 + sin(clock * 2) * 0.031
	for f in flames:
		f.scale.z = (2.6 if thrust.z < 0 or phase < 1 else 0.64) + 0.16 * sin(clock * 39)
	cam.fov = 60 + sin(phase * PI) * 24
	pass_time = fmod(pass_time + dt, 23.0)
	reply -= dt
	saucer.visible = phase >= 1 and pass_time < 12
	saucer.position = Vector3((pass_time - 6) * 0.027, 0.032 + sin(clock * 2) * 0.004, -0.121)
	saucer.rotation.z = sin(clock * 3) * 0.09
	signpost.text = SIGNS[dest]
	if reply > 0:
		signpost.text = ["BEEP TO YOU TOO!", "I COME IN PEAS", "NICE ROCKET!"][dest % 3]
	hud.queue_redraw()


func label(x, y, txt, size, col = Color.WHITE):
	hud.draw_string(
		ThemeDB.fallback_font, Vector2(x, y), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col
	)


func sparkles():
	if phase < 1:
		return
	if reply > 0:
		var t = 3 - reply
		var start = cam.unproject_position(saucer.global_position)
		for i in 36:
			var v = Vector2.from_angle(i * 2.4)
			var pos = start + v * (54 + t * (52 + i % 6 * 23)) + Vector2.DOWN * 35 * t * t
			var color = Color(TINT[i % N.size()], reply / 3)
			hud.draw_line(pos, pos + v * 9, color, 3, true)
	if pass_time > 13 and pass_time < 19:
		var t = (pass_time - 13) / 6
		var pos = Vector2(1560 - t * 1780, 98 + t * 240)
		for i in 52:
			var k = 1.0 - i / 52.0
			hud.draw_circle(pos + Vector2(i * 4, -i * 0.54), k * 8, Color(0.34, 0.94, 1, k * 0.32))
		hud.draw_circle(pos, 12, Color.WHITE, true, -1, true)
		for i in [-1, 1]:
			hud.draw_circle(pos + Vector2(i * 4, -2), 1.8, DARK)
		hud.draw_arc(pos, 5, 0.3, 2.84, 12, DARK, 1.5, true)


func paint():
	if compare:
		scale_chart()
		return
	sparkles()
	var c = Color(TINT[dest])
	hud.draw_style_box(panel(DARK, Color("283d5a")), Rect2(35, 33, 327, 69))
	hud.draw_arc(Vector2(72, 67), 18, 0, TAU, 48, CYAN, 2, true)
	hud.draw_circle(Vector2(72, 67), 8, Color("ffb266"))
	hud.draw_circle(Vector2(87, 57), 4, CYAN)
	label(107, 74, "My Scale Solar System", 21)
	label(1050, 57, "FLIGHT LOG     %02d / %d" % [visited.size(), N.size()], 16, CYAN)
	for i in N.size():
		hud.draw_rect(
			Rect2(1050 + i * 17, 71, 13, 4), Color(TINT[i]) if visited.has(i) else Color("354864")
		)
	if phase < 1:
		for j in 95:
			var v = Vector2.from_angle(j * 2.4)
			var length = fmod(clock * 520 + j * 173, 680)
			hud.draw_line(
				Vector2(640, 360) + v * length,
				Vector2(640, 360) + v * (length + sin(phase * PI) * 80),
				Color(0.55, 0.9, 1, 0.52),
				1.6,
				true
			)
		label(530, 302, "IN TRANSIT    /    " + N[dest].to_upper(), 19, CYAN)
	else:
		hud.draw_style_box(panel(DARK, Color("334764")), Rect2(45, 403, 459, 186))
		label(68, 435, "ORBIT ASSIST" if orbit else "FREE FLIGHT    /    TRACKING", 15, CYAN)
		label(67, 485, N[dest], 40, c)
		if dest == 10:
			label(211, 481, "DWARF PLANET", 16, c)
		label(68, 514, "%.3f Earth radii    •    %.2f AU average" % [R[dest], AU[dest]], 16, PALE)
		label(68, 541, FACT[dest], 14)
		label(68, 569, "On 30 × 45 cm paper     /     " + paper_size(dest) + " across", 15, CYAN)
		if not orbit:
			var d: Vector3 = cam.to_local(spots[dest])
			var pt = Vector2(d.x, -d.y)
			if d.z < 0:
				pt = cam.unproject_position(spots[dest]) - Vector2(640, 360)
			else:
				pt = pt.normalized() * 1200
			pt = pt.limit_length(270) + Vector2(640, 360)
			hud.draw_arc(pt, 14, 0, TAU, 32, c, 2, true)
			label(pt.x + 20, pt.y + 6, N[dest], 15, c)
	hud.draw_rect(Rect2(0,686,1280,34),DARK)
	label(46, 709, "CLICK TO FLY    /    0 – 9 / P", 14, CYAN)
	label(
		248,
		709,
		"WASD  Move     Q/E  Down/up     Arrows or right drag  Steer     Shift  Boost     Space  Return     H  Honk     M  Sizes     Tab  HUD",
		14,
		PALE
	)
	if visited.size() == N.size():
		label(536, 55, "★  Solar system explorer  ★", 18, Color("ffda81"))


const PAPER_SUN_CM = 26.0

func paper_size(i):
	return "%.3f cm" % (PAPER_SUN_CM * R[i] / R[0])

func scale_chart():
	hud.draw_rect(Rect2(0, 0, 1280, 720), Color("050c21ff"))
	label(194, 68, "How big on 30 × 45 cm paper?", 36)
	label(194, 110, "Printed diameters in cm with a 26 cm Sun. The screen shows relative sizes.", 19, PALE)
	label(1060, 70, "M    /    BACK", 17, CYAN)
	var sun_center = Vector2(-1050, 345)
	hud.draw_circle(sun_center, 1201.2, Color("ffae46"), true, -1, true)
	label(38, 346, "Sun", 24, DARK)
	label(20, 377, "109.2×", 18, DARK)
	label(20, 408, "26 cm", 18, DARK)
	var x_positions = [0, 182, 265, 345, 421, 592, 830, 986, 1094, 0, 1200]
	for i in [1,2,3,4,5,6,7,8,10]:
		var x = x_positions[i]
		var c = Color(TINT[i])
		hud.draw_circle(Vector2(x, 345), R[i] * 11, c, true, -1, true)
		hud.draw_line(Vector2(x, 360 + R[i] * 11), Vector2(x, 493), Color("33435b"))
		hud.draw_string(
			ThemeDB.fallback_font,
			Vector2(x - 43, 520),
			N[i],
			HORIZONTAL_ALIGNMENT_CENTER,
			86,
			17,
			c
		)
		hud.draw_string(
			ThemeDB.fallback_font,
			Vector2(x - 43, 547),
			"%.2f×" % R[i],
			HORIZONTAL_ALIGNMENT_CENTER,
			86,
			16,
			PALE
		)
		hud.draw_string(ThemeDB.fallback_font, Vector2(x-39,573), paper_size(i), HORIZONTAL_ALIGNMENT_CENTER, 78, 14, CYAN)
	label(190, 613, "Moon     0.273×     " + paper_size(9) + "          /          × compares diameter with Earth. Rings and orbital distances excluded.", 16, PALE)
