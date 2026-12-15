Shader "LastRefill/Surface" {
Properties {
    _Color("Pigment",Color)=(1,1,1,1)
    _Rough("Grain",Float)=0.3
    _Glow("Glow",Float)=0
    _Water("Lake",Float)=0
}
SubShader {
    Tags { "RenderType"="Opaque" }
    CGPROGRAM
    #pragma surface surf Lambert fullforwardshadows addshadow
    #pragma target 3.0
    struct Input { float3 worldPos; };
    half4 _Color;
    half _Glow, _Rough, _Water;
    float speck(float3 p) {
        p=frac(p*.1031);
        p+=dot(p,p.yzx+33.33);
        return frac((p.x+p.y)*p.z);
    }
    void surf(Input i,inout SurfaceOutput o) {
        float3 p=i.worldPos;
        float f=speck(floor(p*float3(14,6,14)))*.65+speck(floor(p*3))*.35;
        o.Albedo=_Color.rgb*(1+_Rough*(f-.5));
        o.Emission=_Color.rgb*_Glow;
        if(_Water>.5) {
            float ripples=sin(p.z*18+_Time.y*2+sin(p.x*3+_Time.y)+f*3);
            float x=p.x+sin(p.z*5+_Time.y)*1.25;
            float reflection=saturate(1-abs(x)*.122)*saturate(.27+ripples*.66);
            o.Emission+=half3(.82,.28,.05)*reflection+half3(.023,.045,.059)*(ripples+1);
        }
    }
    ENDCG
}
Fallback "Diffuse"
}
