class_name SceneLibrary
extends RefCounted
## Story that answers what the player has done: who they set free, bound or woke, what they chose on the road,
## and who is travelling with them. Storyteller picks from these lists. Nothing here is needed to follow the plot.
##
## "when" says what has to be true, and an empty one always fits:
##   act        the acts it can happen in, counting from 0
##   here       heroes who have to be travelling with the party, fighting or at camp
##   gone       heroes who must not be
##   did        {an encounter in Story.EVENTS, or a scene in ROAD: which options count, from 0}
##   woke       people from PeopleLibrary who are awake because of the player. [] is anybody
##   bound      people whose Echo is still in the deck. [] is anybody
##   folk       true to leave out the dogs and Grandfather when "woke" or "bound" is looking for anybody
##   parted     true if a hero met on the road was sent on their way
##   gave_back  true if the player bound somebody and then let them go
##   holds      a card that is still in the deck
##   lean       how the choices have gone so far, as RunState.ending() would put it: "dawn", "road" or "crown"
##   least      {"released", "bound", "woke" or "asleep": at least this many}
##   most       the same, but at most this many
##   hurt       true if the party has less than half its HP between them
##   after      how the campaign ended (only for AFTERWARDS)
## In the text, {who} and {short} are whoever "woke", "bound" or "parted" found, {echo} is the card that holds
## their light, {woken} is how many are awake because of the player, and {lights} how many are bound.
##
## Bram and Robin never leave, so any scene may use them. Anybody else who is named needs "here" or "gone".
## Hazel's secret is kept until the reveal: she may do something odd, but nobody says what it means.
## Robin and Ember are never called he or she.

const GIVE := "{echo} leaves your deck. Counts as releasing a spirit, not binding one."
const KEEP := "Nothing changes. You keep {echo}."

## Short scenes between one room and the next. "options" are like the ones in Story.EVENTS. A scene without any
## can have "ops" of its own, and then "note" says what they do. "art" is as in Story.EVENT_ART, or "home/" and
## somebody in PeopleLibrary.
const ROAD := {
	# ------------------------------------------------ setting free, and keeping
	"first_light_home": {"name": "The Light on the Road", "when": {"act": [0], "here": ["mender"], "least": {"released": 1}, "most": {"bound": 0}},
		"art": "people/princess", "ops": [["heal_all", 4]], "note": "Everyone heals 4.",
		"text": "The light that you had set free did not go at once. It kept beside you as far as the next milestone. Then it rose over the hedge, and set off for home.\n\nThe princess waved until it was out of sight. \"Does it know the way?\" she said.\n\n\"It used to live there,\" said Bram.\n\nHazel had been watching too. \"So much light,\" she said, \"in only one person.\""},
	"first_light_kept": {"name": "The Sensible Thing", "when": {"act": [0], "here": ["mender"], "bound": []}, "art": "people/mender",
		"text": "That night you took out the light that you had kept. It was warm, like a stone that has been in the sun, and you could feel it pulling. It wanted to go home. The princess looked away.\n\n\"You did the sensible thing,\" said Hazel. \"We need it more than {short} does.\"\n\nShe said it kindly. She held out her hand to feel the warmth, and it was a long time before she took it away.",
		"options": [
			{"label": "Let it go, after all", "hint": GIVE, "ops": [["give_back", "{id}"]],
				"result": "It was over the wall almost before you had opened your hand. \"Well,\" said Hazel, \"it was yours to give.\" But she stood looking down the road for longer than anybody."},
			{"label": "Put it back in the bag", "hint": KEEP, "ops": [],
				"result": "You wrapped it in a spare shirt. It went on pulling for a while, and then it stopped."},
		]},
	"knocking": {"name": "The Bag", "when": {"bound": []}, "art": "people/princess",
		"text": "You put the bag down for a rest, and something inside it began to knock.\n\n\"That is {who},\" said the princess. She crouched beside it, and put her ear to the strap. \"It is a very polite sort of knock,\" she said.",
		"options": [
			{"label": "Open the bag", "hint": GIVE, "ops": [["give_back", "{id}"]],
				"result": "The light came out slowly, as if it were not sure that it was allowed. Then it was sure. It went over the hill so fast that it left a line behind it, and the princess clapped."},
			{"label": "Tie another knot in it", "hint": KEEP, "ops": [],
				"result": "After a while it was quiet. You told each other that it must have gone to sleep."},
		]},
	"whispering": {"name": "What They Said at Night", "when": {"act": [1, 2], "bound": [], "least": {"bound": 3}}, "art": "icons/eye",
		"text": "You were carrying {lights} lights by now, and at night they whispered. Nobody could make out the words.\n\nBram thought that they were saying their own names. Robin thought that they were asking for yours.",
		"options": [
			{"label": "Let {short} go", "hint": GIVE, "ops": [["give_back", "{id}"]],
				"result": "There was one voice less after that. The others went quiet, and you could tell that they were listening to it go."},
			{"label": "Lie still, and listen", "hint": "Upgrade a card of your choice. Add a Forgotten to your deck.", "ops": [["card", "forgotten"], ["pick_upgrade"]],
				"result": "By morning you had learned something from them, and you knew it by heart. You could not remember what you had eaten for supper, or whether you had."},
		]},
	"walking_behind": {"name": "At the Back", "when": {"act": [1, 2], "bound": [], "lean": ["crown"]}, "art": "people/princess",
		"text": "The princess had stopped walking beside you. She walked at the back, next to the bag, and she talked the whole way.\n\n\"I am only telling them what the weather is like,\" she said, \"because they can't see out.\"",
		"options": [
			{"label": "Give her one to let go", "hint": GIVE, "ops": [["give_back", "{id}"]],
				"result": "She carried it to a window in both hands. \"It is raining a little,\" she told it, \"but it looks better over there.\" Then she opened her hands. That evening she sat next to you again."},
			{"label": "Ask her to keep up", "hint": KEEP, "ops": [],
				"result": "She kept up. She did not say anything else until it was dark. Then it was only good night, and it was not to you."},
		]},
	"too_bright": {"name": "Too Bright to Sleep", "when": {"act": [1, 2], "least": {"released": 4}, "lean": ["dawn"]}, "art": "people/princess",
		"ops": [["heal_all", 6]], "note": "Everyone heals 6.",
		"text": "Every light that you set free had left the princess a little brighter. By now she was so bright that nobody could get to sleep.\n\nRobin tried a hat over the eyes. Bram hung up a blanket, and you could see every thread in it.\n\n\"I am sorry,\" said the princess. \"I can't seem to put it out.\"\n\n\"Don't you dare,\" said Bram."},
	"plum_jam": {"name": "Plum Jam", "when": {"act": [1, 2], "woke": [], "least": {"woke": 3}}, "art": "home/{id}",
		"ops": [["heal_all", 10]], "note": "Everyone heals 10.",
		"text": "A carter was looking for you, with a basket from Rosemere. Everybody you had woken had put something in it, and none of them had told the others what.\n\nThere were {woken} jars of plum jam.\n\nYou had it on bread, and in porridge, and then you had it by itself. \"I had forgotten,\" said Robin, \"that people did this sort of thing.\""},
	"still_in_bed": {"name": "News from Home", "when": {"act": [0, 1], "least": {"asleep": 2}, "most": {"woke": 0}}, "art": "icons/scroll",
		"ops": [["silver", 15]], "note": "Gain 15 silver.",
		"text": "You met a carter who had come from Rosemere. \"There are lights in some of the beds,\" he said. \"We don't know who sent them. We keep the fires in, and we have tried shaking them, but they won't wake up.\"\n\nThe princess thought about it. \"You can't just shake somebody,\" she said. \"You have to do the thing that is only for them.\"\n\nHe gave you a little silver for the road, and wrote that down."},
	"boot": {"name": "Bram's Boot", "when": {"hurt": true}, "art": "people/warden", "ops": [["heal_all", 10]], "note": "Everyone heals 10.",
		"text": "Nobody had complained, and nobody could walk straight.\n\n\"Stop,\" said Bram. \"There is something the matter with my boot.\"\n\nHe sat down on a step and looked at it for an hour. He turned it over, and shook it, and looked at it again. By the time he put it on, everybody had slept, and somebody had made tea.\n\nThere was nothing the matter with his boot."},

	# ------------------------------------------------ somebody you bound
	"nell_pins": {"name": "The Boy with the Pins", "when": {"act": [0, 1], "bound": ["nell"]}, "art": "people/scarecrow",
		"text": "A small boy was sitting on a gate, with a tin in his lap.\n\n\"My mother sews coats,\" he said, \"and I hold the pins. Have you seen her?\"\n\nNell Harrow's light was in your bag. It turned over, like somebody who hears their name in their sleep.",
		"options": [
			{"label": "Give her back", "hint": GIVE, "ops": [["give_back", "nell"]],
				"result": "She was out before you had undone the strap. The light went round the boy twice, and tugged at his collar, and set off down the road. He ran after it, holding the lid on the tin."},
			{"label": "Say that you have not seen her", "hint": KEEP, "ops": [],
				"result": "He thanked you. He said that he would wait a bit longer, because she would be wanting the pins."},
		]},
	"tom_wave": {"name": "Market Day", "when": {"act": [0, 1], "bound": ["tom"]}, "art": "people/scarecrow",
		"text": "A young woman had stopped on the road, with a basket on her arm.\n\n\"I always wave to my father from here,\" she said. \"One day he will look up.\"\n\nShe waved. There was nobody in the field. She put down her basket, and waved with both arms.",
		"options": [
			{"label": "Give him back", "hint": GIVE, "ops": [["give_back", "tom"]],
				"result": "Tom Ashby's light went out across the furrows, and stopped where the scarecrow used to stand. It bobbed up and down, twice.\n\n\"There,\" she said. \"That's him.\""},
			{"label": "Walk on", "hint": KEEP, "ops": [],
				"result": "\"He will be at his dinner,\" she said, and sat down on the wall to wait. It was not dinner time."},
		]},
	"bess_gate": {"name": "The Gate", "when": {"act": [0, 1], "bound": ["bess"]}, "art": "people/hound",
		"text": "An old shepherd was shutting a gate, and he was Hollowed. He shut it, and lifted the latch, and opened it again.\n\nEach time, he held it open for exactly as long as it takes a dog to come through.",
		"options": [
			{"label": "Give her back", "hint": GIVE, "ops": [["give_back", "bess"]],
				"result": "Bess went through the gate low and fast, and turned round to wait for him. He shut it. He stood there with his hand on the latch, and he did not open it again."},
			{"label": "Go round by the other field", "hint": KEEP, "ops": [],
				"result": "It was a long way round. You could hear the gate the whole time."},
		]},
	"grandfather_cushions": {"name": "Four Cushions", "when": {"act": [1, 2], "bound": ["grandfather"]}, "art": "people/colossus",
		"text": "Some children had pushed four cushions together. They were masons' children, and they were very dusty.\n\n\"It's for Grandfather to sit on,\" said the biggest. \"He is late. He is not usually late, because he doesn't usually go anywhere.\"\n\nThe youngest had brought a fifth cushion, in case.",
		"options": [
			{"label": "Give him back", "hint": GIVE, "ops": [["give_back", "grandfather"]],
				"result": "The light was much too big for the bag, and you never knew how it had fitted. The children ran along under it, all the way down the road, shouting to it to mind the trees."},
			{"label": "Tell them that he is busy", "hint": KEEP, "ops": [],
				"result": "They were very good about it. They took a cushion each to sit on, and left his where it was."},
		]},
	"leonard_drawer": {"name": "The Next Drawer", "when": {"act": [2], "bound": ["leonard"]}, "art": "icons/cards",
		"text": "Robin had been carrying something since the library, and took it out to look at it. It was a card from the drawer after K.\n\n\"Leonard Lovell,\" Robin read. \"It hasn't faded. He only had to open one more drawer.\"\n\nThe light in your bag had gone very still.",
		"options": [
			{"label": "Read it to him, and let him go", "hint": GIVE, "ops": [["give_back", "leonard"]],
				"result": "Robin read it out twice, and spelled it. The light went home by way of the library. You saw it stop there, at one window after another, putting out the lamps."},
			{"label": "Put the card away", "hint": KEEP, "ops": [],
				"result": "Robin put it back in a pocket, with the writing on the inside."},
		]},
	"clock_ticks": {"name": "The Smallest Clock", "when": {"act": [1, 2], "did": {"clock_room": [1]}, "holds": "echo_alarm_bell"}, "art": "icons/gear",
		"text": "The little clock went off in the middle of the night, and there was no danger at all.\n\n\"What does it want?\" said Robin.\n\nThe princess held it to her ear. \"It is listening for the other ones,\" she said.",
		"options": [
			{"label": "Send it back to him", "hint": GIVE, "ops": [["give_up", "echo_alarm_bell"]],
				"result": "You gave it to a carter, wrapped in a sock. He told you afterwards that he had set it down on the empty place on the shelf. The man had looked at it, and sat down, and put away the key."},
			{"label": "Put it under a pillow", "hint": KEEP, "ops": [],
				"result": "You could still hear it. It did not sound like an alarm any more. It sounded like somebody tapping on a wall."},
		]},

	# ------------------------------------------------ somebody you woke
	"nell_parcel": {"name": "A Parcel", "when": {"act": [0, 1], "woke": ["nell"]}, "art": "home/nell",
		"ops": [["max_hp", "warden", 4], ["heal", "warden", 4]], "note": "Bram gains 4 max HP.",
		"text": "A carter gave you a parcel. There was a coat in it, with new elbows, and it was big enough for Bram.\n\n\"I could not help seeing the state of your sleeves,\" said the note. \"Yours truly, Nell Harrow.\"\n\nUnderneath, somebody had written in very large letters: I HELD THE PINS."},
	"tom_cheese": {"name": "Half a Cheese", "when": {"act": [0, 1], "woke": ["tom"]}, "art": "home/tom",
		"ops": [["heal_all", 7]], "note": "Everyone heals 7.",
		"text": "There was half a cheese on the milestone, and a note under it. \"For whoever waved,\" it said. \"I saw you. Tom Ashby.\"\n\nHis daughter had added a line of her own. \"There was a whole one, but we were so pleased that we ate it.\""},
	"peter_lawn": {"name": "The Castle Lawn", "when": {"act": [2], "woke": ["peter"]}, "art": "home/peter",
		"ops": [["heal_all", 8]], "note": "Everyone heals 8.",
		"text": "Somebody had dug up a corner of the castle lawn. There were ten neat rows with something green coming up in them, and a stick at the end of each one to say what it was.\n\nThere was an eleventh row. The label on that one said: BIRDS, AND ANYBODY WHO IS HUNGRY.\n\nThe carrots were rather small. You ate them standing up, and left some for the birds."},
	"will_carts": {"name": "One Short", "when": {"act": [0, 1], "woke": ["will"]}, "art": "home/will",
		"ops": [["silver", 25]], "note": "Gain 25 silver.",
		"text": "A cart pulled up beside you, although you had not asked it to.\n\n\"I have come from Will Carrow, on the gate,\" said the driver. \"He counts us all in, every evening. He says that he is still one short, and that it's you.\"\n\nYou could not go home yet. So he gave you a purse, from Will, and drove back to say that you were on your way."},
	"captain_dark": {"name": "Something Large", "when": {"woke": ["captain"]}, "art": "home/captain",
		"ops": [["heal_all", 7]], "note": "Everyone heals 7.",
		"text": "Robin went to fetch water in the dark, and took a wrong turning, and was gone for a long time.\n\nThen something large came out of the night, pulling Robin along by the belt. It had walked all the way from Rosemere. It counted you, one after another, with its nose. It lay down on everybody's feet at once, and in the morning it had gone home.\n\n\"I was not lost,\" said Robin."},
	"duke_boot": {"name": "The Other Boot", "when": {"act": [0, 1], "woke": ["duke"]}, "art": "home/duke",
		"ops": [["silver", 30]], "note": "Gain 30 silver.",
		"text": "In the morning there were paw prints all round the camp, and Robin had only one boot.\n\nYou followed the prints to a patch of soft earth. The boot was there. Under it was somebody else's boot, and under that was an old purse that had been buried for years.\n\n\"He likes you,\" said Bram. \"He wanted you to stay.\"\n\nRobin shook the earth out, and tried not to look pleased."},
	"alice_bell": {"name": "One Bell", "when": {"act": [0, 1], "woke": ["alice"]}, "art": "home/alice",
		"ops": [["heal_all", 7]], "note": "Everyone heals 7.",
		"text": "A bell rang, a long way behind you. It rang once.\n\nYou all stood still. Nobody had heard a bell for a year, except for the one that was rung for the princess, and that one had never stopped.\n\n\"What does it mean?\" said the princess.\n\n\"It means that supper is ready,\" said Bram. He had to say it twice, because the first time it did not come out."},
	"hugh_boat": {"name": "Mind the Shelves", "when": {"act": [1], "woke": ["hugh"]}, "art": "home/hugh",
		"ops": [["heal_all", 9]], "note": "Everyone heals 9.",
		"text": "There was a mist on the water that morning, and a small bell somewhere in the middle of it.\n\n\"Mind the shelves!\" called a voice. It was Hugh Tully, in a rowing boat. He had heard that the library was flooded, and thought that somebody might be glad of him.\n\nHe had brought a pie. He rowed you as far as History, and would not take a penny. All the way back you could hear him ringing, in case there was anybody else."},
	"walter_hours": {"name": "All's Well", "when": {"act": [0, 1], "woke": ["walter"]}, "art": "home/walter",
		"ops": [["heal_all", 7]], "note": "Everyone heals 7.",
		"text": "A letter came for you from Walter Finch, the night watchman.\n\n\"I have walked round the whole town,\" it said, \"and there were four windows dark. I stood outside each of them for some time. Four is not a lot, but last week there were none. I thought that you would like to know that somebody is asleep.\"\n\nYou put out your own lamp early, so as to make it five."},
	"grandfather_steps": {"name": "Quiet Feet", "when": {"act": [1], "woke": ["grandfather"]}, "art": "home/grandfather",
		"ops": [["heal_all", 5]], "note": "Everyone heals 5.",
		"text": "Every so often, all the books on the shelves gave a little jump. There would be a long silence, and then they would do it again.\n\n\"What is that?\" said Robin, with a hand on a knife.\n\n\"I think it is only Grandfather, going home,\" said Bram. He listened. The books jumped, but not so high. \"He is trying to do it on tiptoe.\""},
	"simon_letter": {"name": "In Case There Is an Answer", "when": {"act": [1, 2], "woke": ["simon"]}, "art": "home/simon",
		"ops": [["heal_all", 8]], "note": "Everyone heals 8.",
		"text": "Simon Hale had walked a long way to bring you a letter. It said thank you. It had taken him four tries, he told you, and each of them was different.\n\nHe did not go. \"I generally wait,\" he said, \"in case there is an answer.\"\n\nSo the princess wrote him one. She was quick about it until she came to the end. Then she sat and looked at the place where a name goes, and in the end she drew a flower."},
	"clara_song": {"name": "The Last Line", "when": {"act": [1, 2], "woke": ["clara"], "gone": ["bard"]}, "art": "home/clara",
		"ops": [["heal_all", 8]], "note": "Everyone heals 8.",
		"text": "Clara Nash had sent you her song, all but the end of it. Bram tried it over. He was not much of a singer, and when he got to the place where it stopped, he stopped too.\n\nThe princess was half asleep. She sang one more line, and it fitted.\n\nEverybody looked at her. \"What?\" she said. \"That is how it goes.\"\n\nBut nobody had written that part yet."},
	"clara_melody": {"name": "The Last Line", "when": {"act": [1, 2], "woke": ["clara"], "here": ["bard"]}, "art": "people/bard",
		"ops": [["heal_all", 8], ["max_hp", "bard", 4]], "note": "Everyone heals 8. Melody gains 4 max HP.",
		"text": "Clara Nash had sent you her song, all but the end of it. Melody sang it very softly, and stopped where the writing stopped.\n\nThe princess was half asleep. She sang one more line, and it fitted.\n\n\"How did you know that?\" said Melody.\n\n\"That is how it goes,\" said the princess.\n\nMelody wrote it down. For eleven months she had sung to people who could not answer. She had to go for a walk."},
	"arthur_puddles": {"name": "A Map with the Puddles On", "when": {"act": [1, 2], "woke": ["arthur"]}, "art": "home/arthur",
		"ops": [["pick_remove"]], "note": "Remove a card from your deck.",
		"text": "Arthur Lane had sent you a map, and he had put everything in. It said: LOW BEAM. It said: THIS STEP IS WORSE THAN IT LOOKS. It said: GOOD PLACE TO SIT.\n\nIn one corner he had drawn a very small house, with an arrow. MINE, it said. I FOUND IT.\n\nIt saved you half a day, and you left behind something that you had been carrying for no reason."},
	"lucy_jasper": {"name": "How to Post a Letter", "when": {"act": [1, 2], "woke": ["lucy"], "here": ["duelist"]}, "art": "people/duelist",
		"ops": [["max_hp", "duelist", 5], ["heal", "duelist", 5]], "note": "Jasper gains 5 max HP.",
		"text": "News came from Rosemere that Lucy Fairweather had posted one of her letters. Jasper asked the carter to say it again.\n\n\"And what happened?\" he said.\n\n\"He opened the door,\" said the carter. \"He only lives next to her.\"\n\nThat night Jasper took an envelope out of his very fine coat. He read the name on the front, and straightened one corner. He did not post it. But he put it in a different pocket, nearer the top."},
	"ruth_lanterns": {"name": "Lanterns", "when": {"act": [1, 2], "woke": ["ruth"]}, "art": "home/ruth",
		"ops": [["heal_all", 8]], "note": "Everyone heals 8.",
		"text": "It should have been dark, but there was a paper lantern hanging on a nail. A little farther on there was another, and then another.\n\n\"From Ruth Lamb,\" said the label on the first. \"You held a candle for me.\"\n\nThey went on for as far as you could see. On the very last one it said: \"This is all the string I had.\""},
	"henry_rose": {"name": "A Red One", "when": {"act": [2], "woke": ["henry"]}, "art": "home/henry",
		"ops": [["queen_hp", -10]], "note": "The Queen starts her fight with 10 less HP.",
		"text": "The castle was full of white paper roses. They were on every door, and heaped up along the walls, and they had gone grey with dust.\n\nThere was one red rose on the stairs. It was a real one, and there was a greenfly on it. \"Sorry about all the others,\" said the label. \"They told me that she was dead. H. Thorne.\"\n\nThe princess put it in her hair, greenfly and all. \"Now I look like somebody who isn't,\" she said."},
	"leonard_cart": {"name": "A Book on Loan", "when": {"act": [2], "woke": ["leonard"]}, "art": "home/leonard",
		"ops": [["pick_upgrade"]], "note": "Upgrade a card of your choice.",
		"text": "A book had come for you, on a cart, all the way from the library. Inside the cover, where the date ought to be, Leonard Lovell had written one, and crossed it out. He had written another, and crossed that out too.\n\n\"Keep it as long as you like,\" it said at last. The pen had gone right through the paper.\n\nIt was a very good book. You learned something from it, and you were careful not to fold the pages."},
	"roland_joke": {"name": "The One About the Horse", "when": {"act": [2], "woke": ["roland"]}, "art": "home/roland",
		"ops": [["heal_all", 9]], "note": "Everyone heals 9.",
		"text": "Halfway up the stairs, the princess began to laugh. She had to sit down.\n\n\"There was a horse,\" she said, \"who went to buy a hat.\" She could not get any further. \"It has a terrible ending. Somebody told it to me while I was being carried. My knee was bleeding, and I made him tell it four times.\"\n\n\"That will have been Sir Roland,\" said Bram.\n\n\"He did all the voices,\" said the princess."},
	"philip_answer": {"name": "The Answer", "when": {"act": [2], "woke": ["philip"]}, "art": "home/philip",
		"ops": [["silver", 30]], "note": "Gain 30 silver.",
		"text": "Philip Swift came up the stairs three at a time, with a letter that was a year old. It was the answer that he had never been able to deliver. He gave it to you, because he did not know who else to give it to, and his wages as well.\n\n\"I cannot come,\" the healer had written. \"But there is one with her already who has not left her side for nine days. She is better than I am. Only, somebody should tell her when to stop.\"\n\n\"Does it say who?\" said Robin.\n\nIt did not say who."},
	"edmund_toffee": {"name": "Three O'Clock", "when": {"act": [2], "woke": ["edmund"]}, "art": "home/edmund",
		"ops": [["heal_all", 9]], "note": "Everyone heals 9.",
		"text": "There was a paper bag on the window ledge, with toffee in it. It was only a little melted.\n\nThe princess had her hand in the bag before anybody could say anything. \"It's three o'clock,\" she said, with her mouth full. \"I am always hungry at three o'clock.\"\n\nThen she stopped chewing. She looked as if somebody had given her a present.\n\n\"I have an always,\" she said."},
	"harriet_password": {"name": "The Password", "when": {"act": [2], "woke": ["harriet"]}, "art": "home/harriet",
		"ops": [["queen_hp", -10]], "note": "The Queen starts her fight with 10 less HP.",
		"text": "A guard at the great stairs put his spear across them, and waited. He was Hollowed. There was only one word that would move him.\n\n\"Harriet Vale told us the password,\" said Robin. \"I thought that she was being silly.\"\n\nBram said it, and the guard stood aside.\n\nThe word was \"Marigold\". The princess turned round. \"Yes?\" she said, and then she could not think why she had."},
	"oliver_note": {"name": "Under the Door", "when": {"act": [2], "woke": ["oliver"]}, "art": "home/oliver",
		"ops": [["queen_hp", -10]], "note": "The Queen starts her fight with 10 less HP.",
		"text": "Oliver Quick had got here before you. He had pushed a joke under the Queen's door, on a folded piece of paper, and gone home again.\n\nYou could see the end of the paper, sticking out. As you watched, somebody on the other side pulled it in.\n\nThere was no laugh. But it was a long time before the paper was pushed back out, and somebody had corrected the spelling."},

	# ------------------------------------------------ something you did on the road
	"wedding_jar": {"name": "For the Wedding", "when": {"act": [1], "did": {"set_table": [1]}}, "art": "icons/coins",
		"text": "Two people were sharing a sandwich on top of a bookcase, with their feet out of the water.\n\n\"We were going to be married,\" said the young man. \"We had forty-five silver put by. My mother hid it somewhere safe, and now she can't tell us where.\"\n\n\"It was in a jar,\" said the young woman. \"I wrote the label.\"",
		"options": [
			{"label": "Say that you found it", "hint": "Pay 45 silver. Everyone gains 4 max HP.", "needs_silver": 45, "ops": [["silver", -45], ["max_hp_all", 4]],
				"result": "She counted it, and looked at you, and did not ask where the jar was. \"You will come, won't you?\" she said. \"It will be when everybody is awake.\"\n\nYou said that you would. It was good to have something to be on time for."},
			{"label": "Wish them luck", "hint": "Add a Forgotten to your deck.", "ops": [["card", "forgotten"]],
				"result": "They thanked you, and gave you half of the sandwich."},
		]},
	"red_thread": {"name": "When It Is Over", "when": {"act": [1, 2], "did": {"familiar_hood": [1]}}, "art": "people/striker",
		"text": "Robin was winding something round one finger. It was a red thread, from the hood of the boy at the well.\n\n\"You said that we would go back for him when it was over,\" said Robin. \"So when is that?\"",
		"options": [
			{"label": "Promise that it will be soon", "hint": "Robin gains 5 max HP.", "ops": [["max_hp", "striker", 5], ["heal", "striker", 5]],
				"result": "\"Soon,\" said Robin, and tied a knot in the thread. \"All right. I am holding you to that.\""},
			{"label": "Say that you do not know", "hint": "Robin learns Heavy Blow+.", "ops": [["card_up", "heavy_blow"]],
				"result": "Robin nodded for a while. \"Thank you for not making something up,\" said Robin, and went to hit a tree."},
		]},
	"same_punch": {"name": "The Same Old Punch", "when": {"act": [1, 2], "did": {"familiar_hood": [0]}}, "art": "people/striker",
		"ops": [["pick_upgrade"]], "note": "Upgrade a card of your choice.",
		"text": "Robin had been throwing the same punch at a bookcase all morning.\n\n\"He caught it,\" said Robin. \"You all saw. He would not look at me, and he did not know his own name, but he caught it. There's nobody else in the world who is that annoying.\"\n\nRobin hit the bookcase again. \"So he is in there,\" said Robin.\n\nBy the end of the day, everybody could do that punch."},
	"blue_paint": {"name": "Blue Paint", "when": {"act": [2], "did": {"remembering_child": [1]}}, "art": "icons/scroll",
		"ops": [["max_hp_all", 2]], "note": "Everyone gains 2 max HP.",
		"text": "Somebody had painted names along the castle wall, in blue. They went up as high as a girl can reach if she stands on a bucket. The bucket was still there.\n\nYours were the first. After them, in the biggest letters of all, it said: Marigold.\n\n\"She has come all this way,\" said Bram, \"to make sure that we could find it.\"\n\nThe princess put her hand flat on the M. The paint was still wet."},
	"name_on_barn": {"name": "Off the Barn", "when": {"act": [1, 2], "did": {"remembering_child": [0]}}, "art": "icons/scroll",
		"ops": [["silver", 20]], "note": "Gain 20 silver.",
		"text": "A pedlar stopped you on the stairs. \"You are the ones off the barn!\" he said.\n\nThe girl had painted so many names by now that people were walking out from Rosemere to read them. They stood in front of the wall and moved their lips. Every so often, somebody gave a shout.\n\n\"I found my sister up there,\" said the pedlar. He tried to sell you a ladle, and then he gave you some money instead."},
	"new_shoes": {"name": "The Best Shoes in Rosemere", "when": {"act": [1, 2], "did": {"horseshoe_heap": [1]}}, "art": "icons/coin",
		"ops": [["silver", 25]], "note": "Gain 25 silver.",
		"text": "You met the pedlar who had bought your horseshoes. His pony was picking up her feet as if she were in a procession.\n\n\"I went back there,\" he said. \"I told that blacksmith that they were the best shoes she had ever had. He did not look round. But the next one that he made had a little flower on it.\"\n\nHe thought that he had not paid you enough, and he put it right."},
	"last_bee": {"name": "The Last Bee", "when": {"act": [0, 1], "did": {"beekeeper": [1]}}, "art": "people/warden",
		"ops": [["heal", "warden", 10]], "note": "Bram heals 10.",
		"text": "Bram's armour was humming.\n\nHe took it off one piece at a time, and in the left elbow there was a bee. It had been there for days. It had started to build.\n\n\"I think it took me for a hive,\" said Bram. He carried it outside in his two hands, and showed it some flowers, and told it that he was sorry for the misunderstanding."},
	"hazels_offer": {"name": "The Humming Page", "when": {"act": [1], "here": ["mender"], "did": {"margin_notes": [1]}, "holds": "echo_chained_tome"}, "art": "people/mender",
		"text": "The page that you had taken went on humming in your bag. It kept everyone awake.\n\n\"I could look after that for you,\" said Hazel.",
		"options": [
			{"label": "Let her have it", "hint": "Forbidden Page leaves your deck. Everyone heals 10.", "ops": [["lose_card", "echo_chained_tome"], ["heal_all", 10]],
				"result": "She took it by one corner. It was covered in writing on both sides, and very hard to read, but she did not have to look to see which way up it went. It stopped humming at once."},
			{"label": "Keep it", "hint": "Nothing changes. You keep Forbidden Page.", "ops": [],
				"result": "\"As you like,\" said Hazel, and went back to her bandages. She rolled the same one three times."},
		]},
	"not_numbers": {"name": "Counting Bandages", "when": {"act": [1], "here": ["mender"], "did": {"margin_notes": [0, 2]}}, "art": "people/mender",
		"ops": [["heal_all", 4]], "note": "Everyone heals 4.",
		"text": "Hazel was rolling bandages, and saying something under her breath. She got to the end of it, and shook her head, and started again.\n\n\"Are you counting?\" said the princess, from the other side of the room.\n\n\"Yes, my love,\" said Hazel.\n\nThe princess listened for a while longer. It did not sound like numbers."},
	"reading_out": {"name": "Reading Them Out", "when": {"act": [1, 2], "did": {"letter_k": [0]}}, "art": "icons/cards",
		"ops": [["heal_all", 8]], "note": "Everyone heals 8.",
		"text": "You still had the names that you had copied out in the library. After supper you took turns to read them aloud, a page each, so that somebody would have said them that day.\n\nRobin did it at a gallop. Bram read as if each of them were standing in front of him.\n\n\"Do mine,\" said the princess.\n\n\"We will,\" said Bram, \"when you can tell us if we've got it right.\""},
	"last_chapter": {"name": "The Last Chapter", "when": {"act": [1, 2], "did": {"drowned_reader": [0]}}, "art": "icons/scroll",
		"ops": [["pick_upgrade"]], "note": "Upgrade a card of your choice.",
		"text": "Robin had got to the end of the drowned woman's book, the one that was all about you.\n\n\"Well?\" said Bram. \"How does it finish?\"\n\n\"It doesn't,\" said Robin. \"The last thing in it is me, reading it out to you. And then you say something, and I shut the book.\"\n\n\"What do I say?\" said Bram.\n\nRobin shut the book."},

	# ------------------------------------------------ who is with you
	"first_watch": {"name": "The First Watch", "when": {"act": [0]}, "art": "people/striker",
		"ops": [["heal", "warden", 5], ["heal", "striker", 5]], "note": "Bram and Robin heal 5.",
		"text": "Robin could not sleep, and neither could Bram.\n\n\"What is he like?\" said Bram. \"Your brother.\"\n\n\"Loud,\" said Robin. \"He sings when he's washing. I used to throw things at the door.\"\n\nThey sat and listened to the fields. You could hear the rakes going, up and down, and a long way off there was a bucket.\n\n\"I would like to throw something at that door,\" said Robin."},
	"warm_milk": {"name": "Warm Milk", "when": {"act": [0, 1], "here": ["mender"]}, "art": "people/warden",
		"ops": [["heal", "warden", 8]], "note": "Bram heals 8.",
		"text": "Every night, Hazel warmed a cup of milk and left it beside the princess. Every morning it was still there, and it was cold.\n\n\"I don't know why I can't drink it,\" the princess told Bram. \"It is only milk. Please don't tell her.\"\n\nSo Bram drank it. He did not like milk. Each morning Hazel saw the empty cup, and looked so happy that nobody knew what to say."},
	"how_many": {"name": "How Many", "when": {"act": [1, 2], "here": ["mender"], "least": {"bound": 2}}, "art": "people/mender",
		"text": "\"How many have we got now?\" said Hazel. She asked it most evenings, while she was washing up.\n\nYou told her that there were {lights}.\n\nShe looked at the wall, and you could see that she was adding something up. \"No,\" she said. \"That is nowhere near enough.\"\n\n\"Enough for what?\" said Robin.\n\nHazel dried a cup that was already dry. \"To be safe,\" she said."},
	"second_best": {"name": "The Second-Best Bandages", "when": {"act": [2], "gone": ["mender"]}, "art": "items/bandages",
		"ops": [["heal_all", 9]], "note": "Everyone heals 9.",
		"text": "You had to use the bandages that Hazel had given you by the river. They had been boiled and rolled, and there was a label on every one.\n\nOne said: BRAM, LEFT SHOULDER, HE WILL SAY IT IS NOTHING. One said: ROBIN, KNUCKLES.\n\n\"It would be a lot easier,\" said Robin, \"if she had been horrible.\"\n\nThe last label said: HER, IF SHE WILL LET YOU."},
	"hands": {"name": "A Pair of Hands", "when": {"here": ["sexton", "mender"]}, "art": "people/sexton",
		"text": "Willow walked next to Hazel all afternoon, and did not say much.\n\n\"It was raining when they brought me that coffin,\" she said at last. \"The healer had her hood up. All I saw of her was her hands.\"\n\n\"There were a great many healers,\" said Hazel.\n\n\"So there were,\" said Willow.\n\nIt was not a cold day, but Hazel had put her hands in her apron."},
	"willow_apology": {"name": "Sorry for the Trouble", "when": {"here": ["sexton"]}, "art": "people/sexton",
		"ops": [["heal_all", 6]], "note": "Everyone heals 6.",
		"text": "\"I ought to tell you,\" said Willow to the princess, \"that it was a nice grave. It was under a tree. I put you next to a piano teacher.\"\n\n\"Thank you,\" said the princess. \"I am sorry that I wasn't in it.\"\n\n\"Oh, I was glad,\" said Willow. \"I went up there every Sunday, and I was glad every time.\""},
	"biscuit_feet": {"name": "Biscuit Knows", "when": {"here": ["keeper"]}, "art": "people/keeper",
		"ops": [["heal_all", 6]], "note": "Everyone heals 6.",
		"text": "In the night, Biscuit got up from beside Hob, went over to the princess, and lay down on her feet.\n\nHob woke up alone, and it took him some time to remember who he was. Then he saw the two of them, and did not call her back.\n\n\"She only does that for real people,\" he told the princess in the morning. \"She walks straight through ghosts. She did it at my aunt's.\"\n\nThe princess was very quiet at breakfast, and kept looking at her feet."},
	"jasper_robin": {"name": "At Dawn, with Spoons", "when": {"here": ["duelist"]}, "art": "people/duelist",
		"ops": [["heal", "striker", 8], ["heal", "duelist", 8]], "note": "Robin and Jasper heal 8.",
		"text": "Robin had said something about Jasper's coat, and Jasper had thrown down a glove.\n\n\"Dawn,\" said Jasper.\n\n\"It is dawn,\" said Robin.\n\nJasper looked at the sky. In a whole year, it was the first time that anybody had come. They fought with spoons, because Bram had taken everything else away, and Robin won. Jasper shook hands for a very long time."},
	"melody_requests": {"name": "Any Requests", "when": {"here": ["bard"]}, "art": "people/bard",
		"ops": [["heal_all", 6]], "note": "Everyone heals 6.",
		"text": "\"Any requests?\" said Melody. It was a joke. She had been asking for eleven months, and the Hollowed never had any.\n\n\"The one about the goose,\" said Bram.\n\nMelody turned round so fast that she nearly dropped the lute. She played the one about the goose. Then she played it again, because he asked her to, and that had not happened for eleven months either."},
	"embers_list": {"name": "Ember's List", "when": {"act": [2], "here": ["hexer"]}, "art": "people/hexer",
		"ops": [["heal", "hexer", 10]], "note": "Ember heals 10.",
		"text": "Ember kept a list of everybody that it was worth being angry with. The Queen was at the top, and had been underlined until the pen went through.\n\nThat morning she had been crossed out.\n\n\"I saw her window,\" said Ember. \"There was a lamp in it at midnight, and at two, and at four. I know what that is like.\" Ember blew on the ink. \"I have moved her down to the bottom. I have not let her off.\""},
	"embers_warmth": {"name": "Something Useful", "when": {"act": [1], "here": ["hexer"]}, "art": "people/hexer",
		"ops": [["heal_all", 6]], "note": "Everyone heals 6.",
		"text": "Everything in the library was wet, and nothing would burn. You had been trying to light a fire for an hour.\n\n\"Oh, for goodness' sake,\" said Ember, and glared at it.\n\nIt lit. You all sat round it, and got warm, and hung up your socks. Ember sat a little way off, looking as cross as ever, and moved up when the princess wanted to share the step."},
	"third_name": {"name": "The Third Name", "when": {"act": [1, 2], "here": ["runesmith"]}, "art": "people/runesmith",
		"ops": [["max_hp", "runesmith", 5], ["heal", "runesmith", 5]], "note": "Barnaby gains 5 max HP.",
		"text": "Barnaby was carving his children's names on the handle of a hammer, as he did every morning. He did Annie, and he did Jack. Then he stopped, with the knife in the air.\n\n\"She collects snails,\" said Barnaby. \"She has a gap in her teeth. She holds on to my thumb.\" He had gone quite white.\n\nThe princess put her own hand round his thumb, and held on.\n\n\"Posy,\" said Barnaby. \"It's Posy.\" He carved it twice."},
	"parted_bundle": {"name": "Something Left on the Path", "when": {"act": [1, 2], "parted": true}, "art": "people/{id}",
		"ops": [["heal_all", 8]], "note": "Everyone heals 8.",
		"text": "There was a bundle in the middle of the path, with a stone on top to stop it blowing away.\n\nIt was from {who}. There was bread in it, and an onion, and a note. \"You shared your supper with me,\" said the note, \"so this is mine. I have not forgotten who I am. I have not forgotten who you are, either.\"\n\nYou looked up and down the road, but there was nobody on it."},
}

## A few more words at the campfire, under Story.CAMPFIRE. One is chosen for each night.
const FIRESIDE := [
	{"when": {"bound": []}, "text": "Nobody sat near the bag."},
	{"when": {"act": [1, 2], "bound": [], "lean": ["crown"]}, "text": "\"Do you think that they are cold?\" said the princess, and she put her cloak over the bag."},
	{"when": {"least": {"released": 2}, "most": {"bound": 0}}, "text": "Every so often a light went over, high up, on its way home. Robin had started to wave."},
	{"when": {"woke": []}, "text": "\"What do you think {short} is doing now?\" said the princess. \"Nothing at all, I hope,\" said Bram."},
	{"when": {"woke": ["bess", "nipper", "duke", "captain"]}, "text": "Robin threw a stick into the dark, and then remembered that {short} had gone home."},
	{"when": {"least": {"asleep": 1}, "most": {"woke": 0}}, "text": "\"They got home,\" said Bram. \"That is something. It would be better if they knew it.\""},
	{"when": {"hurt": true}, "text": "It was a quiet evening. Bram went round with the bandages, and then he went round again."},
	{"when": {"act": [0, 1], "here": ["mender"]}, "text": "Hazel moved up to make room on the log. The princess said that she would rather stand."},
	{"when": {"act": [2], "here": ["mender"]}, "text": "Hazel did not eat. She was looking up at one window of the castle, on the second floor."},
	{"when": {"act": [2], "gone": ["mender"]}, "text": "There was another fire that night, on the far side of the river. It kept level with yours."},
	{"when": {"here": ["bard"]}, "text": "Melody sang something without any names in it, for once, just because it was pretty."},
	{"when": {"here": ["duelist"]}, "text": "Jasper polished his buttons. \"One never knows,\" he said."},
	{"when": {"here": ["keeper"]}, "text": "\"What does it say on the collar?\" said Hob. Robin read it to him. \"Good,\" said Hob, and went to sleep."},
	{"when": {"here": ["sexton"]}, "text": "Willow was asked for a story. All of hers began with somebody's name, and all of them ended the same way."},
	{"when": {"here": ["hexer"]}, "text": "The fire leaned towards Ember all evening, whichever way the wind blew."},
	{"when": {"here": ["runesmith"]}, "text": "Barnaby mended everybody's buckles without being asked. He mended one that was not broken."},
	{"when": {"did": {"familiar_hood": [0, 1]}}, "text": "Robin filled the bucket at the stream, and sat looking at it, and would not tip it out."},
	{"when": {"did": {"set_table": [1]}}, "text": "Somebody had put the money away in an empty jar. Robin took it out again, and put it in a sock."},
	{"when": {"did": {"beekeeper": [0]}}, "text": "There was still some honey left, and an argument about whose turn it was to scrape the pot."},
	{"when": {"parted": true}, "text": "\"I wonder how far {who} has got,\" said Bram, and he put on another log, to make the fire easier to see."},
]

## The pedlar hears everything. There is only room beside the cart for one line.
const PEDLAR := [
	{"when": {"act": [1, 2], "least": {"woke": 2}}, "text": "\"People in Rosemere are buying ribbon again,\" said the pedlar. \"Is that your doing?\""},
	{"when": {"act": [1, 2], "lean": ["crown"], "least": {"bound": 2}}, "text": "\"I don't buy those,\" said the pedlar, looking at the bag. \"They weren't yours to sell.\""},
	{"when": {"woke": ["duke"]}, "text": "\"One boot,\" said the pedlar. \"Going cheap. I stopped the night in Rosemere.\""},
	{"when": {"act": [0], "did": {"horseshoe_heap": [1]}}, "text": "\"No more horseshoes,\" said the pedlar, before you could open your mouth."},
	{"when": {"act": [2], "gone": ["mender"]}, "text": "\"You just missed a woman in an apron,\" said the pedlar. \"She only wanted candles.\""},
]

## Said by the princess when an act has been won, once she has remembered something. By act, and then by RunState.ending().
const LIGHT_SAYS := {
	0: {
		"dawn": "\"Every time you let one go,\" she said, \"I feel a bit more like somebody.\"",
		"road": "\"You let some of them go, and you kept some,\" she said. \"How do you choose?\" Nobody had a good answer.",
		"crown": "\"One of the lights in your bag told me a joke,\" she said. \"Don't you ever listen to them?\"",
	},
	1: {
		"dawn": "She looked back down the road, and there were lamps lit all along it. \"I think that they are seeing us home,\" she said.",
		"road": "\"When I am home,\" she said, \"will the others in the bag go home too?\" Bram said yes at once. Then he looked at the rest of you.",
		"crown": "She sang it to the lights in the bag, because they could not sleep. Then she asked you, very politely, when you were going to let them out.",
	},
}

## What Hazel says to the party in the reveal, by RunState.ending().
const HAZEL_SAYS := {
	"dawn": "She looked past you, at the lamps along the road. \"You let so many of them go,\" she said. \"I counted. In the end I had to look away.\"",
	"road": "She looked at the lights that you had kept. \"You couldn't quite make up your minds, could you?\" she said.",
	"crown": "She looked at the lights that you had kept. \"You will understand,\" she said. \"You are the only ones who will.\"",
}

## The last lines of a campaign that is lost.
const LOST := [
	{"when": {"woke": [], "folk": true}, "text": "A long way behind you, in Rosemere, {who} was awake, and had put a lamp in the window, and was wondering where you had got to."},
	{"when": {"lean": ["crown"], "bound": []}, "text": "She took the bag with her. As soon as she was round the corner she undid the strap, and told each of the lights the way home."},
	{"when": {"least": {"released": 1}}, "text": "There was a light in Rosemere that had not been there before. You had sent it. You could not remember that, but it was so."},
]

## What became of each hero, by how the story ends. They follow the ending, so everyone knows who cast the spell.
const HEROES_AFTER := {
	"warden": {
		"dawn": "Bram went back to his post outside the princess's door. She brought him a chair, and then a blanket, and in the end she told him to go home to bed.",
		"road": "Bram carries a lantern in front of the princess, everywhere she goes. He says that it is so she can see. She is much brighter than the lantern.",
		"crown": "Bram stood outside your door. He did not go to fetch a blanket. He did not go anywhere, ever again."},
	"striker": {
		"dawn": "Robin and Wren share a room again. Wren sings when he is washing, and Robin throws things at the door.",
		"road": "Robin went to the well first. Wren had put down the bucket. He was sitting beside it, looking puzzled, and he moved up to make room.",
		"crown": "Robin went back to the well. There were two buckets by then. They went up and down, one after the other, and nobody spoke."},
	"hexer": {
		"dawn": "Ember woke up one morning and was not angry. It was very worrying. It passed off by lunch.",
		"road": "Ember still has the list. You are on it, near the top, until every light is back where it belongs.",
		"crown": "Ember was the last to fall asleep, and shouted at you for as long as anybody could."},
	"runesmith": {
		"dawn": "Barnaby went home. Annie and Jack got to him first. Posy came last, because she had a snail in each hand.",
		"road": "Two of Barnaby's children were at the gate. He lifted them both up. Then he put his boots back on, to go and wake the third.",
		"crown": "Barnaby carved three names on his hammer, and then two, and then one. After that he carved a straight line, every morning, very neatly."},
	"bard": {
		"dawn": "Melody sang the names in the market square, and at every one of them somebody shouted, \"Here!\" It took her all day.",
		"road": "Melody sings the names every evening. More people answer than used to. She leaves a gap after each of the others.",
		"crown": "Melody sang for one more winter. Then she only hummed. Then she beat time, on the side of a pail."},
	"duelist": {
		"dawn": "Jasper went back to his field at dawn, and there was somebody there. They had both brought breakfast.",
		"road": "Jasper posted his letter. He goes to the field each morning to see if there is an answer, and he leaves his sword at home.",
		"crown": "Jasper stands in the field with his sword drawn. If anything goes past, he bows. It is mostly cows."},
	"keeper": {
		"dawn": "Hob knows his own name when he wakes up. He pretends that he doesn't, so that Biscuit can show him her collar.",
		"road": "Hob forgets only on Tuesdays now. Biscuit has noticed, and on Tuesdays she does not let go of his sleeve.",
		"crown": "Biscuit still pulls Hob home by the sleeve every night, and he goes out again. She has not given up, and she is not going to."},
	"sexton": {
		"dawn": "Willow dug up the empty coffin, and planted beans in it. She put flowers on the piano teacher, who would be lonely now.",
		"road": "Willow has put down her spade. She sits by the ones who are still asleep, and says their names to them, and tells them that it is nearly morning.",
		"crown": "Willow dug, because there was nothing else to be done. The graves are very straight, and there is nobody in any of them."},
}

## Loose ends, for the page after the heroes. It takes the few that say most about this campaign.
const AFTERWARDS := [
	{"when": {"after": ["dawn"], "did": {"set_table": [0]}}, "text": "At a supper table in the fields, four people put down their spoons. \"It was all right, thank you,\" said the smallest, to nobody in particular. \"How was yours?\""},
	{"when": {"after": ["dawn", "road"], "did": {"wedding_jar": [0]}}, "text": "There was a wedding in the fields that summer, and you were on time for it. In the middle of the table was an empty jar, with a flower in it."},
	{"when": {"after": ["dawn", "road"], "did": {"set_table": [1], "wedding_jar": [1]}}, "text": "One night, somebody left forty-five silver on a doorstep in the fields, in a new jar. They knocked, and ran."},
	{"when": {"after": ["dawn"], "did": {"horseshoe_heap": [0, 1]}}, "text": "The blacksmith let his fire go out, and slept for two days. Then he went to see about getting a horse."},
	{"when": {"after": ["dawn"], "did": {"beekeeper": [0, 1]}}, "text": "The beekeeper lifted the lid of the first hive, and laughed out loud. There was honey for everybody in Rosemere, and it was spring before he got to the fortieth hive."},
	{"when": {"after": ["dawn", "road"], "did": {"remembering_child": [0, 1]}}, "text": "The girl who painted names has run out of barn. She has started on the names of cows."},
	{"when": {"after": ["dawn", "road"], "did": {"book_raft": [0, 1, 2]}}, "text": "The two sisters each have a raft of their own now. They race, and both of them win."},
	{"when": {"after": ["dawn", "road"], "did": {"clock_room": [0]}}, "text": "There are three hundred clocks in the clock room, and they are all wrong. The man who looks after them says that it is about teatime."},
	{"when": {"after": ["road", "crown"], "did": {"clock_room": [1]}, "holds": "echo_alarm_bell"}, "text": "There is still an empty place on a shelf in the clock room. A hand closes on it, and moves on to the next."},
	{"when": {"after": ["dawn", "road"], "did": {"empty_court": [1]}}, "text": "There was a ball at the castle, with music. Bram danced once, and had to be helped to a chair."},
	{"when": {"after": ["dawn", "road"], "did": {"queens_tray": [0, 1]}}, "text": "The Queen came down to the kitchen for her supper. She ate all of it, and washed up, and the cook sat in the best chair and watched her do it."},
	{"when": {"after": ["dawn", "road"], "did": {"princess_room": [0]}}, "text": "The rabbit with one flat ear sits on the throne in the mornings, when the Queen is not using it."},
	{"when": {"after": ["road"], "bound": []}, "text": "You went to {who} first. The light was still warm. You said that you were sorry, and held out your hands, and opened them."},
	{"when": {"after": ["road"], "bound": ["nell"]}, "text": "You took Nell Harrow back first. There was a boy sitting on a gate, with a tin in his lap. \"I said that she would want them,\" he told you."},
	{"when": {"after": ["crown"], "bound": []}, "text": "You had {lights} lights to look after, and you counted them every night. One of them used to be called {who}. You had it written down somewhere."},
	{"when": {"after": ["crown"], "woke": [], "folk": true}, "text": "There was one lamp lit in Rosemere. It was in the window of {who}, who had been woken once, and meant to stay awake until somebody else was."},
	{"when": {"after": ["dawn"], "woke": [], "least": {"woke": 6}}, "text": "You had woken {woken} of them yourselves, on the road, one at a time. When you came down the castle steps they were all standing at the bottom, and none of them could think of anything to say. There was a great deal of jam."},
	{"when": {"after": ["dawn", "road"], "woke": [], "folk": true}, "text": "{who} came to the castle to fetch you, and told everybody on the way home about having known you before you were famous."},
	{"when": {"after": ["dawn", "road"], "parted": true}, "text": "{who} walked into Rosemere one evening, from the other direction, and asked whether there was any supper left. There was."},
	{"when": {"after": ["dawn", "road"], "gave_back": true}, "text": "There was somebody you had bound, and then let go. You went round to say sorry. They said that it was all right, and made you stay to tea."},
]
