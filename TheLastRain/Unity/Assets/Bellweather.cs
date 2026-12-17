using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Rendering;

public class Bellweather:MonoBehaviour {
 [Serializable] class Kit {public Part[] parts;}
 [Serializable] class Part {
  public string name;public float[] v,poses;public int[] c,i;
  public Vector3 At(int j){return new Vector3(poses[j*7],poses[j*7+1],-poses[j*7+2]);}
  public Quaternion Rot(int j){int k=7*j;return new Quaternion(-poses[k+3],-poses[k+4],poses[k+5],poses[k+6]);}
 }
 public readonly Delivery sim=new Delivery();
 readonly Dictionary<Part,Transform> bones=new Dictionary<Part,Transform>();
 readonly List<string> records=new List<string>();
 readonly string[] routes={"Choose a route","Laundry","Market","Vine"};
 readonly string[] signs={"Hold F to brace before a hard stop or landing.","E   Refill ten cups","E   Grow the vine for two cups","E   Deliver to Nori"};
 readonly string[] messages={"","Tank refilled","Vine open! Follow the leaves.","Nori kept your water. Go back for more.","Back on the roof. One cup lost.","Delivery complete","Two cups needed. Refill at the guild."};
 Material flat,cel;Camera cam;Transform actor,tank;GameObject vine,garden,shade,waterObj;
 Mesh waterMesh;Vector3[] waterVertices;
 AudioSource audioOut;AudioClip ding,drop;
 Texture2D art;bool intro=true,close,paused,announced,jump,use;double lag;
 public static Vector3 Point(double x,double y,double z){return new Vector3((float)x,(float)y,(float)-z);}
 [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
 static void Spawn(){if(!FindObjectOfType<Bellweather>())new GameObject("Bellweather").AddComponent<Bellweather>();}
 GameObject Show(string title,Mesh mesh,Transform parent,Material mat){
  var o=new GameObject(title);o.transform.SetParent(parent,false);
  o.AddComponent<MeshFilter>().sharedMesh=mesh;o.AddComponent<MeshRenderer>().sharedMaterial=mat;return o;
 }
 void Load(string key,bool isPip){
  var kit=JsonUtility.FromJson<Kit>(Resources.Load<TextAsset>(key).text);
  foreach(Part p in kit.parts){
   int count=p.v.Length/3;var verts=new Vector3[count];var colors=new Color32[count];
   for(int j=0;j<count;j++){int a=j*3;verts[j]=Point(p.v[a],p.v[a+1],p.v[a+2]);colors[j]=new Color32((byte)p.c[a],(byte)p.c[a+1],(byte)p.c[a+2],255);}
   var mesh=new Mesh{name=p.name,indexFormat=IndexFormat.UInt32};mesh.vertices=verts;mesh.colors32=colors;mesh.triangles=p.i;mesh.RecalculateNormals();
   var obj=Show(p.name,mesh,isPip?actor:transform,isPip?cel:flat);
   if(isPip)bones.Add(p,obj.transform);
   if(p.name=="vessel")tank=obj.transform;if(p.name=="vine")vine=obj;if(p.name=="garden")garden=obj;
  }
 }
 Mesh Disc(bool cylinder,Color color){
  int n=32;var v=new Vector3[n*2+1];var c=new Color[v.Length];var ids=new List<int>();
  for(int j=0;j<n;j++){
   float a=j*Mathf.PI*2/n;int k=(j+1)%n;
   v[j]=new Vector3(Mathf.Sin(a),0,Mathf.Cos(a));v[j+n]=v[j]+Vector3.up;
   c[j]=color;c[j+n]=cylinder?new Color(.36f,.96f,1):color;
   if(cylinder)ids.AddRange(new[]{j,k,n+j,n+j,k,n+k});
   ids.AddRange(new[]{n*2,j+n,k+n});
  }
  v[n*2]=Vector3.up;c[n*2]=cylinder?Color.white:color;
  var mesh=new Mesh();mesh.vertices=v;mesh.colors=c;mesh.triangles=ids.ToArray();mesh.RecalculateNormals();return mesh;
 }
 AudioClip Note(float freq){
  var clip=AudioClip.Create("Chime",8820,1,44100,false);var x=new float[8820];
  for(int i=0;i<x.Length;i++)x[i]=.16f*Mathf.Sin(2*Mathf.PI*freq*i/44100)*Mathf.Exp(-i/2200f);clip.SetData(x,0);return clip;
 }
 void Awake(){
  flat=new Material(Resources.Load<Shader>("Bellweather"));cel=new Material(flat);cel.SetFloat("_Lit",1);
  actor=new GameObject("Pip | Blender poses").transform;actor.SetParent(transform);actor.localScale=Vector3.one*1.26f;
  art=Resources.Load<Texture2D>("Sunset");Load("Roofs",false);Load("Pip",true);
  waterMesh=Disc(true,new Color(.06f,.68f,.91f));waterVertices=waterMesh.vertices;
  waterObj=Show("Free surface",waterMesh,transform,flat);waterObj.transform.localScale=Vector3.one*1.26f;
  shade=Show("Shadow",Disc(false,new Color(.25f,.19f,.29f)),transform,flat);
  cam=Camera.main;
  if(!cam){cam=new GameObject("Delivery camera").AddComponent<Camera>();cam.tag="MainCamera";}
  cam.orthographic=true;cam.transform.position=Point(0,22,16.5);cam.transform.LookAt(Vector3.zero);cam.clearFlags=CameraClearFlags.SolidColor;cam.backgroundColor=new Color(.28f,.47f,.58f);
  if(!FindObjectOfType<AudioListener>())cam.gameObject.AddComponent<AudioListener>();
  audioOut=gameObject.AddComponent<AudioSource>();ding=Note(665);drop=Note(233);
  Application.targetFrameRate=60;DrawWorld();
 }
 void DrawWorld(){
  var d=sim;cam.orthographicSize=Mathf.Max(7.65f,12.45f/cam.aspect)/(close?2.15f:1);
  cam.transform.position=Point(close?d.x:0,close?16:22,close?d.z+21:15.78);cam.transform.LookAt(Point(close?d.x:0,0,close?d.z:-.72));
  float speed=(float)d.Len(d.vx,d.vz),idx=(float)(d.stride%1)*24;int j=Mathf.FloorToInt(idx)%24,k=(j+1)%24;
  float idle=Mathf.Clamp01(1-speed*2),lean=Mathf.Clamp01((float)d.lean+(d.braced?.48f:0));
  actor.localPosition=Point(d.x,d.y+.03,d.z);actor.localRotation=Quaternion.Euler(0,-(float)d.angle*Mathf.Rad2Deg,0);
  foreach(var a in bones){
   Part p=a.Key;
   a.Value.localPosition=Vector3.Lerp(Vector3.Lerp(Vector3.Lerp(p.At(j),p.At(k),idx-j),p.At(25),idle),p.At(24),lean);
   a.Value.localRotation=Quaternion.Slerp(Quaternion.Slerp(Quaternion.Slerp(p.Rot(j),p.Rot(k),idx-j),p.Rot(25),idle),p.Rot(24),lean);
  }
  waterObj.SetActive(d.water>.01);waterObj.transform.position=tank.position;
  for(int i=0;i<65;i++){
   float a=i*Mathf.PI/16;double x=i==64?0:.155*Math.Sin(a),z=i==64?0:-.155*Math.Cos(a);
   double h=i<32?0:Math.Min(.492,Math.Max(.004,.039*d.water+(d.sx*x+d.sz*z)*1.35/Math.Max(1,d.Len(d.sx,d.sz))+d.shock*.07));
   waterVertices[i]=Point(x,h-.253,z);
  }
  waterMesh.vertices=waterVertices;waterMesh.RecalculateBounds();
  shade.transform.position=Point(d.x,.04,d.z);shade.transform.localScale=new Vector3(.43f,.001f,.43f);shade.SetActive(d.y>=0);
  vine.SetActive(d.vine);garden.SetActive(d.won);
 }
 static bool Key(KeyCode a,KeyCode b){return Input.GetKey(a)||Input.GetKey(b);}
 void Restart(){sim.Reset();jump=use=announced=paused=false;lag=0;DrawWorld();}
 void Update(){
  if(intro){if(!Input.anyKeyDown)return;intro=false;if(Input.GetKeyDown(KeyCode.Space))return;}
  if(Input.GetKeyDown(KeyCode.C))close=!close;
  if(Input.GetKeyDown(KeyCode.R)){Restart();return;}
  if(Input.GetKeyDown(KeyCode.M))audioOut.mute=!audioOut.mute;
  if(Input.GetKeyDown(KeyCode.P)||Input.GetKeyDown(KeyCode.Escape))paused=!paused;
  if(sim.won||paused)return;
  int x=(Key(KeyCode.D,KeyCode.RightArrow)?1:0)-(Key(KeyCode.A,KeyCode.LeftArrow)?1:0);
  int z=(Key(KeyCode.S,KeyCode.DownArrow)?1:0)-(Key(KeyCode.W,KeyCode.UpArrow)?1:0);
  jump|=Input.GetKeyDown(KeyCode.Space);use|=Input.GetKeyDown(KeyCode.E);
  bool fast=Key(KeyCode.LeftShift,KeyCode.RightShift),brace=Input.GetKey(KeyCode.F);
  lag+=Math.Min(.12,Time.deltaTime);
  while(lag>=1.0/120){
   double prev=sim.spillFlash;sim.Tick(x,z,fast,brace,jump,use);jump=use=false;lag-=1.0/120;
   if(sim.notice>1.349||prev==0&&sim.spillFlash>0)audioOut.PlayOneShot(sim.notice>1.349?ding:drop);
  }
  if(sim.won&&!announced){
   records.Insert(0,$"{routes[sim.route]}    {sim.time:F1}s    {sim.lost:F1} spilled    {sim.spent} spent");
   if(records.Count>3)records.RemoveAt(3);announced=true;close=false;
  }
  DrawWorld();
 }
 void OnApplicationFocus(bool focused){if(!focused&&sim.time>0&&!sim.won)paused=true;}
 static void RectFill(Rect r,Color c){GUI.color=c;GUI.DrawTexture(r,Texture2D.whiteTexture);GUI.color=Color.white;}
 Color panel=new Color(.1f,.09f,.21f,.96f);
 void Label(Rect r,string t,int pt,bool bg=true){
  if(bg)RectFill(r,panel);
  var st=new GUIStyle(GUI.skin.label){fontSize=pt,fontStyle=FontStyle.Bold,alignment=TextAnchor.MiddleCenter};st.normal.textColor=new Color(1,.95f,.81f);GUI.Label(r,t,st);
 }
 void Tag(double x,double y,double z,string t){
  var p=cam.WorldToScreenPoint(Point(x,y,z));float scale=Screen.width/1280f;
  if(close&&(p.y/scale<100||p.y/scale>Screen.height/scale-100))return;
  Label(new Rect(p.x/scale-82,Mathf.Max(62,(Screen.height-p.y)/scale-25),164,26),t,14);
 }
 void OnGUI(){
  var d=sim;float q=Screen.width/1280f,H=Screen.height/q;GUI.matrix=Matrix4x4.Scale(new Vector3(q,q,1));
  RectFill(new Rect(0,0,1280,58),panel);Label(new Rect(6,0,242,56),"THE LAST RAIN",25,false);
  Label(new Rect(244,0,297,56),$"Nori's greenhouse   {d.bank:F1} / 7",18,false);
  Label(new Rect(560,2,310,29),$"{d.water:F1} cups     {(d.spillFlash>0?"SPILL!":d.braced?"BRACED":d.risk>.76?"TIPPING":"STEADY")}",17,false);
  RectFill(new Rect(558,34,320,11),Color.gray);RectFill(new Rect(558,34,(float)d.water*32,11),Color.cyan);RectFill(new Rect(558+32*(float)(7-d.bank),31,3,17),Color.white);
  Label(new Rect(880,0,398,58),$"{routes[d.route]}   |   {d.time:F1}s   |   {d.falls} falls",17,false);
  Tag(-9.27,1.65,-.15,"E  •  Refill");Tag(0,.1,-5.35,"01   Laundry · walk");Tag(0,.1,-1.24,"02   Market · jump");Tag(-4,.1,3.7,d.vine?"Vine open":"03   Vine · 2 cups");Tag(9.15,2.4,-2.3,"Nori");
  Label(new Rect(0,H-40,1280,40),"WASD / Arrows   Move       Space   Jump       Shift   Sprint       F   Brace       E   Use       R   Retry       C   Camera       P   Pause       M   Sound",17);
  Label(new Rect(348,H-94,584,39),d.notice>0?messages[d.lastEvent]:signs[d.Zone()],18);
  RectFill(new Rect(506,7,45,44),new Color(.15f,.22f,.33f));
  for(int i=0;i<15;i++){
   float ht=Mathf.Clamp((float)(d.water*3.25+d.shock*9+(d.sx*.9+d.sz*.65)*(i-7)*2.1),0,42);
   RectFill(new Rect(507+i*2.85f,50-ht,3,ht),Color.cyan);
  }
  if(intro){
   RectFill(new Rect(0,0,1280,H),new Color(.08f,.06f,.18f,.66f));
   float h=Mathf.Min(H*.77f,490),y=(H-h)/2;
   RectFill(new Rect(146,y,988,h),panel);
   GUI.DrawTexture(new Rect(146,y,484,h),art,ScaleMode.ScaleAndCrop);
   Label(new Rect(636,y,490,h*.25f),"The last tomato",32,false);
   Label(new Rect(633,y+h*.21f,497,h*.51f),@"Nori needs 7 cups. You have 10.
Cross to the right and press E at her greenhouse.

01   Laundry    Walk the planks
02   Market    Jump the striped awnings
03   Vine    Spend 2 cups at the pot

Hold F before landing or braking.",17,false);
   Label(new Rect(673,y+h*.78f,410,45),"Press Enter to start",22,false);
  }
  if(d.won||paused)Label(new Rect(360,H/2-110,560,220),d.won?"Nori's tomatoes are watered!\n\n"+string.Join("\n",records)+"\n\nR    Try another route":"Delivery paused\n\nP    Resume",20);
 }
}
