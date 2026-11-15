class_name SaltwickTalk
extends RefCounted
## Conversations in Saltwick besides Brenna: Maren the provisioner (a shop through the dialogue
## window: buy potions and food, sell what the Hollowed leave behind) and Sister Ilsabet of the
## Pale Archive, the first face of another faction (review 15-11-2026, owner chose the Archive).

const MAREN := "Maren Tull, Provisioner"
const ILSABET := "Sister Ilsabet, Pale Archive"
const STOCK: Array[String] = ["healing_potion", "fury_draught", "salted_fish"]
const SELLABLE: Array[String] = ["hollow_fang", "warden_sigil"]
## The Archive pays a little better for Veil Dust than the stall does.
const ARCHIVE_DUST_PRICE: int = 6

var window: DialogueWindow
var inventory: Inventory
var quests: QuestLog
var hud: Hud
var on_bought: Callable


func _init(w: DialogueWindow, inv: Inventory, q: QuestLog, h: Hud) -> void:
	window = w
	inventory = inv
	quests = q
	hud = h


# --- Maren, provisioner ---

func maren() -> void:
	var first: bool = not quests.has_flag("met_maren")
	quests.set_flag("met_maren")
	var text: String = "Potions, fish and no questions. Well, some questions. Mostly about payment." if not first else "A Warden! First one this year. First one this century, actually. I sell potions for the brave and fish for the hungry. Usually that's the same person."
	window.show_line(MAREN, text + "\n[You have %d coins.]" % inventory.coins, _shop_options())


func _shop_options() -> Array:
	var opts: Array = []
	for id: String in STOCK:
		var d: Dictionary = Inventory.item_data(id)
		opts.append(["Buy %s (%d coins)" % [d["name"], int(d["price"])], _buy.bind(id)])
	var junk: int = _junk_value()
	if junk > 0:
		opts.append(["Sell claws and sigils (%d coins)" % junk, _sell_junk])
	else:
		opts.append(["Goodbye.", _bye])
	return opts


func _buy(id: String) -> void:
	var d: Dictionary = Inventory.item_data(id)
	var price: int = int(d["price"])
	if inventory.coins < price:
		window.show_line(MAREN, "That's %d coins, and you have %d. I do accept Veil Dust, but only as a joke. The Archive buys it, ask the Sister on the lane." % [price, inventory.coins], [["Back to the goods.", maren], ["Goodbye.", _bye]])
		return
	if not inventory.add(id, 1):
		window.show_line(MAREN, "Your pack is full. I'd offer a bag, but then I'd have to sell you a bag.", [["Back to the goods.", maren], ["Goodbye.", _bye]])
		return
	inventory.coins -= price
	inventory.changed.emit()
	if on_bought.is_valid():
		on_bought.call()
	var tip: String = ""
	if d.get("potion", false) and not quests.has_flag("tip_auto_explained"):
		quests.set_flag("tip_auto_explained")
		tip = " Put it on your action bar and right-click it: it'll drink itself when things get grim."
	window.show_line(MAREN, "One %s. Pleasure doing business.%s\n[You have %d coins.]" % [d["name"], tip, inventory.coins], _shop_options())


func _junk_value() -> int:
	var total: int = 0
	for id: String in SELLABLE:
		total += inventory.count_of(id) * int(Inventory.item_data(id).get("value", 0))
	return total


func _sell_junk() -> void:
	var total: int = _junk_value()
	for id: String in SELLABLE:
		var n: int = inventory.count_of(id)
		if n > 0:
			inventory.remove(id, n)
	inventory.add("coins", total)
	window.show_line(MAREN, "Claws for fish hooks, sigils for the collectors in the city. Everyone wins. Mostly me. (+%d coins)" % total, _shop_options())


# --- Sister Ilsabet, Pale Archive ---

func ilsabet() -> void:
	var first: bool = not quests.has_flag("met_ilsabet")
	quests.set_flag("met_ilsabet")
	var text: String = "The Archive remembers, Warden, so that the rest of the world may forget in peace. What do you need?"
	if first:
		text = "A Warden, walking and talking. The Archive's ledgers say your order ended a thousand years ago. I shall have to correct them. In pencil, for now."
	window.show_line(ILSABET, text, _ilsabet_options())


func _ilsabet_options() -> Array:
	var opts: Array = [
		["What is the Pale Archive?", _archive],
		["What happened to the Wardens?", _wardens],
	]
	var dust: int = inventory.count_of("veil_dust")
	var keep: int = _dust_to_keep()
	if dust > keep:
		opts.append(["Sell Veil Dust (%d for %d coins)" % [dust - keep, (dust - keep) * ARCHIVE_DUST_PRICE], _sell_dust])
	opts.append(["Farewell.", _bye])
	return opts


## Do not buy the dust Brenna's quest still needs.
func _dust_to_keep() -> int:
	return int(QuestLog.QUESTS["ashes_on_the_shore"]["needed"]) if quests.state("ashes_on_the_shore") == "active" else 0


func _archive() -> void:
	window.show_line(ILSABET, "We serve Isseth, the Veiled, who keeps what was. Every name, every oath, every debt. We collect Veil Dust because it remembers too: what a Hollowed was, before it forgot itself.", [
		["Before it forgot itself?", _hollowed],
		["Back.", ilsabet],
	])


func _hollowed() -> void:
	window.show_line(ILSABET, "The Hollowed were people once. The Veil took their names. We think the shard above the vale is the reason it takes more of them now. The Archive would very much like to know who put it there.", [
		["So would I.", ilsabet],
	])


func _wardens() -> void:
	window.show_line(ILSABET, "They kept the Veilspires lit, and the lit spires kept the Veil thin. One night, all at once, the order was gone. Not dead. Gone. Our ledgers have an empty page where their ending should be. Someone tore it out.", [
		["Who would do that?", _who],
		["Back.", ilsabet],
	])


func _who() -> void:
	window.show_line(ILSABET, "Someone who wanted to be forgotten. Or someone who wanted the Wardens to be. Relight your spire, Warden, and perhaps the stone will remember what the paper won't.", [
		["I will.", _bye],
	])


func _sell_dust() -> void:
	var n: int = inventory.count_of("veil_dust") - _dust_to_keep()
	if n <= 0:
		ilsabet()
		return
	inventory.remove("veil_dust", n)
	inventory.add("coins", n * ARCHIVE_DUST_PRICE)
	window.show_line(ILSABET, "Thank you. Each grain is a name we may yet give back. (+%d coins)" % (n * ARCHIVE_DUST_PRICE), _ilsabet_options())


func _bye() -> void:
	window.close()
