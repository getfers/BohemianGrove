using System.Collections.Generic;
using UnityEngine;
using static UnityEngine.Mathf;
using K=InteractiveProp.Kind;

public sealed partial class SetBuilder
{
    public readonly Transform root;
    public readonly Dictionary<string,InteractiveProp> props=new Dictionary<string,InteractiveProp>();
    readonly Dictionary<int,Material> palette=new Dictionary<int,Material>();
    readonly List<Mesh> custom=new List<Mesh>();
    readonly Shader shader;
    readonly Soundstage audio;
    readonly StealthAndHiding stealth;
    readonly FearsDialogueManager book;
    public Transform friend,car;
    public readonly List<Transform> carDoors=new List<Transform>();
    public const float Floor=3.0f;
    const int black=0x17151a, wood=0x683e28, milk=0xede0c1, red=0x862d22, fire=0xff8430;
    public static Vector3 V(float x,float y,float z)=>new Vector3(x,y,z);
    static Color C(int c)=>new Color32((byte)(c>>16),(byte)(c>>8),(byte)c,255);

    public SetBuilder(Soundstage sound,StealthAndHiding hiding,FearsDialogueManager story)
    {
        root=new GameObject("Monte Rio").transform;
        shader=Resources.Load<Shader>("Surface");
        audio=sound; stealth=hiding; book=story;
    }
    public void Clear()
    {
        if(root) {
            root.gameObject.SetActive(false);
            Object.Destroy(root.gameObject);
        }
        foreach(var m in palette.Values) Object.Destroy(m);
        foreach(var mesh in custom) Object.Destroy(mesh);
    }
    Transform Group(string name,Vector3 pos,Transform parent=null)
    {
        var t=new GameObject(name).transform;
        t.SetParent(parent?parent:root,false);
        t.localPosition=pos;
        return t;
    }
    Material Paint(int c,bool glow=false,bool water=false)
    {
        int key=c+(glow?1<<24:0)+(water?1<<25:0);
        if(palette.TryGetValue(key,out var mat)) return mat;
        mat=new Material(shader);
        mat.color=C(c);
        mat.SetFloat("_Glow",glow?1.3f:0);
        mat.SetFloat("_Rough",glow?0:.62f);
        mat.SetFloat("_Water",water?1:0);
        mat.enableInstancing=true;
        return palette[key]=mat;
    }
    Transform Form(PrimitiveType kind,Vector3 p,Vector3 size,int color,Transform parent,bool solid,bool glow)
    {
        var o=GameObject.CreatePrimitive(kind);
        o.transform.SetParent(parent?parent:root,false);
        o.transform.localPosition=p;
        o.transform.localScale=size;
        if(!solid) {
            var collider=o.GetComponent<Collider>();
            collider.enabled=false;
            Object.Destroy(collider);
        }
        o.GetComponent<Renderer>().sharedMaterial=Paint(color,glow);
        return o.transform;
    }
    Transform Box(Vector3 p,Vector3 s,int c,Transform parent=null,bool solid=false,bool glow=false)=>
        Form(PrimitiveType.Cube,p,s,c,parent,solid,glow);
    Transform Ball(Vector3 p,Vector3 s,int c,Transform parent=null,bool glow=false)=>
        Form(PrimitiveType.Sphere,p,s,c,parent,false,glow);
    Transform Disc(Vector3 p,float diameter,float height,int c,Transform parent=null,bool glow=false)=>
        Form(PrimitiveType.Cylinder,p,V(diameter,height*.5f,diameter),c,parent,false,glow);

    // Flat shaded elliptical frusta for fabric, stone, faces and lampshades.
    Transform Taper(Vector3 basePos,float h,float w,float top,float depth,int c,Transform parent,int n=9,bool glow=false)
    {
        var verts=new List<Vector3>();
        var indices=new List<int>();
        for(int j=0;j<n;j++) {
            float a=2*PI*j/n,b=2*PI*(j+1)/n;
            var u=V(Cos(a),0,Sin(a)*depth);
            var v=V(Cos(b),0,Sin(b)*depth);
            var up=Vector3.up*h;
            int k=verts.Count;
            verts.AddRange(new[]{u*w,up+u*top,up+v*top,v*w,up,up+v*top,up+u*top,Vector3.zero,u*w,v*w});
            foreach(var ix in new[]{0,1,2,2,3,0,4,5,6,7,8,9}) indices.Add(k+ix);
        }
        var t=Group("Facets",basePos,parent);
        Attach(t,verts,indices,Paint(c,glow));
        return t;
    }
    void Attach(Transform t,List<Vector3> v,List<int> tri,Material mat)
    {
        var mesh=new Mesh();
        mesh.SetVertices(v); mesh.SetTriangles(tri,0);
        mesh.RecalculateNormals(); mesh.RecalculateBounds();
        custom.Add(mesh);
        t.gameObject.AddComponent<MeshFilter>().sharedMesh=mesh;
        t.gameObject.AddComponent<MeshRenderer>().sharedMaterial=mat;
    }
    Light Lamp(Vector3 p,int c,float range,float power,Transform parent=null,LightType type=LightType.Point)
    {
        var l=Group("Light",p,parent).gameObject.AddComponent<Light>();
        l.type=type; l.range=range; l.intensity=power; l.color=C(c);
        return l;
    }
    void Sky(int fog,int ambient,float density)
    {
        RenderSettings.fog=true;
        RenderSettings.fogMode=FogMode.ExponentialSquared;
        RenderSettings.fogDensity=density;
        RenderSettings.fogColor=C(fog);
        RenderSettings.ambientMode=UnityEngine.Rendering.AmbientMode.Flat;
        RenderSettings.ambientLight=C(ambient);
        var moon=Lamp(Vector3.up*30,0xadc4ed,1,.26f,null,LightType.Directional);
        moon.transform.rotation=Quaternion.Euler(54,125,0);
    }
    InteractiveProp Prop(string key,Transform t,K kind=K.Inspect,int uses=1)
    {
        t.name=key;
        var item=t.gameObject.AddComponent<InteractiveProp>();
        item.key=key; item.type=kind; item.uses=uses;
        props.Add(key,item);
        return item;
    }
    void Label(string s,Vector3 p,float width,int ink,Transform parent=null)
    {
        var t=Group("Print",p,parent);
        var text=t.gameObject.AddComponent<TextMesh>();
        text.font=Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
        text.GetComponent<Renderer>().sharedMaterial=text.font.material;
        text.anchor=TextAnchor.MiddleCenter; text.alignment=TextAlignment.Center;
        text.color=C(ink); text.fontSize=64; text.characterSize=width*1.6f/Max(1,s.Length);
        text.text=s;
    }
    public Transform Person(Vector3 p,float yaw,bool hood=false,bool suit=false,bool sneakers=false,Transform parent=null)
    {
        var t=Group(hood?"Cowl":suit?"Visitor":"Marcus",p,parent);
        t.localRotation=Quaternion.Euler(0,yaw,0);
        int coat=hood?0x282129:suit?0x101017:0x345054;
        int skin=suit?0x80584a:0xbf8261;
        foreach(int i in new[]{-1,1}) {
            Box(V(i*.119f,.47f,0),V(.174f,.86f,.21f),suit?black:0x323445,t);
            Box(V(i*.119f,.069f,-.054f),V(.19f,.126f,.335f),sneakers?milk:black,t);
            Box(V(i*.285f,1.128f,0),V(.151f,.63f,.226f),coat,t).localEulerAngles=V(-9,0,i*6);
            Ball(V(i*.31f,.814f,-.06f),V(.117f,.188f,.14f),hood?black:skin,t);
        }
        Taper(V(0,.82f,0),.64f,.226f,.31f,.57f,coat,t);
        if(hood) {
            Taper(V(0,.135f,0),1.25f,.412f,.264f,.76f,coat,t);
            Taper(V(0,1.32f,0),.34f,.364f,.211f,.82f,coat,t);
            Taper(V(0,1.62f,0),.32f,.22f,.04f,1,coat,t);
            Ball(V(0,1.608f,-.165f),V(.299f,.382f,.14f),0x08070b,t);
            Taper(V(0,1,0),.041f,.315f,.312f,.785f,0x967448,t);
        } else {
            Disc(V(0,1.485f,0),.156f,.164f,skin,t);
            Taper(V(0,1.49f,-.024f),.185f,.095f,.151f,1.1f,skin,t,12);
            Taper(V(0,1.674f,-.024f),.129f,.151f,.117f,1.1f,skin,t,12);
            Ball(V(0,1.79f,.002f),V(.33f,.175f,.37f),0x281e1b,t);
            for(int j=-1;j<=1;j++) Ball(V(j*.085f,1.754f+.023f*j,-.124f),V(.135f,.092f,.131f),0x32221b,t);
            foreach(int i in new[]{-1,1}) {
                Ball(V(i*.145f,1.62f,0),V(.046f,.084f,.064f),skin,t);
                Ball(V(i*.059f,1.65f,-.164f),V(.06f,.022f,.022f),0xbdae98,t);
                Ball(V(i*.059f,1.65f,-.175f),V(.021f,.024f,.012f),black,t);
                Box(V(i*.06f,1.686f,-.169f),V(.078f,.014f,.02f),0x392722,t).localEulerAngles=V(0,0,i*7);
                Box(V(i*.065f,1.414f,-.168f),V(.079f,.164f,.042f),suit?milk:0x547176,t).localEulerAngles=V(0,0,-i*35);
            }
            Ball(V(0,1.61f,-.179f),V(.044f,.078f,.044f),skin,t);
            Box(V(0,1.553f,-.153f),V(.088f,.011f,.023f),0x703931,t);
            for(int j=0;j<4;j++) Ball(V(0,1.28f-.11f*j,-.17f),Vector3.one*.022f,milk,t);
        }
        return t;
    }
    public Transform Vehicle(Vector3 p,float yaw,bool suv)
    {
        var t=Group(suv?"Convoy":"Sedan",p);
        t.localEulerAngles=V(0,yaw,0);
        Box(V(0,.63f,0),V(1.94f,.7f,4.87f),0x12141a,t);
        Box(V(0,1.19f,suv?-.42f:0),V(1.78f,suv?.87f:.58f,suv?3.53f:2.7f),0x222836,t);
        Box(V(0,suv?1.66f:1.51f,suv?-.42f:0),V(1.86f,.1f,suv?3.62f:2.74f),black,t);
        if(!suv) {
            foreach(int side in new[]{-1,1}) {
                var hinge=Group("Passenger door",V(1.01f,0,side*1.37f),t);
                carDoors.Add(hinge);
                Box(V(0,.676f,-side*.632f),V(.089f,.67f,1.254f),0x191b21,hinge);
                Box(V(0,1.247f,-side*.632f),V(.056f,.489f,1.251f),0x313743,hinge);
                Box(V(.068f,.878f,-side*1.02f),V(.042f,.048f,.225f),0xa89778,hinge);
            }
        }
        foreach(int i in new[]{-1,1}) {
            Box(V(.94f*i,.91f,0),V(.08f,.052f,4.8f),0x8c8984,t);
            Box(V(.89f*i,1.26f,0),V(.06f,.63f,.15f),black,t);
            Box(V(.64f*i,.74f,2.44f),V(.51f,.18f,.04f),suv?milk:0x51515a,t,false,suv);
            if(suv) Lamp(V(.64f*i,.74f,2.55f),milk,17,3,t,LightType.Spot).spotAngle=52;
            foreach(int j in new[]{-1,1}) {
                Disc(V(.94f*i,.372f,1.55f*j),.744f,.24f,black,t).localEulerAngles=V(0,0,90);
                Disc(V(1.07f*i,.372f,1.55f*j),.4f,.02f,0x635f5d,t).localEulerAngles=V(0,0,90);
            }
        }
        return t;
    }
}
