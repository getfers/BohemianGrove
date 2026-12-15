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
    readonly List<Vector3> verts=new List<Vector3>();
    readonly List<int> tris=new List<int>();

    void Tri(Vector3 a,Vector3 b,Vector3 c)
    {
        int n=verts.Count;
        verts.Add(a);verts.Add(b);verts.Add(c);
        tris.Add(n);tris.Add(n+1);tris.Add(n+2);
    }
    void Flush(int color)
    {
        if(verts.Count>0) Attach(Group("Grove",Vector3.zero),verts,tris,Paint(color));
        verts.Clear(); tris.Clear();
    }
    // Batch the forest by strip. No colliders are needed outside the playable trail.
    void Trees(Vector3 start,Vector3 forward,float length,bool trail,bool clearing=false)
    {
        Vector3 right=Vector3.Cross(Vector3.up,forward);
        for(int j=0;j<52;j++) {
            float d=Random.value*length;
            Vector3 p=start+forward*d;
            if(trail) p.x=PathX(p.z);
            float side=Random.Range(clearing?31:5,clearing?51:29)*(j%2==0?1:-1);
            if(!trail && !clearing) side=Random.Range(11,34)*(j%2==0?1:-1);
            p+=right*side;
            if(!trail && !clearing && Abs(p.x-Gate)<6) continue;
            float w=Random.Range(.61f,1.81f),h=Random.Range(37,76);
            Vector3 lean=right*Random.Range(-2f,2f);
            for(int i=0;i<10;i++) {
                float a=i*PI/5,b=(i+1)*PI/5;
                Vector3 u=V(Cos(a),0,Sin(a))*w,v=V(Cos(b),0,Sin(b))*w;
                Vector3 ca=p+u*.44f+Vector3.up*h+lean,cb=p+v*.44f+Vector3.up*h+lean;
                Tri(p+u,ca,cb);Tri(p+u,cb,p+v);
                Tri(p+u*1.72f,p+u*.94f+Vector3.up*4,p+v);
            }
            if(j==25) Flush(0x532f24);
        }
        Flush(0x71412c);
        for(int j=0;j<166;j++) {
            float d=Random.value*length;
            Vector3 p=start+forward*d;
            if(trail) p.x=PathX(p.z);
            p+=right*Random.Range(clearing?29f:trail?2.15f:6.5f,clearing?43f:12f)*(j%2==0?1:-1);
            if(!trail && !clearing && Abs(p.x-Gate)<4) continue;
            float height=Random.Range(.27f,1.23f);
            for(int i=0;i<9;i++) {
                var u=V(Cos(i*2.39f),0,Sin(i*2.39f));
                var tip=p+(u*Random.Range(.42f,1.16f)+Vector3.up*Random.Range(.36f,1.42f))*height;
                var mid=Vector3.Lerp(p,tip,.61f)+Vector3.up*.167f;
                var w=Vector3.Cross(u,Vector3.up)*.092f;
                Tri(p,mid+w,tip); Tri(p,tip,mid-w); Tri(tip,mid+w,p); Tri(tip,p,mid-w);
            }
            if(j==80) Flush(0x355737);
        }
        Flush(0x4a6533);
    }

    void Bush(Vector3 p)
    {
        var t=Group("Brush",p);
        var b=t.gameObject.AddComponent<BoxCollider>(); b.isTrigger=true;
        b.size=V(3.55f,1.7f,3.55f); b.center=Vector3.up*.85f;
        stealth.bushes.Add(b);
        for(int i=0;i<15;i++) {
            float a=i*2.4f;
            Taper(V(Sin(a)*1.61f,0,Cos(a)*1.61f),Random.Range(.88f,1.56f),.61f,.07f,.99f,i%2==0?0x365534:0x51673a,t,5);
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
        Box(p,V(.201f,.345f,.197f),0xff9931,null,false,true);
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
        for(int i=0;i<7;i++) {
            float a=i*2.399f;
            var tongue=Taper(V(.38f*Sin(a),0,.38f*Cos(a)),Random.Range(.89f,1.92f),.34f,.018f,1,i%2==0?fire:0xffdd66,t,6,true);
            tongue.localEulerAngles=V(Sin(a)*12,0,Cos(a)*19);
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
        Lamp(V(0,9,z+34),0xff9a4c,16,3.5f);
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
        blaze=Fire(V(0,.83f,0),.97f,raft);
        Lamp(V(0,1,0),fire,12,3,blaze);
        blaze.gameObject.SetActive(false);
    }
    public void Flicker(float time)
    {
        foreach(var t in flames) {
            var s=t.localScale;
            s.y=s.x*(.97f+.11f*Sin(time*13+t.position.z)+.094f*Sin(time*21+t.position.x));
            t.localScale=s;
            t.Rotate(0,Time.deltaTime*34,0);
        }
        bonfire.intensity=6+.6f*Sin(time*8.15f)+.29f*Sin(time*21.6f);
    }
}
