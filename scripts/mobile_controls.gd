extends Control
## Lightweight multi-touch controls: left virtual joystick, sprint and jump.
## The overlay is only instantiated on mobile devices.

const JOYSTICK_RADIUS := 76.0
const DEAD_ZONE := 0.18
const BUTTON_RADIUS := 48.0

var joystick_touch := -1
var jump_touch := -1
var sprint_touch := -1
var joystick_origin := Vector2.ZERO
var joystick_vector := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(true)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_handle_touch_start(event.index, event.position)
		else:
			_handle_touch_end(event.index)
	elif event is InputEventScreenDrag:
		if event.index == joystick_touch:
			joystick_vector = (event.position - joystick_origin).limit_length(JOYSTICK_RADIUS) / JOYSTICK_RADIUS
			_update_movement_actions()
			queue_redraw()

func _handle_touch_start(index: int, position: Vector2) -> void:
	var size := get_viewport_rect().size
	if position.x < size.x * 0.48 and joystick_touch == -1:
		joystick_touch = index
		joystick_origin = Vector2(130.0, size.y - 132.0)
		joystick_vector = (position - joystick_origin).limit_length(JOYSTICK_RADIUS) / JOYSTICK_RADIUS
		_update_movement_actions()
		queue_redraw()
		return

	if position.x >= size.x * 0.48:
		var jump_center := Vector2(size.x - 100.0, size.y - 125.0)
		var sprint_center := Vector2(size.x - 220.0, size.y - 100.0)
		if position.distance_to(jump_center) <= BUTTON_RADIUS * 1.35 and jump_touch == -1:
			jump_touch = index
			Input.action_press("jump")
			queue_redraw()
		elif position.distance_to(sprint_center) <= BUTTON_RADIUS * 1.35 and sprint_touch == -1:
			sprint_touch = index
			Input.action_press("sprint")
			queue_redraw()

func _handle_touch_end(index: int) -> void:
	if index == joystick_touch:
		joystick_touch = -1
		joystick_vector = Vector2.ZERO
		_release_movement_actions()
	if index == jump_touch:
		jump_touch = -1
		Input.action_release("jump")
	if index == sprint_touch:
		sprint_touch = -1
		Input.action_release("sprint")
	queue_redraw()

func _update_movement_actions() -> void:
	_set_action("move_left", joystick_vector.x < -DEAD_ZONE)
	_set_action("move_right", joystick_vector.x > DEAD_ZONE)
	_set_action("move_forward", joystick_vector.y < -DEAD_ZONE)
	_set_action("move_back", joystick_vector.y > DEAD_ZONE)

func _release_movement_actions() -> void:
	for action_name in ["move_left", "move_right", "move_forward", "move_back"]:
		Input.action_release(action_name)

func _set_action(action_name: String, pressed: bool) -> void:
	if pressed:
		Input.action_press(action_name)
	else:
		Input.action_release(action_name)

func _draw() -> void:
	var size := get_viewport_rect().size
	var base := Vector2(130.0, size.y - 132.0)
	var knob := base + joystick_vector * JOYSTICK_RADIUS
	draw_circle(base, JOYSTICK_RADIUS, Color(0.08, 0.10, 0.14, 0.42))
	draw_arc(base, JOYSTICK_RADIUS, 0.0, TAU, 48, Color(0.8, 0.86, 0.95, 0.65), 3.0)
	draw_circle(knob, 31.0, Color(0.72, 0.82, 0.96, 0.72))

	var jump_center := Vector2(size.x - 100.0, size.y - 125.0)
	var sprint_center := Vector2(size.x - 220.0, size.y - 100.0)
	draw_circle(jump_center, BUTTON_RADIUS, Color(0.12, 0.55, 0.88, 0.72) if jump_touch != -1 else Color(0.08, 0.10, 0.14, 0.52))
	draw_circle(sprint_center, BUTTON_RADIUS, Color(0.16, 0.62, 0.36, 0.72) if sprint_touch != -1 else Color(0.08, 0.10, 0.14, 0.52))
	draw_string(ThemeDB.fallback_font, jump_center + Vector2(-20, 7), "JUMP", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
	draw_string(ThemeDB.fallback_font, sprint_center + Vector2(-27, 7), "RUN", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
