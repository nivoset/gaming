extends RefCounted

# Faceted leaded glass. The folded wings are finished on both sides, so the
# skylight and service routes see the same specimen and maker's marks.
const CELLS := [
	[0, 1, 2, 12], [2, 3, 4, 12], [4, 5, 6, 12], [6, 7, 12], [7, 0, 12],
	[7, 8, 13], [8, 9, 13], [9, 10, 13], [10, 11, 13], [11, 7, 13]
]
const INLAYS := ["#e6af4c", "#69c7bd", "#308c8d", "#95dfcd", "#ffd884",
	"#cb702d", "#f4ba4d", "#75c5bf", "#197679", "#e19b46"]


static func build(g, parent: Node3D) -> void:
	var metal: Material = g.brass
	var lead: Material = g.dark
	g.rod(parent, Vector3.ZERO, Vector3.UP * 0.4, 0.012, metal)
	g.rod(parent, Vector3.ZERO, Vector3.UP * 0.038, 0.11, metal)
	var insect: Node3D = g.group(parent, "Glass Moth", Vector3.UP * 0.56)
	var body: MeshInstance3D = g.m._oval(Vector3.ZERO,Vector3(0.103,0.45,0.105),lead,insect)
	body.name = "Enamel abdomen"
	for y in [-0.135,-0.09,-0.045,0.0,0.09]:
		g.rod(insect,Vector3.UP*y,Vector3.UP*(y+0.014),0.055,metal)
	g.m._oval(Vector3.UP*0.18, Vector3(0.12,0.12,0.12),metal,insect)
	for side: float in [-1,1]:
		g.rod(insect,Vector3(0,0.20,0),Vector3(0.11*side,0.335,0),0.007,metal)
		g.m._oval(Vector3(0.11*side,0.335,0),Vector3.ONE*0.031,metal,insect)
		var wing: Node3D = g.group(insect,"Leaded wing",Vector3.ZERO)
		wing.rotation.y = side * 0.17
		var points := PackedVector3Array([
			Vector3(0.02,0.105,0), Vector3(0.33,0.292,0.025), Vector3(0.56,0.32,0.04),
			Vector3(0.525,0.18,0.06), Vector3(0.46,0.038,0.045), Vector3(0.375,-0.028,0.02),
			Vector3(0.304,-0.045,0.022), Vector3(0.024,-0.04,0), Vector3(0.324,-0.075,0.027),
			Vector3(0.32,-0.19,0.047), Vector3(0.18,-0.332,0.02), Vector3(0.035,-0.14,0),
			Vector3(0.242,0.112,0.065), Vector3(0.16,-0.136,0.046)
		])
		for i in points.size():
			points[i].x *= side
		var glass := StandardMaterial3D.new()
		glass.vertex_color_use_as_albedo = true
		glass.roughness = 0.24
		glass.metallic = 0.2
		glass.cull_mode = BaseMaterial3D.CULL_DISABLED
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var edges := {}
		for i in CELLS.size():
			var cell: Array = CELLS[i]
			for j in range(1,cell.size()-1):
				for k in [0,j,j+1]:
					tool.set_color(Color(INLAYS[i]))
					tool.add_vertex(points[cell[k]])
			for j in cell.size():
				var a: int = cell[j-1]
				var b: int = cell[j]
				var edge := Vector2i(mini(a,b),maxi(a,b))
				if not edges.has(edge):
					edges[edge] = true
					g.rod(wing,points[a],points[b],0.008,metal)
		tool.generate_normals()
		var panel := MeshInstance3D.new()
		panel.mesh = tool.commit()
		panel.material_override = glass
		wing.add_child(panel)
		for index in [12,13]:
			var r := 0.076 if index == 12 else 0.05
			var p := points[index]
			g.rod(wing,p-Vector3.BACK*0.014,p+Vector3.BACK*0.014,r,metal)
			g.rod(wing,p-Vector3.BACK*0.018,p+Vector3.BACK*0.018,r*0.74,lead)
			g.rod(wing,p-Vector3.BACK*0.022,p+Vector3.BACK*0.022,r*0.34,g.ivory)
