class_name Habits
extends RefCounted
## What everybody does while they wait. They hold quite still, like a drawing, until one of them does some
## small thing that only they would do: a few key poses, each reached quickly and then held. Actor takes them
## in turns, so that there is one thing to look at and never a crowd swaying together.
## Poses are written as in Poses, on top of STANCE.

## A key pose: how long it is held, the pose, how quickly it is reached (3 is a slow droop, 10 is easy, 25 is
## a start), then the eyes and mouth if they change.
## {"again": n} repeats all the keys of a habit that come before it, n more times.

## How somebody stands when nothing is happening. Anybody who isn't here stands as they were painted.
const STANCE := {
	"warden": {"torso": [0.02, 0.03]},
	"striker": {"torso": [0.05, 0.06], "head": [-0.04, 0.0], "arm_b": [-0.10, -0.10]},
	"mender": {"torso": [0.0, 0.16]},
	"hexer": {"torso": [-0.02, -0.05], "head": [0.04, 0.0]},
	"bard": {"torso": [-0.02, -0.04], "head": [0.03, 0.0]},
	"duelist": {"torso": [-0.02, -0.05], "head": [-0.03, 0.0]},
	"keeper": {"torso": [0.02, 0.06]},
	"scarecrow": {"head": [0.10, 0.0], "torso": [0.0, 0.05]},
	"archivist": {"torso": [0.02, 0.08], "head": [0.05, 0.0]},
	"executioner": {"torso": [0.03, 0.08], "head": [0.04, 0.0]},
	"mirror_jester": {"torso": [-0.03, -0.06], "head": [0.10, 0.0]},
}

## How long somebody waits between one habit and the next, in seconds. Hazel's hands are never still.
const WAIT := [5.0, 10.0]
const RESTLESS := {"mender": [1.6, 3.6], "striker": [3.5, 7.0], "hound": [3.0, 6.0], "colossus": [9.0, 15.0], "queen": [7.0, 12.0]}

const LIST := {
	"warden": [
		# He nods off on his feet, and hopes that nobody saw.
		[[1.5, {"head": [0.16, 0.0], "torso": [0.05, 0.10]}, 2.6, "shut"], [0.9, {"head": [0.30, 0.0], "torso": [0.07, 0.16]}, 3.0, "shut"],
			[0.7, {"head": [-0.10, 0.0], "torso": [-0.04, -0.08], "arm_b": [-0.12, -0.05]}, 27.0, "open", "grit"]],
		# Hitches up the shield.
		[[0.22, {"arm_b": [0.06, 0.04], "torso": [0.04, 0.08]}, 14.0], [0.8, {"arm_b": [-0.22, -0.06], "torso": [-0.03, -0.06], "head": [0.06, 0.0]}, 16.0]],
		# Looks along the blade.
		[[1.6, {"arm_f": [-0.42, -0.20], "head": [0.12, 0.0], "torso": [-0.02, 0.0]}, 9.0]],
	],
	"striker": [
		# Spins a dagger, and catches it.
		[[0.25, {"arm_b": [-0.30, -0.35]}, 13.0], [0.75, {"arm_b": [-0.62, -0.35], "prop_b": [TAU, 0.0], "head": [0.05, 0.0]}, 12.0], [0.5, {"arm_b": [-0.30, -0.20], "prop_b": [TAU, 0.0], "head": [-0.10, 0.0]}, 16.0]],
		# Drops into a crouch and listens.
		[[1.3, {"root": [0.0, 0.0, 5.0], "torso": [0.12, 0.20], "head": [-0.20, 0.0], "arm_b": [-0.25, -0.30], "arm_f": [0.35, 0.20], "leg_b": [-0.20, 0.42], "leg_f": [0.10, 0.36]}, 17.0]],
		# Looks back, and then forward again.
		[[0.9, {"head": [-0.22, 0.0], "torso": [-0.07, -0.08]}, 15.0], [0.6, {"head": [0.08, 0.0]}, 15.0]],
	],
	"mender": [
		# Bends down to see better.
		[[1.3, {"torso": [0.05, 0.16], "head": [0.16, 0.0], "arm_f": [-0.25, -0.20]}, 7.0]],
		# Taps her staff on the ground, twice.
		[[0.13, {"arm_b": [-0.16, -0.06], "head": [-0.04, 0.0]}, 20.0], [0.20, {}, 27.0], {"again": 1}],
		# Counts something off on her fingers.
		[[0.32, {"arm_f": [-0.45, -0.35], "head": [0.10, 0.0]}, 15.0], [0.26, {"arm_f": [-0.32, -0.55], "head": [0.12, 0.0]}, 17.0], {"again": 2}],
		# Wrings her hands.
		[[0.24, {"arm_f": [-0.25, -0.10]}, 15.0], [0.24, {"arm_f": [-0.10, -0.30]}, 15.0], {"again": 2}],
	],
	"hexer": [
		# Lifts the flame, and looks at you through it.
		[[1.5, {"arm_f": [0.26, 0.18], "head": [-0.12, 0.0], "torso": [-0.03, -0.05]}, 11.0]],
		# Taps her foot. She has been waiting long enough.
		[[0.13, {"leg_b": [-0.13, 0.0], "head": [-0.05, 0.0]}, 24.0], [0.16, {"head": [-0.05, 0.0]}, 27.0], {"again": 3}],
		# Glares.
		[[1.3, {"torso": [0.09, 0.12], "head": [-0.02, 0.0], "arm_b": [-0.30, -0.20]}, 15.0, "open", "grit"]],
	],
	"runesmith": [
		# Rolls his shoulders.
		[[0.35, {"torso": [-0.05, -0.14], "head": [-0.08, 0.0], "arm_b": [0.16, 0.10], "arm_f": [-0.16, -0.10]}, 9.0, "shut"], [0.5, {"torso": [0.05, 0.12], "head": [0.10, 0.0]}, 11.0]],
		# Weighs the hammer in his hand.
		[[0.45, {"arm_b": [-0.13, -0.10], "prop_b": [-0.30, 0.0], "head": [0.08, 0.0]}, 10.0], [0.18, {"arm_b": [-0.05, -0.04], "prop_b": [0.05, 0.0], "head": [0.08, 0.0]}, 20.0], {"again": 1}],
		# Looks down at the drawing in his pocket.
		[[1.6, {"head": [0.26, 0.0], "torso": [0.0, 0.05], "arm_f": [-0.35, -0.45]}, 7.0]],
	],
	"bard": [
		# Tries a tune, and nods along.
		[[0.17, {"arm_f": [0.16, 0.14], "head": [0.09, 0.0]}, 22.0], [0.17, {"arm_f": [-0.08, -0.06]}, 22.0], {"again": 4}, [0.6, {"arm_f": [0.45, 0.20], "head": [-0.10, 0.0]}, 14.0, "shut"]],
		# Listens for the note.
		[[1.3, {"torso": [0.05, 0.12], "head": [0.18, 0.0]}, 8.0, "shut"]],
		# Keeps time with one foot.
		[[0.15, {"leg_b": [-0.12, 0.0], "head": [0.05, 0.0]}, 22.0], [0.20, {}, 25.0], {"again": 3}],
	],
	"duelist": [
		# A salute, held just a little too long.
		[[1.4, {"arm_f": [-0.50, -0.50], "arm_b": [0.08, 0.05], "torso": [-0.04, -0.08], "head": [-0.06, 0.0]}, 17.0]],
		# Looks down at his fine coat, and is pleased with it.
		[[0.9, {"head": [0.20, 0.0], "arm_b": [0.10, 0.45]}, 10.0], [0.7, {"head": [-0.10, 0.0], "torso": [-0.03, -0.08]}, 13.0]],
		# A small bow to nobody.
		[[0.9, {"torso": [0.16, 0.20], "head": [0.14, 0.0], "arm_f": [0.45, 0.15]}, 11.0, "shut"]],
	],
	"keeper": [
		# Biscuit smells something.
		[[0.16, {"pet_head": [-0.16, 0.0]}, 20.0], [0.16, {"pet_head": [-0.08, 0.0]}, 20.0], {"again": 3}, [0.5, {"pet_head": [0.10, 0.0]}, 14.0]],
		# Hob looks down at her, and she wags.
		[[0.15, {"head": [0.22, 0.0], "torso": [0.06, 0.10], "pet_head": [-0.20, 0.0], "pet_tail": [0.28, 0.24]}, 19.0], [0.15, {"head": [0.22, 0.0], "torso": [0.06, 0.10], "pet_head": [-0.20, 0.0], "pet_tail": [-0.16, -0.20]}, 19.0], {"again": 4}],
		# He has forgotten what he was going to say.
		[[1.3, {"head": [-0.14, 0.0], "torso": [-0.02, -0.06], "arm_f": [-0.30, -0.45]}, 7.0], [0.5, {"head": [0.08, 0.0]}, 12.0, "shut"]],
	],
	"sexton": [
		# Lifts the lantern to look.
		[[1.7, {"arm_b": [-0.20, -0.10], "head": [-0.06, 0.0], "torso": [0.04, 0.05]}, 6.0]],
		# A moment's silence.
		[[2.0, {"head": [0.24, 0.0], "torso": [0.03, 0.07]}, 5.0, "shut"]],
		# Leans on the spade.
		[[1.6, {"torso": [-0.06, 0.05], "head": [0.10, 0.0], "arm_f": [0.10, 0.06]}, 7.0]],
	],
	"princess": [
		# Looks into the light in her hand.
		[[2.0, {"head": [0.14, 0.0], "torso": [0.02, 0.05], "arm_b": [-0.16, -0.10], "light": [0.0, 0.0, 0.0, -5.0]}, 5.0]],
		# Hums with her eyes shut.
		[[1.9, {"head": [-0.09, 0.0], "torso": [-0.02, -0.05]}, 5.0, "shut"]],
		# Thinks that somebody called her.
		[[1.0, {"head": [-0.16, 0.0], "torso": [-0.05, -0.08]}, 16.0], [0.7, {"head": [0.09, 0.0]}, 6.0]],
	],
	"scarecrow": [
		# His head drops, and jerks up again.
		[[1.2, {"head": [0.34, 0.0], "torso": [0.0, 0.12]}, 4.0], [0.8, {"head": [-0.16, 0.0], "torso": [0.0, -0.05]}, 28.0]],
		# One arm slips.
		[[1.1, {"arm_b": [0.24, 0.16], "torso": [0.03, 0.04], "head": [0.06, 0.0]}, 16.0]],
		# Tilts his head, to see you better.
		[[1.5, {"head": [-0.30, 0.0]}, 13.0]],
	],
	"hound": [
		# Wags, once she thinks she knows you.
		[[0.13, {"tail": [0.26, 0.26], "head": [-0.05, 0.0]}, 21.0], [0.13, {"tail": [-0.18, -0.24], "head": [-0.05, 0.0]}, 21.0], {"again": 5}],
		# Hears something at the gate.
		[[1.5, {"head": [-0.20, 0.0], "ear_f": [-0.20, -0.30], "torso": [-0.03, 0.0]}, 21.0]],
		# Lowers her head.
		[[1.3, {"head": [0.24, 0.0], "torso": [0.05, 0.03], "tail": [0.20, 0.10]}, 9.0, "open", "grit"]],
	],
	"bellringer": [
		# Lifts the hammer, and remembers not to.
		[[0.9, {"arm_b": [-0.55, -0.25], "torso": [-0.05, -0.10]}, 7.0], [0.6, {"arm_b": [-0.40, -0.15], "head": [0.10, 0.0]}, 14.0]],
		# The bell is heavy.
		[[1.7, {"head": [0.18, 0.0], "torso": [0.05, 0.14]}, 4.0]],
	],
	"colossus": [
		# Turns his great head, one grind at a time.
		[[0.6, {"head": [0.08, 0.0]}, 14.0], [0.6, {"head": [0.15, 0.0]}, 14.0], [1.4, {"head": [0.21, 0.0]}, 14.0]],
		# Closes a fist.
		[[1.3, {"fore_b": [-0.24, 0.0], "arm_b": [-0.08, 0.0]}, 7.0]],
	],
	"court_knight": [
		# Comes to attention.
		[[1.3, {"torso": [-0.05, -0.10], "head": [-0.08, 0.0], "arm_b": [-0.12, 0.0], "arm_f": [0.12, 0.0]}, 24.0]],
		# There is nobody holding up the helmet.
		[[1.3, {"head": [0.32, 0.0]}, 4.0], [0.4, {"head": [-0.08, 0.0]}, 26.0]],
	],
	"mirror_jester": [
		# Puts his head right over on one side.
		[[1.3, {"head": [-0.34, 0.0], "torso": [0.05, 0.06]}, 21.0]],
		# Laughs without a sound.
		[[0.11, {"torso": [-0.08, -0.12], "head": [-0.12, 0.0]}, 27.0], [0.11, {"torso": [-0.02, -0.02], "head": [0.0, 0.0]}, 27.0], {"again": 4}],
		# A deep bow, and up again before you can clap.
		[[0.9, {"torso": [0.26, 0.30], "head": [0.20, 0.0]}, 14.0]],
	],
	"executioner": [
		# Shifts his grip on the axe.
		[[0.20, {"arm_b": [-0.14, -0.10], "arm_f": [0.10, 0.06]}, 20.0], [0.9, {"arm_b": [-0.24, -0.06], "torso": [-0.03, -0.05]}, 12.0]],
		# Cracks his neck.
		[[0.5, {"head": [-0.24, 0.0]}, 10.0], [0.7, {"head": [0.22, 0.0]}, 27.0]],
	],
	"archivist": [
		# Turns a page with the hands he isn't using.
		[[0.4, {"arm_b2": [-0.25, -0.20], "head": [0.10, 0.0]}, 12.0], [0.7, {"arm_b2": [0.16, 0.15], "head": [0.14, 0.0]}, 14.0]],
		# Raises a hand for quiet.
		[[1.4, {"arm_f": [-0.50, -0.45], "head": [-0.06, 0.0], "torso": [0.05, 0.10]}, 16.0]],
		# Checks one list against the other.
		[[0.7, {"head": [0.18, 0.0], "arm_f2": [-0.20, -0.15]}, 14.0], [0.7, {"head": [-0.10, 0.0], "arm_b": [-0.22, -0.15]}, 14.0], {"again": 1}],
	],
	"ink_wraith": [
		# Reaches for you, and thinks better of it.
		[[1.2, {"arm_b": [-0.45, -0.35], "torso": [0.10, 0.18], "head": [-0.05, 0.0]}, 6.0]],
		# Forgets its shape for a moment.
		[[0.7, {"torso": [0.0, 0.30], "head": [0.25, 0.0], "arm_b": [0.25, 0.25], "arm_f": [-0.25, -0.25]}, 5.0], [0.6, {"torso": [0.0, -0.06]}, 14.0]],
	],
	"paper_moth": [
		# Cleans its feelers.
		[[0.25, {"feeler_b": [0.35, 0.30], "head": [0.08, 0.0]}, 14.0], [0.25, {"feeler_f": [0.35, 0.30], "head": [0.08, 0.0]}, 14.0], {"again": 1}],
	],
	"chained_tome": [
		# Pulls at its chains.
		[[0.14, {"root": [0.05, 5.0, 0.0], "torso": [0.08, 0.0]}, 30.0], [0.16, {"root": [-0.05, -4.0, 0.0]}, 30.0], {"again": 2}],
		# Licks its pages.
		[[0.4, {"tongue": [0.30, 0.40]}, 12.0], [0.5, {"tongue": [-0.30, -0.45]}, 12.0]],
	],
	"queen": [
		# Holds the light tighter.
		[[1.9, {"torso": [0.05, 0.12], "head": [0.16, 0.0], "arm_f": [-0.06, -0.06]}, 4.5, "shut"]],
		# Looks at the door.
		[[1.6, {"head": [-0.13, 0.0], "torso": [-0.02, -0.05]}, 9.0]],
	],
	"odile": [
		# Beckons.
		[[0.4, {"arm_f": [-0.40, -0.20], "head": [-0.05, 0.0]}, 9.0], [0.35, {"arm_f": [-0.30, -0.55], "head": [-0.05, 0.0]}, 12.0], {"again": 1}],
		# Pushes her glasses up, and looks at you kindly.
		[[1.5, {"head": [0.14, 0.0], "torso": [0.06, 0.12]}, 6.0]],
	],
}


## The keys of a habit, with the repeats written out.
static func keys(habit: Array) -> Array:
	var out := []
	for k in habit:
		if k is Dictionary:
			var before := out.duplicate()
			for i in k["again"]:
				out.append_array(before)
		else:
			out.append(k)
	return out


## A key pose laid over how somebody stands.
static func over(id: String, pose: Dictionary) -> Dictionary:
	var out: Dictionary = STANCE.get(id, {}).duplicate(true)
	for part in pose:
		var on: Array = pose[part].duplicate()
		var under: Array = out.get(part, [])
		for i in mini(on.size(), under.size()):
			on[i] += under[i]
		out[part] = on
	return out
