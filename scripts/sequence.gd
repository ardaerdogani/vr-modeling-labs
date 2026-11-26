extends Node
## Lab 2: "Make breakfast" — 12 actions that must be done in order.
## Lab 3: every action plays a sound at the object (audio feedback).

const SND = {
	"door_open": preload("res://assets/audio/door_open.wav"),
	"door_close": preload("res://assets/audio/door_close.wav"),
	"drawer": preload("res://assets/audio/drawer.wav"),
	"blender": preload("res://assets/audio/blender.wav"),
	"coffee": preload("res://assets/audio/coffee.wav"),
	"microwave": preload("res://assets/audio/microwave.wav"),
	"water": preload("res://assets/audio/water.wav"),
	"wrong": preload("res://assets/audio/wrong.wav"),
	"complete": preload("res://assets/audio/complete.wav"),
}

# target = object name in the scene, part = moving child, action = animation
const STEPS = [
	{"target": "Fridge", "part": "kitchenFridge(Clone)/doorFridge", "action": "swing_open", "sound": "door_open", "text": "Open the fridge"},
	{"target": "Fridge", "part": "kitchenFridge(Clone)/doorFridge", "action": "swing_close", "sound": "door_close", "text": "Close the fridge"},
	{"target": "UpperCabinet", "part": "kitchenCabinetUpper(Clone)/door", "action": "swing_open", "sound": "door_open", "text": "Open the wall cabinet"},
	{"target": "UpperCabinet", "part": "kitchenCabinetUpper(Clone)/door", "action": "swing_close", "sound": "door_close", "text": "Close the wall cabinet"},
	{"target": "CabinetDrawer", "part": "kitchenCabinetDrawer(Clone)/drawer", "action": "slide_out", "sound": "drawer", "text": "Open the drawer"},
	{"target": "CabinetDrawer", "part": "kitchenCabinetDrawer(Clone)/drawer", "action": "slide_in", "sound": "drawer", "text": "Close the drawer"},
	{"target": "Blender", "part": "", "action": "shake", "sound": "blender", "text": "Make a smoothie in the blender"},
	{"target": "CoffeeMachine", "part": "kitchenCoffeeMachine(Clone)/mug", "action": "slide_out", "sound": "coffee", "text": "Brew coffee and take the mug"},
	{"target": "Microwave", "part": "kitchenMicrowave(Clone)/Group", "action": "swing_open_close", "sound": "microwave", "text": "Heat food in the microwave"},
	{"target": "Stove", "part": "kitchenStove(Clone)/door", "action": "drop_open", "sound": "door_open", "text": "Open the oven"},
	{"target": "Stove", "part": "kitchenStove(Clone)/door", "action": "drop_close", "sound": "door_close", "text": "Close the oven"},
	{"target": "Sink", "part": "", "action": "shake", "sound": "water", "text": "Wash your hands at the sink"},
]

var current := 0      # index of the next step
var busy := false     # true while an animation is playing
var label: Label      # on-screen text

func _ready():
	add_to_group("sequence")
	label = Label.new()
	label.position = Vector2(20, 16)
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	var hud := CanvasLayer.new()
	hud.add_child(label)
	add_child(hud)
	_show_step()

## Called by an object when the player presses E on it.
func try_interact(prop: Node3D):
	if busy or current >= STEPS.size():
		return
	var s = STEPS[current]
	if prop.name != s.target:          # wrong object -> refuse
		_play_sound(SND.wrong, prop)
		label.text = "Not yet! Next: " + s.text
		return
	busy = true
	_play_sound(SND[s.sound], prop)    # Lab 3: audio feedback
	await _animate(prop, s)            # Lab 2: the action itself
	busy = false
	current += 1
	if current >= STEPS.size():
		_play_sound(SND.complete, prop)
	_show_step()

func _show_step():
	if current >= STEPS.size():
		label.text = "Breakfast is ready! All %d steps done." % STEPS.size()
	else:
		label.text = "Step %d/%d: %s" % [current + 1, STEPS.size(), STEPS[current].text]

## 3D sound at the object; deleted when it finishes.
func _play_sound(stream: AudioStream, at: Node3D):
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	add_child(p)
	p.global_position = at.global_position
	p.finished.connect(p.queue_free)
	p.play()

## Moves/rotates the part with a Tween and waits until it is done.
func _animate(prop: Node3D, s: Dictionary):
	var part: Node3D = prop.get_node(s.part) if s.part != "" else prop
	var t = create_tween()
	match s.action:
		"swing_open":
			t.tween_property(part, "rotation_degrees:y", -100.0, 0.6)
		"swing_close":
			t.tween_property(part, "rotation_degrees:y", 0.0, 0.6)
		"swing_open_close":
			t.tween_property(part, "rotation_degrees:y", -100.0, 0.5)
			t.tween_interval(0.8)
			t.tween_property(part, "rotation_degrees:y", 0.0, 0.5)
		"drop_open":
			t.tween_property(part, "rotation_degrees:x", 80.0, 0.6)
		"drop_close":
			t.tween_property(part, "rotation_degrees:x", 0.0, 0.6)
		"slide_out":
			t.tween_property(part, "position:z", part.position.z + 0.15, 0.5)
		"slide_in":
			t.tween_property(part, "position:z", part.position.z - 0.15, 0.5)
		"shake":
			var p0 = part.position
			for i in 10:
				t.tween_property(part, "position", p0 + Vector3(randf_range(-0.01, 0.01), 0, 0), 0.06)
			t.tween_property(part, "position", p0, 0.06)
	await t.finished
