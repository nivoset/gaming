using NUnit.Framework;
using System;
public class WaterTest {
 static void To(Delivery d,double x,double z){
  for(int i=0;i<1600;i++){
   double a=x-d.x,b=z-d.z;
   if(d.Len(a,b)<.15)break;
   d.Tick(Math.Abs(a)>.1?Math.Sign(a):0,Math.Abs(b)>.1?Math.Sign(b):0,false,false,false,false);
  }
  for(int j=0;j<55;j++)d.Tick(0,0,false,true,false,false);
  Assert.Less(d.Len(d.x-x,d.z-z),.25);
 }
 [Test] public void ThreePaths(){
  for(int i=1;i<=3;i++){
   var d=new Delivery();
   if(i==1){To(d,-7.55,-4.76);To(d,7.53,-4.76);To(d,7.53,0);}
   if(i==2){
    double[] ends={-6.1,-2.99,.74,4.25};int k=0;
    for(int n=0;n<900&&d.x<7.9;n++){
     bool j=k<4&&d.x>ends[k]&&d.ground;
     if(j)k++;
     d.Tick(1,0,false,false,j,false);
    }
   }
   if(i==3){To(d,-6.45,2.42);d.Use();To(d,8,2.42);To(d,8,0);}
   d.Use();Assert.IsTrue(d.won);Assert.AreEqual(i,d.route);Assert.AreEqual(0,d.falls);
   Assert.AreEqual(10,d.water+d.spent+d.bank+d.lost,.0001);
   Console.WriteLine("Route "+i+" won, lost "+d.lost+" spent "+d.spent);
  }
 }
 [Test] public void Brace(){
  var a=new Delivery();var b=new Delivery();
  for(int i=0;i<180;i++){
   a.Tick(i<92?1:0,0,true,false,i==33,false);
   b.Tick(i<92?1:0,0,true,i>80,i==33,false);
  }
  Assert.Greater(a.lost,b.lost+1);Assert.AreEqual(0,b.falls);
 }
 [Test] public void Partial(){
  var d=new Delivery{x=8,water=6.99};d.Use();Assert.IsFalse(d.won);Assert.AreEqual(6.99,d.bank);
  d.x=-8;d.Use();Assert.AreEqual(10,d.water);d.x=8;d.Use();Assert.IsTrue(d.won);Assert.AreEqual(7,d.bank);
  d.Reset();Assert.IsFalse(d.won);Assert.AreEqual(0,d.bank);
 }
 [Test] public void VineCost(){
  var d=new Delivery{x=-6.2,z=2.4,water=1.99};d.Use();Assert.IsFalse(d.vine);Assert.IsFalse(d.Floor(0,2.42));
  d.water=2;d.Use();d.Use();Assert.IsTrue(d.vine);Assert.AreEqual(2,d.spent);Assert.IsTrue(d.Floor(0,2.42));
 }
 [Test] public void Recovery(){
  var d=new Delivery();
  for(int i=0;i<240;i++)d.Tick(i<100?1:0,0,false,false,false,false);
  Assert.AreEqual(1,d.falls);Assert.IsTrue(d.ground);Assert.GreaterOrEqual(d.lost,1);Assert.IsTrue(d.Floor(d.x,d.z));
 }
}
