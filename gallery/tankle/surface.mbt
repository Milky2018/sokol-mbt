///|
/// Shared shading equations. Stage interfaces are the only backend-specific part.
let geometry_vertex =
  #|float3 bx = normalize(axisX.xyz), by = normalize(axisY.xyz), bz = normalize(axisZ.xyz);
  #|float3 basis = bx*point.x + by*point.y + bz*point.z;
  #|float3 n = bx*normalIn.x + by*normalIn.y + bz*normalIn.z;
  #|float3 p = origin.xyz + axisX.xyz*point.x + axisY.xyz*point.y + axisZ.xyz*point.z;
  #|if(point.w > 0.5) {
  #|  float radius = min(0.095,0.32*min(length(axisX.xyz),min(length(axisY.xyz),length(axisZ.xyz))));
  #|  if(point.w>1.5) radius=0.82*min(length(axisX.xyz),min(length(axisY.xyz),length(axisZ.xyz)));
  #|  p += (n-basis)*radius;
  #|} else if(point.w < -1.5) {
  #|  float sway=sin(origin.x*0.57+origin.z*0.39+u[0].w*1.72);
  #|  p+=float3(0.08,0.067,0.036)*(sway*point.z*point.z);
  #|} else if(point.w < -0.5) {
  #|  p -= basis*length(axisY.xyz);
  #|}
  #|float3 d = p-u[0].xyz;
  #|float z = dot(d,u[3].xyz);
  #|float3 lv = p-u[4].xyz;
  #|float3 ls = float3(dot(lv,u[5].xyz),dot(lv,u[6].xyz),dot(lv,u[7].xyz));
  #|float4 clip = float4(dot(d,u[1].xyz),dot(d,u[2].xyz),z-0.12,z);
  #|// Remove whole foreground parts in the chase view, never slices of a
  #|// hollow mesh. The light projection remains intact for the shadow pass.
  #|float coverage=axisY.w;
  #|if(u[7].w>0.0 && origin.y>u[1].w && normalIn.w>=0.0 && origin.w!= -2.0) {
  #|  float3 offset=origin.xyz-u[0].xyz;
  #|  float3 fwd=u[3].xyz;
  #|  float3 right=normalize(u[1].xyz);
  #|  float radius=abs(dot(axisX.xyz,fwd))+abs(dot(axisY.xyz,fwd))+abs(dot(axisZ.xyz,fwd));
  #|  float halfWidth=abs(dot(axisX.xyz,right))+abs(dot(axisY.xyz,right))+abs(dot(axisZ.xyz,right));
  #|  float nearest=dot(offset,fwd)-radius;
  #|  float topClearance=offset.y-abs(axisX.y)-abs(axisY.y)-abs(axisZ.y);
  #|  float clearance=max(nearest-u[7].w,max(topClearance-0.45,abs(dot(offset,right))-halfWidth-3.2));
  #|  coverage*=MIX(1.0,smoothstep(0.0,1.2,clearance),smoothstep(0.0,1.0,origin.y-u[1].w));
  #|  if(coverage<=0.0) clip=float4(0,0,-1,1);
  #|}
  #|float4 lightClip = float4(ls.xy/35.0,(u[4].w-ls.z)/96.0,1.0);
  #|float red=floor(axisX.w/256.0);
  #|float3 albedo=float3(red/255.0,(axisX.w-256.0*red)/255.0,axisZ.w);

///|
let surface_equations =
  #|float3 p = world.xyz;
  #|float3 V = normalize(camera.xyz-p);
  #|float3 N = normalize(norm.xyz);
  #|if(dot(N,V)<0.0) N=-N;
  #|float3 axis = abs(N);
  #|float2 uv = axis.y>max(axis.x,axis.z) ? p.xz : (axis.x>axis.z ? p.zy : p.xy);
  #|float4 grain = SAMPLE(grit,uv*0.23);
  #|float4 wash = SAMPLE(grit,uv*0.039);
  #|float3 T = abs(N.y)>0.95 ? float3(1,0,0) : normalize(cross(float3(0,1,0),N));
  #|float3 B = cross(N,T);
  #|float detail = 1.0-smoothstep(17.0,55.0,world.w);
  #|float bumps = 0.11*detail;
  #|N = normalize(N+((grain.x-0.5)*T+(grain.y-0.5)*B)*bumps);
  #|float3 base = paint.rgb*paint.rgb*(0.68+wash.z*0.50+(grain.z-0.5)*0.55*detail);
  #|float rough = clamp(0.29 + wash.w*0.35 + (grain.w-0.5)*0.28,0.24,0.82);
  #|float metal = 0.56;
  #|if(paint.w<0.0 && paint.w> -0.5) {
  #|  metal=0.01; rough=0.55;
  #|  base*=float3(1.05,1.2,0.94);
  #|}
  #|if(paint.w< -0.5 && paint.w> -1.5) {
  #|  float t=camera.w;
  #|  float2 flow=uv*float2(0.035,0.069)+float2(0.014,0.021)*t;
  #|  float2 swell=float2(sin(uv.y*2.1+uv.x*0.74+t*1.56),cos(uv.x*1.6-uv.y*0.38+t*1.24));
  #|  float2 wave=SAMPLE(grit,flow+swell*0.007).xy+SAMPLE(grit,flow.yx*0.57-float2(0.024*t,0)).xy-float2(1,1);
  #|  N=normalize(N+float3(wave.x,0,wave.y)*(0.04+0.13*detail)+float3(swell.x,0,swell.y)*0.046);
  #|  rough=0.28-0.08*detail; metal=0.03;
  #|}
  #|float3 L = sun.xyz;
  #|float night = smoothstep(0.0,1.0,sun.w);
  #|float works = smoothstep(1.0,2.0,sun.w);
  #|float furnace = lamp.w<0.0 ? 1.0 : 0.0;
  #|float nl = max(0.0,dot(N,L));
  #|float nv = max(0.001,dot(N,V));
  #|float2 st=shadowPos.xy*float2(0.5,-0.5)+float2(0.5,0.5);
  #|float bias=0.00028+0.00065*(1.0-nl);
  #|float shade=0.0;
  #|for(int i=-1;i<=1;i++) for(int j=-1;j<=1;j++){
  #|  float depth = SAMPLE(shadowMap,st+float2(float(i),float(j))/2048.0).r;
  #|  shade+=smoothstep(-0.0004,0.0004,depth-shadowPos.z+bias);
  #|}
  #|float extent=max(abs(shadowPos.x),abs(shadowPos.y));
  #|shade=MIX(shade/9.0,1.0,smoothstep(0.87,0.99,extent));
  #|float3 F0 = MIX(float3(0.04,0.04,0.04),base,metal);
  #|float3 R = reflect(-V,N);
  #|float3 ambient = MIX(float3(0.08,0.055,0.046),float3(0.38,0.54,0.70),N.y*0.5+0.5);
  #|float3 env = MIX(float3(0.11,0.09,0.08),float3(0.48,0.67,0.91),smoothstep(-0.2,0.65,R.y));
  #|float3 color = ambient*base*0.63 + env*(F0+(1.0-F0)*pow(1.0-min(nv,1.0),5.0))*(1.0-rough)*0.58;
  #|for(int j=0;j<3;j++) {
  #|  float3 toLamp = (j==1 ? lamp.xyz : head.xyz)-p;
  #|  float3 light = j==0 ? L : normalize(toLamp);
  #|  float3 radiance = MIX(float3(4.9,3.95,2.84),float3(1.1,1.44,2.16),night)*shade;
  #|  if(j==1) radiance=MIX(float3(0.27,0.87,1.0),float3(1.0,0.48,0.19),works)*MIX(lamp.w,76.0,furnace)/(1.0+dot(toLamp,toLamp));
  #|  if(j==2) radiance=float3(1.0,0.65,0.32)*head.w/(1.0+dot(toLamp,toLamp));
  #|  float3 H = normalize(V+light);
  #|  float nh = clamp(dot(N,H),0.0,1.0);
  #|  float vh = clamp(dot(V,H),0.0,1.0);
  #|  float ndl=max(dot(N,light),0.0);
  #|  float a2 = rough*rough*rough*rough;
  #|  float f = nh*nh*(a2-1.0)+1.0;
  #|  float D = a2/(3.141593*f*f);
  #|  float k = (rough+1.0)*(rough+1.0)/8.0;
  #|  float visibility = 0.25/((nv*(1.0-k)+k)*(ndl*(1.0-k)+k));
  #|  float3 F = F0+(1.0-F0)*pow(1.0-vh,5.0);
  #|  color += radiance*ndl*((1.0-F)*base*(1.0-metal)*0.31831+F*D*visibility);
  #|}
  #|if(paint.w< -0.5 && abs(p.y-mirrorClip.w)<0.12 && N.y>0.8) {
  #|  float2 q=0.5+mirrorClip.xy/mirrorClip.z*float2(0.5,-0.5*SHADOW_Y);
  #|  float2 distortion=N.xz*float2(0.063,0.19);
  #|  float3 bank=SAMPLE(reflected,clamp(q+distortion,0.002,0.998)).rgb;
  #|  float fresnel=pow(1.0-min(nv,1.0),3.0);
  #|  color=MIX(color,bank*float3(0.66,0.91,0.93),0.29+0.51*fresnel);
  #|  float bands=sin(uv.x*4.52+sin(uv.y*2.0+camera.w)+camera.w*0.8)+sin(uv.y*4.3+sin(uv.x*2.7-camera.w));
  #|  color+=float3(0.03,0.17,0.13)*smoothstep(1.5,2.0,bands)*nv*shade*detail;
  #|}
  #|color*=MIX(float3(1,1,1),float3(0.68,0.78,1.0),night);
  #|if(furnace>0.5) {
  #|  float3 q=p-lamp.xyz+float3(4.0,5.0,1.0);
  #|  float2 d=abs(q.xz);
  #|  float edge=max(d.x,d.y)+lamp.w;
  #|  float s=min(d.x,d.y);
  #|  float flame=0.88+0.07*sin(camera.w*2.1+s)+0.05*sin(camera.w*5.7+s*0.5);
  #|  float heat=flame*smoothstep(6.8,10.5,s)/(1.0+0.14*edge*edge+0.21*(q.y-2.5)*(q.y-2.5));
  #|  color=color*float3(0.87,0.78,0.82)+float3(1.0,0.218,0.031)*heat*(base*2.7+0.18);
  #|}
  #|color+=max(paint.w,0.0)*paint.rgb*paint.rgb;
  #|float distanceToEye=length(camera.xyz-p);
  #|float haze = 1.0-exp(-0.000041*distanceToEye*distanceToEye-0.0019*distanceToEye);
  #|float3 mist = MIX(float3(0.048,0.094,0.12),float3(0.43,0.58,0.64),smoothstep(-0.22,0.22,-V.y));
  #|float3 dusk=MIX(float3(0.19,0.071,0.108),float3(0.018,0.026,0.087),smoothstep(-0.08,0.23,-V.y));
  #|float3 smoke=MIX(float3(0.34,0.108,0.041),float3(0.025,0.067,0.086),smoothstep(-0.32,0.24,-V.y));
  #|mist=MIX(MIX(mist,dusk,night),smoke,works);
  #|haze=MIX(haze,1.0-exp(-0.00025*distanceToEye*distanceToEye-0.002*distanceToEye),works);
  #|mist=MIX(mist,MIX(float3(0.085,0.038,0.042),float3(0.038,0.046,0.078),smoothstep(-0.04,0.32,-V.y)),furnace);
  #|color=MIX(color,mist,haze*0.94);
  #|if(paint.w < -2.5) {
  #|  float2 pos=clamp(0.5+mirrorClip.xy/mirrorClip.z*float2(0.5,-0.5*SHADOW_Y),0.002,0.998);
  #|  float3 reflectedLight=paint.w > -3.5 ? SAMPLE(reflected,pos).rgb : SAMPLE(otherGlass,pos).rgb;
  #|  color=reflectedLight*float3(0.84,0.93,1.0)+float3(0.028,0.056,0.087);
  #|} else if(paint.w < -1.5) {
  #|  float2 clouds=V.xz/(0.18+abs(V.y))*0.095;
  #|  float cloud=SAMPLE(grit,clouds+float2(camera.w*0.00055,0)).z;
  #|  float rim=pow(max(dot(-V,L),0.0),9.0);
  #|  float3 sky=MIX(float3(0.66,0.76,0.82),float3(0.085,0.17,0.27),smoothstep(0.0,0.85,-V.y));
  #|  color=sky*(0.61+cloud*0.72)+float3(1.5,0.82,0.44)*rim;
  #|  if(night>0.001){
  #|    float2 tile=-V.xz/max(0.05,1.0-V.y)*208.0;
  #|    float2 cell=floor(tile);
  #|    float seed=sin(dot(cell,float2(23.24,71.11)))*817.491;
  #|    float sparkle=smoothstep(0.988,1.0,seed-floor(seed))*(1.0-smoothstep(0.08,0.24,length(tile-cell-0.5)));
  #|    float3 nightSky=MIX(dusk,float3(0.006,0.008,0.043),smoothstep(0.04,0.58,-V.y));
  #|    float3 moon=normalize(float3(0.87,0.32,-0.47));
  #|    float radius=length(V+moon);
  #|    float disk=1.0-smoothstep(0.096,0.098,radius);
  #|    float crescent=smoothstep(0.082,0.088,length(V+moon+float3(0.014,-0.028,0.006)));
  #|    nightSky+=float3(0.35,0.55,0.95)*(0.07*cloud+0.046*exp(-abs(radius-0.1)*13.0)+sparkle*1.93);
  #|    nightSky=MIX(nightSky,float3(0.05,0.074,0.16)+float3(0.77,1.07,1.37)*crescent,disk);
  #|    color=MIX(color,MIX(nightSky,smoke*(0.63+cloud*0.81),works),night);
  #|  }
  #|}
  #|// Integrate sunlight through the dust between the eye and the first surface.
  #|float3 across=normalize(float3(L.z,0.0,-L.x));
  #|float3 rise=cross(L,across);
  #|float3 ray=float3(dot(V,across)/35.0,SHADOW_Y*dot(V,rise)/35.0,-dot(V,L)/96.0);
  #|float3 start=shadowPos+ray*distanceToEye;
  #|float span=min(distanceToEye,42.0);
  #|float jitter=grain.x;
  #|float scattering=0.0;
  #|for(int k=0;k<12;k++) {
  #|  float t=span*(float(k)+jitter)/12.0;
  #|  float3 at=start-ray*t;
  #|  float depth=SAMPLE(shadowMap,at.xy*float2(0.5,-0.5)+float2(0.5,0.5)).r;
  #|  float visible=smoothstep(-0.003,0.003,depth-at.z);
  #|  float edge=1.0-smoothstep(0.82,0.98,max(abs(at.x),abs(at.y)));
  #|  scattering+=visible*edge*smoothstep(0.0,0.04,at.z);
  #|}
  #|float forwardScatter=0.5+1.8*pow(max(dot(-V,L),0.0),3.0);
  #|color+=MIX(float3(1.0,0.71,0.42),float3(0.035,0.057,0.13),night)*scattering*(span/12.0)*0.0035*forwardScatter;
  #|float4 result=float4(color,world.w);

///|
let metal_defs =
  #|#include <metal_stdlib>
  #|using namespace metal;
  #|#define SHADOW_Y 1.0
  #|#define MIX mix
  #|#define frac fract
  #|#define SAMPLE(tex,uv) tex.sample(s,uv)
  #|struct Vertex {float4 point [[attribute(0)]]; float4 normalIn [[attribute(1)]]; float4 origin [[attribute(2)]]; float4 axisX [[attribute(3)]]; float4 axisY [[attribute(4)]]; float4 axisZ [[attribute(5)]];};
  #|struct Surface {float4 pos [[position]]; float4 world; float4 norm; float4 paint; float3 shadowPos; float4 camera; float4 sun; float4 lamp; float4 head; float4 mirrorClip;};

///|
let hlsl_defs =
  #|#define MIX lerp
  #|#define SHADOW_Y 1.0
  #|#define SAMPLE(tex,uv) tex.Sample(s,uv)
  #|struct Surface {float4 pos:SV_Position; float4 world:TEXCOORD0; float4 norm:TEXCOORD1; float4 paint:TEXCOORD2; float3 shadowPos:TEXCOORD3; float4 camera:TEXCOORD4; float4 sun:TEXCOORD5; float4 lamp:TEXCOORD6; float4 head:TEXCOORD7; float4 mirrorClip:TEXCOORD8;};

///|
let glsl_defs =
  #|#version 410
  #|#define SHADOW_Y -1.0
  #|#define float2 vec2
  #|#define float3 vec3
  #|#define float4 vec4
  #|#define MIX mix
  #|#define frac fract
  #|#define SAMPLE(tex,uv) texture(tex,uv)

///|
let surface_inputs =
  #|float4 world=i.world; float4 norm=i.norm; float4 paint=i.paint; float3 shadowPos=i.shadowPos; float4 camera=i.camera; float4 sun=i.sun; float4 lamp=i.lamp; float4 head=i.head; float4 mirrorClip=i.mirrorClip;

///|
let mirror_vertex =
  #|float distanceToPane=dot(p,u[10].xyz)-u[10].w;
  #|float3 mirrored = p-2.0*distanceToPane*u[10].xyz-u[0].xyz;
  #|float depth = dot(mirrored,u[3].xyz);
  #|float clipHeight = distanceToPane;
  #|clip = float4(dot(mirrored,u[1].xyz),dot(mirrored,u[2].xyz),depth-0.12,depth);

///|
/// Clip the submerged part of each triangle before it can occlude the bank.
let mirror_color =
  #|float facing=max(0.0,dot(normalize(norm.xyz),sun.xyz));
  #|float3 tint=paint.rgb*paint.rgb*(float3(0.27,0.35,0.4)+float3(1.1,0.92,0.68)*facing+max(paint.w,0.0));
  #|float3 indirect=MIX(tint,tint*float3(0.34,0.52,0.93),sun.w*max(0.0,1.0-paint.w));
  #|float3 haze=MIX(float3(0.46,0.59,0.68),float3(0.1,0.05,0.12),sun.w);
  #|float4 result=float4(MIX(indirect,haze,smoothstep(22.0,85.0,mirrorClip.z)),1.0);

///|
fn scene_sources(pass : GeometryPass) -> (String, String) {
  let shadow = pass is Shadow
  let vertex = if pass is Reflection {
    geometry_vertex + "\n" + mirror_vertex
  } else if shadow {
    geometry_vertex + "\ncoverage=axisY.w; float clipHeight=0.0;\n"
  } else {
    geometry_vertex + "\nfloat clipHeight=u[2].w;\n"
  }
  let clip = if shadow { "lightClip" } else { "clip" }
  // One stable pixel mask for the whole assembly, even where parts overlap.
  let drop = match @gfx.query_backend() {
    MetalMacos | MetalSimulator | MetalIos => "discard_fragment()"
    _ => "discard"
  }
  let mask = "if(norm.w<1.0 && norm.w<=frac(52.982*frac(dot(pixelXY,float2(0.06711056,0.00583715))))) " +
    drop +
    ";\n"
  let body = if shadow {
    mask + "float4 result=float4(shadowPos.z,0.0,0.0,1.0);"
  } else if pass is Reflection {
    mask +
    "if(mirrorClip.w<=0.025 || paint.w< -0.5) " +
    drop +
    ";\n" +
    mirror_color
  } else {
    mask + surface_equations
  }
  let assign = "o.pos=" +
    clip +
    "; o.world=float4(p,z); o.norm=float4(n,coverage); o.paint=float4(albedo,origin.w); o.shadowPos=lightClip.xyz; o.camera=u[0]; o.sun=float4(u[7].xyz,u[5].w); o.lamp=u[8]; o.head=u[9]; o.mirrorClip=float4(clip.xy,clip.w,clipHeight); return o;}"
  match @gfx.query_backend() {
    MetalMacos | MetalSimulator | MetalIos => {
      let vs = metal_defs +
        "\nvertex Surface vs_main(Vertex i [[stage_in]], constant float4 *u [[buffer(0)]]){ float4 point=i.point, normalIn=i.normalIn, origin=i.origin, axisX=i.axisX, axisY=i.axisY, axisZ=i.axisZ;\n" +
        vertex +
        "\nSurface o;" +
        assign
      let args = if pass is (Shadow | Reflection) {
        ""
      } else {
        ",texture2d<float> shadowMap [[texture(0)]], texture2d<float> grit [[texture(1)]], texture2d<float> reflected [[texture(2)]],texture2d<float> otherGlass [[texture(3)]], sampler s [[sampler(0)]]"
      }
      (
        vs,
        metal_defs +
        "\nfragment float4 fs_main(Surface i [[stage_in]]" +
        args +
        "){ float2 pixelXY=i.pos.xy; " +
        surface_inputs +
        "\n" +
        body +
        "\nreturn result;}",
      )
    }
    D3d11 => {
      let vs = hlsl_defs +
        "\ncbuffer Camera:register(b0){float4 u[11];}; Surface main(float4 point:TEXCOORD0,float4 normalIn:TEXCOORD1,float4 origin:TEXCOORD2,float4 axisX:TEXCOORD3,float4 axisY:TEXCOORD4,float4 axisZ:TEXCOORD5){\n" +
        vertex +
        "\nSurface o;" +
        assign
      let args = if pass is (Shadow | Reflection) {
        ""
      } else {
        "Texture2D shadowMap:register(t0); Texture2D grit:register(t1); Texture2D reflected:register(t2); Texture2D otherGlass:register(t3); SamplerState s:register(s0);"
      }
      (
        vs,
        hlsl_defs +
        "\n" +
        args +
        "float4 main(Surface i):SV_Target0{float2 pixelXY=i.pos.xy;" +
        surface_inputs +
        "\n" +
        body +
        "\nreturn result;}",
      )
    }
    _ => {
      let varyings = "float4 world; float4 norm; float4 paint; float3 shadowPos; float4 camera; float4 sun; float4 lamp; float4 head; float4 mirrorClip;};"
      let vs = glsl_defs +
        "\nlayout(location=0) in vec4 point;layout(location=1) in vec4 normalIn;layout(location=2) in vec4 origin;layout(location=3) in vec4 axisX;layout(location=4) in vec4 axisY;layout(location=5) in vec4 axisZ;uniform vec4 u[11];out Data {" +
        varyings +
        "void main(){\n" +
        vertex +
        "\ngl_Position=" +
        clip +
        ";gl_Position.z=gl_Position.z*2.0-gl_Position.w;world=vec4(p,z);norm=float4(n,coverage);paint=vec4(albedo,origin.w);shadowPos=lightClip.xyz;shadowPos.y*=-1.0;camera=u[0];sun=float4(u[7].xyz,u[5].w);lamp=u[8];head=u[9]; mirrorClip=vec4(clip.xy,clip.w,clipHeight);}"
      (
        vs,
        glsl_defs +
        "\nin Data {" +
        varyings +
        "uniform sampler2D shadowMap;uniform sampler2D grit;uniform sampler2D reflected;uniform sampler2D otherGlass;out vec4 outColor;void main(){float2 pixelXY=gl_FragCoord.xy;\n" +
        body +
        "\noutColor=result;}",
      )
    }
  }
}
