extends SceneTree
## HALCYON-REVEAL-001 screenshot fixtures (to SHOT_DIR), one frozen frame per stage, from the real encounter screen:
##   hr_ml_01_warning … hr_ml_05_identity      MEMORY LANE: WARNING · black · HALCYON SENTINEL ACTIVATED · black · MEMORY LANE
##   hr_ml_06_handoff                          MEMORY LANE travelling into the header over the prepared encounter
##   hr_core_06_warning … hr_core_10_identity  THE HEARTH: WARNING · black · HALCYON CORE INTELLIGENCE ACTIVATED · black · THE HEARTH
##   hr_core_11_formation                      THE HEARTH opening the Central Node's actual prepared ICE (the current stand-in layer)
##   hr_core_11b_formation_three               the same with a three-ICE TEST layer (formation order; not HEARTH content)
##   hr_ml_07_header / hr_core_12_header       after the reveal: the identity plate in the header, input back
##   hr_rm_ml_* / hr_rm_core_*                 the reduced-motion versions of both sequences
## Pixel checks: black separations are pure #000000; WARNING and ACTIVATED frames are red on black only;
## each text frame has red type; the settled identity has pearl; reduced-motion holds are static.

const Fx := preload("res://tests/halcyon_reveal_fixture.gd")
var out := ""
var shots := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		push_error("FAIL: " + what)

func frames(n := 6) -> void:
	for i in n: await process_frame
	await RenderingServer.frame_post_draw

func grab(name: String) -> Image:
	await frames()
	var img := root.get_texture().get_image()
	if out != "": img.save_png(out.path_join(name + ".png"))
	shots += 1
	print("shot ", name)
	return img

## Sampled pixel statistics: {black_only, red_only, red_text, pearl}.
func stats(img: Image) -> Dictionary:
	var black := true
	var red_only := true
	var red_text := 0
	var pearl := 0
	for y in range(0, img.get_height(), 3):
		for x in range(0, img.get_width(), 3):
			var c := img.get_pixel(x, y)
			if c.r8 != 0 or c.g8 != 0 or c.b8 != 0: black = false
			if not (c.g <= 0.26 and c.b <= 0.26 and c.r + 0.004 >= c.g and c.r + 0.004 >= c.b): red_only = false
			if c.r > 0.75 and c.g < 0.30 and c.b < 0.30: red_text += 1
			if c.r > 0.85 and c.g > 0.88 and c.b > 0.86: pearl += 1
	return {"black": black, "red_only": red_only, "red_text": red_text, "pearl": pearl}

func screen(g: Game, reduced: bool) -> IceEncounterSandbox:
	var sb: IceEncounterSandbox = load("res://scenes/architecture_v2/IceEncounterSandbox.tscn").instantiate()
	sb.instant = true
	sb.embedded = true
	sb.reduced_motion = reduced
	sb.flags_path = "user://shot_halcyon_reveal_flags.json"
	root.add_child(sb)
	await frames(2)
	sb.attach(g)
	sb.reveal.set_process(false)
	return sb

func sequence(prefix: String, g: Game, reduced: bool, extra: Array) -> void:
	var sb := await screen(g, reduced)
	check(sb.is_revealing(), prefix + ": reveal playing")
	var r := sb.reveal
	var names := [["01_warning", "warning", 0.5], ["02_black", "separation_1", 0.5], ["03_activation", "activation", 0.6],
		["04_black", "separation_2", 0.5], ["05_identity", "identity", 0.95]]
	if prefix.contains("core"):
		names = [["06_warning", "warning", 0.5], ["07_black", "separation_1", 0.5], ["08_activation", "activation", 0.6],
			["09_black", "separation_2", 0.5], ["10_identity", "identity", 0.95]]
	for n in names:
		var span := r.stage_span(String(n[1]))
		r.hold_at(lerpf(span.x, span.y, float(n[2])))
		var img := await grab("%s_%s" % [prefix, n[0]])
		var s := stats(img)
		match String(n[1]):
			"separation_1", "separation_2":
				check(s.black, "%s %s: pure black" % [prefix, n[0]])
				check(r.shown_text() == "", "%s %s: no text" % [prefix, n[0]])
			"warning", "activation":
				check(s.red_only, "%s %s: red on black only" % [prefix, n[0]])
				check(s.red_text > 40, "%s %s: red type visible (%d)" % [prefix, n[0], s.red_text])
			"identity":
				check(s.pearl > 40, "%s %s: settled into pearl (%d)" % [prefix, n[0], s.pearl])
	# The identity's first frame: still the peak red only, before any HALCYON colour.
	var id_span := r.stage_span("identity")
	r.hold_at(id_span.x + (id_span.y - id_span.x) * (0.33 if reduced else 0.15))
	var peak_name := ("%s_10a_identity_peak" if prefix.contains("core") else "%s_05a_identity_peak") % prefix
	var first := stats(await grab(peak_name))
	check(first.red_only and first.red_text > 40, "%s: the identity appears first in peak red on black" % prefix)
	if reduced:
		# Static holds: two moments of the activation hold look the same.
		var span := r.stage_span("activation")
		r.hold_at(lerpf(span.x, span.y, 0.40))
		await frames()
		var a := root.get_texture().get_image()
		r.hold_at(lerpf(span.x, span.y, 0.60))
		await frames()
		var b := root.get_texture().get_image()
		check(a.get_data() == b.get_data(), prefix + ": reduced-motion activation hold is static")
	for e in extra:
		var span := r.stage_span(String(e[1]))
		r.hold_at(lerpf(span.x, span.y, float(e[2])))
		await grab("%s_%s" % [prefix, e[0]])
	r.finish()
	sb.flyout.advance(10.0)
	var landed := await grab(("%s_12_header" if prefix.contains("core") else "%s_07_header") % prefix)
	check(not sb.is_revealing() and sb.identity_plate.visible, prefix + ": the identity sits in the header plate, the overlay is gone")
	check(not stats(landed).black, prefix + ": the screen is not left black")
	sb.queue_free()
	await frames(2)

func run() -> void:
	out = OS.get_environment("SHOT_DIR")
	root.size = Vector2i(1600, 1000)
	await sequence("hr_ml", Fx.sentinel(), false, [["06_handoff", "handoff", 0.5]])
	await sequence("hr_core", Fx.core(), false, [["11_formation", "formation", 0.45]])
	var three := await screen(Fx.core3(), false)
	var span := three.reveal.stage_span("formation")
	three.reveal.hold_at(lerpf(span.x, span.y, 0.45))
	await grab("hr_core_11b_formation_three")
	check(three.reveal.formation_ids() == Fx.CORE3, "three-window formation follows the encounter order")
	three.queue_free()
	await frames(2)
	await sequence("hr_rm_ml", Fx.sentinel(), true, [["06_handoff", "handoff", 0.5]])
	await sequence("hr_rm_core", Fx.core(), true, [["11_formation", "formation", 0.45]])
	print("HALCYON REVEAL screenshots: %d written, %d failures" % [shots, failures])
	quit(int(failures > 0))
