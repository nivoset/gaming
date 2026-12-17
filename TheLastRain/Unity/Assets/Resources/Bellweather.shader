Shader "Bellweather/Ink" {
 Properties { _Lit ("Cel", Float) = 0 }
 SubShader {
  Tags {"RenderType"="Opaque"}
  Pass {
   Cull Off
   CGPROGRAM
   #pragma vertex vert
   #pragma fragment frag
   #include "UnityCG.cginc"
   float _Lit;
   struct V {float4 p:POSITION; float3 n:NORMAL; float4 c:COLOR;};
   struct O {float4 p:SV_POSITION; float4 c:COLOR; float3 n:TEXCOORD0;};
   O vert(V v){O o;o.p=UnityObjectToClipPos(v.p);o.n=UnityObjectToWorldNormal(v.n);o.c=v.c;return o;}
   fixed4 frag(O i):SV_Target{
    float light=dot(normalize(i.n),normalize(float3(.4,-.8,.4)));
    float level=light>.63?1.16:light>.1?1:.74;
    return fixed4(i.c.rgb*lerp(1,level,_Lit),1);
   }
   ENDCG
  }
 }
}
