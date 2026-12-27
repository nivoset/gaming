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
var elbows=[Vector3.ZERO,Vector3.ZERO]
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
	for i in 4:
		var node=mesh_node(model)
		hands.append(node)
		if i<2:
			arms.append(mesh_node(limb))
			arms[i].material_override.set_shader_parameter("arm_skin",true)
			arms[i].custom_aabb=AABB(Vector3(-6,-5,-6),Vector3(12,10,12))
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

# One indexed skin from the wrist to the upper arm. The shader bends the
# shared rings at t=1. The wraps ride the straight part next to the cuff.
func ridge(v,center,width):
	var d=(v-center)/width
	return exp(-d*d)

func make_arm():
	const N=56
	var profile=Curve.new()
	for pair in [[0,.335],[.14,.354],[.29,.364],[.5,.437],[.68,.46],[.81,.438],[.94,.398],[1,.413],[1.10,.42],[1.26,.505],[1.47,.565],[1.66,.558],[1.87,.513],[2,.535]]:
		profile.add_point(Vector2(pair[0]*.5,pair[1]))
	for i in range(1,profile.point_count-1):
		var slope=profile.get_point_position(i+1)-profile.get_point_position(i-1)
		profile.set_point_left_tangent(i,slope.y/slope.x)
		profile.set_point_right_tangent(i,slope.y/slope.x)
	for j in 97:
		var t=j/48.0
		var radius=profile.sample(t*.5)
		for k in N:
			var theta=TAU*k/N
			var a=theta+.51*(1-smoothstep(.08,.98,t))
			var x=cos(a)
			var z=sin(a)
			# Pronator, radial flexor and brachioradialis wrap across the radius.
			var muscle=ridge(t,.65,.26)
			var tendon=ridge(t,.34,.225)
			var r=radius
			r+=.097*muscle*ridge(x,-.63,.36)*maxf(z,0)
			r+=.055*ridge(t,.57,.22)*ridge(x,.58,.45)
			r-=.042*muscle*ridge(x,-.21,.12)*maxf(z,0)
			r-=.019*ridge(t,.51,.21)*ridge(x,.51,.11)*maxf(z,0)
			r+=tendon*(.018*ridge(x,.1,.084)+.015*ridge(x,-.38,.086))*maxf(z,0)
			# Flatten the hinge, add the two epicondyles and the point of the ulna.
			var hinge=ridge(t,1,.092)
			r+=hinge*(.042*pow(abs(x),8)+.042*pow(maxf(-z,0),10)-.035*maxf(z,0))
			r-=.022*ridge(t,.985+.075*x,.026)*maxf(z,0)
			r+=.085*ridge(t,1.46,.28)*maxf(z,0)
			r+=.046*ridge(t,1.38,.24)*ridge(x,.43,.33)*maxf(z,0)
			r-=.044*ridge(t,1.37,.25)*ridge(x,.06+.96*(t-1.3),.162)*maxf(z,0)
			r+=.046*ridge(t,1.36,.26)*maxf(-z,0)
			r-=.029*ridge(t,1.39,.32)*ridge(x,-.74,.125)*maxf(z,0)
			var vein=ridge(x,.28+.15*sin(8*t)+.06*sin(17*t),.045)*ridge(t,.51,.286)*maxf(z,0)
			r+=vein*.012
			var color=SKIN.lerp(Color(.60,.233,.15),.21*hinge+.28*ridge(t,.138,.029))
			color=color.lerp(Color(.36,.34,.29),vein*.28)
			var v=Vector3(cos(theta)*r-.033*muscle,-t,sin(theta)*r*(.91-.082*hinge))
			verts.append(v)
			colors.append(color)
			if j:
				var u=(j-1)*N+k
				var w=(j-1)*N+(k+1)%N
				indices.append_array(PackedInt32Array([u,u+N,w,w,u+N,w+N]))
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
		elbows[index]=joint
		var local=frame.inverse()*(shoulder-joint)/unit
		local.x*=mirror
		arms[index].material_override.set_shader_parameter("upper_axis",local)
	else:
		hands[index].material_override.set_shader_parameter("dye",tint)
	axes[index]=[up,Vector2(frame.y.x,-frame.y.y).normalized(),wrist]
	return Vector2(wrist.x+size.x*.5,360-wrist.y)
