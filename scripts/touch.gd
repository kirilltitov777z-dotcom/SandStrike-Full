extends Control
## Сенсорное управление: джойстик, зона обзора и кнопки боя.

var game: Node3D
var joy_id := -1
var joy_origin := Vector2.ZERO
var look_id := -1
var look_last := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s = get_viewport_rect().size
	mkbtn("ОГОНЬ", Vector2(s.x-205, s.y-205), Vector2(160,160), "_fire_down", "_fire_up", true)
	mkbtn("ПРЫЖОК", Vector2(s.x-360, s.y-140), Vector2(135,90), "_jump", "")
	mkbtn("ПЕРЕЗ.", Vector2(s.x-360, s.y-245), Vector2(135,75), "_reload", "")
	mkbtn("НОЖ", Vector2(s.x-135, s.y-315), Vector2(120,70), "_knife", "")
	mkbtn("ФЛИП", Vector2(s.x-135, s.y-395), Vector2(120,70), "_flip", "")
	mkbtn("СМЕНА", Vector2(s.x-270, s.y-395), Vector2(120,70), "_swap", "")
	mkbtn("ПРИСЕСТЬ", Vector2(s.x-270, s.y-315), Vector2(120,70), "_prone", "")
	mkbtn("ЗАКУПКА", Vector2(20, 100), Vector2(150,60), "_buy", "")
	mkbtn("II", Vector2(s.x-90, 20), Vector2(70,60), "_pause", "")

func mkbtn(label: String, pos: Vector2, size: Vector2, down: String, up: String, highlight := false) -> void:
	var b := Button.new()
	b.text = label
	b.position = pos
	b.size = size
	b.add_theme_font_size_override("font_size", 20 if size.x > 130 else 16)
	b.add_theme_color_override("font_color", Color("101216") if highlight else Color("eee9dd"))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("e9af52") if highlight else Color(0.08,0.1,0.1,.82)
	sb.set_corner_radius_all(12)
	sb.set_border_width_all(2)
	sb.border_color = Color("e9af52")
	b.add_theme_stylebox_override("normal", sb)
	b.button_down.connect(Callable(self, down))
	if up != "": b.button_up.connect(Callable(self, up))
	add_child(b)

func _fire_down() -> void:
	game.touch_fire = true
	if game.player: game.player.shoot()

func _fire_up() -> void:
	game.touch_fire = false

func _jump() -> void:
	game.touch_jump = true

func _reload() -> void:
	if game.player: game.player.reload_weapon()

func _knife() -> void:
	if game.player: game.player.equip("knife")

func _flip() -> void:
	if game.player: game.player.flip_knife()

func _swap() -> void:
	if game.player: game.player.equip(game.player.primary if game.player.equip_id != game.player.primary and game.player.primary != "" else game.player.secondary)

func _prone() -> void:
	game.touch_crouch = not game.touch_crouch

func _buy() -> void:
	game.buying = true
	game.hud.rebuild()

func _pause() -> void:
	game.paused = true
	game.hud.rebuild()

func _draw() -> void:
	if joy_id >= 0:
		var s = get_viewport_rect().size
		draw_circle(joy_origin, s.y*.16, Color(1,1,1,.07))
		draw_circle(joy_origin + game.touch_move * s.y*.12, s.y*.055, Color(.886,.718,.4,.55))

func _input(event: InputEvent) -> void:
	if not game or game.state == "menu" or game.buying or game.paused: return
	var s = get_viewport_rect().size
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < s.x*.42 and joy_id < 0:
				joy_id = event.index
				joy_origin = event.position
				game.touch_move = Vector2.ZERO
				queue_redraw()
			elif event.position.x >= s.x*.42 and event.position.x < s.x*.74 and look_id < 0:
				look_id = event.index
				look_last = event.position
		else:
			if event.index == joy_id:
				joy_id = -1
				game.touch_move = Vector2.ZERO
				queue_redraw()
			if event.index == look_id: look_id = -1
	elif event is InputEventScreenDrag:
		if event.index == joy_id:
			var d = (event.position - joy_origin) / (s.y*.16)
			if d.length() > 1.0: d = d.normalized()
			game.touch_move = d
			queue_redraw()
		elif event.index == look_id:
			var d = event.position - look_last
			if game.player: game.player.add_look(d.x*1.5, d.y*1.5)
			look_last = event.position
