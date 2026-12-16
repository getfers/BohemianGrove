Shader "LastRefill/Tape"
{
 SubShader {
 Tags { "RenderPipeline"="UniversalPipeline" }
 Pass {
 ZWrite Off ZTest Always Cull Off
 HLSLPROGRAM
 #pragma vertex Vert
 #pragma fragment Fragment
 #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
 #include "Packages/com.unity.render-pipelines.core/Runtime/Utilities/Blit.hlsl"
 float _TapeLevel, _TapeFear;
 float3 sampleTape(float2 uv){return SAMPLE_TEXTURE2D_X(_BlitTexture,sampler_LinearClamp,uv).rgb;}
 half4 Fragment(Varyings input):SV_Target{
    float2 uv=input.texcoord, d=uv-.5;
    float r=dot(d,d);
    float2 shift=d*(.005*r+.00052+.0017*_TapeFear);
    float3 c=sampleTape(uv);
    float3 tape=float3(sampleTape(uv+shift).r,c.g,sampleTape(uv-shift).b);
    tape=lerp(tape,sampleTape(uv+float2(.0013,0)),.18);
    float2 pixel=floor(uv*float2(1280,720));
    float grain=frac(52.982*frac(dot(pixel,float2(.06711056,.00583715))+.13*floor(_Time.y*24)))-.5;
    tape=tape*(1.04-.45*smoothstep(.04,.55,r)-.015*sin(uv.y*2130))-.009;
    tape+=grain*(.046+.027*_TapeFear);
    return half4(lerp(c,tape,_TapeLevel),1);
 }
 ENDHLSL
 }
 }
}
