Shader "LastRefill/Scanned"
{
 Properties {
    _BaseMap("Photograph",2D)="white"{}
    _BaseColor("Tint",Color)=(1,1,1,1)
    _Metallic("Metallic",Float)=0
    _Smoothness("Smoothness",Float)=0
    _Glow("Emission",Float)=0
    _Mode("Projection",Float)=0
    _Scale("Tiles per metre",Float)=.65
    _Cutoff("Cutoff",Float)=.36
 }
 SubShader {
 Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" }
 Pass {
 Tags {"LightMode"="UniversalForward"}
 Cull Off
 HLSLPROGRAM
 #pragma vertex VS
 #pragma fragment PS
 #pragma multi_compile_fog
 #pragma multi_compile_instancing
 #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE
 #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
 #pragma multi_compile_fragment _ _ADDITIONAL_LIGHT_SHADOWS
 #pragma multi_compile_fragment _ _SHADOWS_SOFT
 #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
 #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
 TEXTURE2D(_BaseMap); SAMPLER(sampler_BaseMap);
 CBUFFER_START(UnityPerMaterial)
 float4 _BaseColor;
 float _Mode,_Glow,_Scale,_Smoothness,_Metallic,_Cutoff;
 CBUFFER_END
 float4 _NightAmbient;
 struct Attributes { float3 pos:POSITION; float3 normal:NORMAL; float2 uv:TEXCOORD0; UNITY_VERTEX_INPUT_INSTANCE_ID };
 struct Out {float4 pos:SV_POSITION; float3 ws:TEXCOORD0; float3 n:TEXCOORD1; float2 uv:TEXCOORD2; float3 local:TEXCOORD3; float fog:TEXCOORD4; UNITY_VERTEX_INPUT_INSTANCE_ID};
 Out VS(Attributes a){
    UNITY_SETUP_INSTANCE_ID(a);
    Out o; UNITY_TRANSFER_INSTANCE_ID(a,o);
    o.ws=TransformObjectToWorld(a.pos);o.pos=TransformWorldToHClip(o.ws);
    o.n=TransformObjectToWorldNormal(a.normal);
    o.uv=a.uv;o.local=a.pos;o.fog=ComputeFogFactor(o.pos.z);return o;
 }
 float3 diffuse(Light l,float3 n){
    return l.color*l.distanceAttenuation*l.shadowAttenuation*(.07+.93*saturate(dot(n,l.direction)));
 }
 half4 PS(Out i):SV_Target{
    UNITY_SETUP_INSTANCE_ID(i);
    float3 n=normalize(i.n),an=abs(n);
    float2 proj=an.y>.6?i.ws.xz:(an.x>an.z?i.ws.zy:i.ws.xy);
    float2 uv=_Mode==0||_Mode==2||_Mode==4?proj*_Scale:i.uv;
    float wave=0;
    if(_Mode==2){
        float2 flow=uv+float2(.013,.029)*_Time.y;
        wave=SAMPLE_TEXTURE2D(_BaseMap,sampler_BaseMap,flow).r;
        uv+=.066*wave+float2(.022,-.006)*_Time.y;
    }
    half4 tex=SAMPLE_TEXTURE2D(_BaseMap,sampler_BaseMap,uv);
    clip(tex.a-_Cutoff);
    float3 c=tex.rgb*_BaseColor.rgb;
    if(_Mode==4){
        float2 diamond=frac(float2(uv.x+uv.y,uv.x-uv.y));
        clip(.067-min(diamond.x,diamond.y));
    }
    if(_Mode==3&&i.local.z<-.018 && i.local.y<1.53){
        float x=abs(i.local.x),width=(i.local.y-1.10)*.29;
        if(x<width&&x>.022)c=tex.rgb*.36+.25;
    }
    if(_Mode==5)return half4(0,0,0,1);
    float3 illumination=_NightAmbient.rgb+diffuse(GetMainLight(TransformWorldToShadowCoord(i.ws)),n);
    #ifdef _ADDITIONAL_LIGHTS
        uint count=GetAdditionalLightsCount();
        for(uint k=0;k<count;k++){
            Light l=GetAdditionalLight(k,i.ws,half4(1,1,1,1));
            illumination+=diffuse(l,n);
        }
    #endif
    float3 lit=c*(illumination+_Glow);
    if(_Mode==6||_Mode==3){
        float3 v=normalize(_WorldSpaceCameraPos-i.ws);
        float edge=pow(1-saturate(abs(dot(n,v))),3);
        lit+=float3(.88,.52,.21)*edge*min(.24,illumination.r*.23);
    }
    if(_Mode==2){
        float spread=exp(-abs(i.ws.x+wave*3-1.)*.65);
        lit+=float3(1,.35,.085)*spread*saturate((wave+tex.r)*1.39-.35);
    }
    return half4(MixFog(lit,i.fog),1);
 }
 ENDHLSL
 }
 UsePass "Universal Render Pipeline/Lit/ShadowCaster"
 }
}
