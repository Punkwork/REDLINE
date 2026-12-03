extends SceneTree
## CSA-07 ICE (CONSISTENCY-001a): IceDB loads res://data/ice.json and must give exactly what the old GDScript
## constants gave. csa_icedb_snapshot.txt was written from those constants before the move (var_to_str keeps types;
## key order is kept in def_keys and the *_keys lists). Approved changes to the data after the snapshot go in
## APPROVED_CHANGES with their decision ID; anything else that differs fails.

var passed := 0
var failed := 0

## ICE data changes since the snapshot, each with its decision ID. PLAYTEST-ICE-001 / DEADLOCK-PAIN-001 (designer brief
## 2026-12-03: "All deadlocks have some variant of a threat"; values proposed by Claude Code, awaiting approval): a threat
## put in front of a bare DEADLOCK on the ICE still in play. id -> {key index: effects added at its front}.
const APPROVED_CHANGES := {
	"WELCOME_MAT": {1: 1}, "PORCH_LIGHT": {1: 1}, "GARDEN_GATE": {1: 1}, "REJECT_ALL": {1: 1},
	"MEMORY_LANE": {4: 1}, "THE_HEARTH": {2: 1, 3: 1},
}
const CHANGE_DECISION := "PLAYTEST-ICE-001"
## Fields CSA-07 adds to every record (metadata the engine does not read). "status" replaces the old
## experimental-only string "status": "experimental" with {"design", "implementation"}.
const METADATA := ["status", "decisions", "note"]
## Fields moved into a record from a separate constant: id -> {field: where it came from}.
const MOVED_IN := {"MEMORY_LANE": {"signature_params": "FOND_EVERY, FOND_CARDS, MEMORY_SHIELD"}}

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func same(a: Variant, b: Variant) -> bool:
	return var_to_str(a) == var_to_str(b)

func legacy(rec: Dictionary) -> Dictionary:
	## The record as the old constant had it: drop CSA-07 metadata and moved-in fields, restore the old status string.
	var out := rec.duplicate(true)
	for k in METADATA: out.erase(k)
	for id in MOVED_IN:
		for k in MOVED_IN[id]: out.erase(k)
	if String(rec.get("status", {}).get("design", "")) == "experimental": out["status"] = "experimental"
	return out

func no_floats(v: Variant, allow: Array) -> bool:
	if v is float: return allow.has(v)
	if v is Dictionary:
		for k in v:
			if not no_floats(v[k], allow): return false
	if v is Array:
		for x in v:
			if not no_floats(x, allow): return false
	return true

func _initialize() -> void:
	var snap: Dictionary = str_to_var(FileAccess.get_file_as_string("res://tests/csa_icedb_snapshot.txt"))
	check(not snap.is_empty(), "snapshot readable")
	check(IceDB.DATA.get("schema", "") == IceDB.SCHEMA, "ice.json schema " + IceDB.SCHEMA)
	# PLAYTEST-ICE-001: the playtest roster joined after the snapshot's ICE; the snapshot's order is kept.
	var added: Array = IceDB.DEFS.keys().filter(func(id): return not snap.defs.has(id))
	check(IceDB.DEFS.keys().filter(func(id): return snap.defs.has(id)) == snap.def_keys, "ICE order unchanged (map building and tests iterate it)")
	check(added.all(func(id): return (IceDB.def(id).decisions as Array).has(CHANGE_DECISION) and IceDB.design_status(id) == "playtest"),
		"every ICE added since the snapshot is a PLAYTEST-ICE-001 playtest record (%d)" % added.size())
	for id in snap.defs:
		var rec: Dictionary = IceDB.def(id)
		if APPROVED_CHANGES.has(id):
			check((rec.decisions as Array).has(CHANGE_DECISION), "%s cites %s for its change" % [id, CHANGE_DECISION])
			rec = rec.duplicate(true)
			for k in APPROVED_CHANGES[id]:
				rec.subs[k] = (rec.subs[k] as Array).slice(int(APPROVED_CHANGES[id][k]))
		check(same(legacy(rec), snap.defs[id]), "def(%s) unchanged apart from CSA-07 metadata and its declared change" % id)
		var design := String(rec.get("status", {}).get("design", ""))
		check(design in ["approved", "playtest", "experimental", "historical"], "%s has a design status" % id)
		check((design == "experimental") == (String(snap.defs[id].get("status", "")) == "experimental"),
			"%s is experimental exactly when the old constant said so" % id)
		check(not (IceDB.def(id).get("decisions", []) as Array).is_empty(), "%s cites its decisions" % id)
	check(same(IceDB.DEFS.MEMORY_LANE.signature_params, {"every": snap.FOND_EVERY, "cards": snap.FOND_CARDS, "memory_shield": snap.MEMORY_SHIELD}),
		"FOND MEMORIES parameters moved into MEMORY LANE's record unchanged")
	check(IceDB.FOND_EVERY == snap.FOND_EVERY and IceDB.FOND_CARDS == snap.FOND_CARDS and IceDB.MEMORY_SHIELD == snap.MEMORY_SHIELD,
		"FOND_EVERY, FOND_CARDS, MEMORY_SHIELD read from the record")
	var tables := {"MAP": IceDB.MAP, "STARTS": IceDB.STARTS, "PUZZLE_01": IceDB.PUZZLE_01, "MINIBOSS": IceDB.MINIBOSS,
		"BOSS": IceDB.BOSS, "BOSS_VICTORY_CRED": IceDB.BOSS_VICTORY_CRED, "TIER1": IceDB.TIER1, "TIER2": IceDB.TIER2,
		"RESERVE": IceDB.RESERVE, "CURVES": IceDB.CURVES, "CORPS": IceDB.CORPS}
	for name in tables:
		check(same(tables[name], snap[name]), "IceDB.%s unchanged" % name)
	check(is_equal_approx(IceDB.RESERVE_SPREAD, snap.RESERVE_SPREAD), "IceDB.RESERVE_SPREAD unchanged")
	check(IceDB.STARTS.keys() == snap.starts_keys and IceDB.CURVES.keys() == snap.curves_keys and IceDB.RESERVE.keys() == snap.reserve_keys,
		"key order unchanged in STARTS, CURVES and RESERVE")
	check(IceDB.DEFS.is_read_only() and IceDB.DEFS.CAPTCHA.is_read_only() and (IceDB.DEFS.CAPTCHA.subs as Array).is_read_only()
		and IceDB.MAP.is_read_only() and IceDB.TIER2.is_read_only(), "ICE data read-only, as the constants were")
	check(no_floats(IceDB.DATA, [IceDB.RESERVE_SPREAD]), "no float values after loading apart from the reserve spread")
	# The engine sees the same ICE: a fresh encounter ICE built from a record equals one built from the snapshot.
	# (Curves are rolled per ICE, so compare everything but the definition itself, which is checked above.)
	var g := Game.new()
	for id in snap.defs:
		var live: Dictionary = g._new_ice(id)
		var old: Dictionary = g._new_ice(id, snap.defs[id])
		live.erase("definition"); old.erase("definition")
		check(same(live, old), "_new_ice(%s) builds the same encounter ICE from the record as from the old constant" % id)
	print("test_csa_ice: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
