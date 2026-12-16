Shader "LastRefill/Plume" {
 Properties { _BaseMap("Ember",2D)="white"{} _Smoke("Smoke",Float)=0 }
 SubShader{
 Tags {"Queue"="Transparent" "RenderPipeline"="UniversalPipeline" "RenderType"="Transparent"}
 Pass{
 Cull Off Blend SrcAlpha OneMinusSrcAlpha ZWrite Off
 HLSLPROGRAM
 #pragma vertex VS
 #pragma fragment PS
 #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
 TEXTURE2D(_BaseMap);SAMPLER(sampler_BaseMap);
 float _Smoke;
 struct Vertex{float4 p:SV_POSITION;float2 uv:TEXCOORD0;};
 Vertex VS(float3 pos:POSITION,float2 uv:TEXCOORD0){Vertex o;o.p=TransformObjectToHClip(pos);o.uv=uv;return o;}
 half4 PS(Vertex i):SV_Target{
    float h=i.uv.y;
    float t=_Time.y*lerp(.57,.08,_Smoke);
    float2 uv=i.uv*float2(.78,1.22)-float2(0,t);
    float f=SAMPLE_TEXTURE2D(_BaseMap,sampler_BaseMap,uv).r;
    float g=SAMPLE_TEXTURE2D(_BaseMap,sampler_BaseMap,uv*1.83+float2(t*.3,t*.48)).g;
    float d=abs(i.uv.x-.5+.13*h*sin(t*9-h*5)+.19*(f-.4));
    if(_Smoke>.5)return half4(lerp(float3(.64,.29,.12),float3(.22,.24,.31),saturate(h*3)),(1-smoothstep(.02,.07+.43*h,d))*sin(h*3.14)*(.31+f)*.48);
    float shape=.39*(1-h)-d+.46*(f+g-.65);
    return half4(1,.18+.66*saturate(shape*3),.045+.37*saturate(shape*3),smoothstep(.0,.13,shape)*smoothstep(0,.15,h)*(1-smoothstep(.54,.96,h)));
 }
 ENDHLSL
 }
 }
}
