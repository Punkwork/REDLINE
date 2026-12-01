class_name EffectPopRules
extends RefCounted
## UI-TYPO-003 (PROPOSED, designer request 2026-12-01; specification UI Bible §2b "Effect pops"): which
## changes get a typographic pop, what it says and who caused it. Read-only: it compares two snapshots
## of state the screen already shows (meters, STR badges, the CRT) and never writes Game or feeds rules.
##
## Rules
## * WHAT: TRACE, PULP (VITAE lost), VITAE gained, SHIELD, CORTEX, CRED, an ICE's STR and an Icepick's
##   STR, each signed as the Rustler sees it ("TRACE +4", "PULP −3", "ICE STR −2"). Only real changes
##   pop: nothing for a TRACE fully reduced to 0, or for a value that didn't move.
## * WHO (the pop's halo): Corporation-generated = while an ICE subroutine resolves (Corporation Response,
##   PARTING SHOT, including a choice it asks for); Rustler-generated = the Rustler's own actions (cards,
##   breaks, programs, CAPS, choices). Changes at END TURN or the start of a turn (Bloatware such as
##   TRACER and MEMORY, ICE abilities, extraction) count as the Corporation's when they hurt the Rustler
##   and the Rustler's when they help. CRED is always the Rustler's (only extraction and spending move it).
## * WHERE: a Corporation pop rises from the subroutine key that fired; any other pop rises from the
##   readout it changed (TRACE gauge, VITAE or SHIELD meter, CORTEX readout, CRED ledger, the ICE's STR
##   badge, the program CRT).

## EncounterController.last_intent values that are the Rustler's own actions.
const RUSTLER_INTENTS := ["request_break", "request_play", "request_choice", "request_skip_ready_rig",
	"request_finish_scan", "request_cull", "request_boost", "request_uninstall_cache", "request_skeleton",
	"request_finish_break", "request_unload", "request_use_cap", "request_choose_ice"]

## The values a pop can report, for the current encounter.
static func snapshot(g: Game) -> Dictionary:
	if g == null or g.enc.is_empty(): return {}
	var ice := []
	for i in g.enc.ice.size():
		ice.append([g.enc.ice[i], g.ice_str(i)])
	var picks := {}
	for p in g.installed:
		if CardDB.def(String(p.inst.id)).has("pick"): picks[int(p.inst.uid)] = g.pick_str(p)
	return {"enc": g.enc, "trace": g.trace, "vitae": g.vitae, "shield": g.shield, "cortex": g.cortex,
		"cred": g.cred, "ice": ice, "picks": picks}

## What changed between two snapshots of the same encounter, in a fixed order: [{what, delta, ref?, uid?}].
## Different encounters (a new layer or Node) compare as no change.
static func changes(a: Dictionary, b: Dictionary) -> Array:
	var out := []
	if a.is_empty() or b.is_empty() or not is_same(a.enc, b.enc): return out
	var dv := int(b.vitae) - int(a.vitae)
	if dv < 0: out.append({"what": "PULP", "delta": dv})
	elif dv > 0: out.append({"what": "VITAE", "delta": dv})
	for pair in [["shield", "SHIELD"], ["trace", "TRACE"], ["cortex", "CORTEX"], ["cred", "CRED"]]:
		var d := int(b[pair[0]]) - int(a[pair[0]])
		if d != 0: out.append({"what": pair[1], "delta": d})
	for now in b.ice:
		for was in a.ice:
			if is_same(was[0], now[0]) and int(was[1]) != int(now[1]):
				out.append({"what": "ICE_STR", "delta": int(now[1]) - int(was[1]), "ref": now[0]})
	for uid in b.picks:
		if a.picks.has(uid) and int(a.picks[uid]) != int(b.picks[uid]):   # newly installed programs don't pop
			out.append({"what": "PICK_STR", "delta": int(b.picks[uid]) - int(a.picks[uid]), "uid": int(uid)})
	return out

## The pop's words, signed as the Rustler sees the change. Uses the true minus sign (U+2212).
static func words(c: Dictionary) -> String:
	var d := int(c.delta)
	var n := ("+%d" % d) if d > 0 else ("−%d" % -d)
	match String(c.what):
		"CRED": return n + " CRED"
		"ICE_STR": return "ICE STR " + n
		"PICK_STR": return "ICEPICK STR " + n
	return String(c.what) + " " + n

## Who caused the change: "corp" or "rustler". intent: EncounterController.last_intent; firing: its
## firing key ({} when no subroutine is resolving).
static func side(c: Dictionary, intent: String, firing: Dictionary) -> String:
	if String(c.what) == "CRED": return "rustler"
	if not firing.is_empty(): return "corp"
	if intent in RUSTLER_INTENTS: return "rustler"
	return "corp" if hostile(c) else "rustler"

## A change that hurts the Rustler.
static func hostile(c: Dictionary) -> bool:
	var d := int(c.delta)
	match String(c.what):
		"PULP": return true
		"TRACE", "CORTEX", "ICE_STR": return d > 0
		"SHIELD", "PICK_STR", "VITAE", "CRED": return d < 0
	return false
