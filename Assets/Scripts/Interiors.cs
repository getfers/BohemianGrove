using UnityEngine;
using K=InteractiveProp.Kind;

public sealed partial class SetBuilder
{
    void Booth(float x,float z)
    {
        var t=Group("Booth",V(x,0,z));
        Box(V(0,.728f,0),V(2.42f,.085f,1.32f),milk,t,true);
        Box(V(0,.677f,0),V(2.43f,.04f,1.33f),0xadb3af,t);
        Disc(V(0,.35f,0),.19f,.7f,black,t);
        foreach(int i in new[]{-1,1}) {
            Box(V(0,.258f,1.01f*i),V(2.45f,.5f,.64f),red,t);
            Box(V(0,.65f,1.34f*i),V(2.45f,1.26f,.17f),red,t);
            Box(V(0,1.186f,1.34f*i),V(2.47f,.045f,.19f),milk,t);
            for(int j=-4;j<=4;j++) Box(V(.255f*j,.884f,1.245f*i),V(.018f,.62f,.022f),0x692223,t);
        }
        Disc(V(-.87f,.907f,0),.096f,.28f,red,t);
        Taper(V(-.87f,1.04f,0),.097f,.053f,.013f,1,milk,t);
        Box(V(-.988f,.887f,0),V(.147f,.22f,.205f),0x958974,t);
        for(int i=0;i<2;i++) Disc(V(-.728f,.833f,.12f*i),.07f,.123f,i==0?milk:black,t);
        Disc(V(0,2.77f,0),.025f,.964f,black,t);
        Taper(V(0,2.219f,0),.21f,.339f,.087f,1,0x597369,t);
        Disc(V(0,2.212f,0),.664f,.032f,0xffdb94,t,true);
        Lamp(V(0,2.08f,0),0xffcf89,4.2f,1.44f,t);
    }

    public void Diner(bool outro=false)
    {
        Sky(0x342628,0x796353,.042f);
        audio.Loop(root.gameObject,"diner",.4f);
        Box(V(2,3.28f,1),V(15,.16f,15),0x967555);
        for(int x=-5;x<10;x++) for(int z=-6;z<9;z++)
            Box(V(x,-.06f,z),V(1,.119f,1),((x+z)&1)==0?milk:0x282628);
        Box(V(2,1.6f,7),V(15,3.4f,.12f),wood);
        Box(V(-1.34f,1.6f,1),V(.1f,3.4f,15),0x191f30);
        for(int i=-2;i<3;i++) {
            Box(V(-1.266f,1.6f,2.65f*i),V(.11f,3.4f,.144f),wood);
            Box(V(-1.255f,1.98f,2.65f*i+1),V(.07f,.036f,1.63f),red,null,false,true);
        }
        Box(V(-1.22f,.5f,1),V(.14f,1,15),wood);
        for(int j=-1;j<2;j++) Booth(0,3.08f*j);
        Booth(3.47f,3.08f);
        Box(V(4,1.2f,5.63f),V(10,.093f,.85f),milk);
        Box(V(4,.59f,5.63f),V(10,1.18f,.61f),red);
        Box(V(6.12f,1.62f,0),V(.18f,3.3f,12),wood);
        for(int j=0;j<7;j++) {
            Disc(V(.8f*j,.39f,4.83f),.1f,.77f,0x988a71);
            Disc(V(.8f*j,.805f,4.83f),.46f,.15f,red);
            Box(V(.81f*j,2.2f,6.85f),V(.75f,1,.074f),0x302a25);
            Label(book.T("board"+j),V(.81f*j,2.28f,6.79f),.47f,milk);
        }
        Lamp(V(2.1f,2.4f,5.45f),0xffd484,6,2);
        Person(V(1.59f,0,6.24f),155);
        Person(V(3.41f,-.41f,4),12);
        if(outro) {
            Box(V(0,1.52f,1.5f),V(3.1f,1.83f,.11f),wood);
            for(int j=-3;j<=3;j++) Box(V(.36f*j,1.47f+(j%3)*.125f,1.429f),V(.332f,.581f,.01f),j%2==0?milk:0xe9a94c).localEulerAngles=V(0,0,j*7);
            Flyer(V(0,1.5f,1.396f));
            return;
        }
        friend=Person(V(0,-.344f,.987f),0);
        Lamp(V(.577f,1.53f,.12f),0xffd7a2,2,.56f);
        Disc(V(0,.789f,.381f),.44f,.039f,milk);
        Disc(V(0,.859f,.381f),.334f,.105f,0xcb8138);
        var plate=Box(V(-.071f,.837f,-.375f),V(.474f,.155f,.432f),milk,null,true);
        plate.GetComponent<Renderer>().enabled=false;
        var food=Prop("bite",plate,K.Eat,3);
        food.portions=new GameObject[3];
        Disc(V(-.071f,.786f,-.375f),.478f,.026f,milk);
        for(int j=0;j<3;j++) {
            var cake=Disc(V(-.071f,.821f+j*.044f,-.375f),.359f,.044f,0xe29b52);
            Disc(V(0,.998f,0),.81f,.176f,0x9c4616,cake);
            Box(V(.05f,1.59f,0),V(.18f,1.04f,.16f),0xffdd85,cake);
            food.portions[j]=cake.gameObject;
        }
        var mug=Group("Cup",V(.321f,.775f,-.357f));
        var hit=mug.gameObject.AddComponent<BoxCollider>();
        hit.size=V(.25f,.244f,.25f); hit.center=Vector3.up*.121f;
        Disc(V(0,.039f,0),.185f,.074f,milk,mug);
        for(int j=0;j<16;j++) {
            float a=j*Mathf.PI/8;
            Box(V(.09f*Mathf.Sin(a),.106f,.09f*Mathf.Cos(a)),V(.039f,.181f,.012f),milk,mug).localEulerAngles=V(0,a*Mathf.Rad2Deg,0);
        }
        Ball(V(.112f,.106f,0),V(.108f,.093f,.029f),milk,mug);
        Prop("sip",mug,K.Drink,2).movingPart=Disc(V(0,.181f,0),.175f,.009f,0x341e11,mug);
        Box(V(-.371f,.784f,-.376f),V(.022f,.018f,.331f),0x8e8072);
    }

    public void House(bool late)
    {
        Sky(late?0x101727:0x422f35,late?0x373746:0x756050,.021f);
        audio.Loop(root.gameObject,"house",.32f);
        Box(V(0,-.1f,2),V(12,.2f,16),wood,null,true);
        Box(V(0,2.89f,-2),V(12,.22f,8),0x845641,null,true);
        Box(V(0,6.2f,-2),V(12,.12f,8),0x90725d);
        Box(V(0,3,-6),V(12,6.4f,.18f),0xa48a69,null,true);
        foreach(int i in new[]{-1,1}) {
            Box(V(6*i,3,2),V(.17f,6.4f,16),0x856353,null,true);
            Box(V(i*3.47f,1.5f,10),V(5.05f,3,.17f),0x83705e,null,true);
            Box(V(i*2.52f,4.63f,2),V(.14f,3.2f,.17f),wood,null,true);
        }
        Box(V(-4.3f,4.57f,2),V(3.4f,3.14f,.16f),0x96785c,null,true);
        Box(V(-.06f,3.44f,2),V(5.18f,.88f,.24f),wood,null,true);
        Box(V(0,5.88f,2),V(5.18f,.67f,.23f),wood,null,true);
        var window=Box(V(0,4.72f,2),V(4.96f,1.68f,.12f),black,null,true);
        window.GetComponent<Renderer>().enabled=false;
        if(late) Prop("window",window);
        for(int j=0;j<18;j++) {
            float h=(18-j)/6f;
            Box(V(4.32f,h*.5f,2.15f+.3f*j),V(3.36f,h,.303f),j%2==0?wood:0x845c3e,null,true);
        }
        Box(V(2.625f,1.85f,4.64f),V(.115f,3.7f,5.45f),wood,null,true);
        var hinge=Group("Door hinge",V(-.968f,0,9.93f));
        var door=Box(V(.968f,1.41f,0),V(1.929f,2.82f,.108f),0x553229,hinge,true);
        Ball(V(1.67f,1.26f,-.103f),Vector3.one*.156f,0xd3a153,hinge);
        for(int i=0;i<3;i++) Box(V(.97f,.53f+i*.88f,-.064f),V(1.31f,.68f,.028f),wood,hinge);
        Prop(late?"open":"out",door,K.Door).movingPart=hinge;
        Lamp(V(1,2.5f,8),0xffaa65,7,1.41f);
        Lamp(V(4.2f,4,3),0xfccb83,7,.98f);
        Lamp(V(-2,5.41f,-1.44f),0xffbb75,7,late?.48f:1.55f);
        Box(V(-3.55f,3.4f,-3.36f),V(3.44f,.8f,1.1f),0x574034,null,true);
        Box(V(-3.55f,3.81f,-3.88f),V(3.44f,1.16f,.19f),0x76513a);
        Box(V(-2.87f,3.424f,.53f),V(4.66f,.848f,1.05f),wood,null,true);
        friend=Person(V(2.06f,3,-1.59f),-33,false,false,true);
        if(!late) {
            for(int j=0;j<3;j++) {
                var page=Box(V(-3.03f+.68f*j,3.876f,.48f),V(.556f,.046f,.72f),milk,null,true);
                Prop(new[]{"map","letter","print"}[j],page);
                for(int n=0;n<6;n++) Box(V(.033f*Mathf.Sin(n),.54f,-.339f+n*.125f),
                    V(j==2?.774f:.5f+.056f*n,.1f,j==2?.122f:.027f),j==0?red:black,page).localEulerAngles=V(0,j==0?23*Mathf.Sin(n):0,0);
            }
            var torch=Box(V(-1.008f,3.951f,.46f),V(.335f,.199f,.504f),black,null,true);
            Disc(V(0,0,-.46f),.92f,.272f,0xe3b44c,torch).localEulerAngles=V(90,0,0);
            Prop("lamp",torch,K.Take);
            var cloth=Box(V(-4.344f,4.02f,.56f),V(1.01f,.34f,.758f),0x231e27,null,true);
            Box(V(0,.52f,0),V(.093f,.062f,1),0x998365,cloth);
            Prop("cloth",cloth,K.Take);
        }
        Street(late);
    }
    void Street(bool parked)
    {
        Box(V(0,-.11f,23),V(97,.19f,26),0x3f4939);
        Box(V(0,.01f,17),V(97,.033f,8.48f),0x292a30);
        for(int j=-4;j<=4;j++) {
            Box(V(j*5,.042f,17),V(2.91f,.02f,.145f),0x9e894a);
            Box(V(j*8,2.16f,29),V(6.92f,4.32f,7.56f),j%2==0?0x5b4b42:0x545365);
            for(int i=-1;i<2;i++) Box(V(j*8+i*2,2.5f,25.17f),V(1.15f,1.61f,.07f),i==0?0x4d402b:0x292334,null,false,i==0);
            Disc(V(j*9+4,4.4f,21.64f),.365f,8.8f,wood);
            Box(V(j*9+4,8,21.64f),V(.15f,.14f,2.1f),wood);
        }
        Lamp(V(4,5.4f,19),0xffce88,14,2.82f);
        if(parked) {
            car=Vehicle(V(0,0,19),90,false);
            audio.Loop(car.gameObject,"idle",.87f,34);
        }
    }
    void Flyer(Vector3 p)
    {
        var flyer=Group("Flyer",p);
        Box(Vector3.zero,V(.88f,1.16f,.013f),milk,flyer);
        Label(book.T("missing"),V(0,.436f,-.014f),.8f,red,flyer);
        Label(book.T("names"),V(0,-.278f,-.014f),.79f,black,flyer);
        Label(book.T("last"),V(0,-.437f,-.014f),.79f,black,flyer);
        foreach(int i in new[]{-1,1}) {
            Box(V(i*.19f,.061f,-.024f),V(.335f,.435f,.01f),0x584e45,flyer);
            var portrait=Person(V(i*.19f,-.803f,-.064f),-9*i,false,false,false,flyer);
            portrait.localScale=Vector3.one*.54f;
            for(int j=0;j<portrait.childCount;j++) {
                var part=portrait.GetChild(j);
                if(part.localPosition.y<1.38f) part.gameObject.SetActive(false);
                if(i<0 && part.localPosition.y>1.72f) part.GetComponent<Renderer>().sharedMaterial=Paint(0x8e633b);
            }
        }
        Ball(V(0,.55f,-.021f),Vector3.one*.047f,red,flyer);
    }
    public void Outside(bool close)
    {
        Sky(0x655956,0x99836c,.034f);
        Street(false);
        for(int j=-3;j<=3;j++) Flyer(V(j*9+4,1.66f,21.437f));
        if(close) Lamp(V(4,2,20.38f),milk,3,1.1f);
    }
}
