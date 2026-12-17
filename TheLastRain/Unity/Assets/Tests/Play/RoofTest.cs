using System.Collections;
using NUnit.Framework;
using UnityEngine;
using UnityEngine.TestTools;
public class RoofTest{
 [UnityTest] public IEnumerator DeliveryScene(){
  var b=Object.FindObjectOfType<Bellweather>();
  if(!b)b=new GameObject("Test world").AddComponent<Bellweather>();
  yield return null;
  Assert.IsNotNull(GameObject.Find("Pip | Blender poses/vessel"));
  Assert.IsNotNull(GameObject.Find("Free surface"));
  Assert.IsTrue(Camera.main.orthographic);
  b.sim.x=-6.3;b.sim.z=2.4;b.sim.Use();
  b.SendMessage("DrawWorld");yield return null;
  Assert.IsTrue(b.transform.Find("vine").gameObject.activeSelf);
  b.sim.x=8;b.sim.z=0;b.sim.Use();b.SendMessage("DrawWorld");
  Assert.IsTrue(b.transform.Find("garden").gameObject.activeSelf);
  b.SendMessage("Restart");yield return null;
  Assert.IsFalse(b.transform.Find("vine").gameObject.activeSelf);
  Assert.IsFalse(b.transform.Find("garden").gameObject.activeSelf);
 }
}
