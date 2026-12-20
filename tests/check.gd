extends SceneTree
func _initialize():
	var sim = preload("res://core/sim.gd").new()
	var world = preload("res://art/world.gd").new()
	root.add_child(world)
	world.setup(sim)
	world.menu = false
	world.paused = false
	call_deferred("run",world,sim)
func run(world,sim):
	for id in [0,1,14,31,42,60,77,-1]:
		sim.s.room = id
		world.rebuild()
		world.step(.1)
		print(id, " ", world.nearby)
		await process_frame
	quit()
