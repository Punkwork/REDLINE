extends SceneTree
## UI-TYPO-003 (PROPOSED, designer request 2026-12-01) screenshot fixtures, written to SHOT_DIR:
##   typo003_01_rustler     the Rustler's own effects: PULP SHIELD (SHIELD), STIM PATCH (TRACE), PROBE (ICE STR),
##                          each rising from the readout it changed, cyan halo
##   typo003_02_corp        a Corporation Response stepped through: each change rises from the key that fired,
##                          vermilion halo
##   typo003_03_timeline    one pop's life, left to right: 0, 0.03, 0.08 (flash settles), 0.25, 0.45, 0.55, 0.61 s,
##                          Corporation row, Rustler row, reduced-motion row
##   typo003_04_palette     every effect's fill, Corporation halo (top) and Rustler halo (bottom)
## Pops are frozen at a chosen moment (their own clock), so the captures don't depend on frame timing.

var out := ""
var shots := 0
var sb: IceEncounterSandbox

func _initialize() -> void:
	call_deferred("run")

func frames(n := 4) -> void:
	for i in n: await process_frame
	await RenderingServer.frame_post_draw

func shot(name: String) -> void:
	await frames()
	if out == "": return
	var img := root.get_texture().get_image()
	img.save_png(out.path_join(name + ".png"))
	shots += 1
	print("shot ", name)

func pops() -> Array:
	return sb.pop_layer.get_children().filter(func(n): return n is EffectPop and not n.is_queued_for_deletion())

## Freeze every live pop at `at` seconds into its life.
func freeze(at: float) -> void:
	for p in pops():
		(p as EffectPop).set_process(false)
		(p as EffectPop).t = 0.0
		(p as EffectPop).advance(at)

func clear_pops() -> void:
	for p in sb.pop_layer.get_children(): p.free()

func play(id: String, ice_ref: Variant = null) -> void:
	var g := sb.game
	var c: Dictionary = g._new_inst(id)
	g.hand.append(c)
	g.bw = 3
	sb.refresh()
	sb.ctrl.request_play(int(c.uid), ice_ref)

func run() -> void:
	out = OS.get_environment("SHOT_DIR")
	root.size = Vector2i(1600, 1000)
	sb = load("res://scenes/architecture_v2/IceEncounterSandbox.tscn").instantiate()
	sb.instant = true
	sb.flags_path = "user://shot_ui_typo_003_flags.json"
	root.add_child(sb)
	await frames()
	var g := sb.game
	if g.phase == "READY_RIG": sb.ctrl.request_skip_ready_rig()
	sb.flyout.advance(10.0)
	sb.refresh()
	# 1. The Rustler's own effects.
	play("PULP_SHIELD")
	play("STIM_PATCH")
	play("PROBE", g.enc.ice[0])
	print("rustler pops: ", pops().map(func(p): return [p.text, p.side]))
	freeze(0.2)
	await shot("typo003_01_rustler")
	clear_pops()
	# 2. A Corporation Response, stepped: every pop frozen at the same moment.
	g.shield = 0
	sb.refresh()
	clear_pops()   # the fixture changed SHIELD by hand; that isn't a game effect
	sb.ctrl.end_turn()
	sb.flyout.advance(10.0)
	var steps := 0
	while sb.ctrl.response_pending() and steps < 20:
		sb.ctrl.step_response(); steps += 1
	print("corp pops: ", pops().map(func(p): return [p.text, p.side]))
	freeze(0.2)
	await shot("typo003_02_corp")
	clear_pops()
	# 3. One pop's life, frame by frame.
	var times := [0.0, 0.03, 0.08, 0.25, 0.45, 0.55, 0.61]
	var rows := [["TRACE +4", "TRACE", "corp", false], ["SHIELD +3", "SHIELD", "rustler", false], ["PULP −3", "PULP", "corp", true]]
	for r in rows.size():
		for k in times.size():
			var p := EffectPop.new()
			p.setup(rows[r][0], rows[r][1], rows[r][2], rows[r][3], true)
			sb.pop_layer.add_child(p)
			p.set_process(false)
			p.place(Vector2(150 + k * 205, 230 + r * 150))
			p.advance(times[k])
	await shot("typo003_03_timeline")
	clear_pops()
	# 4. Palette: every effect, both halos.
	var effects := [["TRACE +4", "TRACE"], ["PULP −3", "PULP"], ["VITAE +5", "VITAE"], ["SHIELD +3", "SHIELD"], ["CORTEX +1", "CORTEX"],
		["+25 CRED", "CRED"], ["ICE STR +1", "ICE_STR"], ["ICEPICK STR +1", "PICK_STR"], ["BW −1", "BW"]]
	for side in ["corp", "rustler"]:
		for k in effects.size():
			var p := EffectPop.new()
			p.setup(effects[k][0], effects[k][1], side, false, false)
			sb.pop_layer.add_child(p)
			p.set_process(false)
			p.place(Vector2(170 + (k % 5) * 300, (200 if side == "corp" else 440) + (k / 5) * 90))
			p.advance(0.2)
	await shot("typo003_04_palette")
	print("UI-TYPO-003 screenshots: %d written" % shots)
	quit(0)
