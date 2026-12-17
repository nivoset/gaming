from math import *
import random,json
random.seed(18)
objects={}
def group(n):
 global g
 g=objects.setdefault(n,dict(name=n,v=[],c=[],i=[]))
def face(points,c,f=1):
 k=len(g['v'])//3
 color=[min(255,int(int(c[j:j+2],16)*f)) for j in (0,2,4)]
 for p in points:g['v']+=list(map(lambda x:round(x,3),p));g['c']+=color
 for i in range(2,len(points)):g['i']+=[k,k+i-1,k+i]
def box(x,y,z,w,h,d,c):
 a,b=x-w/2,x+w/2;l,r=z-d/2,z+d/2;q,t=y-h/2,y+h/2
 face([(a,t,l),(a,t,r),(b,t,r),(b,t,l)],c)
 face([(a,t,r),(a,q,r),(b,q,r),(b,t,r)],c,.79)
 face([(a,t,l),(a,q,l),(a,q,r),(a,t,r)],c,.68)
 face([(b,t,r),(b,q,r),(b,q,l),(b,t,l)],c,.88)
def rod(a,b,r,c,n=6):
 x,y,z=a;X,Y,Z=b;angle=atan2(Z-z,X-x);p=atan2(Y-y,hypot(X-x,Z-z));arr=[]
 for i in range(n):
  j=2*pi*i/n;u=r*sin(j);v=r*cos(j);arr.append((-u*sin(angle)-v*sin(p)*cos(angle),v*cos(p),u*cos(angle)-v*sin(p)*sin(angle)))
 def at(k,t):return tuple(t[j]+arr[k%n][j] for j in range(3))
 for i in range(n):face([at(i,a),at(i+1,a),at(i+1,b),at(i,b)],c,.82+.17*cos(i*2*pi/n))
 face([at(i,b) for i in range(n)],c)
def orb(x,y,z,w,h,d,c,n=7):
 def ring(t,i):return (x+w*cos(t)*sin(i*2*pi/n),y+h*sin(t),z+d*cos(t)*cos(i*2*pi/n))
 for l in range(4):
  a=(l-2)*pi/4;b=a+pi/4
  for j in range(n):face([ring(a,j),ring(a,j+1),ring(b,j+1),ring(b,j)],c,[.61,.8,.97,1.07][l])
def plant(x,z,y=0,r=.24,bloom=False):
 box(x,y+.14,z,.38,.28,.38,'BD6251');box(x,y+.27,z,.43,.095,.43,'F49768')
 for j in range(5):
  a=j*2.51
  orb(x+r*.52*cos(a),y+.36+j*.047,z+r*.5*sin(a),r*.68,r*.82,r*.71,['28665B','4B985D','A0C852','7AB543','478C51'][j])
 if bloom:orb(x,y+.76,z,.123,.116,.123,'FF5952')
def building(x,z,w,d,c,top):
 box(x,top-3,z,w,5.92,d,c)
 for j in range(int(w/1.1)):
  for y in [top-1.06,top-2.55]:
   xx=x-w/2+.55+j*1.1
   box(xx,y,z+d/2,.62,.91,.07,'343456');box(xx,y+.07,z+d/2+.04,.47,.6,.07,random.choice(['FCA667','FFE6A1','585784']))
   box(xx,y,z+d/2+.08,.05,.7,.02,'4F456A')
 box(x,top-.17,z,w+.08,.18,d+.06,'553C62')
 box(x,top-.054,z,w,.104,d,'F9AD7A')
group('town')
box(0,-3.08,0,90,.1,70,'427B9C')
for j in range(800):
 x=random.uniform(-21,21);z=random.uniform(-16,13)
 box(x,-3.015+random.random()*.01,z,random.uniform(.06,1.24),.008,random.uniform(.018,.082),random.choice(['75CBD0','549DB7','9DE1D9','566DA2','F4BE95']))
for z in [-15,-11,10,14]:
 for x in range(-18,20,4):
  t=random.uniform(-2,.4)
  building(x,z,3.73,3.4,random.choice(['766394','C97774','8A7595']),t)
  box(x,t+.4,z,2.7,.8,2,'946D95');box(x,t+.84,z,2.95,.14,2.18,'6E6086')
  for k in [-1,0,1]:box(x+k*.68,t+.43,z+1.01,.47,.43,.04,'FFCF89')
for i in [-1,1]:
 for z in range(-9,10,4):
  building(i*13,z,3.8,3.75,'827096',-.65);box(i*13,0,z,2,1.3,2,'836090')
  for j in range(3):orb(i*(12+.42*j),.51,z+.53*j,.69,.7,.64,'649879')
 x=i*8.075
 building(x,0,4.75,6.4,'C57973',0)
 for j in range(12):
  for k in range(8):
   box(x-2.375+(k+.5)*4.75/8,.005,-3.2+(j+.5)*6.4/12,.578,.012,.518,random.choice(['D68C79','D58B78','DC9582','E29B82']))
 for j in range(6):box(i*10.32,.18,-2.7+j*1.07,.22,.35,1.05,'FFBC83')
 for j in [-2.4,-1.72,1.66,2.51]:plant(i*9.79,j,bloom=True)
 for j in range(4):box(x+(-1.42+j*.91),.1,3.08,.88,.2,.22,'FFBD94')
# laundry boards and rope
wood='8D4B53';cream='FFF0BA';post='603C53'
def board(x,z,w,d):
 box(x,-.135,z,w,.23,d,wood);box(x,-.014,z,w-.023,.05,d-.023,random.choice(['F2BF82','FFD293','F5B680']))
for i in [-1,1]:
 for j in range(3):board(i*7.55,-3.16-j*.33,1.86,.33)
for j in range(48):board(-8.48+(j+.5)*16.96/48,-4.75,16.96/48,1.6)
for j in range(9):
 x=-8.4+j*2.1
 box(x,.62,-5.54,.105,1.64,.105,post);box(x,1.48,-5.54,.16,.105,.16,cream)
 if j==8:continue
 for k in range(6):
  t=k/6;u=(k+1)/6
  rod((x+t*2.1,1.35-.19*sin(pi*t),-5.54),(x+u*2.1,1.35-.19*sin(pi*u),-5.54),.018,'49354C')
 for k in range(3):
  xx=x+.41+k*.61
  box(xx,.98,-5.52,.48,.53,.055,['F95363','FFF6D6','54CAD0','FFB237'][(k+j)%4])
  box(xx,.78,-5.49,.48,.055,.03,cream)
for j in range(12):
 x=-6.53+j*1.18
 box(x,.17,-3.97,.08,.39,.09,wood)
 if j<11:box(x+.59,.26,-3.97,1.18,.052,.065,cream)
# market stalls
for i in [-1,0,1]:
 x=i*3.66
 building(x,0,2,1.83,'954965',-.44)
 for k in range(7):
  xx=x+(k-3)*.326;c=('FF6261' if i else 'F47849') if k%2==0 else 'FFF1C1'
  box(xx,-.067,0,.327,.135,2.04,c);orb(xx,-.12,1.014,.163,.139,.062,c)
  for z in [-1,1]:box(xx,-.31,z,.052,.55,.05,wood)
# greenhouse
for j in range(4):
 x=8.34+j*.54
 box(x,.77,-2.3,.59,1.45,1.6,'589AA0')
 box(x,.71,-1.49,.57,1.25,.045,random.choice(['80D7BD','77BFAD','9DDBC0']))
 box(x-.315,.8,-1.445,.062,1.64,.07,'225B63')
 for side in [-1,1]:
  face([(x-.32,1.53,-2.3+side*.95),(x+.32,1.53,-2.3+side*.95),(x+.32,2.25,-2.3),(x-.32,2.25,-2.3)],'BDEADF' if side==1 else '70A89F')
  rod((x-.315,1.52,-2.3+side*.95),(x-.315,2.26,-2.3),.044,'35777C')
box(9.15,2.26,-2.3,2.33,.09,.1,'245464')
box(9.15,1.52,-1.35,2.33,.12,.11,'265960')
box(9.15,.91,-1.4,2.33,.068,.1,'367675')
box(9.1,.66,-1.32,.86,1.3,.14,'295D66');box(9.1,.68,-1.23,.7,1.18,.066,'F7B15D')
for x in [8.22,9.88]:plant(x,-1.06)
# Nori in straw hat
x=9.15;z=-.55
rod((x,0,z),(x,.63,z),.235,'497C63');orb(x,.87,z,.28,.31,.26,'653740')
orb(x,.84,z+.092,.237,.214,.2,'FFD4A5')
for i in [-1,1]:orb(x+i*.084,.86,z+.277,.026,.05,.02,'442F53')
orb(x,1.07,z,.456,.07,.41,'FFCF65');orb(x,1.137,z,.285,.175,.26,'EFA748');orb(x,1.25,z,.206,.042,.2,'F46558')
# guild reservoir
rod((-9.23,0,-.3),(-9.23,1.48,-.3),.535,'38BBCA',12)
for y in [.1,1.34]:rod((-9.23,y,-.3),(-9.23,y+.13,-.3),.57,'FFE19B',12)
rod((-9.23,1.48,-.3),(-9.23,1.52,-.3),.48,'ACFDFB',12)
for j in range(3):box(-9.8+j*.45,.61,-2.41,.49,1.22,.93,'AD6156');box(-9.8+j*.45,1.23,-2.41,.51,.09,.98,'FFA369')
plant(-6.04,2.43,r=.17)
# warm reflected bars, flower boxes and marker lanterns
for i in [-1,1]:
 for x in [5.86,10.25]:
  for z in [-2.98,2.96]:
   if i<0 and x==5.86 and z>0:continue
   box(i*x,.37,z,.086,.74,.086,'643852')
   box(i*x,.81,z,.24,.24,.24,'FFE899')
   box(i*x,.97,z,.32,.065,.32,'BC5551')
for x in [-3.66,0,3.66]:
 for i in [-1,1]:
  for z in [-.64,.64]:box(x+i*.914,.013,z,.13,.4e-1,.4,'923956')
for x,z in [(-4,3.8),(2.6,4.5),(5,4),(-2.7,-2.2),(4.6,-2.25),(-1.6,5.1)]:
 for j in range(5):
  a=x+.54*sin(j*2.72);b=z+.48*cos(j*2.72)
  orb(a,-2.98,b,.27,.034,.21,'50A594')
  if j==0:orb(a,-2.93,b,.13,.094,.12,'FFC0AB')
group('vine')
for j in range(34):
 x=-5.62+j*.34
 box(x,-.09,2.42,.36,.16,1.08,'306B5B')
 for i in [-1,1]:orb(x,.006,2.42+i*.261,.26,.058,.333,random.choice(['A7D953','7FBF4C','5AA457']))
 if j%4==0:orb(x,.08,2.93,.095,.09,.095,'FFD28D')
group('garden')
for i in range(8):
 x=6.37+i*.46
 plant(x,2.6,r=.31,bloom=True)
 for j in range(3):orb(x+.15*sin(i+j),.86+j*.19,2.6,.24,.26,.18,'8AB94B');orb(x+.13*cos(j),.9+j*.15,2.83,.1,.114,.1,'FF5747')
for k,d in objects.items():print(k,len(d['v'])//3)
json.dump(dict(parts=list(objects.values())),open('Unity/Assets/Resources/Roofs.json','w'),separators=(',',':'))
