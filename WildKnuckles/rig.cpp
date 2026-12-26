// Orthographic baker for joint-attached muscle segments. +y runs from
// shoulder to elbow, or elbow to cuff. Render at 3x for antialiased edges.
#include <algorithm>
#include <cmath>
#include <fstream>
#include <string>
using namespace std;
struct Vec {
 double x,y,z;
 Vec operator+(Vec v) const{return{x+v.x,y+v.y,z+v.z};}
 Vec operator*(double s) const{return{x*s,y*s,z*s};}
};
double sq(double a){return a*a;}
double sat(double a){return clamp(a,0.,1.);}
double fleck(int i,int j){
 unsigned n=(unsigned)i*113019u+(unsigned)j*9013313u;
 n=(n^(n>>13))*194713u;
 return ((n^(n>>9))&65535)/65535.-.5;
}
Vec pigment[]={{189,100,41},{81,108,147},{74,62,86},{133,62,41},{184,99,63}};
void limb(int id,bool fore){
 int w=432,h=840;
 ofstream out((fore?"lower":"upper")+to_string(id)+".tga",ios::binary);
 unsigned char hdr[18]={0,0,2}; hdr[12]=w%256;hdr[13]=w/256;hdr[14]=h%256;hdr[15]=h/256;hdr[16]=32;hdr[17]=40;
 out.write((char*)hdr,18);
 for(int j=0;j<h;j++)for(int i=0;i<w;i++){
 double y=j/double(h),t=(y-.211)/.578;
 double x=(i/double(w)-.5)*2.0;
 double f=fore?(.88-.29*sat(t)+.1*sin(t*5)):(.89-.24*sat(t)+.13*sin(t*4.4));
 double cap=sq(min(0.,t)/.345)+sq(max(0.,t-1.)/.29);
 double nx=(x-.05*sin(t*5))/f;
 double z2=1-nx*nx-cap;
 if(z2<=0){out.write("\0\0\0\0",4);continue;}
 double z=sqrt(z2);
 double grain=fleck(i,j)*.13+fleck(int(i+20*sin(3*y+x)),j/13)*.13;
 double valley=exp(-sq((nx-.10-.18*sin(t*4.6))/.078))*exp(-sq((t-.47)/.28));
 double light=0.30+.65*z-.36*nx+.13*cos(nx*5+2*t)-.21*valley;
 double spec=pow(sat(.80*z-.58*nx),20)*.24;
 Vec base=pigment[id];
 if(id==0){
 double bar=sin(21*y+nx*2+0.45*sin(7*nx+3*t));
 if(bar>.46+(nx+1.)*.36)base={45,24,26};
 }
 if(id==2&&t<.26)base=base+Vec{62,58,68}*sat((.26-t)*2.7);
 if(fore&&t>.60+.035*nx){
 double thread=sin((y-.026*nx)*119);
 base=thread<-.82?Vec{91,80,78}:Vec{224,216,197};
 grain=grain*.6+thread*.07;
 }
 Vec col=base*(light+grain)+Vec{216,181,164}*spec+Vec{65,121,210}*pow(sat(nx*.92+.25*z),8)+Vec{10,5,16};
 auto ch=[](double v){return (unsigned char)clamp(v,0.,255.);};
 unsigned char pixel[]={ch(col.z),ch(col.y),ch(col.x),255};
 out.write((char*)pixel,4);
 }}
int main(){
 for(int i=0;i<4;i++){limb(i,true);if(i<4)limb(i,false);}
}
