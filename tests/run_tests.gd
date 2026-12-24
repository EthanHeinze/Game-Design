extends SceneTree
## Headless rules tests, content checks and a full-campaign balance sim.
## Run: godot --headless --path . -s tests/run_tests.gd
## Add "-- rules" for the rules alone, or "-- sim 0" to "-- sim 3" for one part of the sim, so the
## parts can run side by side.

const Bot := preload("res://tests/bot.gd")
const SIM_RUNS := 300

var failures := 0


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if not "sim" in args:
		_rules()
	if not "rules" in args:
		balance_sim(range(4) if args.is_empty() else [int(args[-1])])
	print("\n%s (%d failures)" % ["ALL PASSED" if failures == 0 else "FAILED", failures])
	quit(1 if failures > 0 else 0)


func _rules() -> void:
	test_setup()
	test_damage_and_ailments()
	test_relay()
	test_ally_targeting()
	test_downed_and_revive()
	test_dead_hand()
	test_taunt_redirects()
	test_burn_and_forget()
	test_enemy_ailments_last()
	test_fades()
	test_win_and_loss()
	test_boss_phases()
	test_traitor()
	test_told_events()
	test_art()
	test_music()
	test_content()
	test_map()
	test_run_flow()
	test_endings()
	test_events()
	test_new_mechanics()
	test_items()
	test_camp()
	test_meetings()
	test_princess()
	test_previews()
	test_people()
	test_clues()
	test_reaching()
	test_moods()
	test_who_is_where()
	test_queues()
	test_rare_luck()
	test_gifts()
	test_kingdom()
	test_scenes()
	test_scene_words()
	test_giving_back()
	test_save()


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  ok   ", msg)
	else:
		failures += 1
		print("  FAIL ", msg)


func new_combat(foe := "colossus", extra_members := []) -> CombatState:
	var run := RunState.new_run(1)
	for id in extra_members:
		run.recruit(id)
	var c := run.make_combat(foe, 1)
	for u in c.party:
		u.items = [] # plain numbers; items have a test of their own
	c.start()
	c.energy = 20
	return c


## Puts a card in hand and plays it.
func play(c: CombatState, id: String, target := "", up := false) -> bool:
	c.hand.append(CardLibrary.make(id, up))
	return c.play_card(c.hand.size() - 1, target)


func test_setup() -> void:
	print("setup")
	var c := RunState.new_run(1).make_combat("colossus", 1)
	for u in c.party:
		u.items = []
	c.start()
	check(c.hand.size() == 5 and c.draw_pile.size() == 7, "draws 5 of 12")
	check(c.energy == 3, "3 energy")


func test_damage_and_ailments() -> void:
	print("damage and ailments")
	var c := new_combat()
	play(c, "strike")
	check(c.enemy.hp == c.enemy.max_hp - 6 and c.energy == 19, "strike deals 6 and costs 1")
	var hp := c.enemy.hp
	c.enemy.exposed = 1
	play(c, "strike")
	check(c.enemy.hp == hp - 9, "exposed takes 50% more")
	hp = c.enemy.hp
	c.enemy.exposed = 0
	c.get_member("striker").weakened = 1
	play(c, "strike")
	check(c.enemy.hp == hp - 4, "weakened deals 25% less")
	hp = c.enemy.hp
	c.enemy.block = 5
	c.get_member("striker").weakened = 0
	play(c, "strike")
	check(c.enemy.hp == hp - 1, "enemy block absorbs")
	c.get_member("warden").block = 0
	play(c, "challenge")
	hp = c.enemy.hp
	play(c, "shield_slam")
	check(c.enemy.hp == hp - 6, "shield slam hits for the Warden's block")


func test_relay() -> void:
	print("relay")
	var c := new_combat()
	var hp := c.enemy.hp
	play(c, "follow_through")
	check(c.enemy.hp == hp - 5, "no relay as the first card")
	hp = c.enemy.hp
	play(c, "follow_through")
	check(c.enemy.hp == hp - 5, "no relay after the same member")
	play(c, "insight")
	hp = c.enemy.hp
	play(c, "follow_through")
	check(c.enemy.hp == hp - 11, "relay after someone else")


func test_ally_targeting() -> void:
	print("choosing an ally")
	var c := new_combat()
	check(CardLibrary.make("ward").needs_ally() and not CardLibrary.make("strike").needs_ally(), "only ally cards ask")
	play(c, "ward", "striker")
	check(c.get_member("striker").block == 7, "block goes to the chosen ally")
	c.get_member("mender").hp = 5
	c.get_member("warden").hp = 5
	play(c, "mend", "mender")
	check(c.get_member("mender").hp == 11 and c.get_member("warden").hp == 5, "heal goes to the chosen ally")


func test_downed_and_revive() -> void:
	print("downed")
	var c := new_combat()
	check(not play(c, "second_dawn"), "can't revive when nobody is down")
	c.get_member("striker").hp = 0
	check(not play(c, "strike"), "downed member's cards unplayable")
	check(play(c, "echo_hound"), "echoes always playable")
	check(play(c, "second_dawn") and c.get_member("striker").hp == 8, "revive brings them back")


func test_dead_hand() -> void:
	print("dead hands")
	# Only the Mender stands. Her card is at the bottom of the draw pile, under everybody else's.
	var deal := func(forgotten: int, hers: Array, discarded := []) -> CombatState:
		var c := new_combat()
		c.get_member("warden").hp = 0
		c.get_member("striker").hp = 0
		c.hand.clear()
		c.draw_pile.clear()
		c.discard_pile.clear()
		for id in hers:
			c.draw_pile.append(CardLibrary.make(id))
		for id in discarded:
			c.discard_pile.append(CardLibrary.make(id))
		for i in 8 - forgotten:
			c.draw_pile.append(CardLibrary.make("strike"))
		for i in forgotten:
			c.draw_pile.append(CardLibrary.make("forgotten"))
		c._start_player_turn()
		return c
	var ready := func(c: CombatState) -> Array: return range(c.hand.size()).filter(c.can_play)
	var c: CombatState = deal.call(0, ["mend"])
	check(ready.call(c).size() == 1 and c.hand.size() == 5 and c.draw_pile.size() == 4, "a dead hand is given a card from the draw pile")
	c = deal.call(0, [], ["mend"])
	check(ready.call(c).size() == 1 and c.hand.size() == 5 and c.discard_pile.size() == 1, "or from the discard pile")
	c = deal.call(0, [])
	check(ready.call(c).size() == 1 and c.hand[ready.call(c)[0]].fades, "or lent one, if they have none left")
	c = deal.call(2, ["mend"])
	check(ready.call(c).size() == 1 and c.hand.filter(func(x): return x.owner_id == "curse").size() == 2, "two Forgotten don't prevent it, and stay")
	c = deal.call(3, ["mend"])
	check(ready.call(c).is_empty(), "three Forgotten do")
	c = new_combat()
	c.get_member("warden").hp = 10
	c.hand = [CardLibrary.make("mend"), CardLibrary.make("ward")] as Array[CardDef]
	check(c.preview_ally(0, "warden")["hp"] == 6 and c.preview_ally(0, "mender")["hp"] == 0 and c.preview_ally(1, "warden")["block"] == 7
		and c.get_member("warden").hp == 10, "an ally's gain is worked out without playing the card")


func test_taunt_redirects() -> void:
	print("taunt")
	var c := new_combat()
	c.intent_target_id = "mender"
	play(c, "challenge")
	check(c.threatened_member().id == "warden", "taunt makes the Warden the target")
	c.end_turn()
	check(c.get_member("mender").hp == 22 and c.get_member("warden").hp == 32 - (11 - 6), "Warden takes the hit")


func test_burn_and_forget() -> void:
	print("burn and forgotten")
	var c := new_combat("ink_wraith", ["hexer"])
	play(c, "kindling")
	var before := c.draw_pile.size() + c.discard_pile.size() + c.hand.size()
	c.end_turn()
	check(c.enemy.hp == c.enemy.max_hp - 5 and c.enemy.burn == 4, "burn ticks then drops by 1")
	check(c.draw_pile.size() + c.discard_pile.size() + c.hand.size() == before + 1, "a Forgotten joins the deck")
	check(not play(c, "forgotten"), "Forgotten can't be played")


func test_enemy_ailments_last() -> void:
	print("ailment timing")
	var c := new_combat("paper_moth")
	c.end_turn() # Wing Dust: weaken everyone 2
	check(c.get_member("warden").weakened == 2, "fresh ailments keep full length")
	c.end_turn()
	check(c.get_member("warden").weakened == 1, "then tick down once a turn")
	c.enemy.weakened = 1
	c.end_turn()
	check(c.enemy.weakened == 0, "enemy ailments tick after it acts")


func test_fades() -> void:
	print("fades")
	var c := new_combat()
	play(c, "kindle")
	check(not c.discard_pile.any(func(card): return card.id == "kindle"), "faded card leaves the fight")


func test_win_and_loss() -> void:
	print("win/loss")
	var c := new_combat()
	var won := [null]
	c.combat_ended.connect(func(w): won[0] = w)
	c.enemy.hp = 3
	play(c, "strike")
	check(c.phase == CombatState.Phase.WON and won[0] == true, "win when the enemy hits 0")
	check(not c.can_play(0), "no plays after a win")
	var d := new_combat()
	for u in d.party:
		u.hp = 1
	d.intent_index = 1 # Sweep
	d.end_turn()
	check(d.phase == CombatState.Phase.LOST, "lose when everyone is down")


func test_boss_phases() -> void:
	print("boss phases")
	var c := new_combat("queen")
	c.enemy.hp = 60
	c.end_turn()
	check(c.second_phase and c.current_intent()["name"] == "Grief", "the Queen's second phase at half HP")
	c = new_combat("odile")
	c.enemy.hp = 60
	c.end_turn()
	check(c.second_phase and c.current_intent()["name"] == "The Spell", "and Hazel's")


## However the player treats Hazel, four people and a working deck reach the last fight.
func test_traitor() -> void:
	print("traitor")
	for kept in [true, false]:
		var how := "kept" if kept else "left behind"
		var run := RunState.new_run(1)
		run.recruit("hexer")
		run.add_card("circle_of_care", true)
		run.learn_trait({"member": "mender", "trait": "morning_rite"})
		run.member("warden")["hp"] = 1
		check(run.stand_in() == "runesmith", "%s: the recruit nobody picked is waiting" % how)
		if not kept:
			run.leave_traitor()
			check(run.member("warden")["hp"] == 1, "%s: parting heals nobody" % how)
		run.traitor_turns()
		check(run.member_ids() == ["warden", "striker", "hexer", "runesmith"], "%s: four in the last fight, Hazel not among them" % how)
		check(run.member("runesmith")["traits"].size() == 1, "%s: the newcomer has as many traits as she had" % how)
		check(run.deck.slice(-4).all(func(card): return card["up"] == kept), "%s: a latecomer's cards are upgraded" % how)
		check(run.members.all(func(m): return m["hp"] == m["max_hp"]), "%s: everyone is healed" % how)
		var c := run.make_combat("odile", 1)
		var lessons := c.draw_pile.filter(func(card): return card.owner_id == "lesson")
		check(lessons.size() == (5 if kept else 0), "%s: %d Lessons in the deck" % [how, lessons.size()])
		check(not c.draw_pile.any(func(card): return card.owner_id == "mender"), "%s: no card still needs her" % how)
		c.start()
		c.energy = 20
		if kept:
			c.get_member("warden").hp = 0
			c.get_member("striker").hp = 4
			c.hand.append(CardLibrary.make("mend", false, true))
			check(c.play_card(c.hand.size() - 1, "striker") and c.get_member("striker").hp == 10, "a Lesson works without her")
			c.hand.append(CardLibrary.make("staff_crack", false, true))
			var hp := c.enemy.hp
			check(c.play_card(c.hand.size() - 1) and c.enemy.hp == hp - 6, "even one that attacks")


func test_new_mechanics() -> void:
	print("new heroes' mechanics")
	var c := new_combat("colossus", ["bard"])
	play(c, "insight")
	var hp := c.enemy.hp
	play(c, "opening_note")
	check(c.enemy.hp == hp - 8, "Chorus counts both members who have acted")
	c = new_combat("colossus", ["duelist"])
	play(c, "en_garde")
	hp = c.enemy.hp
	c.end_turn() # Slam, 11 to the Duelist
	check(c.get_member("duelist").hp == 30 - (11 - 7) and c.enemy.hp == hp - 6, "Riposte hits back")
	check(c.get_member("duelist").riposte == 0, "and is gone next turn")
	c = new_combat("colossus", ["keeper"])
	play(c, "feed")
	hp = c.enemy.hp
	play(c, "sic_em")
	check(c.enemy.hp == hp - 4, "Biscuit bites on command")
	c.end_turn()
	check(c.enemy.hp == hp - 6 and c.get_member("keeper").companion == 2, "and again at the end of the turn, every turn")
	c = new_combat("colossus", ["sexton"])
	play(c, "strike")
	play(c, "bash")
	var before := c.hand.size()
	play(c, "exhume")
	check(c.hand.size() == before + 2 and c.discard_pile.is_empty(), "Unearth brings back discards")


func test_items() -> void:
	print("items")
	var run := RunState.new_run(1)
	run.members[0]["items"] = ["blanket", "gate_key", "whistle"]
	run.members[1]["items"] = ["feather", "loaded_dice"]
	run.members[2]["items"] = []
	var c := run.make_combat("colossus", 1)
	c.start()
	c.energy = 20
	check(c.get_member("mender").block == 3, "one that works at the start of a fight")
	var warden := c.get_member("warden")
	var block := warden.block
	play(c, "bash")
	check(warden.block == block + 3 + 3, "one for the first card each turn")
	play(c, "bash")
	check(warden.block == block + 3 + 3 + 3, "but only the first")
	var hp := c.enemy.hp
	play(c, "follow_through")
	check(c.enemy.hp == hp - 11 - 2, "one for Relay")
	play(c, "strike")
	var held := c.hand.size()
	play(c, "strike")
	check(c.hand.size() == held + 1, "one for every third card")
	c.end_turn()
	warden.hp = 20
	warden.block = 0
	c.intent_index = 0
	c.intent_target_id = "warden"
	var drawn := c.hand.size()
	c._hit(warden, 6)
	check(c.get_member("striker").block >= 8 and c.hand.size() == drawn + 1, "one for falling under half HP")
	var bad := []
	for id in PartyLibrary.MEMBERS:
		var solo := RunState.new_run(1)
		if solo.hero(id).is_empty():
			solo.recruit(id)
		for item in PartyLibrary.MEMBERS[id]["items"]:
			if not ItemLibrary.ITEMS.has(item) or not ResourceLoader.exists("res://assets/items/%s.png" % item):
				bad.append(item)
		solo.member(id)["items"] = PartyLibrary.MEMBERS[id]["items"]
		Bot.play_fight(solo.make_combat("colossus", 2))
	check(bad.is_empty(), "every item exists, has a picture and runs %s" % [bad])
	check(ItemLibrary.ITEMS.keys().all(func(i): return ItemLibrary.owner_of(i) != ""), "every item belongs to someone")
	run = RunState.new_run(4)
	check(run.item_choices().all(func(i): return ItemLibrary.owner_of(i) in run.member_ids()), "only the party's items turn up")


func test_camp() -> void:
	print("camp")
	var run := RunState.new_run(1)
	run.recruit("bard")
	run.recruit("keeper", 2, 1)
	check(run.members.size() == 4 and run.camp.size() == 1 and run.deck.size() == 16, "the fifth hero waits at camp, cards and all")
	check(run.hero("keeper")["cards"].filter(func(card): return card["up"]).size() == 2 and run.hero("keeper")["traits"].size() == 1, "having learnt a few things")
	run.add_card("flurry", true)
	run.swap("striker", "keeper")
	check("keeper" in run.member_ids() and not "striker" in run.member_ids() and run.deck.size() == 16, "swapping trades people and cards")
	check(not run.deck.any(func(card): return CardLibrary.CARDS[card["id"]]["owner"] == "striker"), "nobody's cards are left stranded")
	run.apply_ops([["hurt", "striker", 6], ["card_up", "follow_through"]])
	check(run.hero("striker")["hp"] == 18 and run.hero("striker")["cards"].size() == 6, "events still reach people at camp")
	run.swap("bard", "striker")
	check(run.deck.any(func(card): return card["id"] == "flurry" and card["up"]), "swapping back returns every card")
	run.swap("mender", "bard")
	run.traitor_turns()
	check(not run.traitor_is_here() and run.members.size() == 4 and not run.deck.any(func(card): return card.has("lesson")), "Hazel can turn from camp too")


func test_meetings() -> void:
	print("meetings")
	var counts := {}
	for s in 200:
		var run := RunState.new_run(s)
		var found := []
		for act in 3:
			for column in RunState.COLUMNS:
				run.act = act
				run.column = column
				var who := run.meeting_due()
				if who != "":
					found.append(who)
					if run.meeting_due() != "":
						found.append("twice")
		counts[found.size()] = counts.get(found.size(), 0) + 1
		if "twice" in found or found.any(func(id): return found.count(id) > 1):
			counts["repeat"] = true
	check(counts.size() == 2 and counts.has(2) and counts.has(3), "two or three different heroes a campaign %s" % counts)


## The animator relies on these: right order, and numbers frozen at the time of each blow.
func test_told_events() -> void:
	print("told events")
	var c := new_combat()
	var told := []
	c.happened.connect(func(e): told.append(e))
	var hp := c.enemy.hp
	play(c, "twin_cut")
	check(told.map(func(e): return e["type"]) == ["card", "strike", "strike"], "a card tells its play, then each hit")
	check(told[1]["units"]["colossus"].hp == hp - 4 and told[2]["units"]["colossus"].hp == hp - 8, "each hit has its own snapshot")
	told.clear()
	var victim := c.threatened_member()
	victim.hp = 1
	victim.block = 3
	c.end_turn()
	var hits := told.filter(func(e): return e["type"] == "hit")
	check(told[0]["type"] == "intent" and hits.size() == 1, "the enemy tells its move, then the hit")
	check(hits[0]["target"] == victim.id and hits[0]["lost"] == 1 and hits[0]["blocked"] == 3, "overkill isn't counted as blocked")


## Every fighter needs a jointed figure and an attack style, and every card, neighbour and effect a picture.
func test_art() -> void:
	print("art")
	var ids := PartyLibrary.MEMBERS.keys() + FoeLibrary.FOES.keys() + ["princess"]
	var bad := PackedStringArray()
	for id in CardLibrary.CARDS:
		if not ResourceLoader.exists("res://assets/cards/%s.webp" % id):
			bad.append("%s: no picture for the card" % id)
	for id in PeopleLibrary.everybody().map(func(p): return p["person"]["id"]) + ["asleep", "away"]:
		for path in [id, "faces/" + id]:
			if not ResourceLoader.exists("res://assets/people/%s.webp" % path):
				bad.append("%s: no picture at home" % path)
	for id in ids:
		if not ResourceLoader.exists("res://assets/rigs/%s.png" % id):
			bad.append("%s: not painted" % id)
			continue
		var parts := []
		var faces := []
		for part in load("res://assets/rigs/%s.json" % id).data["parts"]:
			parts.append(part["name"])
			faces.append(part.get("face", ""))
		if parts.size() > 32:
			bad.append("%s: more parts than figure.gdshader has room for" % id)
		# A face with a gap in it would leave somebody without eyes for a moment.
		for on in ["eyes:open", "eyes:shut", "eyes:hurt", "mouth:calm", "mouth:shout", "mouth:grit"]:
			var kind: String = on.get_slice(":", 0)
			if faces.any(func(f): return f.begins_with(kind)) and not on in faces:
				bad.append("%s: no %s" % [id, on])
		for pose in Poses.SPECIAL.get(id, {}):
			for part in Poses.SPECIAL[id][pose]:
				if part != "root" and not part in parts and not part in Poses.EVERYBODY["down"]:
					bad.append("%s: %s moves a %s they haven't got" % [id, pose, part])
		if not Habits.LIST.has(id):
			bad.append("%s: nothing to do while they wait" % id)
			continue
		var stands: Dictionary = Habits.STANCE.get(id, {})
		for habit in Habits.LIST[id]:
			for key in Habits.keys(habit):
				for part in key[1].keys() + stands.keys():
					if part != "root" and not part in parts:
						bad.append("%s: a habit moves a %s they haven't got" % [id, part])
	var intro := Story.INTRO.map(func(page): return page["art"]).filter(func(a): return not a in ["PARTY", "CHOICE"])
	for art in Story.EVENT_ART.values() + intro:
		var path: String = art.replace("people/", "rigs/")
		if not ResourceLoader.exists("res://assets/%s.png" % path):
			bad.append("no picture %s" % art)
	for e in Story.ENDINGS.values():
		if not Place.FINE.has(e["place"]) or not ResourceLoader.exists("res://assets/scenes/%s.webp" % e["place"]):
			bad.append("no place for %s" % e["name"])
	check(bad.is_empty(), "everyone is painted and can move %s" % ", ".join(bad))
	check(PartyLibrary.MEMBERS.keys().all(func(id): return BattleAnimator.HERO_STYLE.has(id)), "every member has an attack style")
	check(FoeLibrary.FOES.keys().all(func(id): return BattleAnimator.FOE_STYLE.has(id)), "every foe has an attack style")
	var fx := BattleAnimator.EFFECT_FX.values()
	for style in BattleAnimator.HERO_STYLE.values():
		fx.append_array(style["fx"] + ([style["bolt"]] if style.has("bolt") else []))
	for style in BattleAnimator.FOE_STYLE.values():
		for key in ["fx", "bolt", "debris"]:
			if style.has(key):
				fx.append(style[key])
	check(fx.all(func(f): return ResourceLoader.exists("res://assets/fx/%s.webp" % f)), "every effect has a picture")
	var blows := []
	for style in BattleAnimator.HERO_STYLE.values() + BattleAnimator.FOE_STYLE.values():
		blows.append_array(style["fx"] if style["fx"] is Array else [style["fx"]])
	check(blows.all(func(f): return BattleAnimator.PAINT.has(f)), "every blow has its paint")
	check(Sfx.NAMES.all(func(n): return ResourceLoader.exists("res://assets/sfx/%s.wav" % n)), "every sound is there")


func test_music() -> void:
	print("music")
	for song in Music.SONGS:
		var lengths := {}
		for layer in Music.SONGS[song]:
			var file: String = Music.FOLDER % [song, layer]
			var stream := AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes(file)) if FileAccess.file_exists(file) else null
			lengths[stream.get_length() if stream != null else 0.0] = true
		check(lengths.size() == 1 and lengths.keys()[0] > 30.0, "%s: every layer is there, and they are equally long" % song)
	var calm := Music.fight_layers(false, 1, 0.0, 1.0, false, false)
	check(calm["pulse"] == 1.0 and calm["tune"] == 0.0 and calm["drive"] == 0.0 and calm["peril"] == 0.0, "a fight starts with one layer")
	check(Music.fight_layers(false, 2, 0.0, 1.0, false, false)["tune"] == 1.0, "the tune comes in on the second turn")
	check(Music.fight_layers(false, 2, 0.6, 1.0, false, false)["drive"] == 1.0, "the drums come in once the enemy is hurt")
	check(Music.fight_layers(false, 2, 0.0, 0.15, false, false)["peril"] == 1.0, "danger is heard when a hero is close to falling")
	check(Music.fight_layers(true, 1, 0.0, 1.0, false, true)["fury"] == 1.0, "a boss in its second phase gets everything")
	for song in ["fight", "boss"]:
		var all: Array = Music.fight_layers(song == "boss", 1, 0.0, 1.0, false, false).keys()
		check(all == Music.SONGS[song], "%s: every layer has its moment" % song)
	check(Music.town_layers(0.0) == {"asleep": 1.0, "stirring": 0.0, "awake": 0.0}, "a sleeping Rosemere is almost silent")
	check(Music.town_layers(1.0)["awake"] == 1.0, "and an awake one is not")


func test_content() -> void:
	print("content")
	var bad := []
	for owner in ["echo", "lesson"]:
		if not ResourceLoader.exists("res://assets/ui/card_%s.png" % owner):
			bad.append("%s: no frame" % owner)
	for id in CardLibrary.CARDS:
		var base := CardLibrary.make(id)
		var up := CardLibrary.make(id, true)
		if id != "forgotten" and base.text == up.text and base.cost == up.cost:
			bad.append("%s: upgrade changes nothing" % id)
		for e in base.effects:
			if e.get("target", "") == "" and base.owner_id == "echo" and e["type"] in ["block", "heal", "strength"]:
				bad.append("%s: echo has no owner to target" % id)
		if not ResourceLoader.exists("res://assets/ui/card_%s.png" % base.owner_id):
			bad.append("%s: no frame" % id)
		if not ResourceLoader.exists("res://assets/icons/%s.png" % base.icon()) :
			bad.append("%s: no icon" % id)
	for id in PartyLibrary.MEMBERS:
		var m: Dictionary = PartyLibrary.MEMBERS[id]
		for card in m["cards"]:
			if CardLibrary.CARDS[card]["owner"] != id:
				bad.append("%s starts with someone else's %s" % [id, card])
		for t in m["traits"]:
			if not PartyLibrary.TRAITS.has(t):
				bad.append("missing trait %s" % t)
	for id in FoeLibrary.FOES:
		var f: Dictionary = FoeLibrary.FOES[id]
		if id in ["queen", "odile"]:
			continue
		if f["echoes"].size() != 3:
			bad.append("%s: not three echoes" % id)
		for echo in f["echoes"]:
			if CardLibrary.CARDS.get(echo, {}).get("foe") != id:
				bad.append("%s: no echo %s" % [id, echo])
	for act in Story.ACTS.size():
		if FoeLibrary.ids(act, "fight").size() < 2 or FoeLibrary.ids(act, "elite").is_empty() or FoeLibrary.ids(act, "boss").is_empty():
			bad.append("act %d is short of foes" % act)
	check(bad.is_empty(), "cards, party, foes and art line up %s" % [bad])


func test_map() -> void:
	print("map")
	var dead_ends := 0
	var crossings := 0
	for s in 200:
		var map: Array = RunState.new_run(s).map
		for c in RunState.COLUMNS - 1:
			var entered := {}
			for l in RunState.LANES:
				var next: Array = map[c][l]["next"]
				if next.is_empty():
					dead_ends += 1
				for n in next:
					entered[n] = true
			if c < RunState.COLUMNS - 2:
				dead_ends += RunState.LANES - entered.size()
				for l in RunState.LANES - 1:
					if l + 1 in map[c][l]["next"] and l in map[c][l + 1]["next"]:
						crossings += 1
	check(dead_ends == 0, "every room can be reached and left")
	check(crossings == 0, "paths never cross")


func test_run_flow() -> void:
	print("run")
	var run := RunState.new_run(3)
	check(run.deck.size() == 12 and run.members.size() == 3, "starts with 3 members, 12 cards")
	var c := run.make_combat("hound", 1)
	c.start()
	c.get_member("warden").hp = 7
	c.get_member("striker").hp = 0
	run.finish_fight(c, "fight")
	check(run.member("warden")["hp"] == 7 and run.member("striker")["hp"] == 8, "wounds carry over; the downed get up")
	run.release_spirit()
	check(run.released == 1 and run.member("warden")["hp"] == 12, "releasing heals a little")
	run.bind_spirit("hound")
	check(run.bound == 1 and run.deck[-1]["id"] == "echo_hound", "binding adds an echo")
	run.bind_spirit("hound", "echo_moon_howl")
	check(run.bound == 2 and run.deck.pop_back()["id"] == "echo_moon_howl", "whichever of the three was chosen")
	var choices := run.card_choices()
	check(choices.size() == 3 and choices[0]["id"] != choices[1]["id"], "three different cards offered")
	check(choices.all(func(x): return CardLibrary.CARDS[x["id"]]["owner"] in run.member_ids()), "only cards the party can use")
	run.recruit("hexer")
	check(run.deck.size() == 17 and run.recruits_available() == ["runesmith"], "recruit brings 4 cards")
	var m := run.member("warden")
	run.learn_trait({"member": "warden", "trait": "warden_hp"})
	check(m["max_hp"] == 42 and "warden_hp" in m["traits"], "trait raises max HP")


func test_endings() -> void:
	print("endings")
	var run := RunState.new_run(1)
	run.released = 9
	run.bound = 1
	check(run.ending() == "dawn", "mostly released: dawn")
	var kind_hp := run.final_max_hp()
	run.released = 5
	run.bound = 4
	check(run.ending() == "road", "mixed: road")
	run.released = 1
	run.bound = 8
	check(run.ending() == "crown", "mostly bound: crown")
	check(run.final_max_hp() > kind_hp, "bound spirits make the last fight harder")


func test_events() -> void:
	print("events")
	var options := 0
	for id in Story.EVENTS:
		for option in Story.EVENTS[id]["options"]:
			var run := RunState.new_run(1)
			run.apply_ops(option["ops"])
			options += 1
			if run.members.any(func(m): return m["hp"] < 1) or run.silver < 0:
				check(false, "%s / %s leaves a legal state" % [id, option["label"]])
	check(options >= 18, "%d event options run" % options)


func test_princess() -> void:
	print("the princess")
	var c := new_combat()
	var held := c.hand.size()
	var spent := c.energy
	check(c.can_call_light() and c.call_light(), "she can be asked for help")
	check(c.get_member("warden").block == 3 and c.hand.size() == held + 1 and c.energy == spent, "she shields everyone, draws a card and costs nothing")
	check(not c.call_light(), "but only once a fight")
	check(Princess.help(0, 6)[0]["amount"] == 6 and Princess.help(0, 99)[0]["amount"] == 3 + Princess.BRIGHTEST, "spirits set free make her brighter, up to a point")
	c = RunState.new_run(1).make_combat("odile", 1)
	c.start()
	check(c.call_light() and c.get_member("striker").strength == 1 and c.energy == 4, "once she knows her name, everything she remembers works")


## What the screen promises has to be what happens, whatever is going on.
func test_previews() -> void:
	print("previews")
	var c := new_combat()
	c.get_member("striker").strength = 3
	c.enemy.exposed = 2
	c.hand.append(CardLibrary.make("twin_cut"))
	var p := c.preview_card(c.hand.size() - 1)
	check(p["total"] == 20 and p["hits"] == [[10, 10]] and not p["kills"], "Strength and Exposed are counted")
	check(CardDef.describe(c.hand[-1].effects, "Striker", false, p["hits"]) == "Deal ↑10 x2.", "and written on the card")
	c.enemy.hp = 20
	check(c.preview_card(c.hand.size() - 1)["kills"], "it says when a card would end the fight")
	c = new_combat("executioner") # Measure: Exposes first, then hits for 9
	var u := c.threatened_member()
	check(c.intent_damage(u) == 13 and c.preview_turn()["party"][u.id]["hit"] == 13, "a move that Exposes first and then hits")
	var wrong := []
	for s in 60:
		var run := RunState.new_run(s)
		for id in [["hexer", "bard"], ["duelist", "keeper"], ["runesmith", "sexton"]][s % 3]:
			run.recruit(id)
		run.swap("striker", run.camp[0]["id"])
		for m in run.members:
			m["traits"] = PartyLibrary.MEMBERS[m["id"]]["traits"].slice(0, 2)
			m["items"] = PartyLibrary.MEMBERS[m["id"]]["items"]
			for card in CardLibrary.reward_pool([m["id"]], false):
				run.add_card(card)
		var foes := FoeLibrary.FOES.keys()
		var foe: String = foes[s % foes.size()]
		wrong.append_array(_fight_as_shown(run.make_combat(foe, s, somebody(foe, s))))
	check(wrong.is_empty(), "sixty fights went exactly as shown %s" % [wrong.slice(0, 5)])


## Plays everything it can for a few turns, and returns whatever didn't go as the previews said.
func _fight_as_shown(c: CombatState) -> Array:
	var wrong := []
	var dealt := [0]
	var lost := {}
	c.start()
	c.happened.connect(func(e):
		if e["type"] in ["strike", "bite"]:
			dealt[0] += e["lost"] + e["blocked"]
		elif e["type"] == "hit":
			lost[e["target"]] = lost.get(e["target"], 0) + e["lost"])
	for turn in 6:
		var i := c.hand.size() - 1
		while i >= 0 and c.phase == CombatState.Phase.PLAYER_TURN:
			if i < c.hand.size() and c.can_play(i):
				var said := c.preview_card(i)
				var card := c.hand[i]
				dealt[0] = 0
				c.play_card(i)
				var won := c.phase == CombatState.Phase.WON
				if won != said["kills"] or (not won and dealt[0] != said["total"]):
					wrong.append("%s: said %s, did %d" % [card.id, said, dealt[0]])
			i -= 1
		if c.phase != CombatState.Phase.PLAYER_TURN:
			break
		if turn == 3 and not c.reached:
			c.energy = 1
			for option in c.reach_options(): # one wrong try, or the right one
				c.reach(option["index"])
		var coming: Dictionary = c.preview_turn()["party"]
		lost.clear()
		c.end_turn()
		for id in coming:
			if coming[id]["lost"] != lost.get(id, 0):
				wrong.append("%s: %s was to lose %d, lost %d" % [c.enemy.id, id, coming[id]["lost"], lost.get(id, 0)])
	return wrong


# ---------------------------------------------------------------- who they were

## A room for this foe, with one of its people in it and any mood it can have.
func somebody(foe: String, n: int) -> Dictionary:
	var room := {"id": foe}
	var people := PeopleLibrary.people(foe)
	if not people.is_empty():
		room["who"] = people[n % people.size()]["id"]
	var moods := FoeLibrary.moods(foe) + [""]
	room["mood"] = moods[n % moods.size()]
	return room


## A fight against somebody, with the first clue seen and plenty of Energy.
func meet(foe: String, who: int, seed_value := 1, mood := "", lantern := false) -> CombatState:
	var run := RunState.new_run(1)
	if lantern:
		run.apply_gift("lantern")
	var c := run.make_combat(foe, seed_value, {"id": foe, "who": PeopleLibrary.people(foe)[who]["id"], "mood": mood})
	for u in c.party:
		u.items = []
	c.start()
	c.energy = 20
	return c


## The option that is right, or one that is wrong. Only a test may look.
func option(c: CombatState, right: bool) -> int:
	for o in c.reach_options():
		if (o["act"] == c.person["act"]) == right and not o["tried"]:
			return o["index"]
	return -1


func reachable_foes() -> Array:
	return PeopleLibrary.FOES.keys().filter(PeopleLibrary.can_be_reached)


## The deduction has to work for every foe, however many more are written.
func test_people() -> void:
	print("people")
	var bad := []
	var ids := {}
	var answers := PeopleLibrary.ANSWERS
	for d in 3:
		for a in 2:
			var fits := answers.filter(func(p): return p[d] == a)
			if fits.size() != 2:
				bad.append("answer %d to detail %d fits %d" % [a, d, fits.size()])
	for d in 3:
		for e in range(d + 1, 3):
			for a in 2:
				for b in 2:
					if answers.filter(func(p): return p[d] == a and p[e] == b).size() != 1:
						bad.append("details %d and %d don't settle it" % [d, e])
	for foe in PeopleLibrary.FOES:
		if not FoeLibrary.FOES.has(foe):
			bad.append("%s: no such foe" % foe)
			continue
		var f: Dictionary = PeopleLibrary.FOES[foe]
		var people: Array = f["people"]
		for p in people:
			for key in ["id", "name", "memory", "home"]:
				if p.get(key, "") == "":
					bad.append("%s: no %s" % [foe, key])
			if ids.has(p["id"]):
				bad.append("%s: two people called %s" % [foe, p["id"]])
			ids[p["id"]] = true
			if not Kingdom.GIFTS.has(p.get("gift", "")):
				bad.append("%s: no such gift" % p["id"])
		if not f.has("details"):
			if people.size() != 1:
				bad.append("%s: nothing to tell its people apart by" % foe)
			continue
		if people.size() != 4 or f["details"].size() != 3:
			bad.append("%s: not four people and three details" % foe)
			continue
		var acts := []
		for p in people:
			if p.get("act", "") == "" or p.get("woke", "") == "" or p["act"] in acts:
				bad.append("%s: %s can't be reached" % [foe, p["id"]])
			acts.append(p.get("act", ""))
		var eyes := {}
		var lines := []
		for d in f["details"]:
			eyes[d["eye"]] = true
			if d["lines"].size() != 2:
				bad.append("%s: not two answers" % foe)
			for answer in d["lines"]:
				if answer.is_empty():
					bad.append("%s: an answer with no words" % foe)
				for line in answer:
					if line == "" or line in lines:
						bad.append("%s: the same clue twice" % foe)
					lines.append(line)
		if eyes.size() != 3 or not eyes.keys().all(func(e): return e in PeopleLibrary.EYES.values()):
			bad.append("%s: not one detail of each kind" % foe)
	check(bad.is_empty(), "everybody's details, words and gifts line up %s" % [bad])
	check(PartyLibrary.MEMBERS.keys().all(func(id): return PeopleLibrary.EYES.has(id)), "every hero has an eye for something")
	check(not reachable_foes().is_empty(), "%d people behind %d foes" % [ids.size(), PeopleLibrary.FOES.size()])


func test_clues() -> void:
	print("clues")
	var bad := []
	var orders := {}
	for foe in reachable_foes():
		for who in 4:
			for s in 6:
				var c := meet(foe, who, s)
				var found := [c.clues.size()]
				for turn in 3:
					for u in c.party:
						u.hp = u.max_hp
					c.end_turn()
					found.append(c.clues.size())
				if found != [1, 2, 3, 3]:
					bad.append("%s: clues came %s" % [foe, found])
				var lines := c.clues.map(func(clue): return clue["line"])
				orders[lines] = true
				if lines.any(func(line): return lines.count(line) > 1):
					bad.append("%s: the same clue twice" % foe)
				var left := func(seen: Array) -> Array: return Bot.suspects(foe, seen).map(func(p): return p["id"])
				if lines.any(func(line): return left.call([line]).size() != 2 or not c.person["id"] in left.call([line])):
					bad.append("%s: one clue doesn't leave two" % foe)
				for i in 3:
					if left.call([lines[i], lines[(i + 1) % 3]]) != [c.person["id"]]:
						bad.append("%s: two clues don't leave one" % foe)
	check(bad.is_empty(), "three clues, one a turn: one leaves two people and any two leave the right one %s" % [bad.slice(0, 4)])
	check(orders.size() > reachable_foes().size() * 8, "in different orders and words")
	# A hero with the right eyes sees theirs as soon as they play a card.
	var foe: String = reachable_foes()[0]
	var quick := 0
	for s in 20:
		var c := meet(foe, s % 4, s)
		var told := []
		c.happened.connect(func(e): told.append(e))
		play(c, "strike") # the Striker looks at hands
		play(c, "strike")
		var seen := c.clues.filter(func(clue): return clue["by"] == "striker")
		var hands: Array = PeopleLibrary.FOES[foe]["details"].filter(func(d): return d["eye"] == "hands")[0]["lines"]
		if seen.size() == 1:
			quick += 1
			if not seen[0]["line"] in hands[0] + hands[1] or told.map(func(e): return e["type"]) != ["card", "strike", "clue", "card", "strike"]:
				bad.append("seen wrongly")
		elif not c.clues[0]["line"] in hands[0] + hands[1] or told.size() != 4:
			bad.append("missed")
	check(bad.is_empty() and quick > 5 and quick < 20, "a hero with an eye for it sees it at once, and only once %s" % [bad])
	var c := meet(foe, 0)
	play(c, "echo_hound")
	c.call_light()
	check(c.clues.size() == 1, "an Echo and the princess have no eyes")
	var before := [c.clues.duplicate(), c._unseen.duplicate()]
	var told := [0]
	c.happened.connect(func(_e): told[0] += 1)
	c.log_added.connect(func(_t): told[0] += 1)
	c.hand = [CardLibrary.make("strike"), CardLibrary.make("bash"), CardLibrary.make("mend")] as Array[CardDef]
	for i in 3:
		c.preview_card(i)
		c.preview_ally(i, "warden")
	c.preview_turn()
	check([c.clues, c._unseen] == before and told[0] == 0, "the previews see nothing for themselves, and say nothing")
	c.enemy.hp = 1
	var had := c.clues.size()
	play(c, "strike")
	check(c.phase == CombatState.Phase.WON and c.clues.size() == had and c.why_cant_reach() != "", "nothing more to see once the fight is over")
	c = new_combat("scarecrow")
	c.end_turn()
	check(c.person.is_empty() and c.clues.is_empty() and c.reach_options().is_empty() and not c.reach(0), "nobody to find out about, nothing to find out")
	c = new_combat("colossus")
	check(c.person == PeopleLibrary.people("colossus")[0] if PeopleLibrary.has_past("colossus") else c.person.is_empty(), "a boss is always the same person")
	check(c.reach_options().is_empty() and c.clues.is_empty() and c.why_cant_reach() != "", "and can't be reached")


func test_reaching() -> void:
	print("reaching")
	var foe: String = reachable_foes()[0]
	var c := meet(foe, 2)
	var told := []
	c.happened.connect(func(e): told.append(e["type"]))
	var acts := PeopleLibrary.people(foe).map(func(p): return p["act"])
	check(c.reach_options().size() == 4 and c.reach_options().all(func(o): return o["act"] in acts and not o["tried"]), "four things to try")
	var wrong := option(c, false)
	var hits := c.preview_turn()
	check(not c.reach(wrong) and c.energy == 19 and c.enemy.strength == 1 and not c.reached, "a wrong one costs 1 Energy and makes the foe stronger")
	check(c.reach_options()[wrong]["tried"] and c.reach_options().filter(func(o): return o["tried"]).size() == 1, "and is crossed out")
	check(c.preview_turn() != hits, "which the forecast knows about")
	check(c.why_cant_reach() != "" and not c.reach(option(c, true)) and c.energy == 19, "only once a turn")
	c.end_turn()
	check(not c.reach(wrong) and not c.reach(9) and not c.reach(-1) and c.why_cant_reach() == "", "nothing is spent on one that is crossed out")
	c.energy = 0
	check(not c.reach(option(c, true)) and not c.reached, "nor without Energy")
	c.energy = 2
	var next: String = c.enemy_pattern[(c.intent_index + 1) % c.enemy_pattern.size()]["name"]
	check(c.reach(option(c, true)) and c.reached and c.energy == 1 and c.enemy.weakened == 2, "the right one reaches them, and Weakens 2")
	check(told.count("not_reached") == 1 and told.count("reached") == 1, "and both are told")
	check(c.current_intent()["acts"].is_empty() and c.threatened_member() == null and c.intent_attack().is_empty(), "their move comes to nothing")
	check(c.preview_turn()["party"].values().all(func(p): return p["hit"] == 0), "and the forecast says so")
	var hp := c.party.map(func(u): return u.hp)
	c.end_turn()
	check(c.party.map(func(u): return u.hp) == hp, "nobody is hurt")
	check(c.current_intent()["name"] == next and c.enemy.weakened == 1 and c.phase == CombatState.Phase.PLAYER_TURN, "then the fight goes on with the next move")
	check(c.why_cant_reach() != "" and not c.reach(option(c, true)), "nobody is reached twice")
	c.enemy.hp = 1
	play(c, "strike")
	check(c.phase == CombatState.Phase.WON and c.reached, "and damage still wins")
	# Somebody who has fallen sees nothing, and the others can still reach the foe.
	c = meet(foe, 1)
	c.get_member("striker").hp = 0
	var seen := c.clues.size()
	check(not play(c, "strike") and c.clues.size() == seen and c.reach(option(c, true)), "a hero who is down sees nothing, but the rest can still reach out")
	# What is promised after reaching somebody is what happens.
	var broken := []
	for f in reachable_foes():
		for s in 8:
			c = meet(f, s % 4, s, (FoeLibrary.moods(f) + [""])[s % (FoeLibrary.moods(f).size() + 1)])
			for turn in 6:
				if turn == s % 3:
					c.reach(option(c, s % 5 != 0))
				var said: Dictionary = c.preview_turn()["party"]
				hp = c.party.map(func(u): return u.hp)
				c.end_turn()
				for i in c.party.size():
					if hp[i] - c.party[i].hp != said[c.party[i].id]["lost"]:
						broken.append("%s turn %d" % [f, turn])
	check(broken.is_empty(), "every forecast holds, reached or not %s" % [broken.slice(0, 5)])
	var ok := true
	for s in 40:
		c = meet(foe, s % 4, s)
		c.energy = 3
		var saw := Bot.suspects(foe, c.clues.map(func(clue): return clue["line"]))
		ok = ok and saw.size() == 2 and Bot.sure_act(c) == -1
		c.end_turn()
		ok = ok and c.reach_options()[Bot.sure_act(c)]["act"] == c.person["act"]
	check(ok, "the bot waits until it is sure, and then is right")


func test_moods() -> void:
	print("moods")
	var plain := meet("scarecrow", 0)
	var c := meet("scarecrow", 0, 1, "guarded")
	check(c.mood == "guarded" and c.enemy.block > 0 and c.enemy.hp == plain.enemy.hp, "Guarded starts with Block")
	c = meet("scarecrow", 0, 1, "brittle")
	check(c.enemy.hp < plain.enemy.hp and c.enemy.hp == c.enemy.max_hp and c.enemy.strength == 1, "Brittle has less HP and hits harder")
	c = meet("scarecrow", 0, 1, "weary")
	check(c.enemy.hp > plain.enemy.hp and c.enemy.hp == c.enemy.max_hp and c.enemy.strength == -1, "Weary has more HP and hits softer")
	var starts := {}
	for s in 20:
		starts[meet("scarecrow", 0, s, "restless").intent_index] = true
	check(not starts.has(0) and starts.size() == 2, "Restless starts further along")
	check(FoeLibrary.MOODS.values().all(func(m): return m["name"] != "" and m["text"] != ""), "every mood says what it does")
	check(FoeLibrary.NO_MOOD.keys().all(func(id): return FoeLibrary.FOES.has(id) and FoeLibrary.NO_MOOD[id].all(func(m): return FoeLibrary.MOODS.has(m))), "and the exceptions are real")
	var seen := {}
	var wrong := 0
	for s in 100:
		var run := RunState.new_run(s)
		for act in 3:
			if act > 0:
				run.next_act()
			for col in run.map.size():
				for room in run.map[col]:
					var mood: String = room.get("mood", "") if room != null else ""
					seen[mood] = seen.get(mood, 0) + 1
					if mood != "" and (not mood in FoeLibrary.moods(room["id"]) or (act == 0 and col == 0)):
						wrong += 1
	check(wrong == 0 and seen.size() == FoeLibrary.MOODS.size() + 1, "all turn up, but not in the first fight or on a boss %s" % seen)


func _fights(run: RunState) -> Array:
	var out := []
	for col in run.map:
		out.append_array(col.filter(func(room): return room != null and room["type"] in ["fight", "elite", "boss"]))
	return out


func test_who_is_where() -> void:
	print("who is where")
	var bad := []
	var first := {}
	for s in 60:
		var run := RunState.new_run(s)
		for act in 3:
			if act > 0:
				run.next_act()
			var rooms := _fights(run)
			var met := {}
			for room in rooms:
				var people := PeopleLibrary.people(room["id"])
				if people.is_empty():
					if room.has("who") or not run.person_in(room).is_empty():
						bad.append("somebody nobody has written about")
					continue
				if run.person_in(room).get("id") != room["who"]:
					bad.append("%s: %s" % [room["id"], room["who"]])
				met[room["id"]] = met.get(room["id"], []) + [room["who"]]
			for foe in met:
				var different := {}
				for who in met[foe]:
					different[who] = true
				if different.size() < mini(met[foe].size(), PeopleLibrary.people(foe).size()):
					bad.append("%s: met twice, with others left" % foe)
			if act == 0:
				first[run.map[0][0].get("who", "")] = true
	check(bad.is_empty(), "nobody is met twice while there are others left %s" % [bad.slice(0, 4)])
	check(first.size() > 2, "and the first is not always the same")
	check(RunState.new_run(1).person_in({"type": "boss", "id": "queen"}).is_empty(), "the Queen is nobody else")
	# Those who are away come before those asleep, and they before those awake.
	Kingdom.path = "user://test_kingdom.save"
	var foe: String = reachable_foes()[0]
	var people := PeopleLibrary.people(foe)
	var kingdom := Kingdom.new()
	kingdom.welcome(foe, people[0]["id"], true)
	kingdom.welcome(foe, people[1]["id"], false)
	kingdom.welcome(foe, people[2]["id"], true)
	var order_ok := true
	for s in 30:
		var run := RunState.new_run(s, kingdom)
		run.map = [[{"type": "fight", "id": foe, "next": [0]}, null, null], [{"type": "fight", "id": foe, "next": [0]}, null, null], [{"type": "fight", "id": foe, "next": []}, null, null]]
		run._place_people()
		order_ok = order_ok and run.map[0][0]["who"] == people[3]["id"] and run.map[1][0]["who"] == people[1]["id"] \
			and run.map[2][0]["who"] in [people[0]["id"], people[2]["id"]]
	check(order_ok, "away first, then asleep, then awake")
	var run := RunState.new_run(3)
	var room := run.enter(0)
	var c := run.make_combat(room["id"], 1)
	check(c.person == run.person_in(room) and not c.person.is_empty() or PeopleLibrary.people(room["id"]).is_empty(), "a fight is with whoever is in the room")
	_forget_kingdom()


func test_queues() -> void:
	print("queues")
	var opening := {}
	var again := 0
	var repeats := 0
	for s in 100:
		var run := RunState.new_run(s)
		opening[run.map[0][0]["id"]] = true
		var events := []
		for act in 3:
			if act > 0:
				run.next_act()
			for col in run.map:
				for room in col:
					if room != null and room["type"] == "event":
						again += int(room["id"] in events)
						events.append(room["id"])
			# With enough foes to go round, nobody on the way here can be the same.
			var fights := FoeLibrary.ids(act, "fight")
			for c in RunState.COLUMNS - 1:
				for l in RunState.LANES:
					if run.map[c][l]["type"] == "fight":
						var before := run._fights_before(c, l).map(func(r): return r["id"])
						repeats += int(run.map[c][l]["id"] in before and fights.any(func(id): return not id in before))
	check(opening.size() == FoeLibrary.ids(0, "fight").size(), "any fight can be the first")
	check(again == 0, "no encounter turns up twice")
	check(repeats == 0, "a route repeats a foe only when it has to")


func test_rare_luck() -> void:
	print("rare cards")
	var run := RunState.new_run(1)
	var longest := 0
	var misses := 0
	var counted := true
	for i in 400:
		for c in run.card_choices():
			misses = 0 if CardLibrary.CARDS[c["id"]].get("rare", false) else misses + 1
			longest = maxi(longest, misses)
		counted = counted and run.rare_misses == misses
	check(counted and longest < 40, "a rare card gets likelier until one turns up (the longest wait was %d)" % longest)
	run.rare_misses = 9
	run.card_choices(true)
	check(run.rare_misses == 9, "a choice of only rares doesn't count")
	run.rare_misses = 99
	check(CardLibrary.CARDS[run.card_choices()[0]["id"]].get("rare", false) and run.rare_misses < 3, "and then it starts again")


# ---------------------------------------------------------------- Rosemere

func test_gifts() -> void:
	print("gifts")
	var bad := []
	var ids := Kingdom.GIFTS.keys()
	ids.sort()
	check(ids == ["bandages", "basket", "copying", "farewell", "keepsake", "lantern", "lesson", "mending", "purse", "rare_page", "signpost", "trade"], "twelve gifts")
	for a in Kingdom.GIFTS:
		if Kingdom.GIFTS[a]["name"] == "" or Kingdom.GIFTS[a]["text"] == "":
			bad.append("%s: says nothing" % a)
		for b in Kingdom.GIFTS:
			var run := RunState.new_run(2)
			Bot.answer(run, run.apply_gift(a))
			if a != b:
				Bot.answer(run, run.apply_gift(b))
			if run.silver < 0 or run.members.any(func(m): return m["hp"] < 1 or m["hp"] > m["max_hp"]) or run.gifts != ([a, b] if a != b else [a]):
				bad.append("%s with %s" % [a, b])
			for i in run.deck.size():
				run.card(i)
			run.enter(0)
			Bot.play_fight(run.make_combat(run.current_room()["id"], 1))
	check(bad.is_empty(), "each works, alone and with any other %s" % [bad])
	var given := func(id: String) -> RunState:
		var run := RunState.new_run(2)
		Bot.answer(run, run.apply_gift(id))
		return run
	var hp := func(run: RunState) -> Array: return [run.member("warden")["hp"], run.member("warden")["max_hp"]]
	var forgotten := func(run: RunState) -> int: return run.deck.filter(func(x): return x["id"] == "forgotten").size()
	var run: RunState = given.call("basket")
	check(hp.call(run) == [34, 34] and run.silver == 20, "a basket")
	run = given.call("purse")
	check(hp.call(run) == [27, 32] and run.silver == 80, "a purse")
	run = given.call("mending")
	check(run.deck.filter(func(x): return x["up"]).size() == 1 and run.silver == 25, "mending")
	run = given.call("copying")
	check(run.deck.size() == 13 and run.deck[0] == run.deck[-1] and run.silver == 25, "copying")
	run.upgrade_card(0)
	check(not run.deck[-1]["up"], "a copy is a card of its own")
	run = given.call("farewell")
	check(run.deck.size() == 11 and hp.call(run) == [31, 31], "a farewell")
	run = given.call("keepsake")
	check(run.members.filter(func(m): return m["items"].size() == 2).size() == 1 and hp.call(run) == [29, 29], "a keepsake")
	run = given.call("rare_page")
	check(CardLibrary.CARDS[run.deck[-1]["id"]].get("rare", false) and forgotten.call(run) == 1, "a rare page")
	run = given.call("lesson")
	check(run.members.filter(func(m): return m["traits"].size() == 1).size() == 1 and forgotten.call(run) == 1, "a lesson")
	run = RunState.new_run(2)
	run.upgrade_card(3)
	var old: Dictionary = run.deck[3]
	run.apply_gift("trade")
	var swapped := run.trade_card(3)
	check(run.deck.size() == 12 and swapped["id"] != old["id"] and swapped["up"] and CardLibrary.CARDS[swapped["id"]]["owner"] == CardLibrary.CARDS[old["id"]]["owner"], "a trade")
	var counts := func(r: RunState, type: String) -> int:
		return r.map.map(func(col): return col.filter(func(room): return room != null and room["type"] == type).size()).slice(0, 4).reduce(func(a, b): return a + b)
	var odd := 0
	for s in 40:
		run = RunState.new_run(s)
		run.apply_gift("signpost")
		for act in 3:
			if act > 0:
				run.next_act()
			odd += int(counts.call(run, "shop") != 0 or counts.call(run, "event") != 4)
	var usual := RunState.new_run(2)
	check(odd == 0 and counts.call(usual, "shop") == 1 and counts.call(usual, "event") == 3, "a signpost: one more encounter and one less pedlar, in every act")
	run = given.call("lantern")
	var silver := run.silver
	run.enter(0)
	var c := run.make_combat(run.current_room()["id"], 1)
	c.start()
	var earned := run.finish_fight(c, "fight")
	check(earned >= 13 and earned <= 21 and run.silver == silver + earned, "a lantern burns oil")
	c = meet(reachable_foes()[0], 0, 1, "", true)
	check(c.clues.size() == 2, "and shows a second clue at once")
	c.end_turn()
	c.end_turn()
	check(c.clues.size() == 3, "and still only three")
	run = given.call("bandages")
	c = run.make_combat("hound", 1)
	c.start()
	c.get_member("striker").hp = 0
	run.finish_fight(c, "fight")
	check(run.member("striker")["max_hp"] == 22 and run.member("striker")["hp"] == 14, "bandages")
	run = RunState.new_run(2)
	check(run.apply_gift("a pony").is_empty() and run.gifts.is_empty(), "a gift nobody has heard of does nothing")
	var r := Bot.play_run(5, false, true, "mixed", ["lantern", "signpost"])
	check(r["reached"] <= r["reachable"] and r["reachable"] <= r["fights"], "a campaign with gifts runs")


func _forget_kingdom() -> void:
	for file in [Kingdom.path, Kingdom.path + ".tmp"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	Kingdom.path = "user://kingdom.save"


func test_kingdom() -> void:
	print("Rosemere")
	Kingdom.path = "user://test_kingdom.save"
	var foe: String = reachable_foes()[0]
	var people := PeopleLibrary.people(foe)
	var ids := people.map(func(p): return p["id"])
	var dice := RandomNumberGenerator.new()
	dice.seed = 1
	var k := Kingdom.load_kingdom()
	check(k.home_count() == 0 and k.state(ids[0]) == "away" and k.total() == PeopleLibrary.everybody().size(), "empty to begin with")
	check(k.at_the_gate(dice).is_empty() and k.echo_offer(dice) == "", "with nobody at the gate")
	var run := RunState.new_run(1, k)
	run.release_spirit(foe, ids[0], false)
	check(k.state(ids[0]) == "asleep" and Kingdom.load_kingdom().state(ids[0]) == "asleep", "somebody set free is home, asleep, and saved at that moment")
	run.release_spirit(foe, ids[0], true)
	run.release_spirit(foe, ids[1], true)
	check(k.state(ids[0]) == "awake" and k.state(ids[1]) == "awake" and k.home_count() == 2 and k.awake_count() == 2, "somebody reached wakes up")
	check(k.news.size() == 2 and k.news.all(func(n): return n["awake"] and n["foe"] == foe and n["person"]["name"] != ""), "each is news once")
	check(not k.welcome(foe, ids[0], false) and k.state(ids[0]) == "awake", "nobody goes back to sleep")
	check(not k.welcome(foe, "nobody", true) and not k.welcome("nowhere", ids[2], true) and k.home_count() == 2, "strangers are not counted")
	run.release_spirit()
	run.release_spirit("queen")
	check(k.home_count() == 2 and run.released == 5, "nor is a spirit without a name")
	run.bind_spirit(foe, "echo_straw_storm")
	run.bind_spirit(foe, "echo_straw_storm")
	k.remember_echo("strike")
	check(k.echoes == ["echo_straw_storm"] and k.state(ids[2]) == "away" and k.echo_offer(dice) == "echo_straw_storm", "a bound Echo is remembered, and nobody comes home")
	for one in PeopleLibrary.FOES:
		if not PeopleLibrary.can_be_reached(one):
			run.release_spirit(one)
			check(k.state(PeopleLibrary.people(one)[0]["id"]) == "awake", "%s can't be reached, so being set free is enough" % one)
	k.end_campaign("dawn")
	k.end_campaign("defeat")
	var back := Kingdom.load_kingdom()
	check(back._home == k._home and back.echoes == k.echoes and back.news == k.news and back.endings == {"dawn": 1, "defeat": 1}, "all of it comes back")
	RunState.new_run(1, back)
	check(back.news.is_empty() and Kingdom.load_kingdom().news.is_empty() and back.home_count() == k.home_count(), "a new campaign starts with no news")
	for p in PeopleLibrary.everybody():
		k.welcome(p["foe"], p["person"]["id"], true)
	check(k.awake_count() == k.total(), "everybody can come home")
	var gate_ok := true
	var faces := {}
	var kinds := {}
	for p in PeopleLibrary.everybody():
		kinds[p["person"]["gift"]] = true
	for i in 40:
		var gate := k.at_the_gate(dice)
		var gifts := gate.map(func(p): return p["person"]["gift"])
		gate_ok = gate_ok and gate.size() == mini(5, kinds.size()) and gifts.all(func(g): return gifts.count(g) == 1)
		faces[gate[0]["person"]["id"]] = true
	check(gate_ok and faces.size() > 1, "up to five at the gate, not always the same, no gift twice")
	# Whatever is wrong with the file, the game goes on.
	var broken := 0
	var whole := FileAccess.get_file_as_bytes(Kingdom.path)
	for bytes in [PackedByteArray(), PackedByteArray([1, 2]), "not a save at all".to_utf8_buffer(), whole.slice(0, whole.size() / 2), var_to_bytes("words")]:
		var f := FileAccess.open(Kingdom.path, FileAccess.WRITE)
		f.store_buffer(bytes)
		f.close()
		broken += int(Kingdom.load_kingdom().home_count() == 0)
	check(broken == 5, "a damaged save gives an empty kingdom")
	for data in [{"version": 2}, {"version": "1"}, {"version": 1, "home": 3, "echoes": "x", "endings": [], "news": {}}]:
		var f := FileAccess.open(Kingdom.path, FileAccess.WRITE)
		f.store_var(data)
		f.close()
		broken += int(Kingdom.load_kingdom().home_count() == 0)
	check(broken == 8, "so does one that makes no sense")
	var f := FileAccess.open(Kingdom.path, FileAccess.WRITE)
	f.store_var({"version": 1, "home": {ids[0]: true, "a stranger": true, 4: true, ids[1]: "yes"}, "echoes": ["echo_hound", "echo_nothing", 7, "strike"],
		"endings": {"dawn": 2, 3: 3}, "news": [{"person": "a stranger", "awake": true}, 5, {"person": ids[0], "awake": true}]})
	f.close()
	back = Kingdom.load_kingdom()
	check(back.home_count() == 1 and back.echoes == ["echo_hound"] and back.news.size() == 1 and back.endings == {"dawn": 2}, "and whatever isn't known is left out")
	_forget_kingdom()
	check(not FileAccess.file_exists("user://test_kingdom.save"), "the test cleans up after itself")


## A campaign in which everything in `when` is true.
func run_where(when: Dictionary) -> RunState:
	var run := RunState.new_run(1)
	run.act = when.get("act", [0])[-1]
	run.column = 0
	for id in when.get("here", []):
		if run.hero(id).is_empty():
			run.recruit(id)
	if "mender" in when.get("gone", []):
		run.leave_traitor()
	for id in when.get("did", {}):
		run.choices[id] = when["did"][id][0]
	if when.has("parted"):
		run.met.append("keeper")
	if when.has("gave_back"):
		run.bind_spirit("hound", "", "bess")
		run.give_back("bess")
	var people := PeopleLibrary.everybody()
	for what in ["woke", "bound"]:
		if when.has(what):
			var p: Dictionary = people.filter(func(x): return x["person"]["id"] in when[what] or when[what].is_empty())[0]
			if what == "woke":
				run.release_spirit(p["foe"], p["person"]["id"], true)
			else:
				run.bind_spirit(p["foe"], "", p["person"]["id"])
	if when.has("holds"):
		run.apply_ops([["card", when["holds"]], ["bound", 1]])
	var least: Dictionary = when.get("least", {})
	for p in people:
		if Storyteller.count(run, "woke") < least.get("woke", 0) or (not when.has("most") and run.released < least.get("released", 0)):
			run.release_spirit(p["foe"], p["person"]["id"], true)
		elif Storyteller.count(run, "asleep") < least.get("asleep", 0) and PeopleLibrary.can_be_reached(p["foe"]):
			run.release_spirit(p["foe"], p["person"]["id"], false)
		elif run.bound < least.get("bound", 0):
			run.bind_spirit(p["foe"], "", p["person"]["id"])
	run.released = maxi(run.released, least.get("released", 0))
	var ending: String = when.get("lean", when.get("after", [""]))[0]
	if ending == "road":
		run.bound = maxi(run.bound, 1)
		run.released = run.bound
	elif ending == "crown":
		run.bound = maxi(run.bound, run.released + 1)
	elif ending == "dawn":
		run.released = maxi(run.released, maxi(run.bound * 3, 1))
	if when.get("hurt", false):
		for m in run.members:
			m["hp"] = 1
	return run


## Every scene and line can happen, and works when it does.
func test_scenes() -> void:
	print("scenes")
	var bad := PackedStringArray()
	var lists := {"fireside": SceneLibrary.FIRESIDE, "pedlar": SceneLibrary.PEDLAR, "lost": SceneLibrary.LOST, "afterwards": SceneLibrary.AFTERWARDS}
	for name in lists:
		for entry in lists[name]:
			var run := run_where(entry["when"])
			if not Storyteller.fits(run, entry["when"], entry["when"].get("after", [""])[0]):
				bad.append("%s can't happen: %s" % [name, entry["when"]])
			elif "{" in Storyteller._say(run, entry):
				bad.append("%s has a gap: %s" % [name, entry["text"]])
	for id in SceneLibrary.ROAD:
		var scene: Dictionary = SceneLibrary.ROAD[id]
		var when: Dictionary = scene["when"]
		if not Storyteller.fits(run_where(when), when):
			bad.append("%s can't happen" % id)
			continue
		if Story.EVENTS.has(id):
			bad.append("%s is an encounter too" % id)
		if scene.has("ops") != scene.has("note") or (scene.has("ops") and scene.has("options")):
			bad.append("%s: ops and a note go together, and not with options" % id)
		for i in scene.get("options", [scene]).size():
			var run := run_where(when)
			run.silver = 100
			var told := Storyteller.scene_for(run, id)
			if "{" in str(told.get("options", [])).replace("{ ", "") or "{" in told["text"] or "{" in told["name"]:
				bad.append("%s has a gap: %s" % [id, told])
			var art: String = told["art"]
			var file := "res://assets/people/%s.webp" % art.trim_prefix("home/") if art.begins_with("home/") \
				else ("res://assets/rigs/%s.png" % art.trim_prefix("people/") if art.begins_with("people/") else "res://assets/%s.png" % art)
			if not ResourceLoader.exists(file):
				bad.append("%s: no picture %s" % [id, art])
			var ops: Array = told["options"][i]["ops"] if told.has("options") else told.get("ops", [])
			var before := [run.released, run.bound, run.deck.size()]
			run.apply_ops(ops)
			if ops.any(func(op): return op[0] in ["give_back", "give_up"]) and [run.released, run.bound, run.deck.size()] != [before[0] + 1, before[1] - 1, before[2] - 1]:
				bad.append("%s doesn't give anybody back" % id)
			if run.members.any(func(m): return m["hp"] < 1 or m["hp"] > m["max_hp"]) or run.silver < 0 or run.bound < 0:
				bad.append("%s leaves things in a bad state" % id)
	check(bad.is_empty(), "%d scenes and their choices work %s" % [SceneLibrary.ROAD.size(), "\n".join(bad)])
	# What is told, and how often.
	Kingdom.path = "user://test_kingdom.save"
	var counts := {}
	var seen := {}
	for s in 60:
		var run := RunState.new_run(s, Kingdom.new())
		for act in 3:
			run.act = act
			var here := 0
			for column in 5:
				run.column = column
				run.map[column][0]["type"] = "event" if column == 1 else "fight"
				run.lane = 0
				var scene := Storyteller.next_scene(run)
				if not scene.is_empty():
					here += 1
					seen[scene["id"]] = true
					if column == 1:
						counts["after an encounter"] = true
				var p: Dictionary = PeopleLibrary.everybody()[(s * 5 + act * 11 + column * 3) % 34]
				if (s + column) % 3 == 0:
					run.bind_spirit(p["foe"], "", p["person"]["id"])
				else:
					run.release_spirit(p["foe"], p["person"]["id"], s % 2 == 0)
			counts[here] = counts.get(here, 0) + 1
		if run.told.size() != run.scenes_at.size() or run.told.any(func(id): return run.told.count(id) > 1):
			counts["repeat"] = true
	check(counts.keys().all(func(n): return n is int and n <= Storyteller.SCENES_AN_ACT), "never the same scene twice, and at most two an act %s" % counts)
	check(seen.size() >= 25, "different campaigns hear different scenes: %d turned up" % seen.size())
	# What says most about this campaign comes first, and what Rosemere has heard waits.
	var run := run_where({"bound": ["nell"], "here": ["mender"]})
	run.bind_spirit("hound", "", "duke")
	check(Storyteller.next_scene(run)["id"] == "nell_pins", "the boy asks after his mother if she is in the bag")
	check(Storyteller.next_scene(run).is_empty(), "one scene at a time")
	run = RunState.new_run(1, Kingdom.new())
	run.column = 0
	run.kingdom.heard = ["warm_milk"]
	check(Storyteller.next_scene(run)["id"] == "first_watch", "something Rosemere hasn't heard is told first")
	_forget_kingdom()


## The writing keeps its promises: nobody speaks who isn't there, and pages fit.
func test_scene_words() -> void:
	print("scene words")
	var bad := PackedStringArray()
	var entries := SceneLibrary.FIRESIDE + SceneLibrary.PEDLAR + SceneLibrary.ROAD.values()
	for entry in entries:
		var words: String = str(entry)
		var known: Array = entry["when"].get("here", []) + entry["when"].get("gone", [])
		for id in PartyLibrary.MEMBERS:
			if not id in ["warden", "striker"] and not id in known and PartyLibrary.MEMBERS[id]["person"] in words:
				bad.append("%s may not be there: %s" % [id, words.left(90)])
		if "\u2014" in words:
			bad.append("a dash: %s" % words.left(90))
	for list in [[SceneLibrary.PEDLAR, 88], [SceneLibrary.FIRESIDE, 115]]:
		for entry in list[0]:
			if entry["text"].length() > list[1] or "\n" in entry["text"]:
				bad.append("more than one line: %s" % entry["text"])
	for id in SceneLibrary.ROAD:
		var scene: Dictionary = SceneLibrary.ROAD[id]
		var most := 520 if scene.has("options") else 640
		if scene["text"].length() > most:
			bad.append("%s: %d letters is more than fit" % [id, scene["text"].length()])
	for id in PartyLibrary.MEMBERS:
		for ending in Story.ENDINGS:
			if id != RunState.TRAITOR and not SceneLibrary.HEROES_AFTER.get(id, {}).has(ending):
				bad.append("%s has no afterwards for %s" % [id, ending])
	for ending in Story.ENDINGS:
		for lines in SceneLibrary.LIGHT_SAYS.values() + [SceneLibrary.HAZEL_SAYS]:
			if not lines.has(ending):
				bad.append("nothing said for %s" % ending)
	check(bad.is_empty(), "everybody who is named is there, and it fits %s" % "\n".join(bad))


func test_giving_back() -> void:
	print("giving back")
	Kingdom.path = "user://test_kingdom.save"
	_forget_kingdom()
	var run := RunState.new_run(1, Kingdom.new())
	run.bind_spirit("scarecrow", "echo_patched_coat", "nell", true)
	run.bind_spirit("hound", "echo_hound", "bess", false)
	var size := run.deck.size()
	run.give_back("nell")
	check(run.released == 1 and run.bound == 1 and run.deck.size() == size - 1 and not run.holds("echo_patched_coat"), "the Echo goes, and the count changes")
	check(run.kingdom.state("nell") == "awake" and Storyteller.count(run, "woke") == 1, "somebody who was reached wakes up at home")
	run.give_back("bess")
	check(run.kingdom.state("bess") == "asleep" and Storyteller.count(run, "asleep") == 1, "somebody who wasn't goes home asleep")
	run.give_back("bess")
	check(run.released == 2 and run.bound == 0, "nobody is given back twice")
	run.bind_spirit("hound", "echo_hound", "duke")
	run.lose_card("echo_hound")
	check(not Storyteller.fits(run, {"bound": []}), "nobody asks for a light that has gone from the deck")
	_forget_kingdom()


func test_save() -> void:
	print("save")
	var backup := RunState.load_run()
	var run := RunState.new_run(5)
	run.enter(1)
	run.silver = 77
	run.rare_misses = 4
	run.apply_gift("lantern")
	run.bind_spirit("hound")
	run.choices["set_table"] = 1
	Storyteller.next_scene(run)
	run.save()
	var back := RunState.load_run()
	check(back.rng.seed == run.rng.seed and back.rng.state == run.rng.state and back.card_choices() == run.card_choices(), "and what chance has in store")
	check(back != null and back.silver == 77 and back.deck == run.deck and back.map == run.map and back.column == 0, "saves and loads a run")
	check(back.gifts == ["lantern"] and "lantern" in back.rules, "gifts and all")
	check(back.deeds == run.deeds and back.choices == run.choices and back.told.size() == 1 and back.scenes_at == [[0, 0]], "and what has been done and told")
	# A save from before heroes and items still opens.
	var old := {"version": 1, "act": 1, "members": [{"id": "warden", "hp": 9, "max_hp": 32, "traits": []}]}
	for key in ["map", "column", "lane", "deck", "silver", "released", "bound", "queen_hp", "removals", "seen_events"]:
		old[key] = run.get(key)
	old["map"] = run.map.duplicate(true)
	for col in old["map"]:
		for room in col:
			if room != null:
				room.erase("who")
				room.erase("mood")
	FileAccess.open(RunState.SAVE_PATH, FileAccess.WRITE).store_var(old)
	back = RunState.load_run()
	check(back.members[0]["items"] == ["blanket"] and back.camp.is_empty() and back.meetings.size() == 3, "older saves still open")
	check(back.gifts.is_empty() and back.rare_misses == 0 and _fights(back).all(func(room): return room.has("who") or PeopleLibrary.people(room["id"]).is_empty()), "and its foes get their names back")
	RunState.delete_save()
	check(RunState.load_run() == null, "save can be deleted")
	if backup != null:
		backup.save()


func balance_sim(parts: Array) -> void:
	for part in parts:
		var bind_all: bool = part >= 2
		var keep_odile: bool = part % 2 == 0
		var wins := 0
		var turns := 0
		var fights := 0
		var finals := 0
		var deaths := {}
		var reachable := 0
		var reached := 0
		var scenes := 0
		for s in SIM_RUNS:
			var r: Dictionary = Bot.play_run(1000 + s, bind_all, keep_odile)
			turns += r["turns"]
			fights += r["fights"]
			reachable += r["reachable"]
			reached += r["reached"]
			scenes += r["scenes"]
			finals += int(r["foe"] == "odile")
			if r["won"]:
				wins += 1
			else:
				deaths[r["foe"]] = deaths.get(r["foe"], 0) + 1
		print("balance sim, %s every spirit, Hazel %s: %d%% of %d runs won, last fight won %d%% of %d times, %.1f fights a run, %.1f turns a fight" % [
			"binding" if bind_all else "releasing", "kept" if keep_odile else "left behind",
			100 * wins / SIM_RUNS, SIM_RUNS, 100 * wins / maxi(finals, 1), finals,
			float(fights) / SIM_RUNS, float(turns) / fights])
		print("  %.1f scenes a run" % (float(scenes) / SIM_RUNS))
		print("  reached %d of the %d foes that could be (%d%%)" % [reached, reachable, 100 * reached / maxi(reachable, 1)])
		print("  lost to: ", deaths)
