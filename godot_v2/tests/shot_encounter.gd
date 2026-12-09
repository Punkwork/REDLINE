extends SceneTree
## Screenshot fixture: renders the encounter screen from its fixture and writes
## a PNG to $SHOT_DIR (default /tmp). Needs a display (xvfb on a server):
##   xvfb-run -a -s '-screen 0 1920x1080x24' godot --path godot_v2 \
##     --rendering-driver opengl3 --resolution 1920x1080 --script res://tests/shot_encounter.gd


func _init() -> void:
	root.size = Vector2i(1920, 1080)
	var scene: Node = (load("res://scenes/EncounterScreen.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame
	await create_timer(0.4).timeout
	var dir := OS.get_environment("SHOT_DIR")
	if dir == "":
		dir = "/tmp"
	var img := root.get_texture().get_image()
	var path := dir.path_join("v2_encounter_row4_turn4.png")
	var err := img.save_png(path)
	print("shot: ", path, " ", img.get_size(), " err=", err)
	quit(0 if err == OK else 1)
