shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 dye : source_color;
uniform float near_scale=1.0;
varying vec3 p;
void vertex(){
    p=VERTEX;
    float along=clamp(-p.y,0.,1.);
    float factor=mix(1.,near_scale,along);
    VERTEX.xz*=factor;
    NORMAL.y=NORMAL.y*factor+(near_scale-1.)*dot(NORMAL.xz,p.xz);
}
float hash(vec3 q){
    q=fract(q*vec3(.1031,.11369,.13787));
    q+=dot(q,q.yzx+19.19);
    return fract((q.x+q.y)*q.z);
}
void fragment(){
    vec3 n=normalize(NORMAL);
    if(n.z<0.)n=-n;
    float skin=step(.95,COLOR.a);
    float grain=hash(floor(p*90.))-.5;
    vec3 l=normalize(vec3(-.45,.81,.48));
    vec3 h=normalize(vec3(-.35,.48,.83));
    float nl=dot(n,l);
    float gloss=max(0.,dot(n,h)+grain*.038);
    vec3 base=mix(COLOR.rgb,dye,1.-step(.1,COLOR.a));
    float valley=1.-.21*exp(-pow(abs((p.y+.56)*12.),2.));
    vec3 c=base*(.26+.58*max(0.,nl)+.24*n.z+grain*.07)*valley;
    c+=vec3(1.,.78,.54)*(.31*pow(gloss,32.)+.45*pow(gloss,115.))*(1.-skin*.85);
    c+=vec3(.11,.35,.79)*pow(max(dot(n,normalize(vec3(.92,.31,.18))),0.),8.)*.67;
    c+=vec3(.92,.45,.19)*pow(max(dot(n,normalize(vec3(-.79,.62,.02))),0.),9.)*.68;
    ALBEDO=c*(.56+.44*smoothstep(0.,.26,n.z));
}
