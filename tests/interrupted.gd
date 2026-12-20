extends SceneTree
# Always isolate user:// using tools/interruption.sh.
const Sim=preload("res://core/sim.gd")
const Saves=preload("res://core/saves.gd")
func _initialize():
	var model=Sim.new()
	if "prepare" in OS.get_cmdline_user_args():
		model.command("inspect",1)
		model.command("note",["manual","Cole"])
		if not Saves.save("forced",model.s): quit(1)
		var primary=Saves.path("forced")
		if DirAccess.rename_absolute(primary,primary+".bak")!=OK: quit(1)
		var file=FileAccess.open(primary+".new",FileAccess.WRITE)
		file.store_string("incomplete")
		file.flush()
		print("QA_READY")
	else:
		model.s=Saves.load_slot("forced")
		if model.s.is_empty(): quit(1)
		elif model.current().clues.has("A") and model.current().cards[1].body=="Cole" and 9 in model.s.items:
			print("Recovered record, note and key after forced process exit")
			quit()
		else: quit(1)
