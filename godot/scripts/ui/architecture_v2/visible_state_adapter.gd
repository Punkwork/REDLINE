class_name VisibleStateAdapter
extends RefCounted
## CAS-001 C04 (ARCH-V2-003): read-only display models for the Architecture V2 ICE components.
## Ported from Build 12's FriendlyEncounter.build_key / key_rule_lines / response_words so keys show
## the same glyph, value, badge, state and BW chip. Never mutates Game.
##
## Hidden information: a hidden subroutine's model carries only its position and state "hidden".
## Game.response_preview() includes the effects of hidden steps; they are dropped here, before any
## component sees them.

const HIDDEN_TITLE := "? HIDDEN"
const HIDDEN_RULE := "Revealed when it fires."

static func ice_models(game: Game, ctrl: EncounterController) -> Array:
	var out := []
	if game.enc.is_empty(): return out
	var biggest := biggest_hit(game)
	for i in game.enc.ice.size(): out.append(ice_model(game, ctrl, i, biggest))
	return out

static func ice_model(game: Game, ctrl: EncounterController, i: int, biggest: int) -> Dictionary:
	var ice: Dictionary = game.enc.ice[i]
	var d := game.ice_definition(ice)
	var tumbler := String(d.type) == "TUMBLER"
	var active: Array = game.active_subs(i)
	var order: Array = active.duplicate() if tumbler else range(d.subs.size())
	var keys := []
	for n in order.size(): keys.append(key_model(game, ctrl, i, int(order[n]), n, biggest, false))
	var pool := []
	if tumbler:
		# The reel column: spent or seen subroutines outside the slots; unseen ones only as a count.
		for s in d.subs.size():
			if active.has(s) or (not ice.seen[s] and not ice.broken[s]): continue
			pool.append(key_model(game, ctrl, i, s, -1, biggest, true))
	var delta: int = game.ice_str(i) - int(d.str)
	return {
		"ref": ice, "index": i, "id": String(ice.id), "name": String(d.name).to_upper(),
		"type": String(d.type), "subtype": String(d.get("subtype", "")), "black": bool(d.get("black", false)),
		"str": game.ice_str(i), "str_base": int(d.str), "str_delta": delta,
		"mood": mood(game, i), "breached": bool(game.enc.get("breached", false)),
		## UI-TYPO-002 LETHAL lens: the ICE has turned LETHAL (FORM-001); not Black ICE's look-only form.
		"lethal": bool(ice.get("lethal", false)),
		## RECHARGE-001 / RECHARGE-002: recharging this response, or (on the Rustler's turn) on the next one.
		"recharging": bool(ice.get("recharging", false)) or recharges_next(game, i),
		"passive": _passive_text(game, ice, d), "zeroed": bool(ice.get("zeroed", false)),
		"keys": keys, "pool": pool, "hidden_pool": game.hidden_count(i) if tumbler else 0,
		"broken": ice.broken.count(true), "subs": d.subs.size(),
		"slots": int(d.get("slots", d.subs.size())) if tumbler else d.subs.size(),
		"virus": virus_model(ice),
		## MEMORY-LANE-001: portrait borrowed from existing art for the first pass; a signature attack's cadence.
		"art": String(d.get("art", ice.id)),
		"signature": signature_model(game, d),
	}

## The passive chip's text: the ICE's ability, plus AMPLIFY-001's note on an amplified FORTRESS (source, key and bonus), so
## the existing chip and inspector show where its extra STR comes from. Empty when there's neither.
static func _passive_text(game: Game, ice: Dictionary, d: Dictionary) -> String:
	var parts := []
	if String(d.get("ability_text", "")) != "": parts.append(String(d.ability_text))
	for a in game.amplifiers_of(ice):
		parts.append("AMPLIFIED +%d STR by %s (S%d). Break that key to remove it at once." % [int(a.v), String(game.ice_definition(a.ice).name), int(a.sub) + 1])
	return " ".join(parts)

## MEMORY-LANE-001: a signature attack (not a subroutine, no key) for the ICE panel's album lamps and the inspector.
const SIGNATURE_TEXT := {"FOND_MEMORIES": "After every 2nd Corporation Response, 2 MEMORY cards are shuffled into your draw pile. MEMORY can't be played; each one in your hand at the end of your turn removes 2 SHIELD. FOND MEMORIES can't be broken or disabled."}

static func signature_model(game: Game, d: Dictionary) -> Dictionary:
	var sig := String(d.get("signature", ""))
	if sig == "": return {}
	var f := game.fond_state()
	var when := "FOND MEMORIES fires when the next Corporation Response completes." if int(f.until) == 1 else "Next batch after %d more Corporation Responses." % int(f.until)
	return {"id": sig, "name": sig.replace("_", " "), "rule": String(SIGNATURE_TEXT.get(sig, "")),
		"lit": int(f.lit), "every": int(f.every), "until": int(f.until), "batches": int(f.batches), "when": when}

## I10 (Core Rules §5.4 strains): virus counters on an ICE, in a fixed strain order.
const STRAIN_RULE := {
	"ROT": "−1 STR each (minimum 0).",
	"SCRAMBLE": "This ICE's PULP −1 each when it acts.",
	"BLIND": "This ICE's TRACE −1 each when it acts.",
	"LEECH": "Extract 1 CRED each at the start of your turn.",
	"WORM": "On your turn, remove 2 WORM to break 1 subroutine on this ICE (no Icepick, no BW).",
}
static func virus_model(ice: Dictionary) -> Array:
	var out := []
	var v: Dictionary = ice.get("virus", {})
	for st in ["ROT", "SCRAMBLE", "BLIND", "LEECH", "WORM"]:
		if int(v.get(st, 0)) > 0: out.append({"strain": st, "n": int(v[st]), "rule": STRAIN_RULE[st]})
	for st in v:
		if not STRAIN_RULE.has(st) and int(v[st]) > 0: out.append({"strain": String(st), "n": int(v[st]), "rule": ""})
	return out

static func key_model(game: Game, ctrl: EncounterController, i: int, s: int, order: int, biggest: int, mini: bool) -> Dictionary:
	var ice: Dictionary = game.enc.ice[i]
	var d := game.ice_definition(ice)
	var m := {"ref": ice, "sub": s, "order": order, "mini": mini, "kind": "HIDDEN", "value": "", "badge": "",
		"extra": 0, "state": "hidden", "cost_text": "", "cost": 0, "breakable": false, "locked": false,
		"reason": "", "firing": ctrl.is_firing(ice, s), "title": HIDDEN_TITLE, "rules": [{"kind": "HIDDEN", "text": HIDDEN_RULE}],
		"place": place_label(game, i, s)}
	var hidden: bool = not ice.seen[s] and not ice.broken[s]
	if ice.broken[s]: m.state = "broken"
	if hidden:
		return m   # nothing about the effect leaves the adapter
	var effects := []
	for source in d.subs[s]: effects.append(game.effect_value(ice, source))
	var main := {}
	for e in effects:
		if e.k != "DEADLOCK": main = e; break
	var kind := "DEADLOCK" if main.is_empty() else String(main.k)
	var value := ""
	if not main.is_empty() and main.has("v"): value = ("−%d" if kind == "BW_DRAIN" else "%d") % int(main.v)
	if kind == "DEADLOCK" and Game.deadlock_steps(d.subs[s]) > 1:
		value = "%d/%d" % [ice.break_progress[s], Game.deadlock_steps(d.subs[s])]
	var state := "ready"
	if ice.broken[s]: state = "broken"
	elif not mini:
		if kind == "PULP" and main.get("curve", "") != "B" and int(main.get("v", 0)) == biggest and biggest > 0: state = "hit"
		elif ctrl.tumbled_subs(ice).has(s): state = "new"
	# SUSPEND-004 (Core Rules §5.3a): a suspended key stays visible, isn't broken, and reads as paused.
	var suspended: bool = not ice.broken[s] and ice.get("suspended", {}).has(s)
	var deferred := int(ice.get("deferred", {}).get(s, 0)) if not ice.broken[s] else 0
	if suspended: state = "suspended"
	m.kind = kind; m.value = value; m.state = state
	if not mini and not ice.broken[s]:
		var info := ctrl.break_preview(i, s)
		m.breakable = bool(info.get("ok", false))
		m.cost = int(info.get("cost", 0))
		m.reason = String(info.get("reason", ""))
		m.cost_text = ("FREE" if m.cost == 0 else "%d BW" % m.cost) if m.breakable else "—"
		if info.get("suspend", false): m.cost_text = "PAUSE" if m.breakable else "—"   # SUSPEND choice: the chip says what a click does
		m.locked = m.reason.begins_with("LOCKED")
	if not mini:
		if Game._has_deadlock(d.subs[s]) and kind != "DEADLOCK": m.badge = "lock"
		elif m.locked: m.badge = "lock"
		elif main.get("curve", "") == "B": m.badge = "dice"
		elif main.get("curve", "") == "C": m.badge = "hammer"
		elif main.get("escalate", false): m.badge = "up"
		m.extra = maxi(0, effects.filter(func(e): return e.k != "DEADLOCK").size() - 1)
		if deferred > 0: m.badge = "x2"     # SUSPEND-004: deferred double resolution (wins over other corner badges)
		elif suspended: m.badge = "pause"
	var words := []
	var rules := []
	for source in d.subs[s]:
		var e := game.effect_value(ice, source)
		words.append(effect_text(e))
		rules.append({"kind": String(e.k), "text": effect_rule(e)})
	m.title = " + ".join(words)
	# HEARTH-001 / GUARD-001: the GUARD key and the key it protects. While the protected key is concealed, GUARD says only
	# that it protects a concealed key; once revealed, both keys show the link (badge) and name each other.
	for source in d.subs[s]:
		if source.k != "GUARD": continue
		var target: Dictionary = ice.get("guard", {}).get(s, {})
		var hit := int(game.effect_value(ice, {"k": "PULP", "v": int(source.v)}).v)
		var tname := String(game.ice_definition(target).name) if not target.is_empty() else "another ICE"
		var tsub := int(source.link_sub)
		var shown: bool = not target.is_empty() and (target.seen[tsub] or target.broken[tsub])
		rules = [{"kind": "GUARD", "text": ("GUARD %d: protects %s's key S%d. Breaking that key while this GUARD is active and unbroken costs PULP %d at once (SHIELD first). Break this key first to disarm it. It never fires on its own." % [int(source.v), tname, tsub + 1, hit]) if shown
			else ("GUARD %d: protects a concealed key on %s. Breaking that key while this GUARD is active and unbroken costs PULP %d at once (SHIELD first). Break this key first to disarm it. It never fires on its own." % [int(source.v), tname, hit])}]
		if not mini and shown and m.badge == "": m.badge = "link"
	# AMPLIFY-001: the AMPLIFY key names the FORTRESS it boosts; both show the existing link badge (the FORTRESS through its
	# STR badge's +X and its AMPLIFIED note).
	for source in d.subs[s]:
		if source.k != "AMPLIFY": continue
		var amp_t: Dictionary = ice.get("amplify", {}).get(s, {})
		var amp_name := String(game.ice_definition(amp_t).name) if not amp_t.is_empty() else "an adjacent FORTRESS"
		rules = [{"kind": "AMPLIFY", "text": "AMPLIFY +%d: while this key is unbroken, %s has +%d STR. Breaking it removes the bonus at once. It never fires on its own." % [int(source.v), amp_name, int(source.v)]}]
		if not mini and not ice.broken[s] and m.badge == "": m.badge = "link"
	var gd := game.guard_for(ice, s)
	if not gd.is_empty() and (ice.seen[s] or ice.broken[s]):
		var ghit := int(game.effect_value(gd.ice, {"k": "PULP", "v": int(gd.e.v)}).v)
		var live := game.guard_live(gd)
		rules.append({"kind": "GUARD", "text": ("GUARDED by %s (S%d): breaking this key now costs PULP %d at once. Break the GUARD first to avoid it." % [String(game.ice_definition(gd.ice).name), gd.sub + 1, ghit]) if live
			else "GUARD disarmed: breaking this key costs nothing extra."})
		if not mini and live: m.badge = "link"
	# SUSPEND-004: the inspector explains the pause and any deferred double resolution (Core Rules §5.3a).
	var times := int(ice.get("deferred_times", {}).get(s, 2))
	if deferred == 1:
		rules.append({"kind": "SUSPEND", "text": "SUSPENDED and DEFERRED: it skips the next Corporation Response, then resolves %d times, separately, in the one after, unless you break it first. A BREACH also cancels that." % times})
	elif deferred == 2:
		rules.append({"kind": "SUSPEND", "text": "DEFERRED: resolves %d times, separately, in the next Corporation Response unless you break it first (a BREACH also cancels it). It can't be suspended again." % times})
	elif suspended:
		rules.append({"kind": "SUSPEND", "text": "SUSPENDED: it won't resolve in the next Corporation Response, and is active again after it. It isn't broken and doesn't count toward BREACH."})
	m.rules = rules
	m["suspended"] = suspended
	m["deferred"] = deferred
	return m

static func place_label(game: Game, i: int, s: int) -> String:
	var d := game.ice_definition(game.enc.ice[i])
	var slot: int = game.active_subs(i).find(s)
	return ("SLOT %d · S%d" % [slot + 1, s + 1]) if d.type == "TUMBLER" and slot >= 0 else "S%d" % (s + 1)

## The shared NEXT RESPONSE rail, in firing order. Broken (skipped) steps are left out; hidden steps
## carry no effect. "state" is "fired", "firing" or "waiting" during a response.
static func response_model(game: Game, ctrl: EncounterController) -> Array:
	var out := []
	if game.enc.is_empty(): return out
	var steps: Array = []
	if game.phase == "RESPONSE":
		for f in ctrl.fired: steps.append({"ref": f.ref, "sub": f.sub, "done": true})
		for st in game.response_queue:
			if ctrl.is_firing(st.ref, st.sub) and not steps.is_empty() and is_same(steps[-1].ref, st.ref) and steps[-1].sub == st.sub: continue
			steps.append({"ref": st.ref, "sub": st.sub, "done": false})
	else:
		var breached: bool = game.enc.get("breached", false)
		for st in game.response_preview():
			if st.skipped or game._inert(st.effects): continue   # HEARTH-001: GUARD never fires in a response
			if recharges_next(game, int(st.ice)): continue   # RECHARGE-002: it recharges: none of its keys fire
			# DEADLOCK-PAIN-001 (designer 2026-12-02): after a BREACH nothing fires (no PARTING SHOT), so the rail is empty.
			if breached: continue
			steps.append({"ref": game.enc.ice[st.ice], "sub": st.sub, "done": false})
	var biggest := biggest_hit(game)
	for st in steps:
		var i := ctrl.ice_index(st.ref)
		if i < 0: continue
		var key := key_model(game, ctrl, i, st.sub, -1, biggest, false)
		var state := "waiting"
		if ctrl.is_firing(st.ref, st.sub): state = "firing"
		elif st.done: state = "fired"
		out.append({"ref": st.ref, "sub": st.sub, "ice_name": String(game.ice_definition(st.ref).name).to_upper(),
			"ice_type": String(game.ice_definition(st.ref).type),
			"kind": key.kind, "value": key.value, "badge": key.badge, "extra": key.extra,
			"hidden": key.kind == "HIDDEN", "title": key.title, "state": state})
	return out

## RECHARGE-002 (designer 2026-12-01): on the Rustler's turn, an ICE that will recharge on the next Corporation
## Response already shows RECHARGING, so the Rustler can plan the turn. Same schedule as Game._begin_response
## (its Nth, 2Nth… response). False during the response (the rules' own flag shows it then), after a BREACH
## (no Corporation Response follows it, DEADLOCK-PAIN-001) and with BLACKOUT played (the response is skipped). A hidden PURGE can
## still delay it: the PURGE limit is never shown, so the screen doesn't account for it.
static func recharges_next(game: Game, i: int) -> bool:
	if game.enc.is_empty() or i < 0 or i >= game.enc.ice.size() or game.phase == "RESPONSE": return false
	if game.enc.get("breached", false) or game.enc.get("blackout", false): return false
	var ice: Dictionary = game.enc.ice[i]
	if ice.has("recharging"): return false
	var per := int(game.ice_definition(ice).get("recharge", 0))
	return per > 0 and (int(ice.get("corp_turns", 0)) + 1) % per == 0

## PULP the next Corporation Response will deal from subroutines the Rustler can see (hidden steps
## are not counted, so the readout discloses nothing). Before SHIELD. 0 after a BREACH (nothing fires, DEADLOCK-PAIN-001).
static func incoming_pulp(game: Game) -> int:
	var total := 0
	if game.enc.is_empty() or game.enc.get("breached", false): return 0
	for step in game.response_preview():
		if step.skipped or step.hidden or recharges_next(game, int(step.ice)): continue   # RECHARGE-002
		for source in step.effects:
			var e := game.effect_value(game.enc.ice[step.ice], source)
			if e.k == "PULP": total += game.pulp_taken(int(e.get("v", 0)))   # GHOST-BUILD-001: BURNOUT CHIP +2 per source
	return total

static func biggest_hit(game: Game) -> int:
	var biggest := 0
	if game.enc.get("breached", false): return 0   # DEADLOCK-PAIN-001: nothing fires after a BREACH
	for step in game.response_preview():
		if step.skipped or step.hidden or recharges_next(game, int(step.ice)): continue   # RECHARGE-002
		for source in step.effects:
			var e := game.effect_value(game.enc.ice[step.ice], source)
			if e.k == "PULP": biggest = maxi(biggest, int(e.get("v", 0)))
	return biggest

## Portrait mood. CORE_LOOP: FORM-001 (rules state). Mapped to the three painted moods.
static func mood(game: Game, i: int) -> String:
	if game.enc.get("breached", false): return "wary"
	if Game.CORE_LOOP: return game.ice_form(i).to_lower()
	if alarm(game) >= 2 or game.ice_definition(game.enc.ice[i]).get("black", false): return "lethal"
	return "wary" if game.trace >= 20 or game.enc.ice[i].broken.has(true) else "cheery"

# ----- Words, ported unchanged from Build 12 (encounter.gd effect_text / effect_rule, main._effect_word).

static func effect_word(e: Dictionary) -> String:
	match e.k:
		"INSERT": return "INSERT %s" % e.card
		"DEADLOCK": return "DEADLOCK"
		"BW_DRAIN": return "−%d BW" % e.v
		"SHIELD_BREAK": return "SHIELD BREAK"
		"PURGE_ALL": return "PURGE ALL"
		"AMEND": return "AMEND +%d" % e.v
		"PULP":
			match String(e.get("pulp_mode", "")):
				"CHARGE":
					if int(e.get("charges", 0)) == 0: return "CHARGE"
				"PROGRAM": return "PULP %d OR UNINSTALL" % e.v
				"TRACER": return "PULP %d PER TRACER" % int(e.get("per", 1))   # PLAYTEST-ICE-001
				"EXPOSURE": return "PULP TRACE÷%d" % int(e.get("per", 5))
			if e.has("per_penetration"): return "PULP %d × PENETRATION" % int(e.per_penetration)
			return "PULP %d" % e.v
		"CRED_LOSS": return ("−%d CRED PER TRACER" % e.v) if String(e.get("per", "")) == "TRACER" and not e.has("tracers") else "−%d CRED" % e.v
		"UNLOAD": return "UNLOAD %d PROGRAM" % e.v
		"TRACE":
			var mode := String(e.get("trace_mode", ""))
			var w := "TRACE %d" % e.v
			if mode in ["THRESHOLD", "SPOOF"]: w = mode + " " + w
			if mode == "MAX": w = "TRACE %d · AT 40" % e.v
			for rider in e.get("then", []): w += " ▸ " + effect_word(rider)
			return w
		"HARDEN": return "HARDEN +%d STR" % e.v
		"GUARD": return "GUARD %d" % e.v
		"AMPLIFY": return "AMPLIFY +%d STR" % e.v
		"RETALIATE": return "RETALIATE %d · PULP %d" % [e.v, int(e.get("dmg", 0))]
		_: return "%s %d" % [e.k, e.get("v", 0)]

static func effect_text(e: Dictionary) -> String:
	if e.k == "DEADLOCK": return "DEADLOCK" + (" ×%d" % e.v if e.get("v", 1) > 1 else "")
	if e.get("curve", "") == "B": return "PULP %d · RANDOM" % e.v
	if e.k == "BW_DRAIN": return "−%d BW next turn" % e.v
	if e.k == "DISCARD": return "DISCARD %d next turn" % e.v + (" ↑" if e.get("escalate", false) else "")
	if e.k == "INSERT": return "INSERT %d %s → %s" % [e.v, e.card, e.to]
	return effect_word(e) + (" ↑" if e.get("escalate", false) else "")

static func effect_rule(e: Dictionary) -> String:
	var v := int(e.get("v", 0))
	var t := ""
	match String(e.k):
		"PULP":
			t = "Lose %d VITAE (SHIELD blocks)." % v
			match String(e.get("pulp_mode", "")):
				"STR":
					var formula := "half this ICE's current STR, rounded up" if e.get("half_str", false) else "this ICE's current STR"
					t = "Inflict PULP equal to %s, minimum %d (currently %d after modifiers)." % [formula, Game.PULP_STR_MIN, v]
				"CHARGE": t = "If this ICE has no Charge Counters, put one on it. Otherwise, remove them all and inflict 3 PULP per counter. Current counters %d." % int(e.get("charges", 0))
				"DEADLOCK": t = "Inflict 2 PULP plus 2 if any of this ICE's DEADLOCK subroutines are unbroken (currently %d after modifiers)." % v
				"PROGRAM": t = "Inflict %d PULP unless the Rustler uninstalls an installed PROGRAM of their choice." % v
				"TRACER": t = "Inflict %d PULP for each TRACER in your deck (currently %d)." % [int(e.get("per", 1)), v]   # PLAYTEST-ICE-001
				"EXPOSURE": t = "Inflict PULP equal to your TRACE divided by %d, rounded down (currently %d)." % [int(e.get("per", 5)), v]
			if e.has("per_penetration"):
				t = "Inflict %d PULP for each point of TRACE that got through (penetration)." % int(e.per_penetration)

		"TRACE":
			t = "Gain %d TRACE." % v
			if e.get("trace_mode", "") == "THRESHOLD": t += " Its follow-up happens only if your TRACE is then above 20."
			if e.get("trace_mode", "") == "MAX": t += " Its follow-up happens only if your TRACE is then at 40."
			if e.get("trace_mode", "") == "SPOOF":
				t = "Pay 3 CRED per point of TRACE after reductions to cancel the entire attempt. Otherwise, " + t.to_lower()

		"DEADLOCK": t = "Blocks BREACH until broken. Everything else on this key fires in every Corporation Response until you break it."   # DEADLOCK-PAIN-001
		"DISCARD": t = "Discard %d card%s at the start of your next turn." % [v, "" if v == 1 else "s"]
		"CRED_LOSS": t = ("Lose CRED for each TRACER in your deck: %d now (%d TRACER%s)." % [v, int(e.tracers), "" if int(e.tracers) == 1 else "s"]) if e.has("tracers") else "Lose %d CRED." % v   # PLAYTEST-ICE-001
		"UNLOAD": t = "%d random installed Program%s go%s to your discard pile." % [v, "" if v == 1 else "s", "es" if v == 1 else ""]
		"INSERT": t = "Put %d %s into your %s." % [v, e.get("card", ""), String(e.get("to", "draw pile")).replace("_", " ")]
		"BW_DRAIN": t = "You have %d less BW next turn." % v
		"CORTEX": t = "Discard %d random card%s from your hand now; gain %d CORTEX (−1 DRAW each)." % [v, "" if v == 1 else "s", v]   # CORTEX-001
		"FORGET": t = "%d random non-CACHED card%s in your hand go to the bottom of your draw pile." % [v, "" if v == 1 else "s"]
		"HARDEN": t = "HARDEN: this ICE gains %d STR for the rest of the encounter." % v
		"PURGE_ALL": t = "PURGE ALL: remove every virus counter from every ICE."
		"SHIELD_BREAK": t = "SHIELD BREAK: your SHIELD drops to 0 when this fires, so PULP after it hits in full."
		"RETALIATE": t = "RETALIATE: PULP %d for each subroutine already broken on this ICE (now PULP %d)." % [v, int(e.get("dmg", 0))]
		"AMEND": t = "AMEND: this response, the ICE to its right deals +%d on each of its PULP subroutines." % v
		_: t = effect_word(e)
	if e.k == "TRACE" and not e.get("then", []).is_empty():
		var riders := []
		for r in e.then: riders.append(effect_word(r))
		match String(e.get("trace_mode", "")):
			"STANDARD", "SPOOF": t += " Then %s." % ", ".join(riders)
			"THRESHOLD": t += " Then, if TRACE is above 20, %s." % ", ".join(riders)
			_: t += " If any of this TRACE lands (not stopped by JAMMER, GHOST SIGNAL or PROXY CHAIN), also: %s." % ", ".join(riders)
	if e.get("curve", "") == "B": t += " Random roll."
	if e.get("curve", "") == "C": t += " Hammer curve."
	if e.get("escalate", false): t += " Grows each response."
	return t

## CAS-001 C11 (ARCH-V2-004, Batch 2): a card's display model. `where` is "hand" (playability comes
## from Game.can_play) or "pick" (a choice candidate; always selectable). Read-only.
static func card_model(game: Game, c: Dictionary, where: String = "hand") -> Dictionary:
	## CSA-04e: static fields come from the Inspector content contract (CardDB.inspector_model), built
	## from the canonical record; only live state (playability, the engine's current text) is added here.
	var id := String(c.id)
	var im := CardDB.inspector_model(id)
	var play := game.can_play(int(c.uid)) if where == "hand" else {"ok": true, "reason": ""}
	return {"uid": int(c.uid), "id": id, "name": String(im.name), "type": String(im.type), "classification": String(im.classification),
		"tags": im.tags, "itype": String(im.get("itype", "")), "bw": int(im.costs.bw), "cred": int(im.costs.cred), "trace": int(im.costs.trace),
		"ram": int(im.costs.ram),   # RAM-UI-001: a PROGRAM's RAM on the card face and in the inspector
		"text": game.card_text(id) if game.has_method("card_text") else String(im.rules),
		"target": bool(game.play_def(id).get("target", false)), "playable": bool(play.get("ok", false)), "reason": String(play.get("reason", "")),
		"art": String(im.art),
		"flavor": String(im.flavour),   # UI-INSPECTOR-001: subordinate flavour line
		"cached": bool(c.get("cached", false)), "cache_turns": int(c.get("cache_turns", 0))}

## UI-PROTOCOL-001: the active Protocols, one model per card in game.rack, in deployment order. Display
## models only; nothing here changes Game. Deployed Protocols last the encounter (Core Rules §3.1).
## `state` reports a once-per-turn trigger already spent this turn, read from the engine.
static func protocol_models(game: Game) -> Array:
	var out := []
	for c in game.rack:
		var m := card_model(game, c, "rack")
		m["kind"] = "PROTOCOL"
		var used := false
		match String(c.id):
			"OVERCLOCK": used = game.enc.get("overclock_used", {}).has(c.uid)
			"SALVAGE": used = game.enc.get("salvage_used", {}).has(c.uid)
		m["state"] = "Already triggered this turn." if used else ""
		out.append(m)
	return out

## CAPS (UPL-001: 3 slots, single-use, 0 BW, your turn only). CAPS-TEST-001: Game.caps holds [{uid, id}];
## names and text come from CardDB.CAPS; art is the designer's vial (assets/architecture_v2/caps/).
static func cap_models(game: Game) -> Array:
	var out := []
	for c in game.caps:
		var id := String(c.get("id", ""))
		var d: Dictionary = CardDB.CAPS.get(id, {})
		out.append({"uid": int(c.get("uid", -1)), "id": id, "name": String(d.get("name", id.replace("_", " "))), "kind": "CAP",
			"text": String(d.get("text", "")), "target": bool(d.get("target", false)),
			"usable": game.phase == "PLAYER" and not game.enc.is_empty(),
			"art": "res://assets/architecture_v2/caps/%s.png" % id})
	return out

## ARCH-V2-006c: the hostile reveal as 0..1 (the ADP bleed curve; Friendly 0, Cracking 20%–60% from TRACE 20 to 39,
## Mask off 100%). TRACE-002: with the strikes gone, Mask off is a Black ICE in the encounter (alarm 2).
static func hostile_reveal(game: Game) -> float:
	if alarm(game) >= 2: return 1.0
	if game.trace < 20: return 0.0
	return AtomicDecoPunk.reveal(AtomicDecoPunk.target(game.trace, alarm(game), false))

## TRACE-002: the facade's alarm level for presentation (was the strike count): 2 while a Black ICE is in the
## encounter, else 0. Presentation only; rules never read it.
static func alarm(game: Game) -> int:
	return 2 if not game.enc.is_empty() and game._black_ice_present() else 0

## ARCH-V2-006b: Ghostware for the reel, ORIGIN first (as the prototype's rail).
static func ghostware_models(game: Game) -> Array:
	var out := []
	var r: Dictionary = CardDB.RUSTLERS.get(game.rustler, {})
	if not r.is_empty():
		out.append(_ghost(String(r.origin), String(r.origin_text), true))
	for id in game.ghostware:
		out.append(_ghost(String(id).replace("_", " "), "", false))
	return out

static func _ghost(n: String, text: String, origin: bool) -> Dictionary:
	var key := n.to_upper().replace(" ", "_").replace("'", "").replace("’", "")
	return {"name": n, "text": text, "origin": origin, "art": "res://assets/concept/ghostware/GW_%s.png" % key}

## ARCH-V2-006g: where the run is, for the eye's hover.
static func place_line(game: Game) -> String:
	var n: Dictionary = game.node
	var tier := String(n.get("tier", "T1")).replace("T", "TIER ")
	if n.get("miniboss", false): tier = "SENTRY"                    # MAP-UI-002: no Mini-Boss / boss language on screen
	elif n.get("central", false): tier = "CENTRAL INTELLIGENCE"
	var layers: Array = n.get("layers", [])
	var lay := " · LAYER %d / %d" % [game.layer + 1, layers.size()] if layers.size() > 0 else ""
	return "%s · %s · NODE %s %s%s" % [game.corporation, tier, String(n.get("id", "?")), String(n.get("name", "")), lay]

## PT11-UI / R03: what the next response deals. Visible steps only. PULP includes RETALIATE. DEADLOCK-PAIN-001: after a
## BREACH nothing fires at END TURN (no PARTING SHOT): everything is 0 and "breached" is true.
static func incoming(game: Game) -> Dictionary:
	var out := {"pulp": 0, "trace": 0, "cortex": 0, "breached": bool(game.enc.get("breached", false))}
	if game.enc.is_empty() or out.breached: return out
	for step in game.response_preview():
		if step.skipped or step.hidden or recharges_next(game, int(step.ice)): continue   # RECHARGE-002
		for source in step.effects:
			var e := game.effect_value(game.enc.ice[step.ice], source)
			if e.k == "PULP": out.pulp += game.pulp_taken(int(e.get("v", 0)))   # GHOST-BUILD-001: BURNOUT CHIP +2 per source
			elif e.k == "RETALIATE": out.pulp += game.pulp_taken(int(e.get("dmg", 0)))
			elif e.k == "TRACE": out.trace += int(e.get("v", 0))
			elif e.k == "CORTEX": out.cortex += int(e.get("v", 0))   # CORTEX-UI-001
			if e.k == "TRACE":   # CORTEX-UI-001: a rider's CORTEX counts too (it lands if any of the TRACE does)
				for rider in e.get("then", []):
					if String(rider.get("k", "")) == "CORTEX": out.cortex += int(rider.get("v", 0))
	return out

## ARCH-V2-006d: the ledger's values.
static func ledger(game: Game) -> Dictionary:
	var layers: Array = game.node.get("layers", [])
	return {"layers": maxi(1, layers.size()), "current": game.layer, "cred": game.cred,
		"reserve": int(game.enc.get("reserve", 0)) if not game.enc.is_empty() else 0}

## C09: a pile to view. The draw pile is shown sorted by name so its order is never disclosed;
## discard and burned show in the order they arrived (newest last).
static func pile_models(game: Game, pile: String) -> Array:
	# UPLINK-UI-001 (1): "run" is the whole run deck (the Uplink's deck viewer).
	var src: Array = {"deck": game.draw_pile, "discard": game.discard, "burned": game.burned, "run": game.run_deck}.get(pile, [])
	var out := src.map(func(c): return card_model(game, c, "pile"))
	if pile == "deck" or pile == "run": out.sort_custom(func(a, b): return String(a.name) < String(b.name))
	return out

