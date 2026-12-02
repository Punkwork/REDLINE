extends SceneTree
## ART-COMPRESS-001 (designer 2026-12-01): "yes lets compress the illustrations in the game. leave the small icons alone."
## Expectations come from the decision, not from the import files: every painted illustration and V2 part in the folders
## below is imported lossy (WebP, quality 0.5), so the build copy stays small; the small icons, plates and CAP art keep
## their lossless import (the CAP art is also sampled pixel by pixel in the Uplink). Card art is CARD-ART-003's own check.

var passed := 0
var failed := 0
const LOSSY := [
	"res://assets/concept/backgrounds/", "res://assets/concept/mascots/", "res://assets/concept/rustlers/",
	"res://assets/concept/ghostware/", "res://assets/architecture_v2/avatars/", "res://assets/architecture_v2/chassis/",
	"res://assets/architecture_v2/controls/", "res://assets/architecture_v2/ice/", "res://assets/architecture_v2/crt/",
	"res://assets/friendly_lie/chrome/", "res://assets/friendly_lie/cartridges/",
]
const LOSSLESS := ["res://assets/concept/ui/", "res://assets/architecture_v2/icons/", "res://assets/architecture_v2/caps/"]

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	for dir in LOSSY:
		var pngs := 0
		var wrong := []
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".png"): continue
			pngs += 1
			var imp := FileAccess.get_file_as_string(dir + f + ".import")
			if not (imp.contains("\ncompress/mode=1\n") and imp.contains("\ncompress/lossy_quality=0.5\n")): wrong.append(f)
			# The lossy copy still loads and decodes (V2Art and the encounter read the pixels to resize them).
			if pngs == 1:
				var t: Texture2D = load(dir + f)
				check(t != null and t.get_image() != null, "%s%s loads and decodes after lossy import" % [dir, f])
		check(pngs > 0, "%s has illustrations" % dir)
		check(wrong.is_empty(), "every illustration in %s is imported lossy at 0.5 (ART-COMPRESS-001) (not: %s)" % [dir, wrong])
	for dir in LOSSLESS:
		var lossy := []
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".png") and FileAccess.get_file_as_string(dir + f + ".import").contains("\ncompress/mode=1\n"): lossy.append(f)
		check(lossy.is_empty(), "small icons in %s keep their lossless import (ART-COMPRESS-001) (lossy: %s)" % [dir, lossy])
	# HALCYON-AVATAR-001 (designer 2026-12-01): every HALCYON ICE has its three mood avatars, the designer's own art,
	# 576 px with a transparent background: the tier rosters, the Mini-Boss and boss ICE, HOUSE CALL and RECURRING DREAM.
	# OPEN-003 starts (designer art 2026-12-02): WELCOME MAT, PORCH LIGHT, GARDEN GATE.
	var roster: Array = IceDB.TIER1 + IceDB.TIER2 + [IceDB.MINIBOSS["HALCYON"]] + IceDB.BOSS["HALCYON"]["ice"] + ["HOUSE_CALL", "RECURRING_DREAM"] + IceDB.STARTS.values().map(func(x): return String(x.id))
	var missing := []
	for id in roster:
		check(IceDB.DEFS.has(id), "%s is an ICE in IceDB" % id)
		for mood in ["cheery", "wary", "lethal"]:
			var path := "res://assets/architecture_v2/avatars/%s_%s.png" % [id, mood]
			if not ResourceLoader.exists(path): missing.append("%s_%s" % [id, mood]); continue
			var img := (load(path) as Texture2D).get_image()
			var clear := 0
			for x in range(0, 576, 16): if img.get_pixel(x, 2).a < 0.05: clear += 1
			if img.get_width() != 576 or img.get_height() != 576 or clear < 6: missing.append("%s_%s (size or background)" % [id, mood])
	check(roster.size() == 27 and missing.is_empty(), "all 27 HALCYON ICE (with the three Rustler starts) have cheery, wary and lethal avatars, 576 px, transparent (HALCYON-AVATAR-001) (not: %s)" % [missing])
	print("ART COMPRESS: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))
