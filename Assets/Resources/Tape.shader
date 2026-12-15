Shader "LastRefill/Tape" {
Properties { _MainTex("Source",2D)="white"{} }
SubShader {
    Cull Off ZWrite Off ZTest Always
    Pass {
        CGPROGRAM
        #pragma vertex vert_img
        #pragma fragment frag
        #pragma target 3.0
        #include "UnityCG.cginc"
        sampler2D _MainTex;
        float4 _Tape;
        float hash(float2 p) {
            float3 q=frac(p.xyx*.1031);
            q+=dot(q,q.yzx+33.33);
            return frac((q.x+q.y)*q.z);
        }
        half4 frag(v2f_img i):SV_Target {
            float k=_Tape.x, fear=_Tape.y, t=_Tape.z;
            float2 uv=i.uv;
            float2 d=uv-.5;
            float2 raster=float2(round(340*_Tape.w),340);
            float frame=floor(t*24);
            float band=smoothstep(.954,1.,frac(uv.y*.97-t*.14));
            uv+=d*dot(d,d)*.05*k;
            uv.x+=k*((hash(float2(floor(uv.y*340),frame))-.5)*.0018+
                band*(.002+fear*.022)*sin(uv.y*140+t*8)+fear*.002*sin(uv.y*31+t*6));
            uv=lerp(uv,(floor(uv*raster)+.5)/raster,k);
            float2 shift=float2(k*(.0012+fear*.004+dot(d,d)*.003),0);
            half3 col=tex2D(_MainTex,uv).rgb;
            col.r=tex2D(_MainTex,uv+shift).r;
            col.b=tex2D(_MainTex,uv-shift).b;
            float grain=hash(floor(i.uv*raster*1.6)+frame*7.7)-.5;
            col=lerp(col,col*half3(1.05,1,.91)+.012,k);
            col*=1-k*(.065+.065*cos(i.uv.y*2136.28));
            col+=grain*k*(.084+band*.06+fear*.045);
            col*=saturate(1-k*dot(d,d)*(1.36+fear*.38));
            return half4(col,1);
        }
        ENDCG
    }
}
}
