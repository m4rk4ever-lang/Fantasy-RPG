class_name Tutorial
extends Node
## Step-by-step tips for the first quarter hour (review 15-11-2026, owner: pop-up and chat both).
## One tip at a time: a card at the top of the screen and the same line in the chat log.
## A tip appears when its moment comes (near Brenna, first enemy close, hurt, level up) and goes
## away once the player has done it, or after its time runs out. Seen tips are stored as quest
## flags ("tip_<id>"), so they are saved with the game and never repeat.

const MIN_SHOW: float = 3.0

var player: Player
var hud: Hud
var main: Node
var active: bool = false

var _steps: Array[Dictionary] = []
var _current: Dictionary = {}
var _shown_for: float = 0.0
var _events: Dictionary = {}
var _start_pos: Vector3
var _cooldown: float = 0.0


func setup(p_main: Node, p_player: Player, p_hud: Hud) -> void:
	main = p_main
	player = p_player
	hud = p_hud
	var q: QuestLog = player.quests
	_steps = [
		{"id": "move", "text": "[b][color=#f2d48a]Click[/color][/b] the ground or use [b][color=#f2d48a]WASD[/color][/b] to walk. Follow the worn path south to Saltwick.",
			"when": func() -> bool: return true,
			"done": func() -> bool: return player.global_position.distance_to(_start_pos) > 8.0, "max": 30.0},
		{"id": "camera", "text": "Hold the [b][color=#f2d48a]middle mouse button[/color][/b] or use the [b][color=#f2d48a]arrow keys[/color][/b] to look around. [b][color=#f2d48a]Scroll[/color][/b] to zoom.",
			"when": func() -> bool: return _seen("move"),
			"done": func() -> bool: return _events.has("look"), "max": 12.0},
		{"id": "run", "text": "Press [b][color=#f2d48a]Shift[/color][/b] or [b][color=#f2d48a]Space[/color][/b] to switch running on or off. Running costs stamina.",
			"when": func() -> bool: return _seen("camera"),
			"done": func() -> bool: return _events.has("run"), "max": 12.0},
		{"id": "talk", "text": "That is Brenna Gale, the harbourmaster. A [b][color=#f2d48a]![/color][/b] means she has work for you. [b][color=#f2d48a]Click her[/color][/b] to talk.",
			"when": func() -> bool: return not q.has_flag("met_brenna") and _near_brenna(22.0),
			"done": func() -> bool: return q.has_flag("met_brenna"), "max": 40.0},
		{"id": "quests", "text": "Press [b][color=#f2d48a]L[/color][/b] for your quest log. The tracker on the right always shows your next step.",
			"when": func() -> bool: return q.state("ashes_on_the_shore") == "active" and not _dialogue_open(),
			"done": func() -> bool: return _events.has("quest_log"), "max": 14.0},
		{"id": "combat", "text": "A Hollowed. [b][color=#f2d48a]Click it[/color][/b] to attack. With auto retaliate on ([b][color=#f2d48a]R[/color][/b]) you also strike back by yourself.",
			"when": func() -> bool: return _enemy_near(18.0),
			"done": func() -> bool: return _events.has("kill"), "max": 25.0},
		{"id": "skills", "text": "Your skills sit on [b][color=#f2d48a]1-4[/color][/b]. Every hit builds [b][color=#d9552e]Fury[/color][/b]; strong skills spend it.",
			"when": func() -> bool: return _events.has("kill") or _events.has("hit"),
			"done": func() -> bool: return _events.has("skill"), "max": 14.0},
		{"id": "loot", "text": "The Hollowed leave something behind. [b][color=#f2d48a]Click the glow[/color][/b] to pick it up, and press [b][color=#f2d48a]I[/color][/b] to open your backpack.",
			"when": func() -> bool: return _events.has("kill"),
			"done": func() -> bool: return _events.has("loot") and _events.has("backpack"), "max": 20.0},
		{"id": "eat", "text": "Hurt? [b][color=#f2d48a]Eat[/color][/b] something from your backpack, or drag food to a free slot on the action bar. Back off and a Hollowed loses interest.",
			"when": func() -> bool: return player.health < player.max_health * 0.55,
			"done": func() -> bool: return player.health > player.max_health * 0.8, "max": 14.0},
		{"id": "level", "text": "You have a skill point. Press [b][color=#f2d48a]K[/color][/b] to open the skill tree and spend it.",
			"when": func() -> bool: return player.progression.skill_points > 0,
			"done": func() -> bool: return _events.has("skill_tree") or player.progression.skill_points == 0, "max": 16.0},
		{"id": "shop", "text": "The provisioner on the square sells potions. [b][color=#f2d48a]Right-click[/color][/b] a potion on the action bar to let it drink itself when your health runs low.",
			"when": func() -> bool: return q.state("ashes_on_the_shore") == "done" and not _dialogue_open(),
			"done": func() -> bool: return _events.has("bought"), "max": 18.0},
		{"id": "dungeon", "text": "The Undercroft lies behind the door at the foot of the Veilspire's crag. Bring food. The Hollowed below are stronger.",
			"when": func() -> bool: return q.state("the_dark_spire") == "active" and not _dialogue_open(),
			"done": func() -> bool: return q.has_flag("entered_undercroft"), "max": 16.0},
	]


## Starts the tips (new game after the wake-up, or after loading a save).
func begin() -> void:
	_start_pos = player.global_position
	active = true


## Gameplay events the tips listen for: "kill", "hit", "skill", "loot", "bought".
func notify(event: String) -> void:
	_events[event] = true


func _input(event: InputEvent) -> void:
	if not active:
		return
	if event.is_action_pressed("quest_log"):
		_events["quest_log"] = true
	elif event.is_action_pressed("inventory"):
		_events["backpack"] = true
	elif event.is_action_pressed("skill_tree"):
		_events["skill_tree"] = true
	elif event.is_action_pressed("toggle_run"):
		_events["run"] = true
	elif event.is_action_pressed("zoom_in") or event.is_action_pressed("zoom_out") or event.is_action_pressed("look_left") or event.is_action_pressed("look_right"):
		_events["look"] = true
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_MIDDLE:
		_events["look"] = true


func _process(delta: float) -> void:
	if not active or player == null:
		return
	if not _current.is_empty():
		_shown_for += delta
		var done: bool = (_current["done"] as Callable).call()
		if (done and _shown_for > MIN_SHOW) or _shown_for > float(_current["max"]):
			hud.hide_tip()
			_current = {}
			_cooldown = 1.5
		return
	_cooldown -= delta
	if _cooldown > 0.0:
		return
	for st: Dictionary in _steps:
		if _seen(st["id"]):
			continue
		if (st["when"] as Callable).call():
			# Already done before the tip came up (a fast player): mark it, say nothing.
			if (st["done"] as Callable).call() and st["id"] != "move":
				player.quests.flags["tip_" + st["id"]] = true
				continue
			_show(st)
			return


func _show(st: Dictionary) -> void:
	_current = st
	_shown_for = 0.0
	player.quests.flags["tip_" + st["id"]] = true
	hud.show_tip(st["text"])
	hud.add_chat("Tip", st["text"])


func _seen(id: String) -> bool:
	return player.quests.flags.get("tip_" + id, false)


func _near_brenna(dist: float) -> bool:
	var arena: Variant = main.get("arena")
	if arena == null or (arena as TestArena).village == null or (arena as TestArena).village.brenna == null:
		return false
	return player.global_position.distance_to((arena as TestArena).village.brenna.global_position) < dist


func _enemy_near(dist: float) -> bool:
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		if e is Node3D and is_instance_valid(e) and (e as Node3D).global_position.distance_to(player.global_position) < dist:
			return true
	return false


func _dialogue_open() -> bool:
	var d: Variant = main.get("dialogue")
	return d is DialogueWindow and (d as DialogueWindow).is_open()
