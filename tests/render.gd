extends SceneTree
var game
func _initialize():
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	call_deferred("capture")
func shot(title):
	for i in 5: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://"+title+".png")
func capture():
	await shot("menu")
	game.new_game()
	await shot("journal")
	game.hud()
	await shot("office")
	game.travel(0)
	await shot("door")
	game.sim.s.yaw=0.
	game.sim.s.x=1.
	game.sim.s.z=5.
	game.world.rebuild()
	await shot("street")
	game.sim.command("note",["Test","Test"])
	game.evidence_board()
	await shot("board")
	game.quit_game()
