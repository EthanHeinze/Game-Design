class_name PeopleLibrary
extends RefCounted
## Who the Hollowed used to be. The same foe is one of four people, and which one changes from fight to
## fight. The player can work it out from what the foe does, and reach them by doing the right thing.
##
## Each foe has three "details", and each detail has two answers. Every answer fits exactly two of the four
## people, so one clue never settles it and any two do: see ANSWERS. Nobody says what a clue means.
## A clue is something the foe does. It never names a feeling, a trade or a person.

## ANSWERS[person][detail] is which of the detail's two answers that person shows.
const ANSWERS := [[0, 0, 0], [0, 1, 1], [1, 0, 1], [1, 1, 0]]

## Which kind of detail each hero is quick to see. They see it as soon as they play a card.
const EYES := {
	"warden": "body", "mender": "body", "sexton": "body",
	"striker": "hands", "runesmith": "hands", "duelist": "hands",
	"hexer": "heart", "bard": "heart", "keeper": "heart",
}

## "details": one of each kind ("body": how it moves, "hands": what it does with them, "heart": what it
##   turns towards). "lines" holds two answers, each with two ways of putting it.
## "people": four, in the order of ANSWERS. "act" is what you do to reach them, "woke" what happens then,
##   "memory" who they were (read after the fight), "home" what they do in Rosemere, "gift" a key of Kingdom.GIFTS.
## A foe with no "details" is always the same person, and can't be reached during the fight.
const FOES := {
	"scarecrow": {
		"details": [
			{"eye": "body", "lines": [
				["A crow landed on its arm, and it kept that arm quite still.", "It swung wide, to miss the crow."],
				["A crow landed on its arm, and the whole of it flinched.", "The crow called once, and it ducked."]]},
			{"eye": "heart", "lines": [
				["Between blows, it looked up the road.", "It had turned its back on the field, to face the road."],
				["Between blows, it looked down at the furrows.", "It stepped over the furrows, and never once on them."]]},
			{"eye": "hands", "lines": [
				["It stopped to tuck a loose thread back into its sleeve.", "It smoothed down a patch on its coat."],
				["It was moving its fingers one at a time, up to ten and back again.", "It touched each fence post as it passed."]]},
		],
		"people": [
			{"id": "tom", "name": "Tom Ashby", "act": "Wave from the road", "gift": "basket",
				"woke": "It lifted one straw hand and waved back.",
				"memory": "Tom Ashby was a farmer. His daughter walked up the road to see him every market day, and he mended his good coat for it. When the grief came he went on working, and one market day she waved, and he did not look up.",
				"home": "Tom sits on the wall in his good coat. His daughter comes on market days."},
			{"id": "peter", "name": "Peter Marsh", "act": "Scatter a handful of grain", "gift": "purse",
				"woke": "It watched where the grain fell. Then it bent down, and moved one seed a little to the left.",
				"memory": "Peter Marsh sowed ten rows of wheat, and an eleventh for the birds. When the grief came he sowed by day and by night, until he could not have told you what the seeds were for.",
				"home": "Peter has dug up the castle lawn. Nobody has liked to stop him."},
			{"id": "will", "name": "Will Carrow", "act": "Call out that the last cart is in", "gift": "signpost",
				"woke": "It stopped counting.",
				"memory": "The crows took Will Carrow's harvest, so his brother drove the carts to market to buy more seed. Will counted the carts home every evening. One was always missing, and he would not go in to bed until it came.",
				"home": "Will keeps the gate. He still counts the carts, and then he goes in to supper."},
			{"id": "nell", "name": "Nell Harrow", "act": "Hold out a torn sleeve", "gift": "mending",
				"woke": "It took hold of the sleeve, and looked about for a needle.",
				"memory": "Nell Harrow sewed the scarecrow's coat herself, because her little boy was afraid of the crows. So was she, though she never told him. After the grief came she sewed coat after coat, for a field full of nobody.",
				"home": "Nell mends for the whole street, and her boy holds the pins."},
		]},
	"hound": {
		"details": [
			{"eye": "body", "lines": [
				["It crept towards you with its belly to the ground.", "It lay flat in the grass, quite still, and then sprang."],
				["It trotted on ahead, and looked round to see if you were coming.", "It ran a little way off, came back, and ran off again."]]},
			{"eye": "heart", "lines": [
				["Something moved, far down the road, and its ears went up.", "It sat down with its back to you, and watched the road."],
				["It ran its nose along the bottom of the wall.", "You stepped aside, and it sniffed the place where you had been."]]},
			{"eye": "hands", "lines": [
				["It took hold of a sleeve and tugged, and did not tear it.", "It butted the backs of your legs, until you all stood closer together."],
				["It dug so hard that the earth flew out behind it.", "It scratched a hole in the bank, and pushed its head in."]]},
		],
		"people": [
			{"id": "bess", "name": "Bess", "act": "Whistle, and hold the gate open", "gift": "lesson",
				"woke": "It trotted through, and waited for you to shut it.",
				"memory": "Bess was a sheepdog. Her shepherd worked late one night, and then every night, and she waited for him at the gate. He forgot to come home, and then he forgot her. She was still at the gate.",
				"home": "Bess has rounded up six ducks and a small boy, and keeps them in a corner of the square. The boy says he does not mind."},
			{"id": "nipper", "name": "Nipper", "act": "Squeak like a rat", "gift": "trade",
				"woke": "It looked behind you for the rat, and its tail began to wag.",
				"memory": "Nipper kept the rats out of the mill. When the miller began to grind all night as well as all day, Nipper hunted all night too. By autumn there was not a rat left in the place, and he had dug up most of the floor.",
				"home": "Nipper has not caught a rat in Rosemere yet. He did bring in a hedgehog, and it has stayed."},
			{"id": "duke", "name": "Duke", "act": "Take off one boot, and offer it", "gift": "keepsake",
				"woke": "It carried the boot away round a corner, and came back without it.",
				"memory": "Duke lived at an inn, and ran out to show every coach into the yard. If he liked a guest he buried one of their boots, so that they would have to stay another night. Then the coaches stopped coming. He dug the whole yard over, and buried nothing.",
				"home": "If you have lost a boot, ask Duke. He is always very pleased that you have stayed."},
			{"id": "captain", "name": "Captain", "act": "Lie in the ditch, and call out", "gift": "bandages",
				"woke": "It lay down on top of you, to keep you warm.",
				"memory": "When it snowed on the mountain road, Captain was sent out to look for lost travellers, and he brought them all down. After the grief came his master sent him every night, snow or no snow. He was still searching in June.",
				"home": "Captain finds the children at bedtime. So far they have tried the hayloft, the cellar and the bread oven."},
		]},
	"bellringer": {
		"details": [
			{"eye": "body", "lines": [
				["It reached up with both hands, and pulled down hard on nothing.", "Its arms went up so high that its heels left the ground."],
				["It walked all the way round you, slowly, before it struck.", "It went round behind you, and came back to where it had started."]]},
			{"eye": "heart", "lines": [
				["There was a steeple on the hill, and it kept turning to face it.", "It looked up, over your heads and over the rooftops."],
				["There was mist at the end of the road, and it stopped to stare into it.", "It shaded its eyes, and looked out into the dark between the trees."]]},
			{"eye": "hands", "lines": [
				["After each blow, it folded down one finger.", "It tapped its thumb against its side, once for every blow."],
				["It wiped the hammer dry with its sleeve.", "It took hold of the rim of its bell, and rubbed it with a cuff."]]},
		],
		"people": [
			{"id": "alice", "name": "Alice Penrose", "act": "Ask it to ring for a wedding", "gift": "lantern",
				"woke": "The hammer swung, and this time it rang.",
				"memory": "Alice Penrose rang the church bell for weddings, and fires, and lost children. Then she rang it for the princess, and found that she did not feel so sad while she was counting the strokes. So she did not stop.",
				"home": "Alice rings the bell for supper. She rings it once, and then she goes in and eats hers."},
			{"id": "hugh", "name": "Hugh Tully", "act": "Answer, like a boat in the fog", "gift": "signpost",
				"woke": "It called back, and told you to mind the rocks.",
				"memory": "Hugh Tully kept the fog bell at the mouth of the river. It was sad work sitting still that year, so he pulled the rope on clear days too. The boats had been tied up for a month by then, and nobody was out there to hear it.",
				"home": "Hugh has a rowing boat now, with a small bell on the front. The ducks have learned to get out of the way."},
			{"id": "martha", "name": "Martha Kell", "act": "Tap the bell, and hum the note", "gift": "mending",
				"woke": "\"Flat,\" it said.",
				"memory": "Martha Kell made bells for church towers. She once heard a wrong note in a new one, though nobody else could, and she melted it down and made it again. After the princess was lost she heard it in all of them. That year she made one bell, forty times.",
				"home": "The school has a new bell. Martha says that it will do, and goes past twice a day to listen."},
			{"id": "walter", "name": "Walter Finch", "act": "Tell it that the sun is up", "gift": "lantern",
				"woke": "It yawned.",
				"memory": "Walter Finch was the night watchman. He walked round the town and called out the hours, while everybody slept. That winter there was a lamp in every window, and people at work behind it, and he did not think it fair to go home to bed.",
				"home": "Walter calls the hours in a whisper now, because people are asleep."},
		]},
	"colossus": {
		"people": [
			{"id": "grandfather", "name": "Grandfather", "gift": "bandages",
				"memory": "The masons carved him to keep their families safe, and whispered four hundred names into the stone. Their children called him Grandfather. Then the grief came, and the masons went on carving for a year, and forgot the families they were carving for.",
				"home": "Grandfather sits behind the school, with his feet in the river. One end of the washing line is tied to his thumb, so he keeps very still on Mondays."},
		]},
	"ink_wraith": {
		"details": [
			{"eye": "body", "lines": [
				["It crossed from left to right, went back, and crossed again a little lower down.", "Its ink ran over the floor in straight lines, one under another."],
				["It drew back from you, tilted its head, and shut one eye.", "Its ink ran round the edge of your shadow, and left the outline on the floor."]]},
			{"eye": "heart", "lines": [
				["It stopped at the window, and looked out at the far hills.", "The door blew open, and it stood looking at the road outside."],
				["A bird sang outside, and its pen stopped in the air.", "There was a nest on top of the bookcase, and it went round without shaking it."]]},
			{"eye": "hands", "lines": [
				["It looked up at you, made one small mark, and looked up again.", "It held two sheets side by side, and looked from one to the other."],
				["It tapped its pen along the shelf, with the same space between every tap.", "It walked two fingers along the edge of the table, in even steps."]]},
		],
		"people": [
			{"id": "simon", "name": "Simon Hale", "act": "Read its letter aloud", "gift": "copying",
				"woke": "It put down its pen, and listened to the end.",
				"memory": "Simon Hale was a clerk. He was given a mother's last letter to copy out for her son, and it made him so sad that he copied it again, to keep from thinking about it. By the hundredth copy he was not reading the words.",
				"home": "Simon takes the letters round himself, and waits on the step in case there is an answer."},
			{"id": "clara", "name": "Clara Nash", "act": "Whistle a tune, and stop early", "gift": "rare_page",
				"woke": "It whistled the rest.",
				"memory": "Clara Nash was writing a song for the princess's birthday, and it only needed a last line. Then the news came from the castle. She wrote the song out again every morning, as far as the same place.",
				"home": "Clara's song still has no last line. When people get to that part, they just sing louder."},
			{"id": "arthur", "name": "Arthur Lane", "act": "Ask it the way to the sea", "gift": "signpost",
				"woke": "It pointed, and told you which bridge not to trust.",
				"memory": "Arthur Lane made maps, and he walked every road before he drew it. When the grief came he stayed at his desk, and drew them without looking. He put in roads that had never been there. He left out the one he lived on.",
				"home": "Arthur has made a map of Rosemere with all the puddles on it. He has to start again whenever it rains."},
			{"id": "edith", "name": "Edith Crane", "act": "Hold a feather up to the light", "gift": "copying",
				"woke": "It put down the big pen, and picked up a small one.",
				"memory": "Edith Crane was painting every bird in Rosemere, one to a page, and her sister wrote the names underneath. One day her sister did not come. Edith painted the same sparrow until the paper ran out, and then she started on the walls.",
				"home": "Edith sits in the orchard with her paints. There is a sparrow that likes to sit on her hat, and nobody has told her."},
		]},
	"paper_moth": {
		"details": [
			{"eye": "body", "lines": [
				["It darted at you, stopped short, and went back.", "Three times it came halfway across the room, and three times it turned round."],
				["It folded itself up small, and then opened all at once.", "Its wings came open slowly, one crease at a time, until they were quite round."]]},
			{"eye": "heart", "lines": [
				["It flew round the lamp, and round it again.", "A candle was burning low on a desk, and it would not leave it."],
				["It beat its wings against the window, though the door was open.", "It settled on the sill, in the one patch of daylight."]]},
			{"eye": "hands", "lines": [
				["It creased a torn page with one foot, turned it, and creased it again.", "It picked the red scraps out of the torn paper, and left the rest."],
				["It picked up a splinter of wood, and tried how far it would bend.", "It tied a knot in a loose thread, and bit off the end."]]},
		],
		"people": [
			{"id": "lucy", "name": "Lucy Fairweather", "act": "Hold out your hand for the post", "gift": "rare_page",
				"woke": "It gave you a letter. Then it tried to take it back.",
				"memory": "Lucy Fairweather sat up at night writing love letters, and never sent a single one. She folded them into little wings instead. When the grief came she folded faster, until she forgot who they were for. He lived next door.",
				"home": "Lucy has posted one. She would like everybody to stop asking."},
			{"id": "ned", "name": "Ned Gale", "act": "Run, with a thread held high", "gift": "keepsake",
				"woke": "It went straight up to the ceiling, and you felt the thread pull.",
				"memory": "Ned Gale made kites, and flew each one himself before he would sell it. The year of the grief he only made them. They were stacked to the roof of his shop, and outside there was a good wind all that month.",
				"home": "If there is a kite on your roof, it is Ned's. If there is a man on your roof, that is Ned."},
			{"id": "ruth", "name": "Ruth Lamb", "act": "Cup your hands round a candle", "gift": "lantern",
				"woke": "It closed its wings round your hands, and the light came through the paper.",
				"memory": "Every midsummer, Ruth Lamb made a paper lantern for each house in her street. The year the princess was lost, nobody hung them up. Ruth thought that she must have made them badly, and she made them all again.",
				"home": "Ruth has hung a lantern on every door in the street, and one on the pig."},
			{"id": "henry", "name": "Henry Thorne", "act": "Smell one of the paper scraps", "gift": "trade",
				"woke": "It waited to hear what you thought.",
				"memory": "Henry Thorne made red paper roses, for people to wear when their gardens were bare. When the princess was lost, the castle sent to him for white ones. Nobody said how many.",
				"home": "Henry is growing real roses. He thinks they are quite good, but he does not care for the way they are folded."},
		]},
	"archivist": {
		"people": [
			{"id": "leonard", "name": "Leonard Lovell", "gift": "rare_page",
				"memory": "When people began to forget their names, Leonard Lovell tried to write them all down. He started with A, and never slept. By the time he got to K, he could not read his own name. It would have been in the next drawer.",
				"home": "Leonard lends out books from a cart, and has promised not to ask for them back. You can see that it is not easy for him."},
		]},
	"court_knight": {
		"details": [
			{"eye": "body", "lines": [
				["It clicked its tongue, and dug in its heels.", "It charged with its knees apart, and one hand held low in front of it."],
				["It took ten steps along the wall, turned about, and took ten steps back.", "It turned a square corner, and brought its heels together."]]},
			{"eye": "heart", "lines": [
				["A stone fell near the princess, and it put its shield over her.", "The princess spoke, and its sword came down a little."],
				["It kept its face to the great stairs, and fought you over its shoulder.", "A curtain moved in the Queen's window, and it stood up straight."]]},
			{"eye": "hands", "lines": [
				["It rubbed a mark off its shield with the corner of its cloak.", "It breathed on the flat of its sword, and wiped it."],
				["It undid a buckle, looked inside its breastplate, and did it up again.", "It fought with one arm held across its chest."]]},
		],
		"people": [
			{"id": "roland", "name": "Sir Roland West", "act": "Ask for a leg up", "gift": "lesson",
				"woke": "It put down its sword, and made a step out of its two hands.",
				"memory": "Sir Roland West taught the princess to ride. When she fell he carried her home, four miles, and told her jokes until she laughed. When he heard that she was dead he polished his armour, and polished it, until there was nobody in it.",
				"home": "Sir Roland gives riding lessons on a very old donkey. He walks beside it the whole way, in case it should suddenly go fast."},
			{"id": "philip", "name": "Philip Swift", "act": "Hold its horse, and nod upstairs", "gift": "basket",
				"woke": "It went up three stairs, and came back to pat the horse.",
				"memory": "Philip Swift carried the Queen's letters. On the night of the spell she sent him for one more healer, and he was back by breakfast with the answer. Her door was shut. He rode the same road every night after that, to see if it could be done any faster.",
				"home": "Philip brings the bread round. It has been known to come before it was baked."},
			{"id": "edmund", "name": "Sir Edmund Pike", "act": "Ask if it has any toffee", "gift": "basket",
				"woke": "It undid the buckle. There was one piece left.",
				"memory": "Sir Edmund Pike guarded the rose garden. He kept toffee inside his breastplate, because the princess was usually hungry by three o'clock. After she was gone he guarded the garden day and night, and let nobody in, not even the gardeners. The toffee melted in July.",
				"home": "Sir Edmund guards the plum tree. All the plums have gone, and he says that he saw nothing."},
			{"id": "harriet", "name": "Harriet Vale", "act": "Salute, and take its place", "gift": "mending",
				"woke": "It told you the password, and went to sit down.",
				"memory": "Harriet Vale stood guard on the great stairs. One morning the Queen went up, and said that nobody was to follow her. Harriet polished the handrail, and the lamps, and her own armour, so that it would all look nice when the Queen came down.",
				"home": "Harriet looks after the steps of the town hall. Anybody may go up, once they have wiped their feet."},
		]},
	"mirror_jester": {
		"details": [
			{"eye": "body", "lines": [
				["It tripped over nothing, rolled, and came up on its feet.", "It fell flat on its back, and was up again before you could hit it."],
				["It sank into a low curtsey, with one foot behind the other.", "It crossed the floor with its chin up, and its back as straight as a broom."]]},
			{"eye": "heart", "lines": [
				["After each blow, it stopped to look at your faces.", "It held out both arms to you, and waited."],
				["It held up its knife, and watched itself in the blade.", "It passed a dark window, and went back to see itself go by again."]]},
			{"eye": "hands", "lines": [
				["It clicked its fingers three times, and struck on the fourth.", "It beat time against its leg, and moved when the beat came round."],
				["It dusted its gloves with white powder, and clapped them together.", "Its gloves left white marks on everything they touched."]]},
		],
		"people": [
			{"id": "oliver", "name": "Oliver Quick", "act": "Groan, as if at a bad joke", "gift": "farewell",
				"woke": "It told you a worse one.",
				"memory": "Oliver Quick was the only one who could still make the Queen laugh. When she stopped laughing, he practised all day and all night. In the end he had every joke word for word, and could not remember what was funny.",
				"home": "Oliver tries out his new jokes at the inn. One of them is good."},
			{"id": "kate", "name": "Kate Somers", "act": "Hold out your arms to catch it", "gift": "bandages",
				"woke": "It looked at your arms, and asked if you were sure.",
				"memory": "Kate Somers was a tumbler. She jumped, and her husband Fred caught her. Then the grief took Fred, and he went out to dig ditches, and did not come in. Kate taught herself to land without him, and did it again and again, until she could not have said who used to stand there.",
				"home": "On Saturdays Kate jumps off the hay cart. She has never yet said when, so the whole street keeps its arms free."},
			{"id": "rosalind", "name": "Rosalind Dray", "act": "Whisper its next line", "gift": "copying",
				"woke": "\"I knew that,\" it said.",
				"memory": "Rosalind Dray was an actress at the castle. When the princess was lost there were no more plays, but she went on learning the parts, in case they were wanted. She learned two hundred. By then she would answer to any name but Rosalind.",
				"home": "Rosalind is putting on a play with nine queens in it. She has agreed to be only four of them."},
			{"id": "felix", "name": "Felix Marlow", "act": "Offer your hand for a dance", "gift": "lesson",
				"woke": "It took your hand, and told you to stand up straight.",
				"memory": "Felix Marlow was the dancing master. There was to be a ball as soon as the princess was well, and he was getting the steps ready. When he heard the bells ring for her, he shut the door of the practice room, and counted louder.",
				"home": "Felix gives dancing lessons in the barn. He tells everybody that they are getting better, which is good of him."},
		]},
	"executioner": {
		"details": [
			{"eye": "body", "lines": [
				["It set its feet wide apart, and lifted the axe straight up over its head.", "It rested the blade on the spot, looked at it, and only then swung."],
				["It ducked under every beam without looking up.", "It came down the steps sideways, with one hand on the wall."]]},
			{"eye": "heart", "lines": [
				["It kept looking past you, at the small door in the corner.", "A hinge squeaked somewhere, and it turned round at once."],
				["It hit a wooden post, and bent down to look at the cut.", "It stopped by an old oak chest, and sniffed the wood."]]},
			{"eye": "hands", "lines": [
				["It held up a finger and thumb, and looked at you through the gap.", "It spread its hand along the edge of the table, thumb to little finger, and then again."],
				["It took a crust out of its pouch, broke it, and put half of it back.", "It turned out its pouch, and shook the crumbs onto the floor."]]},
		],
		"people": [
			{"id": "martin", "name": "Martin Cole", "act": "Lay your head down, and wink", "gift": "farewell",
				"woke": "It winked back, and brought the axe down beside you, very loudly.",
				"memory": "Martin Cole was the headsman. He let eleven people out by the back door, in secret, and never told a soul. Then he asked for more work, so that he would not have to think about the twelfth.",
				"home": "Martin cuts hair now. He is very gentle, and people try not to ask what he did before."},
			{"id": "joseph", "name": "Joseph Birch", "act": "Shout \"Timber!\"", "gift": "purse",
				"woke": "It jumped out of the way, and looked up.",
				"memory": "Joseph Birch cut the firewood for the castle. He thought that the Queen might feel better if she were warmer, so he cut more. He cut down the wood, and then the orchard, and then his own front door.",
				"home": "Joseph has planted thirty apple trees. They come up to his knee, and he will not hear a word against them."},
			{"id": "stephen", "name": "Stephen Locke", "act": "Hold out a ring of keys", "gift": "farewell",
				"woke": "It went along the passage, and left every door open.",
				"memory": "Stephen Locke kept the castle gaol. There were three prisoners, and he shared his supper with them. That year he could not sleep for sorrow, so he spent his nights locking the doors and unlocking them again. One night the prisoners walked out past him, and he locked up carefully behind them.",
				"home": "Stephen's house is the only one in the street without a lock. So many people come in to supper that he has had to buy a longer table."},
			{"id": "george", "name": "George Tubbs", "act": "Say that a barrel is leaking", "gift": "purse",
				"woke": "It asked you which one.",
				"memory": "George Tubbs made barrels, down in the castle cellar. Then nobody came to fill them, and he found it was better not to stop and wonder why. The barrels filled the cellar, and then the stairs, and after that nobody could get down to tell him to stop.",
				"home": "George has made a bath big enough for six. It does not leak, but it will not go through any door in Rosemere."},
		]},
}


static func has_past(foe_id: String) -> bool:
	return FOES.has(foe_id)


## Whether the player can work out who this is during the fight.
static func can_be_reached(foe_id: String) -> bool:
	return FOES.has(foe_id) and FOES[foe_id].has("details")


static func people(foe_id: String) -> Array:
	return FOES[foe_id]["people"] if FOES.has(foe_id) else []


static func person(foe_id: String, id: String) -> Dictionary:
	for p in people(foe_id):
		if p["id"] == id:
			return p
	return {}


## What friends call them.
static func short_name(who: Dictionary) -> String:
	var words: PackedStringArray = who["name"].split(" ")
	return " ".join(words.slice(0, 2)) if words[0] == "Sir" else words[0]


## Everybody who can come home, as {"foe", "person"}.
static func everybody() -> Array:
	var out := []
	for foe_id in FOES:
		for p in FOES[foe_id]["people"]:
			out.append({"foe": foe_id, "person": p})
	return out
