import bpy as b, json,math
from mathutils import Matrix as M,Vector as V
s=b.context.scene;r=b.data.objects['PIP | motion rig'];D={};bones=r.pose.bones
C=M(((1,0,0,0),(0,0,1,0),(0,1,0,0),(0,0,0,1)))
def data(k):return D.setdefault(k,dict(name=k,v=[],i=[],c=[],poses=[]))
def pack(a):return [round(j,5) for j in a]
for o in list(s.objects):
 if o.parent!=r or o.parent_bone=='root' or o.type not in ['MESH','CURVE'] or o.hide_render or o.name.startswith(('Glass','Rain','Bubble')):continue
 for mod in list(o.modifiers):
  if mod.name.startswith('Ink'):o.modifiers.remove(mod);continue
  if mod.type=='SUBSURF':mod.levels=1
 if o.type=='MESH' and len(o.data.vertices)>260:
  mod=o.modifiers.new('Realtime','DECIMATE');mod.ratio=.28 if o.name not in ['Shadow mask','Peaked hood'] else .64
s.frame_set(1);deps=b.context.evaluated_depsgraph_get()
for o in list(s.objects):
 if o.parent!=r or o.parent_bone=='root' or o.type not in ['MESH','CURVE'] or o.hide_render or o.name.startswith(('Glass','Rain','Bubble')):continue
 name=o.parent_bone;d=data(name);ob=o.evaluated_get(deps);me=ob.to_mesh();me.calc_loop_triangles();base=len(d['v'])//3;mat=C@bones[name].matrix.inverted()@ob.matrix_world
 col=o.data.materials[0].diffuse_color[:3];col=[round(max(0,x)**(1/2.2)*255) for x in col]
 for v in me.vertices:d['v']+=pack(mat@v.co);d['c']+=col
 for t in me.loop_triangles:d['i']+=[base+j for j in reversed(t.vertices[:])]
 ob.to_mesh_clear()
for f in [*range(1,25),81,110]:
 s.frame_set(f)
 for k,d in D.items():
  ma=C@M.Translation(-bones['root'].head)@bones[k].matrix@C
  # take out world translation of motion root
  d['poses']+=pack(ma.translation)+pack(ma.to_quaternion()[1:])+[round(ma.to_quaternion().w,6)]
print([(k,len(d['i'])//3) for k,d in D.items()])
json.dump(dict(parts=list(D.values())),open('Unity/Assets/Resources/Pip.json','w'),separators=(',',':'))
