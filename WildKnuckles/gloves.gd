extends SubViewport
# One left-hand mesh. Local Y points up the forearm toward the knuckles,
# Z through the back of the hand, X toward the attached thumb.
const LEATHER=preload("res://leather.gdshader")
const HIDE=Color(1,1,1,0)
const BLACK=Color(.077,.054,.098,.6)
const BIND=Color(.18,.108,.118,.6)
const GOLD=Color(.99,.62,.19,.6)
const TAPE=Color(.95,.85,.74,.6)
const SKIN=Color(.83,.43,.28,1)
var camera=Camera3D.new()
var hands=[]
var arms=[]
var biceps=[]
var verts=PackedVector3Array()
var colors=PackedColorArray()
var indices=PackedInt32Array()
var axes={}
func setup():
	transparent_bg=true
	own_world_3d=true
	render_target_update_mode=SubViewport.UPDATE_ALWAYS
	msaa_3d=Viewport.MSAA_2X
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=720
	camera.far=5000
	camera.position=Vector3(0,0,3000)
	add_child(camera)
	var model=make_glove()
	var limb=make_arm()
	var upper=make_upper()
	for i in 4:
		var node=mesh_node(model)
		hands.append(node)
		if i<2:
			arms.append(mesh_node(limb))
			biceps.append(mesh_node(upper))
			node.material_override.set_shader_parameter("dye",Color("d72027"))

func mesh_node(shape):
	var node=MeshInstance3D.new()
	node.mesh=shape
	var mat=ShaderMaterial.new()
	mat.shader=LEATHER
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node

# Each section gives height, two radii and optional lateral/depth offsets.
func lathe(rows,col,n=32,crease=false):
	var start=verts.size()
	for j in rows.size():
		var r=rows[j]
		for k in n:
			var a=TAU*k/n
			var x=cos(a)
			var z=sin(a)
			var bulge=1.0
			if crease:
				bulge+=0.018*sin(11*a+12*r[0])*exp(-pow((r[0]+.44)*6,2))
			var v=Vector3(r[1]*x*bulge,r[0],r[2]*z*bulge)
			if r.size()>3:
				v+=Vector3(r[3],0,r[4])
			verts.append(v)
			colors.append(col)
			if j:
				var u=start+(j-1)*n+k
				var w=start+(j-1)*n+(k+1)%n
				indices.append_array(PackedInt32Array([u,w,u+n,w,w+n,u+n]))

func finish():
	var normals=PackedVector3Array()
	normals.resize(verts.size())
	for j in range(0,indices.size(),3):
		var a=indices[j]
		var b=indices[j+1]
		var c=indices[j+2]
		var face=(verts[c]-verts[a]).cross(verts[b]-verts[a])
		for k in [a,b,c]:
			normals[k]+=face
	for i in normals.size():
		normals[i]=normals[i].normalized()
	var data=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=verts
	data[Mesh.ARRAY_NORMAL]=normals
	data[Mesh.ARRAY_COLOR]=colors
	data[Mesh.ARRAY_INDEX]=indices
	var model=ArrayMesh.new()
	model.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	verts=PackedVector3Array()
	indices=PackedInt32Array()
	colors=PackedColorArray()
	return model

func make_glove():
	# Dorsal padding, curled fingers, palm bridge and tucked thumb.
	lathe([[-.73,.32,.28],[-.56,.435,.38],[-.51,.46,.395],[-.46,.449,.38],[-.39,.49,.406],[-.34,.483,.393],[-.22,.54,.42,-.02,.03],[.03,.618,.485,-.044,.066],[.22,.625,.508,-.056,.068],[.38,.6,.51,-.06,.05],[.5,.556,.468,-.06,.03],[.59,.485,.41,-.06,.015],[.66,.387,.327,-.06,.01],[.71,.26,.225,-.06,0],[.735,.12,.11,-.06,0],[.74,0,0,-.06,0]],HIDE,48,true)
	lathe([[-.055,.06,.04,-.12,-.37],[.005,.34,.16,-.12,-.36],[.09,.484,.212,-.1,-.34],[.24,.544,.235,-.075,-.325],[.39,.526,.216,-.065,-.317],[.52,.43,.17,-.064,-.26],[.64,.26,.1,-.06,-.17],[.69,0,0,-.06,-.16]],HIDE)
	lathe([[-.55,.03,.04,.24,-.19],[-.44,.134,.14,.32,-.23],[-.3,.186,.176,.434,-.268],[-.14,.216,.205,.49,-.303],[.026,.21,.212,.494,-.339],[.14,.178,.174,.46,-.36],[.22,.11,.119,.41,-.39],[.25,0,0,.38,-.398]],HIDE)
	# Leather wrist strap and rolled edges.
	lathe([[-1.16,.04,.04],[-1.15,.404,.36],[-1.1,.456,.414],[-.66,.464,.413],[-.58,.45,.39],[-.57,.35,.31]],BLACK)
	for y in [-1.11,-.625]:
		lathe([[y-.038,.44,.392],[y-.024,.469,.424],[y,.476,.43],[y+.022,.47,.422],[y+.033,.442,.395]],HIDE)
	for y in [-1.04,-.693]:
		lathe([[y-.01,.46,.41],[y,.468,.419],[y+.01,.46,.41]],GOLD)
	# Gold angled chevrons on both sides of the cuff.
	for s in [-1,1]:
		for y in [-.947,-.834]:
			lathe([[y-.06,.012,.012,-.11,s*.41],[y+.008,.126,.016,0,s*.414],[y+.085,.012,.01,.10,s*.409]],GOLD,12)
	return finish()

func make_upper():
	lathe([[-1.16,.02,.02],[-1,.59,.58],[-.77,.68,.63],[-.48,.693,.665],[-.25,.575,.54],[-.11,.504,.48],[0,.47,.45],[.07,.417,.404],[.13,.28,.25],[.16,0,0]],SKIN)
	return finish()

func make_arm():
	lathe([[-1.105,.01,.01],[-1.072,.323,.325],[-1.025,.44,.435],[-.966,.475,.465],[-.86,.557,.51,.023,0],[-.74,.605,.559,.039,.015],[-.61,.588,.553,.04,.024],[-.46,.52,.49,.024,.015],[-.29,.431,.413],[-.155,.389,.352],[0,.35,.32]],SKIN)
	for i in 5:
		var y=-.121+i*.025
		var r=.406-i*.009
		lathe([[y-.014,r-.02,r-.046],[y-.012,r,r-.023],[y+.006,r,r-.023],[y+.013,r-.017,r-.04]],TAPE)
	return finish()

func fit(w):
	var desired=Vector2i(roundi(w),720)
	if size!=desired:
		size=desired

func pose(index,center,elbow,unit,pitch,twist,depth,tint=Color.WHITE):
	var player=index<2
	var mirror=1 if index in [0,3] else -1
	var up=elbow.direction_to(center)
	var roll=atan2(-up.x,-up.y)
	var frame=Basis(Vector3.BACK,roll)*Basis(Vector3.RIGHT,pitch)
	var basis=frame*Basis(Vector3.UP,twist*mirror)
	basis.x*=mirror
	var origin=Vector3(center.x-size.x*.5,360-center.y,depth)
	hands[index].transform=Transform3D(basis.scaled(Vector3.ONE*unit),origin)
	var wrist=origin-frame.y*unit*1.08
	if player:
		# Use a fixed anatomical ratio. The elbow hint supplies direction only.
		# Magnify the near end of the limb as the hand moves into the ring.
		var span=unit*1.86
		var near_scale=1.0+0.20*smoothstep(0.16,0.86,-pitch)
		arms[index].material_override.set_shader_parameter("near_scale",near_scale)
		arms[index].transform=Transform3D(Basis(frame.x*unit*mirror,frame.y*span,frame.z*unit),wrist)
		var joint=wrist-frame.y*span
		var lateral_reach=absf(up.x)
		var shoulder=Vector3(joint.x-mirror*(95+145*lateral_reach),minf(-508,joint.y-190),joint.z+220)
		var upper_width=unit*near_scale*.96
		var axis=joint-shoulder
		var lateral=axis.cross(Vector3.BACK).normalized()
		biceps[index].transform=Transform3D(Basis(lateral*upper_width,axis,lateral.cross(axis).normalized()*upper_width),joint)
	else:
		hands[index].material_override.set_shader_parameter("dye",tint)
	axes[index]=[up,Vector2(frame.y.x,-frame.y.y).normalized(),wrist]
	return Vector2(wrist.x+size.x*.5,360-wrist.y)
