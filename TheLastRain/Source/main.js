import * as T from 'three'
import town from './Unity/Assets/Resources/Roofs.json'
import pip from './Unity/Assets/Resources/Pip.json'
const $=n=>document.getElementById(n),d=new window.Delivery(),canvas=document.querySelector('canvas')
const layer=document.createElement('canvas'),front=canvas.getContext('2d')
canvas.width=1548;canvas.height=900;canvas.after(layer);layer.style.pointerEvents="none"
function software(){
 const ctx=layer.getContext('2d')
 let w,h,im,pixels,depth,clear
 function setSize(x,y){w=layer.width=x;h=layer.height=y;im=ctx.createImageData(w,h);pixels=new Uint32Array(im.data.buffer);depth=new Float32Array(w*h)}
 function setClearColor(c,a){clear=a?0xff957a47:0}
 function render(scene,cam){
  pixels.fill(clear);depth.fill(2);scene.updateMatrixWorld()
  const vp=new T.Matrix4().multiplyMatrices(cam.projectionMatrix,cam.matrixWorldInverse)
  scene.traverseVisible(o=>{
   if(!o.isMesh)return
   const g=o.geometry,v=g.attributes.position.array,I=g.index.array,m=new T.Matrix4().multiplyMatrices(vp,o.matrixWorld).elements
   let q=g.userData.screen??=new Float32Array(v.length)
   for(let i=0;i<v.length;i+=3){
    let x=v[i],y=v[i+1],z=v[i+2]
    q[i]=(1+m[0]*x+m[4]*y+m[8]*z+m[12])*w*.5
    q[i+1]=(1-m[1]*x-m[5]*y-m[9]*z-m[13])*h*.5
    q[i+2]=m[2]*x+m[6]*y+m[10]*z+m[14]
   }
   let col=g.attributes.color?.array
   if(col&&!g.userData.rgb)g.userData.rgb=Uint8Array.from(col,c=>255*Math.pow(c,1/2.2)+.5)
   let rgb=g.userData.rgb,c=o.material.color.getHex(),flat=0xff000000|(c>>16)|(c&65280)|((c&255)<<16)
   for(let i=0;i<I.length;i+=3){
    let a=I[i]*3,b=I[i+1]*3,t=I[i+2]*3,x=q[a],y=q[a+1],u=q[b],j=q[b+1],s=q[t],r=q[t+1]
    let x0=Math.max(0,Math.ceil(Math.min(x,u,s))),x1=Math.min(w-1,Math.floor(Math.max(x,u,s))),y0=Math.max(0,Math.ceil(Math.min(y,j,r))),y1=Math.min(h-1,Math.floor(Math.max(y,j,r)))
    if(x1<x0||y1<y0)continue
    let det=(u-x)*(r-y)-(j-y)*(s-x)
    if(Math.abs(det)<1e-7)continue
    let db=(r-y)/det,dt=(y-j)/det,z=q[a+2],dz=q[b+2]-z,ez=q[t+2]-z
    let color=rgb?0xff000000|rgb[a]|rgb[a+1]<<8|rgb[a+2]<<16:flat
    if(o.material.isMeshToonMaterial&&((j-y)*ez-(r-y)*dz)*w/det>.35)color=0xff000000|((color&0xfefefe)>>>1)+((color&0xfcfcfc)>>>2)
    for(let Y=y0;Y<=y1;Y++){
     let B=(x0-x)*db+(Y-y)*(x-s)/det,D=(x0-x)*dt+(Y-y)*(u-x)/det
     for(let X=x0,n=Y*w+x0;X<=x1;X++,n++,B+=db,D+=dt){
      if(B<-.00001||D<-.00001||B+D>1.00001)continue
      let Z=z+B*dz+D*ez
      if(Z<depth[n]){depth[n]=Z;pixels[n]=color}
     }
    }
   }
  });ctx.putImageData(im,0,0)
 }
 return {render,setSize,setClearColor}
}
const renderer=layer.getContext('webgl2',{antialias:true,alpha:true,preserveDrawingBuffer:true})?new T.WebGLRenderer({canvas:layer,antialias:true,alpha:true,preserveDrawingBuffer:true}):software(),scene=new T.Scene()
renderer.setSize(1548,900,false);renderer.setClearColor(0x477a95,0)
const cam=new T.OrthographicCamera(-12.45,12.45,7.86,-6.62,.1,100)
cam.position.set(0,22,16.5);cam.lookAt(0,0,0);cam.updateMatrixWorld()
const base=new T.MeshBasicMaterial({side:T.DoubleSide,vertexColors:true})
function mesh(part,char=false){
 const geo=new T.BufferGeometry();geo.setAttribute('position',new T.Float32BufferAttribute(part.v,3));geo.setIndex(part.i)
 let colors=part.c.map(v=>Math.pow(v/255,2.2));geo.setAttribute('color',new T.Float32BufferAttribute(colors,3));geo.computeVertexNormals()
 let o=new T.Mesh(geo,char?new T.MeshToonMaterial({vertexColors:true,side:T.DoubleSide}):base);o.name=part.name;return o
}
let map={};for(let a of town.parts){let m=mesh(a);scene.add(m);map[a.name]=m}
scene.add(new T.AmbientLight(0xfffaff,1.58));let sun=new T.DirectionalLight(0xfff4dd,2.5);sun.position.set(-4,8,4);scene.add(sun)
let actor=new T.Group;scene.add(actor);actor.scale.setScalar(1.26)
let parts=pip.parts.map(a=>{let o=mesh(a,true);actor.add(o);let poses=[];for(let k=0;k<26;k++){let idx=k*7;poses.push([new T.Vector3().fromArray(a.poses,idx),new T.Quaternion().fromArray(a.poses,idx+3)])}return {o,poses}})
function item(geo,color,parent=scene){let o=new T.Mesh(geo,new T.MeshBasicMaterial({color,side:T.DoubleSide}));parent.add(o);return o}
let vessel=parts.find(k=>k.o.name=='vessel').o
// vessel rest bone origin is 0.9 above ground with local +Y upright
const liquid=item(new T.CylinderGeometry(.155,.155,1,32),0x1eddee),lip=item(new T.CircleGeometry(.157,32),0xbaffff)
lip.geometry.rotateX(-Math.PI/2)
for(let p of [lip,liquid])p.geometry.userData.orig=p.geometry.attributes.position.array.slice()
let shadow=item(new T.CircleGeometry(.45,32),0x30243c);shadow.rotation.x=-Math.PI/2;shadow.material.transparent=true;shadow.material.opacity=.45
const rings=[[-8.96,-.10,0x8fffff],[-6.16,2.42,0xefff92],[8.15,-.35,0xffec95]].map(([x,z,c])=>{let o=item(new T.RingGeometry(.76,.81,44),c);o.rotation.x=-Math.PI/2;o.position.set(x,.048,z);return o})
const tags=[[-8.95,1.75,-.1,'<b>E</b> · Refill'],[-.3,1.1,-5.55,'<b>01</b> &nbsp; Laundry · walk'],[0,.15,-1.26,'<b>02</b> &nbsp; Market · jump'],[-4.1,.1,3.49,'<b>03</b> &nbsp; Vine · 2 cups'],[9.15,2.52,-2.3,'<b>◆</b> &nbsp; Nori']]
for(let [x,y,z,t] of tags){let v=new T.Vector3(x,y,z).project(cam),a=document.createElement('div');a.className='tag';a.style.left=(v.x+1)*50+'%';a.style.top=(1-v.y)*50+'%';a.innerHTML=t;$('labels').appendChild(a)}
const k=new Set;let close=false;let intro=true;function begin(){intro=false;$('intro').hidden=true;canvas.focus();if(!ctx&&window.AudioContext)ctx=new AudioContext();sound(494);sound(740,.25,.04,.1)};$('start').onclick=begin;let jump=false,use=false,paused=false,muted=false,ctx,celebrate=false,prev=0,history=[]
function sound(freq,len=.09,vol=.05,delay=0){
 if(!ctx||muted)return;let a=ctx.createOscillator(),g=ctx.createGain(),t=ctx.currentTime+delay
 a.type='sine';a.frequency.value=freq;a.connect(g);g.connect(ctx.destination);g.gain.setValueAtTime(vol,t);g.gain.exponentialRampToValueAtTime(.001,t+len);a.start(t);a.stop(t+len)
}
function restart(){d.Reset();prev=0;celebrate=false;paused=false;use=jump=false;k.clear();$('end').hidden=true}
function pause(){if(d.won)return;paused=!paused;k.clear();$('end').hidden=!paused;$('card').innerHTML='<div class="sub">Delivery paused</div><h2>Catch your breath</h2><p>Bring 7 cups to Nori. Hold F before braking or landing. Fall and you lose one cup. Nori keeps partial deliveries.</p><button>Resume · P</button>'}
$('card').onclick=()=>d.won?restart():pause()
window.onkeydown=e=>{
 if(e.repeat)return;
 if(intro){begin();if(['Space','Enter'].includes(e.code))return}
 if(!ctx&&window.AudioContext)ctx=new AudioContext()
 let c=e.code;if(['Space','ArrowUp','ArrowDown','ArrowLeft','ArrowRight'].includes(c))e.preventDefault()
 if(c=='KeyC'){close=!close;return}if(c=='KeyR'){restart();return}if(c=='KeyP'||c=='Escape'){pause();return}
 if(c=='KeyM'){muted=!muted;sound(520);return}
 if(paused||d.won)return;k.add(c)
 if(c=='Space')jump=true;if(c=='KeyE')use=true
}
window.onkeyup=e=>k.delete(e.code);window.onblur=()=>{k.clear();if(!paused&&!d.won&&d.time>1)pause()}
let steps=0
const drops=Array.from({length:12},()=>item(new T.SphereGeometry(.047,5,4),0xaaffff))
const ripple=new T.Group();scene.add(ripple)
for(let i=0;i<65;i++){
 let a=item(new T.PlaneGeometry(.07+(i%6)*.064,.042),i%2?0x8ef7ef:0xffde9f,ripple)
 a.position.set(10*Math.sin(i*142),-2.984,7*Math.cos(i*51));a.rotation.x=-Math.PI/2
}
function tick(){
 const h=(a,b)=>+(k.has(a)||k.has(b))
 let oldj=d.jumps,oldw=d.water
 d.Tick(h('KeyD','ArrowRight')-h('KeyA','ArrowLeft'),h('KeyS','ArrowDown')-h('KeyW','ArrowUp'),!!h('ShiftLeft','ShiftRight'),k.has('KeyF'),jump,use)
 jump=use=false
 if(d.jumps>oldj)sound(460,.11)
 if(oldw>d.water&&d.spillFlash>.32&&steps%12==0)sound(220+100*Math.random(),.12)
 if(prev!=Math.floor(d.stride*2)&&d.ground){sound(138,.07,.035);prev=Math.floor(d.stride*2)}
 if(d.notice>1.349){sound(392,.2);sound(580,.22,.05,.1)}
 steps++
}
const names=['Choose a route','Laundry','Market','Vine']
let cacheKey='',stage=document.createElement('canvas');stage.width=1548;stage.height=900
const bg=stage.getContext('2d'),actors=[actor,lip,liquid,shadow,...drops],scenery=[map.town,map.vine,map.garden,...rings,ripple]
function render(){
 const key=String(close)+d.vine+d.won
 if(close){
   if(cacheKey!==key)renderer.setSize(860,500,false);Object.assign(layer.style,{width:"100%",height:"100%",left:"0",top:"0"})
   cacheKey=key;renderer.setClearColor(0x477a95,1);renderer.render(scene,cam);return
 }
 if(cacheKey!==key){
  cacheKey=key;const vis=actors.map(o=>o.visible)
  actors.forEach(o=>o.visible=false)
  renderer.setClearColor(0x477a95,1);renderer.setSize(1548,900,false);renderer.render(scene,cam);front.drawImage(layer,0,0)
  actors.forEach((o,i)=>o.visible=vis[i])
  renderer.setSize(192,288,false)
 }
 let center=new T.Vector3(d.x,.68,d.z).project(cam)
 const x=Math.round((center.x+1)*774)-96,y=Math.round((1-center.y)*450)-144
 const vis=scenery.map(o=>o.visible);scenery.forEach(o=>o.visible=false)
 // Orthographic sub-frustum keeps the full 3D animated geometry and water at screen resolution.
 cam.setViewOffset(1548,900,x,y,192,288)
 renderer.setClearColor(0,0);renderer.render(scene,cam);cam.clearViewOffset()
 scenery.forEach((o,i)=>o.visible=vis[i])
 Object.assign(layer.style,{width:(192/15.48)+"%",height:"32%",left:(x/15.48)+"%",top:(y/9)+"%"})
}
function update(){
 let m=close?2.15:1;cam.zoom=m
 cam.position.set(close?d.x:0,close?16:22,(close?d.z+21:16.5));cam.lookAt(close?d.x:0,0,close?d.z:0)
 cam.updateProjectionMatrix();cam.updateMatrixWorld()
 for(let i=0;i<tags.length;i++){
  let [x,y,z]=tags[i],a=$('labels').children[i],v=new T.Vector3(x,y,z).project(cam)
  a.style.left=(v.x+1)*50+'%';a.style.top=(1-v.y)*50+'%';a.hidden=close&&(Math.abs(v.x)>.77||Math.abs(v.y)>.65)
 }

 let speed=Math.hypot(d.vx,d.vz),idx=d.stride%1*24,j=Math.floor(idx),next=(j+1)%24
 let lean=Math.min(1,d.lean+.48*+d.braced),idle=Math.max(0,1-speed*2)
 actor.position.set(d.x,d.y+.03,d.z);actor.rotation.y=d.angle;actor.visible=d.y> -1.28
 for(let {o,poses:p} of parts){
  o.position.copy(p[j][0]).lerp(p[next][0],idx-j).lerp(p[25][0],idle).lerp(p[24][0],lean)
  o.quaternion.copy(p[j][1]).slerp(p[next][1],idx-j).slerp(p[25][1],idle).slerp(p[24][1],lean)
 }
 let vv=vessel.getWorldPosition(new T.Vector3());let tilt=Math.max(1,Math.hypot(d.sx,d.sz))
 for(let o of [lip,liquid]){
  let pos=o.geometry.attributes.position,orig=o.geometry.userData.orig;o.position.copy(vv);o.scale.setScalar(1.26);o.visible=d.water>.01
  for(let i=0;i<pos.count;i++){
   let dx=orig[i*3],dz=orig[i*3+2],ny=-.253
   if(o===lip||orig[i*3+1]>0)ny+=Math.min(.492,Math.max(.004,.039*d.water+(d.sx*dx+d.sz*dz)*1.35/tilt+d.shock*.07))
   pos.setY(i,ny)
  }pos.needsUpdate=true
 }
 for(let [i,b] of drops.entries()){
  let q=(.35-d.spillFlash)/.35
  b.visible=!d.won&&d.spillFlash>0;b.position.copy(vv);b.position.y+=.28+.3*Math.sin(q*3.14)-.8*q*q;b.position.x+=Math.cos(i*5)*(.22+q*.5);b.position.z+=Math.sin(i*5)*(.22+q*.5)
 }
 ripple.children.forEach((a,i)=>a.scale.x=1+.94*Math.sin(i+d.time*3))
 shadow.position.set(d.x,.04,d.z);shadow.scale.setScalar(1-.28*Math.max(0,d.y));shadow.visible=d.y>=0
 map.vine.visible=d.vine;rings[1].visible=!d.vine;map.garden.visible=d.won
 if($('labels').children[3].dataset.state!==String(d.vine)){$('labels').children[3].dataset.state=String(d.vine);$('labels').children[3].innerHTML=d.vine?'Vine · open':'<b>03</b> &nbsp; Vine · 2 cups'}
 $('amt').textContent=d.water.toFixed(1)+' / 10 cups';$('fill').style.width=d.water*10+'%';$('mark').style.left=(7-d.bank)*10+'%'
 $('surface').style.top=(99-d.water*7.5-d.shock*20)+'%'
 $('surface').style.transform='rotate('+(-d.sx*38-d.sz*25)+'deg)'
 $('meter').style.borderColor=d.spillFlash>0?'#ff5760':'#ffcf72'
 let risk=d.won?'DELIVERED':d.spillFlash>0?'SPILL!':d.braced?'BRACED':d.risk>.76?'TIPPING':'STEADY'
 $('motion').textContent=risk;$('motion').style.color=d.spillFlash>0?'#ff9688':'#aef2e7'
 $('goal').textContent=d.bank?'Delivered '+d.bank.toFixed(1)+' / 7 cups':'Deliver 7 cups'
 $('clock').innerHTML=d.time.toFixed(1)+' s &nbsp; · &nbsp; '+d.falls+(d.falls===1?' fall':' falls')+'<div id="route">'+names[d.route]+(muted?' · muted':'')+'</div>'
 let hints=['Go right to Nori. Hold F before landing or braking.',d.water>=9.999?'Head up for the bridge, right for jumps or down for the vine.':'E · Top up at the guild','E · Spend 2 cups to grow a crossing','E · Pour water for Nori']
 let events=['','Tank refilled','The vine is open. Cross the green leaves.','Nori kept your water. Return to the blue tank for more.','Back on the roof · one cup lost','The greenhouse is watered!','You need two cups. Refill at the guild.']
 $('hint').textContent=d.notice>0?events[d.lastEvent]:d.Zone()?hints[d.Zone()]:d.water+d.bank<7?'Short on water · refill at the blue tank or bank what you have':d.route===2?'Jump near the edge · hold F just before touchdown':hints[0]
 if(d.won&&!celebrate){close=false;
  celebrate=true;[392,494,587,784].forEach((v,i)=>sound(v,.5,.07,.13*i))
  let result=names[d.route]+' · '+d.time.toFixed(1)+'s · '+d.lost.toFixed(1)+' spilled · '+d.spent+' spent'
  history.unshift(result);$('card').innerHTML='<div class="sub">Delivery complete</div><h2>Nori’s tomatoes!</h2><p>“Seven cups. That’ll get us through the day.”</p><p>'+history.slice(0,3).join('<br>')+'</p><button>Try another route · R</button>'
  $('end').hidden=false
 }
 render()
}
let last=performance.now(),lag=0
function draw(now){if((intro||paused||celebrate)&&cacheKey){last=now;requestAnimationFrame(draw);return}lag+=Math.min(.12,(now-last)/1000);last=now;while(lag>=1/120){if(!intro&&!paused&&!d.won)tick();lag-=1/120}update();requestAnimationFrame(draw)}
requestAnimationFrame(draw)
