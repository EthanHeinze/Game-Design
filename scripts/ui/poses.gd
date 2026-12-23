class_name Poses
extends RefCounted
## How everybody holds themselves. Angles are in radians for someone facing right: positive tips forward.
## A joint is [turn, bend] or [turn, bend, x, y]; "root" is [turn, x, y] and carries the whole figure.
## Anything a character doesn't list comes from EVERYBODY.

const ZERO := [0.0, 0.0, 0.0]

const EVERYBODY := {
	"windup": {"root": [-0.03, -7.0, 3.0], "torso": [-0.12, -0.20], "head": [0.10, 0.0], "arm_b": [-0.95, -0.55], "arm_f": [0.45, 0.35],
		"leg_b": [-0.22, 0.35], "leg_f": [0.26, 0.10]},
	"strike": {"root": [0.05, 9.0, 1.0], "torso": [0.20, 0.30], "head": [-0.18, 0.0], "arm_b": [0.32, 0.10], "arm_f": [0.85, -0.30],
		"leg_b": [-0.55, 0.35], "leg_f": [0.50, 0.05]},
	"hurt": {"root": [-0.10, -5.0, 0.0], "torso": [-0.16, -0.38], "head": [-0.22, 0.0], "arm_b": [-0.45, -0.25], "prop_b": [0.75, 0.0], "arm_f": [-0.65, 0.35],
		"leg_b": [-0.35, 0.30], "leg_f": [0.12, 0.25]},
	"cast": {"root": [0.0, 0.0, -2.0], "torso": [-0.05, -0.12], "head": [-0.14, 0.0], "arm_b": [-0.85, -0.25], "prop_b": [0.95, 0.0], "arm_f": [0.75, 0.30]},
	"down": {"root": [0.04, 2.0, 5.0], "torso": [0.20, 0.55], "head": [0.35, 0.0], "arm_b": [0.45, 0.25], "arm_f": [0.05, -0.25],
		"leg_b": [-0.30, 0.60], "leg_f": [-0.18, 0.55]},
}

const SPECIAL := {
	"warden": {
		"windup": {"root": [-0.05, -9.0, 4.0], "torso": [-0.10, -0.22], "head": [0.12, 0.0], "arm_b": [0.45, -0.25], "arm_f": [1.25, 0.45], "leg_b": [-0.25, 0.4], "leg_f": [0.28, 0.1]},
		"strike": {"root": [0.10, 14.0, 2.0], "torso": [0.24, 0.24], "head": [-0.12, 0.0], "arm_b": [-0.62, 0.10], "arm_f": [0.55, 0.1], "leg_b": [-0.55, 0.35], "leg_f": [0.55, 0.0]},
		"cast": {"torso": [-0.05, -0.08], "head": [-0.10, 0.0], "arm_b": [-0.75, 0.15], "arm_f": [0.35, 0.2]},
	},
	"striker": {
		"windup": {"root": [-0.06, -12.0, 8.0], "torso": [0.18, 0.28], "head": [-0.25, 0.0], "arm_b": [0.70, 0.55], "arm_f": [1.30, 0.65], "leg_b": [-0.55, 0.95], "leg_f": [0.35, 0.40]},
		"strike": {"root": [0.12, 16.0, 0.0], "torso": [0.32, 0.26], "head": [-0.32, 0.0], "arm_b": [-0.55, -0.15], "arm_f": [-1.15, -0.40], "leg_b": [-0.85, 0.35], "leg_f": [0.85, -0.10]},
	},
	"mender": {
		"windup": {"root": [-0.05, -6.0, 2.0], "torso": [-0.14, -0.18], "head": [0.10, 0.0], "arm_b": [-0.34, -0.26], "arm_f": [0.35, 0.3]},
		"strike": {"root": [0.08, 9.0, 0.0], "torso": [0.26, 0.24], "head": [-0.15, 0.0], "arm_b": [0.42, 0.12], "arm_f": [0.70, -0.2]},
		"cast": {"root": [0.0, 0.0, -2.0], "torso": [-0.10, -0.15], "head": [-0.16, 0.0], "arm_b": [-0.42, -0.42], "prop_b": [0.80, 0.0], "arm_f": [-1.35, -0.30]},
	},
	"hexer": {
		"windup": {"root": [-0.04, -5.0, 2.0], "torso": [-0.16, -0.20], "head": [0.14, 0.0], "arm_b": [-0.35, -0.25], "arm_f": [0.60, 0.30], "prop_f": [-0.60, 0.0]},
		"strike": {"root": [0.08, 9.0, 0.0], "torso": [0.24, 0.26], "head": [-0.14, 0.0], "arm_b": [0.22, 0.15], "arm_f": [-1.30, -0.35], "prop_f": [0.95, 0.0]},
		"cast": {"torso": [-0.10, -0.12], "head": [-0.10, 0.0], "arm_b": [-0.45, -0.30], "arm_f": [-1.15, -0.45], "prop_f": [1.20, 0.0]},
	},
	"runesmith": {
		"windup": {"root": [-0.06, -7.0, 2.0], "torso": [-0.18, -0.24], "head": [0.14, 0.0], "arm_b": [-2.45, -0.30], "arm_f": [0.35, 0.3], "leg_b": [-0.2, 0.3], "leg_f": [0.25, 0.1]},
		"strike": {"root": [0.10, 10.0, 3.0], "torso": [0.30, 0.34], "head": [-0.20, 0.0], "arm_b": [-0.72, 0.10], "arm_f": [0.85, 0.2], "leg_b": [-0.45, 0.4], "leg_f": [0.5, 0.0]},
		"cast": {"torso": [-0.06, -0.10], "head": [-0.12, 0.0], "arm_b": [-0.95, -0.1], "arm_f": [-1.0, -0.8]},
	},
	"princess": { # she holds the light up, and it goes out to everyone
		"cast": {"root": [0.0, 0.0, -5.0], "torso": [-0.08, -0.10], "head": [-0.20, 0.0], "arm_b": [-0.75, -0.30], "arm_f": [0.55, 0.20], "light": [0.0, 0.0, 0.0, -12.0]},
	},
	"bard": {
		"windup": {"root": [-0.05, -4.0, 2.0], "torso": [-0.16, -0.22], "head": [-0.10, 0.0], "arm_f": [0.45, 0.20], "arm_b": [-0.16, 0.1], "leg_f": [0.25, 0.1]},
		"strike": {"root": [0.06, 6.0, 0.0], "torso": [0.16, 0.24], "head": [0.10, 0.0], "arm_f": [-0.55, -0.75], "arm_b": [0.05, 0.0], "leg_b": [-0.65, 0.5]},
		"cast": {"root": [0.0, 0.0, -2.0], "torso": [-0.12, -0.14], "head": [-0.22, 0.0], "arm_f": [-0.50, -0.70], "arm_b": [-0.10, 0.0], "leg_b": [-0.5, 0.9]},
	},
	"duelist": {
		"windup": {"root": [-0.04, -10.0, 3.0], "torso": [-0.10, -0.10], "head": [0.06, 0.0], "arm_b": [-0.55, -0.60], "arm_f": [0.75, -0.95], "prop_f": [-0.20, 0.0], "leg_b": [-0.18, 0.3], "leg_f": [0.35, 0.15]},
		"strike": {"root": [0.06, 20.0, 7.0], "torso": [0.24, 0.14], "head": [-0.18, 0.0], "arm_b": [1.10, 0.35], "arm_f": [-1.55, 0.10], "prop_f": [0.75, 0.0], "leg_b": [-0.95, 0.70], "leg_f": [0.95, -0.10]},
		"cast": {"root": [0.0, 0.0, -1.0], "torso": [-0.05, -0.05], "arm_b": [0.35, 0.25], "arm_f": [-0.65, -1.10], "prop_f": [-0.30, 0.0], "head": [-0.06, 0.0]},
	},
	"keeper": {
		"windup": {"torso": [-0.10, -0.12], "arm_b": [-0.95, -0.25], "head": [-0.06, 0.0], "pet": [0.10, 0.0, -14.0, 2.0], "pet_head": [0.18, 0.0], "pet_leg_c": [0.35, 0.3], "pet_leg_a": [0.30, 0.3]},
		"strike": {"torso": [0.14, 0.18], "arm_b": [-1.10, 0.05], "arm_f": [0.5, 0.0], "head": [0.0, 0.0], "pet": [-0.22, 0.0, 34.0, -8.0], "pet_head": [-0.30, 0.0], "pet_leg_d": [-0.90, 0.2], "pet_leg_b": [-0.75, 0.2], "pet_leg_c": [0.85, 0.0], "pet_leg_a": [0.70, 0.0]},
		"cast": {"torso": [0.22, 0.34], "head": [0.12, 0.0], "arm_b": [0.62, 0.30], "pet": [-0.10, 0.0, 0.0, 0.0], "pet_head": [-0.45, 0.0]},
		"hurt": {"root": [-0.06, -5.0, 0.0], "torso": [-0.18, -0.34], "head": [-0.22, 0.0], "arm_b": [-0.7, -0.3], "arm_f": [-0.6, 0.3], "pet_head": [0.25, 0.0], "pet": [0.0, 0.0, -4.0, 2.0]},
		"down": {"root": [0.0, 2.0, 5.0], "torso": [0.34, 0.60], "head": [0.45, 0.0], "arm_b": [0.45, 0.2], "leg_b": [-0.3, 0.6], "leg_f": [-0.2, 0.5], "pet": [0.06, 0.0, 0.0, 5.0], "pet_head": [0.42, 0.0]},
	},
	"sexton": {
		"windup": {"root": [-0.05, -8.0, 2.0], "torso": [-0.18, -0.24], "head": [0.14, 0.0], "arm_b": [-0.30, -0.20], "prop_b": [0.45, 0.0], "arm_f": [1.05, 0.30], "leg_b": [-0.2, 0.3], "leg_f": [0.25, 0.1]},
		"strike": {"root": [0.08, 12.0, 2.0], "torso": [0.26, 0.28], "head": [-0.16, 0.0], "arm_b": [0.75, 0.25], "prop_b": [-0.70, 0.0], "arm_f": [-1.20, -0.10], "prop_f": [0.45, 0.0], "leg_b": [-0.5, 0.35], "leg_f": [0.5, 0.0]},
		"cast": {"torso": [-0.06, -0.10], "head": [-0.10, 0.0], "arm_b": [-0.75, -0.20], "prop_b": [0.90, 0.0], "arm_f": [0.15, 0.10]},
	},
	# ------------------------------------------------------------------ foes
	"scarecrow": {
		"windup": {"torso": [-0.22, -0.28], "head": [0.18, 0.0], "arm_b": [-0.75, -0.45], "arm_f": [-0.55, 0.35]},
		"strike": {"root": [0.10, 14.0, 0.0], "torso": [0.32, 0.36], "head": [-0.20, 0.0], "arm_b": [0.55, 0.35], "arm_f": [-0.65, -0.35]},
		"hurt": {"root": [-0.08, -4.0, 0.0], "torso": [-0.25, -0.40], "head": [-0.32, 0.0], "arm_b": [0.35, 0.65], "arm_f": [-0.35, -0.65]},
	},
	"hound": {
		"windup": {"root": [0.0, -12.0, 9.0], "torso": [-0.06, -0.10], "head": [0.24, 0.0], "leg_ff": [0.45, 0.7], "leg_fb": [0.35, 0.7], "leg_bf": [-0.35, 0.75], "leg_bb": [-0.25, 0.7], "tail": [0.35, 0.3]},
		"strike": {"root": [-0.10, 26.0, -14.0], "torso": [0.0, 0.10], "head": [-0.16, 0.0], "leg_ff": [-0.95, 0.1], "leg_fb": [-0.75, 0.1], "leg_bf": [0.95, 0.0], "leg_bb": [0.75, 0.0], "tail": [-0.35, -0.3]},
		"hurt": {"root": [-0.08, -8.0, 0.0], "torso": [-0.05, 0.10], "head": [-0.35, 0.0], "ear_b": [0.7, 0.4], "leg_ff": [-0.4, 0.3], "leg_bf": [-0.2, 0.3], "tail": [0.6, 0.5]},
	},
	"bellringer": {
		"windup": {"root": [-0.05, -7.0, 2.0], "torso": [-0.16, -0.20], "head": [0.12, 0.0], "arm_b": [-2.10, -0.30], "arm_f": [0.5, 0.2]},
		"strike": {"root": [0.10, 13.0, 0.0], "torso": [0.28, 0.26], "head": [-0.10, 0.0], "arm_b": [-0.60, 0.05], "arm_f": [0.7, 0.0]},
	},
	"colossus": {
		"windup": {"root": [-0.06, -8.0, 0.0], "torso": [-0.12, -0.10], "head": [0.14, 0.0], "arm_b": [-2.05, 0.0], "fore_b": [-0.60, 0.0], "arm_f": [-0.55, 0.0], "fore_f": [-0.35, 0.0]},
		"strike": {"root": [0.10, 20.0, 2.0], "torso": [0.18, 0.12], "head": [-0.12, 0.0], "arm_b": [-0.62, 0.0], "fore_b": [-0.10, 0.0], "arm_f": [0.45, 0.0], "fore_f": [-0.2, 0.0], "leg_b": [-0.20, 0.1]},
		"hurt": {"root": [-0.07, -6.0, 0.0], "torso": [-0.10, -0.10], "head": [-0.14, 0.0], "arm_b": [-0.35, 0.0], "fore_b": [-0.4, 0.0], "arm_f": [0.35, 0.0]},
	},
	"ink_wraith": {
		"windup": {"root": [-0.08, -10.0, -4.0], "torso": [-0.14, -0.24], "head": [0.14, 0.0], "arm_b": [-0.45, -0.35], "arm_f": [0.65, 0.30]},
		"strike": {"root": [0.14, 14.0, 0.0], "torso": [0.24, 0.34], "head": [-0.10, 0.0], "arm_b": [0.38, 0.35], "arm_f": [-1.10, -0.35], "prop_f": [0.50, 0.0]},
	},
	"paper_moth": {
		"windup": {"root": [-0.10, -8.0, -12.0], "torso": [-0.10, -0.10], "wing_b": [0.55, 0.35], "wing_f": [-0.55, -0.35], "wing_low_b": [0.35, 0.3], "wing_low_f": [-0.35, -0.3]},
		"strike": {"root": [0.16, 18.0, 4.0], "torso": [0.12, 0.18], "wing_b": [-0.42, -0.40], "wing_f": [0.42, 0.40], "wing_low_b": [-0.45, -0.3], "wing_low_f": [0.45, 0.3], "head": [0.1, 0.0]},
		"hurt": {"root": [-0.22, -10.0, -6.0], "wing_b": [-0.25, 0.6], "wing_f": [0.35, -0.6], "head": [-0.25, 0.0]},
	},
	"chained_tome": {
		"windup": {"root": [-0.14, -14.0, -10.0], "torso": [-0.16, -0.12], "tongue": [0.35, 0.45]},
		"strike": {"root": [0.20, 22.0, -4.0], "torso": [0.05, 0.16], "tongue": [-0.75, -0.55]},
		"hurt": {"root": [-0.16, -8.0, 0.0], "torso": [-0.10, -0.14], "tongue": [0.30, -0.35]},
	},
	"archivist": {
		"windup": {"root": [-0.04, -6.0, 0.0], "torso": [-0.12, -0.18], "head": [0.12, 0.0], "arm_b": [0.55, 0.30], "arm_b2": [-0.40, -0.20], "arm_f": [0.30, 0.2], "arm_f2": [0.25, 0.15]},
		"strike": {"root": [0.08, 13.0, 0.0], "torso": [0.24, 0.26], "head": [-0.10, 0.0], "arm_b": [-0.75, -0.25], "arm_b2": [0.35, 0.10], "arm_f": [0.55, 0.2], "arm_f2": [-0.30, -0.1]},
	},
	"court_knight": {
		"windup": {"root": [-0.05, -8.0, 2.0], "torso": [-0.12, -0.16], "head": [0.12, 0.0], "arm_f": [0.75, 0.30], "prop_f": [0.35, 0.0], "arm_b": [-0.35, 0.1], "leg_b": [-0.2, 0.3], "leg_f": [0.2, 0.1]},
		"strike": {"root": [0.08, 16.0, 2.0], "torso": [0.24, 0.24], "head": [-0.12, 0.0], "arm_f": [-1.25, -0.15], "prop_f": [0.45, 0.0], "arm_b": [0.45, 0.1], "leg_b": [-0.45, 0.35], "leg_f": [0.45, 0.0]},
	},
	"mirror_jester": {
		"windup": {"root": [-0.08, -7.0, 0.0], "torso": [-0.20, -0.30], "head": [0.25, 0.0], "arm_b": [-0.55, -0.35], "arm_f": [-0.25, -0.35], "leg_b": [-0.7, 1.0]},
		"strike": {"root": [0.10, 10.0, 0.0], "torso": [0.24, 0.32], "head": [-0.25, 0.0], "arm_b": [0.75, 0.30], "arm_f": [-0.35, 0.2], "leg_f": [0.75, 0.2]},
	},
	"executioner": {
		"windup": {"root": [-0.06, -8.0, 2.0], "torso": [-0.14, -0.20], "head": [0.14, 0.0], "arm_b": [-2.15, -0.35], "arm_f": [-0.55, -0.6], "leg_b": [-0.2, 0.3], "leg_f": [0.2, 0.1]},
		"strike": {"root": [0.10, 16.0, 4.0], "torso": [0.28, 0.30], "head": [-0.14, 0.0], "arm_b": [-0.65, 0.05], "arm_f": [0.7, -0.2], "leg_b": [-0.45, 0.4], "leg_f": [0.45, 0.0]},
	},
	"queen": {
		"windup": {"root": [-0.03, -5.0, -3.0], "torso": [-0.10, -0.16], "head": [-0.12, 0.0], "arm_b": [-0.22, -0.15], "arm_f": [-0.12, 0.0], "light": [0.0, 0.0, 0.0, -12.0]},
		"strike": {"root": [0.05, 9.0, 0.0], "torso": [0.14, 0.22], "head": [0.06, 0.0], "arm_b": [-0.75, -0.35], "arm_f": [-0.30, 0.1], "light": [0.0, 0.0, 34.0, -8.0]},
		"hurt": {"root": [-0.05, -6.0, 0.0], "torso": [-0.10, -0.28], "head": [-0.20, 0.0], "arm_b": [-0.15, 0.1], "light": [0.0, 0.0, -4.0, 4.0]},
	},
	"odile": {
		"windup": {"root": [-0.08, -8.0, -10.0], "torso": [-0.12, -0.22], "head": [0.08, 0.0], "arm_b": [-0.60, -0.35], "arm_f": [0.35, 0.2]},
		"strike": {"root": [0.14, 14.0, -2.0], "torso": [0.18, 0.28], "head": [-0.10, 0.0], "arm_b": [0.55, 0.15], "arm_f": [0.85, 0.2]},
	},
}

## Who never touches the ground, and how high they ride up and down.
const FLOATS := {"ink_wraith": 4.0, "paper_moth": 8.0, "chained_tome": 4.0, "odile": 5.0, "princess": 0.0}


static func of(id: String, pose: String) -> Dictionary:
	if pose == "idle":
		return Habits.STANCE.get(id, {})
	return SPECIAL.get(id, {}).get(pose, EVERYBODY[pose])


## What never stops, laid over the pose at time `t`: running, floating, and things that would fall if they did.
## Everything else about standing about is in Habits. `calm` is 1 at rest and less in the middle of a blow,
## `run` is 0 to 1, and `stride` counts steps.
static func living(id: String, t: float, calm: float, run: float, stride: float) -> Dictionary:
	var o := {}
	var bob: float = -absf(sin(stride)) * 9.0 * run
	if FLOATS.has(id):
		bob = sin(t * 0.9) * FLOATS[id]
	o["root"] = [run * 0.10, 0.0, bob]
	# Only the chest breathes, and hardly enough to see.
	o["torso"] = [run * 0.14, 0.008 * sin(t * 1.7) * calm, 0.0, 0.0]
	o["head"] = [-run * 0.12, 0.0]
	o["arm_b"] = [run * sin(stride + PI) * 0.4, 0.0]
	o["arm_f"] = [run * sin(stride) * 0.7, 0.0]
	if run > 0.01 and not FLOATS.has(id):
		o["leg_b"] = [sin(stride) * 0.85 * run, maxf(0.0, cos(stride)) * 0.95 * run]
		o["leg_f"] = [sin(stride + PI) * 0.85 * run, maxf(0.0, -cos(stride)) * 0.95 * run]
	match id:
		"hexer": # the diary never quite stops burning
			o["flame"] = [0.05 * sin(t * 6.1), 0.12 * sin(t * 8.3)]
		"keeper":
			o["pet"] = [0.0, 0.0, 0.0, -absf(sin(stride)) * 7.0 * run]
		"scarecrow":
			_crow(o, t, 1.0 - clampf((calm - 0.35) / 0.55, 0.0, 1.0))
		"hound":
			for leg in [["leg_ff", 0.0], ["leg_fb", 0.5], ["leg_bf", 2.7], ["leg_bb", 3.2]]:
				o[leg[0]] = [sin(stride + leg[1]) * 0.9 * run, cos(stride + leg[1]) * 0.35 * run]
		"colossus": # the bird on his shoulder: two hops, and a long look round
			var day := fmod(t, 6.0)
			var hop := absf(sin(day * PI / 0.22)) if day < 0.44 else 0.0
			o["bird"] = [0.12 if fmod(t, 12.0) < 6.0 else -0.08, 0.0, 0.0, -3.5 * hop]
		"paper_moth": # a few quick beats, and then a glide
			var day := fmod(t, 3.4)
			var beating := smoothstep(0.0, 0.15, day) * (1.0 - smoothstep(1.5, 1.75, day))
			var flap := sin(day * 13.0) * beating
			var after := sin(day * 13.0 - 0.8) * beating
			o["wing_b"] = [0.30 * flap - 0.10 * (1.0 - beating), 0.40 * after]
			o["wing_f"] = [-0.30 * flap + 0.10 * (1.0 - beating), -0.40 * after]
			o["wing_low_b"] = [0.18 * after, 0.26 * after]
			o["wing_low_f"] = [-0.18 * after, -0.26 * after]
			# It climbs while it beats and sinks while it glides.
			o["root"][2] = lerpf(8.0, -8.0, smoothstep(0.1, 1.7, day)) + 16.0 * smoothstep(1.7, 3.4, day)
		"mirror_jester":
			for i in 2: # one over each hand, up and down and round
				var a := t * 2.6 + i * PI / 2.0
				o["knife_%d" % i] = [a * 2.0, 0.0, 4.0 * sin(a), 14.0 - 46.0 * absf(sin(a))]
		"odile": # her pages hang in the air, and drift
			for i in 8:
				o["page_%d" % i] = [0.12 * sin(t * 0.35 + i * 1.9), 0.0, 5.0 * sin(t * 0.3 + i * 1.3), 8.0 * sin(t * 0.4 + i * 2.2)]
		"ink_wraith":
			for i in 5:
				o["drop_%d" % i] = [0.0, 0.0, 0.0, 7.0 * sin(t * 0.7 + i * 2.4)]
	return o


const CROW_DAY := 9.0 # seconds between one flight and the next

## The scarecrow's crow. Mostly it sits and looks about, a quarter turn at a time. Now and then it takes
## two quick hops along the arm, and once a while it goes for a turn round the field. A `fright` of 1
## puts it straight up in the air until things are quiet again.
static func _crow(o: Dictionary, t: float, fright: float) -> void:
	var day := fmod(t, CROW_DAY)
	# Birds don't turn their heads slowly: they are looking one way, and then another.
	var glance := floorf(t * 1.3)
	var turn := 0.10 * sin(glance * 2.4) * smoothstep(0.0, 0.10, t * 1.3 - glance) + 0.10 * sin((glance - 1.0) * 2.4) * (1.0 - smoothstep(0.0, 0.10, t * 1.3 - glance))
	var at := Vector2.ZERO
	var wings := 0.0
	# Out along the arm, and back.
	for hop in [[1.4, 0.0, 7.0], [1.72, 7.0, 13.0], [3.3, 13.0, 5.0], [3.58, 5.0, 0.0]]:
		var since: float = day - hop[0]
		if since >= -0.10 and since < 0.0:
			at.y += 2.2 * sin((since + 0.10) / 0.10 * PI / 2.0) # gathers itself
		elif since >= 0.0 and since < 0.17:
			var k := since / 0.17
			at.y -= 4.0 * k * (1.0 - k) * 8.0
			turn += 0.16 * (1.0 - 2.0 * k)
		elif since >= 0.17 and since < 0.29:
			at.y += 1.8 * sin((since - 0.17) / 0.12 * PI) # and gives as it lands
		if since >= 0.0:
			at.x = lerpf(hop[1], hop[2], minf(since / 0.17, 1.0))
	# Up, round and down again.
	const OFF := 5.4
	const TRIP := 2.3
	if day > OFF - 0.16 and day <= OFF:
		at.y += 3.0 * sin((day - OFF + 0.16) / 0.16 * PI / 2.0)
		turn -= 0.10
	elif day > OFF and day < OFF + TRIP:
		var k := (day - OFF) / TRIP
		var way := smoothstep(0.0, 1.0, k)
		at += Vector2(46.0 * sin(way * TAU), -52.0 * pow(sin(k * PI), 0.7) - 8.0 * sin(way * TAU * 2.0) * sin(k * PI))
		turn += -0.30 * cos(way * TAU) * sin(k * PI) - 0.25 * (1.0 - smoothstep(0.0, 0.2, k))
		wings = 1.0
	elif day >= OFF + TRIP and day < OFF + TRIP + 0.2:
		at.y += 2.6 * sin((day - OFF - TRIP) / 0.2 * PI)
	if fright > 0.04:
		at = at.lerp(Vector2(14.0 * sin(t * 3.1), -58.0 - 7.0 * sin(t * 5.3)), smoothstep(0.0, 1.0, fright))
		wings = 1.0
	if wings > 0.0:
		var flap := t * 27.0
		at.y -= 2.4 * cos(flap - 0.5) # each beat lifts it
		o["crow_wing_b"] = [0.35 + 0.95 * sin(flap), 0.75 * sin(flap - 1.1)]
		o["crow_wing_f"] = [0.05 + 0.90 * sin(flap), 0.75 * sin(flap - 1.1)]
		o["flying"] = true
	o["crow"] = [turn, 0.0, at.x, at.y]


## Lays a jump over whatever else `o` holds. `crouch` and `air` are 0 to 1, and `rising` is 1 on the way up
## and -1 on the way down: knees fold on take-off, legs reach for the ground before it arrives.
static func jumping(id: String, o: Dictionary, crouch: float, air: float, rising: float) -> void:
	var root: Array = o["root"]
	root[0] += 0.10 * crouch + air * 0.13 * rising
	root[2] += 7.0 * crouch
	o["torso"][0] += 0.20 * crouch - 0.05 * air * rising
	o["torso"][1] += 0.24 * crouch
	o["arm_f"][0] += 0.55 * crouch - 0.45 * air * rising
	if id != "hound":
		var back: Array = o.get("leg_b", [0.0, 0.0])
		var front: Array = o.get("leg_f", [0.0, 0.0])
		o["leg_b"] = [back[0] - 0.42 * crouch - air * (0.62 + 0.18 * rising), back[1] + 0.85 * crouch + air * (0.85 + 0.35 * rising)]
		o["leg_f"] = [front[0] + 0.10 * crouch + air * (0.30 * rising - 0.12), front[1] + 0.80 * crouch + air * (0.70 + 0.30 * rising)]
