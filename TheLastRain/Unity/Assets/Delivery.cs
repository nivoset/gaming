using System;

// Bellweather runs at 120 Hz. World X points right, Z points down the screen.
// Coordinates, velocities and amounts are measured in metres, m/s and cups.
public sealed class Delivery {
 public double x,z,y,vx,vz,vy,water,bank,spent,lost,time,angle,stride,lean,sx,sz,wx,wz,shock,risk,spillFlash,notice,buffer,coyote,fallTimer,saveX,saveZ;
 public int jumps,falls,route,lastEvent;
 public bool vine,won,ground,braced;
 public Delivery(){Reset();}
 public void Reset(){
  x=-8;z=0;y=0;vx=vz=vy=0;water=10;bank=spent=lost=time=stride=lean=sx=sz=wx=wz=shock=risk=spillFlash=notice=buffer=fallTimer=0;
  angle=-2.65;saveX=x;saveZ=z;jumps=falls=route=lastEvent=0;vine=won=braced=false;ground=true;coyote=.09;
 }
 public double Len(double a,double b){return Math.Sqrt(a*a+b*b);}
 public bool Near(double a,double b,double radius){return Len(x-a,z-b)<radius;}
 public int Zone(){
  if(!ground)return 0;
  if(Near(-8.95,-.1,1.33))return 1;
  if(!vine&&Near(-6.15,2.42,1.26))return 2;
  if(Near(8.15,-.35,1.48))return 3;
  return 0;
 }
 public bool Floor(double a,double b){
  double u=Math.Abs(a);
  return (u>=5.7&&u<=10.45&&Math.Abs(b)<=3.2)
   ||(u>=6.62&&u<=8.48&&b>=-5.55&&b<=-3)
   ||(u<=8.48&&b>=-5.55&&b<=-3.95)
   ||(Math.Abs(b)<=1.02&&(u<=1.16||Math.Abs(u-3.66)<=1.13))
   ||(vine&&u<=5.75&&Math.Abs(b-2.42)<=.59);
 }
 public void Event(int n){lastEvent=n;notice=1.35;}
 public void Lose(double q){double loss=Math.Min(water,q);water-=loss;lost+=loss;if(loss>.00001)spillFlash=.34;}
 public void Use(){
  int a=Zone();
  if(a==1){water=10;sx=sz=wx=wz=shock=0;Event(1);}
  if(a==2){
   if(water>=2){water-=2;spent+=2;vine=true;Event(2);}else Event(6);
  }
  if(a==3){
   double amount=Math.Min(7-bank,water);water-=amount;bank+=amount;
   if(bank>=6.99999){bank=7;spillFlash=risk=sx=sz=shock=0;won=true;Event(5);}else Event(3);
  }
 }
 public void Tick(double ix,double iz,bool fast,bool brace,bool jump,bool use){
  if(won)return;
  double dt=1.0/120.0;
  if(time==0&&ix==0&&iz==0&&!jump&&!use)return;
  time+=dt;notice=Math.Max(0,notice-dt);spillFlash=Math.Max(0,spillFlash-dt);
  if(fallTimer>0){
   fallTimer-=dt;y-=dt*4;
   if(fallTimer<=0){x=saveX;z=saveZ;y=vx=vz=vy=sx=sz=wx=wz=shock=risk=0;ground=true;Event(4);}
   return;
  }
  if(use){Use();if(won)return;}
  braced=brace;
  double mag=Len(ix,iz);if(mag>1){ix/=mag;iz/=mag;}
  double pace=brace?2.15:(fast?5.65:3.55);
  double dx=ix*pace-vx;double dz=iz*pace-vz;
  double lim=dt*(ground?(brace?27:(mag<.01?32:19)):10);
  double frac=Math.Min(1,lim/Math.Max(.00001,Len(dx,dz)));
  dx*=frac;dz*=frac;vx+=dx;vz+=dz;
  double speed=Len(vx,vz);
  if(speed>.12)angle=Math.Atan2(-vx,-vz);
  if(ground)stride+=speed*dt/1.55;
  lean=Math.Max(lean-dt*3,mag<.01?speed/5.65:0);
  buffer=jump?.12:Math.Max(0,buffer-dt);
  coyote=ground?.085:Math.Max(0,coyote-dt);
  if(buffer>0&&coyote>0){vy=5.7;buffer=coyote=0;ground=false;jumps++;}
  double oldX=x;double oldZ=z;
  x+=vx*dt;z+=vz*dt;
  // Keep the greenhouse and guild tank out of the walking lane.
  if(x>7.98&&z< -1.15&&z> -3.4&&x<10.45){
   if(oldX<=7.98){x=7.98;vx=0;}else if(oldZ<=-3.4){z=-3.4;vz=0;}else{z=-1.15;vz=0;}
  }
  if(Near(-9.23,-.3,.74)){
   double l=Math.Max(.0001,Len(x+9.23,z+.3));x=-9.23+(x+9.23)*.74/l;z=-.3+(z+.3)*.74/l;
  }
  bool support=Floor(x,z);
  if(!support)ground=false;
  if(!ground){
   double prev=y;vy-=17.5*dt;y+=vy*dt;
   if(y<=0&&prev>=0&&support&&vy<=0){
    shock=Math.Min(1.4,-vy*.143+speed*.072)*(brace?.22:1);y=vy=0;ground=true;
   }
   if(y< -1.22){falls++;Lose(1);fallTimer=.24;return;}
  }
  if(ground){
   if(Math.Abs(x)>6.2&&Math.Abs(z)<2.97){saveX=x<0?-8:7.25;saveZ=0;}
   if(Math.Abs(x)<1.15)route=z< -3?1:(z>1.3?3:2);
  }
  // Driven damped oscillator. A change of velocity kicks the free surface.
  double damping=brace?22:5.2;double impulse=brace?.8:2.95;
  wx+=(-125*sx-damping*wx)*dt-dx*impulse;
  wz+=(-125*sz-damping*wz)*dt-dz*impulse;
  sx+=wx*dt;sz+=wz*dt;shock*=Math.Exp(-5*dt);
  double rim=.58+(10-water)*.121;
  risk=(Len(sx,sz)+shock)/rim;
  if(risk>1)Lose((risk-1)*dt*10);
 }
}
