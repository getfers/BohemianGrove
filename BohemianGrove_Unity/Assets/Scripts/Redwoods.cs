using UnityEngine;
using System.Collections.Generic;
using static UnityEngine.Mathf;
using Random=UnityEngine.Random;
using K=InteractiveProp.Kind;

public sealed partial class SetBuilder
{
    public const float Trail=420, Gate=-144;
    public static float PathX(float z)=>z<=0 || z>=Trail?0:8*Sin(z*PI/42)+3*Sin(z*PI/21);
    public readonly List<Transform> trucks=new List<Transform>();
    public readonly List<Transform> guards=new List<Transform>();
    public readonly List<Transform> flames=new List<Transform>();
    public Transform raft, blaze, bearerA, bearerB, witness;
    public Light bonfire;
    void Trees(Vector3 start,Vector3 forward,float length,bool trail,bool clearing=false)
    {
        Vector3 right=Vector3.Cross(Vector3.up,forward);
        for(int j=0;j<93;j++){
            float d=Random.value*length;
            Vector3 p=start+forward*d;
            if(trail)p.x=PathX(p.z);
            bool tree=j<32;
            float radius=clearing?30:trail?(tree?4.7f:2.4f):tree?11:7;
            p+=right*(radius+Random.value*(tree?24:9))*(j%2==0?1:-1);
            if(!trail&&!clearing&&Abs(p.x-Gate)<6)continue;
            var t=Model(tree?"fir":"fern",p);
            float h=Random.Range(1.38f,2.7f);
            t.localScale=tree?V(h*1.36f,j%6==0?.58f:h*1.24f,h*1.36f):Vector3.one*h;
            t.localEulerAngles=V(0,Random.Range(0,360),0);
        }
    }

    public void TitleView()
    {
        Sky(0x172842,0x617897,.029f);
        audio.Loop(root.gameObject,"wind",.45f);
        var state=Random.state;Random.InitState(693);
        Box(V(0,-.12f,19),V(90,.24f,78),0x554435);
        for(int i=0;i<165;i++){
            float x=Random.Range(-30f,30f),z=Random.Range(2f,65f);
            if(z<24&&Abs(x)<2.7f)continue;
            var tree=Model("fir",V(x,0,z));
            tree.localScale=V(3.2f,2.82f,3.2f);
            tree.localEulerAngles=V(0,Random.Range(0,360),0);
        }
        foreach(var p in new[]{V(-4,0,5),V(4,0,7),V(-2,0,10),V(4.5f,0,12)})
            Model("fir",p).localScale=V(4,3,4);
        for(int i=0;i<56;i++)Model("fern",V(Random.Range(2.4f,11f)*(i%2==0?1:-1),0,Random.Range(1f,16f))).localScale=Vector3.one*Random.Range(2f,4f);
        Fire(V(1,0,21),2.3f);
        bonfire=Lamp(V(1,2.45f,21),fire,17,9);
        audio.Loop(bonfire.gameObject,"fire",.31f,44);
        Random.state=state;
    }

    void Bush(Vector3 p)
    {
        var t=Group("Brush",p);
        var b=t.gameObject.AddComponent<BoxCollider>(); b.isTrigger=true;
        b.size=V(3.55f,1.7f,3.55f); b.center=Vector3.up*.85f;
        stealth.bushes.Add(b);
        for(int i=0;i<15;i++) {
            float a=i*2.4f;
            Model("fern",V(Sin(a)*1.12f,0,Cos(a)*1.12f),t).localScale=Vector3.one*5.7f;
        }
    }

    public void Perimeter()
    {
        Sky(0x111a26,0x414558,.034f);
        audio.Loop(root.gameObject,"wind",.56f);
        var state=Random.state; Random.InitState(113);
        Box(V(-69,-.11f,0),V(231,.22f,90),0x554435,null,true);
        Box(V(Gate,.009f,0),V(7,.017f,82),0x484348);
        for(int j=-7;j<=1;j++) Trees(V(j*24,0,-6),Vector3.right,24,false);
        for(int i=-168;i<22;i++) {
            if(Abs(i-Gate)<4) continue;
            bool gap=Abs(i)<=1;
            float y=gap?2.16f:1.55f;
            Box(V(i,y,0),V(.106f,gap?1.83f:3.1f,.14f),black);
            Box(V(i,2.85f,0),V(1,.08f,.106f),black);
            Box(V(i,gap?1.25f:.31f,0),V(1,.079f,.111f),black);
            var wire=Box(V(i+.5f,y,0),V(1,gap?1.83f:3.1f,.012f),black);
            wire.GetComponent<Renderer>().sharedMaterial=Photo("wire",0xbfa28c,4,5.5f);
            if(i%25==0 && !gap) Lantern(V(i,1.8f,-.21f));
        }
        foreach(int i in new[]{-1,1}) {
            Box(V(Gate+i*4,2,0),V(.83f,4,.83f),0x665145);
            Lamp(V(Gate+i*4,3.55f,-.73f),0xffcf78,10,2);
            var gate=Group("Iron gates",V(Gate+i*4,0,0));
            gate.localEulerAngles=V(0,i*85,0);
            for(int j=0;j<13;j++) Box(V(-i*j*.31f,1.77f,0),V(.09f,3.54f,.11f),black,gate);
            Box(V(-i*2,2.9f,0),V(4,.117f,.12f),black,gate);
        }
        Bush(V(Gate+6,0,-5));
        Lamp(V(Gate+6,2.4f,-5),0xffcc88,5,1.6f);
        for(int i=0;i<5;i++) {
            float x=Gate+21+i*26;
            var log=Group("Fallen redwood",V(x,.661f,-15));
            log.localEulerAngles=V(0,7*i,89);
            Disc(Vector3.zero,1.32f,9,0x523328,log);
            Disc(Vector3.up*4.51f,1.12f,.023f,0x926441,log);
        }
        Lantern(V(-1.92f,1.69f,-.24f));
        Box(V(0,2.166f,-.012f),V(2.98f,.152f,.171f),0xcf973e).localEulerAngles=V(0,0,-12);
        for(int i=0;i<4;i++) {
            var truck=Vehicle(V(Gate,0,-26-16*i),0,true);
            trucks.Add(truck);
            audio.Loop(truck.gameObject,"suv",.57f,32);
        }
        Guard(V(Gate-2,2.2f,.19f));
        Random.state=state;
    }
    void Guard(Vector3 p)
    {
        var light=Lamp(p,0xe6ecff,24,5,null,LightType.Spot);
        light.spotAngle=29;
        light.transform.rotation=Quaternion.Euler(12,155,0);
        Ball(Vector3.zero,Vector3.one*.147f,milk,light.transform,true);
        guards.Add(light.transform); stealth.beams.Add(light);
    }
    void Lantern(Vector3 p)
    {
        Box(p-V(0,.88f,0),V(.074f,1.76f,.079f),wood);
        Model("lantern",p-Vector3.up*.29f).localScale=Vector3.one*.81f;
        Lamp(p,0xff9f40,7,2.12f);
    }

    public void Grove()
    {
        Sky(0x111c29,0x424757,.024f);
        var state=Random.state; Random.InitState(223);
        audio.Loop(root.gameObject,"wind",.37f);
        Box(V(0,-.116f,Trail/2-1),V(124,.228f,Trail+18),0x2d3529,null,true);
        for(int z=0;z<Trail;z+=28) Trees(V(0,0,z),Vector3.forward,28,true);
        for(int z=0;z<Trail;z+=4) {
            var a=V(PathX(z),0,z);
            var b=V(PathX(z+4),0,z+4);
            var track=Box((a+b)*.5f,V(4.58f,.014f,(b-a).magnitude+.58f),0x71533d);
            track.forward=b-a;
            if(z%16==0) Lantern(a+V(z%32==0?2.15f:-2.15f,1.39f,0));
            if(z%84==28) {
                Guard(a+V(3.24f,1.92f,0));
                Person(a+V(3.24f,0,0),95,true);
                Bush(a+V(-2.39f,0,-6));
            }
        }
        foreach(var g in guards) g.gameObject.SetActive(false);
        for(int i=-10;i<=10;i++) {
            bool gap=Abs(i)<=1;
            Box(V(i,gap?2.1f:1.5f,-1),V(.12f,gap?1.8f:3,.12f),black);
        }
        Box(V(0,1.23f,-1),V(21,.12f,.1f),black);
        Lantern(V(1.75f,1.6f,-.85f));
        Prop("robe",Group("Robe",Vector3.zero),K.EquipRobe);
        var mark=Box(V(0,.03f,Trail),V(2.2f,.04f,1.3f),0x967447,null,true);
        Prop("join",mark,K.Position);
        for(int i=0;i<3;i++) Trees(V(0,0,Trail+i*23),Vector3.forward,23,false,true);
        Shrine();
        Random.state=state;
    }

    Transform Fire(Vector3 p,float size,Transform parent=null)
    {
        var t=Group("Fire",p,parent);
        for(int i=0;i<5;i++){
            bool smoke=i==4;
            int key=smoke?1:0;
            if(!surfaces.TryGetValue("plume"+key,out var mat)){
                mat=new Material(Resources.Load<Shader>("Plume"));
                mat.SetTexture("_BaseMap",Resources.Load<Texture2D>("Photos/burned_ground_01"));
                mat.SetFloat("_Smoke",key);surfaces["plume"+key]=mat;
            }
            var part=Form(PrimitiveType.Quad,V(0,smoke?3.47f:.91f,0),smoke?V(4.4f,6,1):V(1.42f,2.1f+i*.13f,1),fire,t,false,true);
            part.GetComponent<Renderer>().sharedMaterial=mat;
            part.GetComponent<Renderer>().shadowCastingMode=UnityEngine.Rendering.ShadowCastingMode.Off;
            part.localEulerAngles=V(0,i*45,0);
        }
        t.localScale=Vector3.one*size; flames.Add(t);
        return t;
    }

    void Shrine()
    {
        float z=Trail;
        Box(V(0,-.218f,z+23),V(63,.36f,30),0x0d1522).GetComponent<Renderer>().sharedMaterial=Paint(0x101725,false,true);
        Box(V(0,-.11f,z+53),V(146,.2f,30),0x403529);
        for(int i=0;i<5;i++) Box(V(0,i*.243f,z+37+i*.72f),V(21-i,.32f,6.1f),0x665b4c);
        var owl=Group("Stone owl | 12.19 m",V(0,1.12f,z+40.5f));
        const int granite=0x817767, moss=0x53553a;
        Taper(Vector3.zero,7.44f,4.44f,3.05f,.64f,granite,owl,12);
        Taper(V(0,7,0),3.12f,3.22f,2.36f,.81f,moss,owl,12);
        for(int i=-1;i<=1;i+=2) {
            Taper(V(i*3.13f,0,.136f),8.36f,1.81f,1.167f,1.33f,granite,owl);
            Taper(V(i*1.54f,9.12f,0),3.27f,1.51f,.06f,1.21f,granite,owl).localEulerAngles=V(0,0,-i*21);
            Ball(V(i*1.265f,8.52f,-1.835f),V(2.42f,2.32f,1.127f),granite,owl);
            Ball(V(i*1.251f,8.51f,-2.253f),V(1.452f,1.456f,.622f),0x29251d,owl);
            Ball(V(i*1.251f,8.51f,-2.527f),V(.649f,.669f,.205f),0x906739,owl);
            Box(V(i*1.46f,9.368f,-2.166f),V(3.52f,.572f,.924f),moss,owl).localEulerAngles=V(0,0,i*23);
            for(int j=0;j<5;j++) Taper(V(i*(2.43f+.426f*j),.01f,-1.21f),6.76f-j*.3f,.379f,.068f,1.5f,j%2==0?moss:granite,owl,5);
        }
        Taper(V(0,6.437f,-2.44f),2.15f,.061f,.792f,1.28f,granite,owl,5);
        for(int i=0;i<52;i++) {
            float y=Random.Range(1.1f,6.94f);
            float x=Random.Range(-2.27f,2.27f);
            Ball(V(x,y,-2.75f+y*.11f+x*x*.105f),V(Random.Range(.3f,1.28f),.652f,.427f),i%4==0?moss:granite,owl);
        }
        Fire(V(0,1.21f,z+35.9f),2.15f);
        bonfire=Lamp(V(0,4,z+34),0xff7626,21,6);
        Lamp(V(0,9,z+34),0xff9a4c,16,5.5f);
        Lamp(V(1.91f,1.79f,z+3.46f),0xff8529,5,2.27f);
        audio.Loop(bonfire.gameObject,"fire",.78f,68);
        audio.Loop(owl.gameObject,"chant",.91f,220);
        for(int i=-1;i<=1;i+=2) {
            for(int j=0;j<8;j++) Person(V(i*(3.46f+j*1.34f),.34f,z+35+Random.value),i*17,true);
            for(int j=0;j<9;j++) {
                var figure=Person(V(i*(1.94f+j%4*1.45f),0,z+2.7f+j/4*1.62f),180+i*8,true);
                if(i==1 && j==0) witness=figure;
            }
            for(int j=0;j<3;j++) {
                var p=V(i*(j==0?1.94f:j==1?7:9),1.81f,z+(j==0?0:j==1?6:34));
                Disc(p-Vector3.up*.91f,.103f,1.87f,wood);
                Fire(p,.393f);
                Lamp(p,fire,9,2.15f);
            }
        }
        friend=Person(V(-.994f,0,z+.855f),180,true,false,true);
        bearerA=Person(V(-4,0,z+6),180,true);
        bearerB=Person(V(-6,0,z+6),180,true);
        raft=Group("Offering",V(-5,.78f,z+6));
        for(int j=-3;j<=3;j++) Box(V(.24f*j,.082f,0),V(.237f,.17f,3.57f),wood,raft);
        Box(V(0,.43f,0),V(1.114f,.593f,2.32f),0x8c5634,raft);
        Box(V(0,.762f,0),V(1.228f,.12f,2.461f),0xca9353,raft);
        Person(V(0,.83f,0),0,true,false,false,raft).localScale=Vector3.one*.85f;
        blaze=Fire(V(0,.83f,0),1.32f,raft);
        Lamp(V(0,1,0),fire,12,3,blaze);
        blaze.gameObject.SetActive(false);
    }
    public void Flicker(float time)
    {
        foreach(var t in flames) {
            var s=t.localScale;
            s.y=s.x*(.97f+.11f*Sin(time*13+t.position.z)+.094f*Sin(time*21+t.position.x));
            t.localScale=s;
            t.localRotation=Quaternion.Euler(0,Mathf.Sin(time)*13,0);
        }
        bonfire.intensity=24+.6f*Sin(time*8.15f)+.29f*Sin(time*21.6f);
    }
}
