shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 dye : source_color;
uniform float near_scale=1.0;
uniform vec3 upper_axis=vec3(0.,-1.,0.);
uniform bool arm_skin=false;
varying vec3 p;
vec3 bend(vec3 v){
    float t=-v.y;
    vec3 lower=vec3(0.,-1.,0.);
    float w=smoothstep(.81,1.19,t);
    vec3 dir=normalize(mix(lower,normalize(upper_axis),w));
    vec3 pivot=cross(lower,dir);
    float magnification=mix(1.,near_scale,smoothstep(.08,1.,t));
    vec3 radial=vec3(v.x,0.,v.z)*magnification;
    radial+=cross(pivot,radial)+cross(pivot,cross(pivot,radial))/(1.+dot(lower,dir));
    vec3 center=lower*1.86+mix(lower*1.86,upper_axis,w)*(t-1.);
    vec3 result=center+radial;
    result.y/=1.86;
    return result;
}
void vertex(){
    p=VERTEX;
    if(arm_skin){
        vec3 t=normalize(cross(NORMAL,vec3(0.,1.,.001)));
        vec3 b=cross(NORMAL,t);
        VERTEX=bend(p);
        NORMAL=normalize(cross(bend(p+.002*t)-VERTEX,bend(p+.002*b)-VERTEX));
    }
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
    if(skin>.5){
        float fold=p.y+.989+.17*p.x;
        float occlusion=exp(-fold*fold*1250.)*.31*smoothstep(.04,.37,p.z);
        float rim=pow(max(dot(n,normalize(vec3(-.92,.5,.13))),0.),6.);
        float bounce=smoothstep(-.56,-.28,nl);
        c=base*(.16+.18*bounce+.57*smoothstep(-.08,.66,nl)+.11*n.z+grain*.076);
        c*=1.-occlusion-.19*exp(-pow(abs(p.y+.139)*48.,2.));
        c+=vec3(.97,.58,.30)*(.24*rim+.176*pow(gloss,21.));
        c+=vec3(.084,.15,.31)*pow(max(dot(n,normalize(vec3(.91,.35,.17))),0.),5.);
    }
    ALBEDO=c*(.56+.44*smoothstep(0.,.26,n.z));
}
