extends Node3D
# Flat shaded, vertex tinted meshes. All dimensions in metres.
var surface = SurfaceTool.new()
var solids = []
var started = false
func tri(a,b,c,col):
	if not started:
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		started = true
	surface.set_color(col)
	surface.set_normal((c-a).cross(b-a).normalized())
	for point in [a,b,c]: surface.add_vertex(point)
func quad(a,b,c,d,col):
	tri(a,b,c,col)
	tri(a,c,d,col)
func taper(x,y,z,w,h,d,paint,ratio=1.0,sides=8,offset=0.0):
	var color = Color(paint)
	var low = Vector3(x,y-h/2.,z)
	var high = Vector3(x,y+h/2.,z+offset)
	for i in sides:
		var a = TAU*(i+0.5)/sides
		var b = a+TAU/sides
		var u = Vector3(cos(a)*w,0,sin(a)*d)*0.5
		var v = Vector3(cos(b)*w,0,sin(b)*d)*0.5
		quad(low+u,low+v,high+v*ratio,high+u*ratio,color)
		tri(high,high+u*ratio,high+v*ratio,color)
		tri(low,low+v,low+u,color)
func box(x,y,z,w,h,d,paint,solid=false):
	if solid: solids.append(Rect2(x-w/2.,z-d/2.,w,d))
	taper(x,y,z,w*sqrt(2),h,d*sqrt(2),paint,1.,4)
func finish(glow=false):
	if not started: return
	var mesh = MeshInstance3D.new()
	mesh.mesh = surface.commit()
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.79
	if glow: mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material_override = mat
	add_child(mesh)
	surface = SurfaceTool.new()
	started = false
