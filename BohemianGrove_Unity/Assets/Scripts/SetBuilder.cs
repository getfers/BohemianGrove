using System.Collections.Generic;
using UnityEngine;
using static UnityEngine.Mathf;
using K=InteractiveProp.Kind;

public sealed partial class SetBuilder
{
    public readonly Transform root;
    public readonly Dictionary<string,InteractiveProp> props=new Dictionary<string,InteractiveProp>();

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
        foreach(var m in surfaces.Values) Object.Destroy(m);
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
        if(water)return Photo("metal_plate",0x344c65,2,.48f);
        if(c==red&&!glow)return Photo("leather_white",0x91352c,0,1.12f);
        if(glow)return Photo("",c,1,1,1.3f);
        string name=c switch {
            0x554435 or 0x2d3529 or 0x403529 or 0x3f4939=>"forest_ground_04",
            0x71533d=>"forrest_ground_03",
            0x5b4b42 or 0x545365=>"dark_brick_wall",
            0x231e27=>"denim_fabric",
            0x8c5634 or 0xca9353=>"burned_ground_01",
            0x817767 or 0x53553a or 0x665b4c=>"mossy_rock",
            0x292a30 or 0x484348=>"asphalt_02",
            0x553229 or 0x967555=>"plywood",
            0x845641 or 0x845c3e or 0x90725d or 0x683e28=>"dark_wooden_planks",
            0x856353 or 0xa48a69 or 0x96785c or 0x83705e=>"decrepit_wallpaper",
            0x574034 or 0x76513a or red=>"leather_white",
            0x523328=>"metasequoia_bark",
            0x665145=>"concrete_floor_worn_001",
            0x17151a or 0x988a71 or 0xadb3af=>"rusty_metal_grid",
            _=>"grey_plaster"
        };
        return Photo(name,c,0,.68f);
    }
    readonly Dictionary<string,Material> surfaces=new Dictionary<string,Material>();
    Material Photo(string id,int tint,int mode=1,float scale=1,float glow=0)
    {
        string key=id+":"+tint+":"+mode+":"+scale+":"+glow;
        if(surfaces.TryGetValue(key,out var mat))return mat;
        mat=new Material(shader){enableInstancing=true};
        if(id!=""){
            var tex=Resources.Load<Texture2D>("Photos/"+id);
            if(!tex)throw new System.Exception("Missing photograph "+id);
            mat.SetTexture("_BaseMap",tex);
        }
        var color=C(tint);
        if((mode==0||mode==2)&&tint!=red)color=Color.Lerp(color,Color.white,.29f)*1.46f;
        mat.SetColor("_BaseColor",color);
        mat.SetFloat("_Glow",glow);mat.SetFloat("_Mode",mode);mat.SetFloat("_Scale",scale);
        mat.SetFloat("_Metallic",0);mat.SetFloat("_Smoothness",0);
        return surfaces[key]=mat;
    }
    void Finish(Transform t,string name,int tint=0xffffff,float scale=1)
    {
        t.GetComponent<Renderer>().sharedMaterial=Photo(name,tint,0,scale);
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

    // Facets on the stone monument and light fixtures.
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
        l.type=type; l.range=range; l.intensity=power*(type==LightType.Directional?.56f:2.6f);
        if(type==LightType.Directional||type==LightType.Spot||power>2.8f){
            l.shadows=LightShadows.Soft;l.shadowBias=.032f;l.shadowNormalBias=.24f;
        } l.color=C(c);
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
        Shader.SetGlobalColor("_NightAmbient",C(ambient)*.66f);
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
        text.color=C(ink); text.fontSize=64; text.characterSize=width*.24f/Max(1,s.Length);
        text.text=s;
    }
    public Transform Person(Vector3 p,float yaw,bool hood=false,bool suit=false,bool sneakers=false,Transform parent=null)
    {
        string id=suit?"suit":hood?(sneakers?"white":"hood"):p.y<0?"seated":"marcus";
        var t=Model(id,p,parent);
        t.localEulerAngles=V(0,yaw,0);
        return t;
    }
    public Transform Vehicle(Vector3 p,float yaw,bool suv)
    {
        var t=Group(suv?"Convoy":"Sedan",p);
        t.localEulerAngles=V(0,yaw,0);
        var body=Model(suv?"car":"car2",Vector3.zero,t);
        if(suv){
            body.localEulerAngles=V(0,180,0);
            body.localScale=V(1.19f,1.31f,1.22f);
            foreach(int i in new[]{-1,1}){
                var l=Lamp(V(.68f*i,.85f,2.52f),milk,17,5,t,LightType.Spot);
                l.spotAngle=47;l.transform.localEulerAngles=V(9,0,0);
            }
        } else {
            foreach(int side in new[]{-1,1}){
                var hinge=Group("Passenger door",V(.96f,0,side*1.35f),t);
                carDoors.Add(hinge);hinge.gameObject.SetActive(false);
                Box(V(0,.67f,-side*.61f),V(.065f,.56f,1.22f),0x11151c,hinge);
                Box(V(0,1.12f,-side*.61f),V(.04f,.42f,1.22f),0x202838,hinge);
            }
        }
        return t;
    }
}
