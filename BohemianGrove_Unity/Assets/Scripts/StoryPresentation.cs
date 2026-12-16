using UnityEngine;
using static UnityEngine.Mathf;
using static SetBuilder;
using static TapeUI;

public sealed partial class NightStory
{
    static readonly float[] moments={4,23,41,57,72,93,103,112};
    static readonly string[] subs={"first","second","third","fourth","fifth","sixth","seventh","shout"};
    void Ceremony(float dt)
    {
        float t=clock;
        player.Look(dt);
        player.yaw=Clamp(Mathf.DeltaAngle(0,player.yaw),-70,70);
        player.pitch=Clamp(player.pitch,-33,34);
        player.Eye.fieldOfView=Lerp(48,34,SmoothStep(0,1,t/40));
        player.Pose(dt);
        player.Tape.unrest=Clamp01(.11f+t*.005f+.14f*Sin(t*.2f));
        float approach=SmoothStep(0,1,(t-20)/24);
        float lower=SmoothStep(0,1,(t-44)/6);
        float push=SmoothStep(0,1,(t-61)/41);
        var p=V(Lerp(-5,0,approach),.78f-.771f*lower+.03f*Sin(2*t),Trail+6+2.42f*approach);
        set.raft.position=p+Vector3.forward*push*23;
        set.raft.localEulerAngles=V(Sin(t),push*34,1.4f*Cos(t*2));
        set.bearerA.position=V(p.x+1.12f,0,p.z-.65f);
        set.bearerB.position=V(p.x-1.12f,0,p.z-.65f);
        set.bearerA.localEulerAngles=V(lower*17,180-64*lower,0);
        set.bearerB.localEulerAngles=V(lower*17,180+64*lower,0);
        set.witness.localRotation=Quaternion.Euler(0,Lerp(188,37,SmoothStep(0,1,(t-94)/5)),0);
        float advance=SmoothStep(0,1,(t-98)/10);
        set.witness.position=V(1.94f-.964f*advance,0,Trail+2.7f-1.42f*advance);
        set.friend.localPosition=V(-.994f+.231f*SmoothStep(0,1,(t-92)/2),0,Trail+.855f);
        if(t>=103){
            float turn=SmoothStep(0,1,(t-105.4f)/1.9f);
            player.yaw=Lerp(-39,37,turn);player.pitch=Lerp(44,4,turn);
            player.Eye.fieldOfView=Lerp(68,39,turn);player.Pose(0,true);
        }
        if(beat<moments.Length && t>=moments[beat]) {
            if(beat==1) sound.Cue("horn");
            if(beat==3) {set.blaze.gameObject.SetActive(true);sound.Cue("ignite");}
            if(beat==5) sound.Cue("twig");
            if(beat==6) {
                player.yaw=-39; player.pitch=26; player.Eye.fieldOfView=68;
                player.Pose(0,true);
            }
            if(beat==7) sound.Cue("shout");
            caption=subs[beat++];
        }
        if(beat>0 && t-moments[beat-1]>6) caption="";
        if(t>=114) {
            caption="";
            talk.Play(promise?"caughtWord":"caughtShoe",()=>{checkpoint=Trail-4;RestartHunt();});
        }
    }

    void Finale(float dt)
    {
        if(scene==Scene.Porch) {
            player.Eye.fieldOfView=Lerp(57,36,SmoothStep(0,1,clock/7));
            for(int j=0;j<set.carDoors.Count;j++) {
                float swing=SmoothStep(0,1,(clock-1.62f-j*.19f)/.72f);
                set.carDoors[j].gameObject.SetActive(swing>0);
                set.carDoors[j].localEulerAngles=V(0,(j==0?1:-1)*71*swing,0);
            }
            if(clock>1.65f && beat==0) {
                sound.Cue("carDoor");
                manA=set.Person(V(-.74f,0,18.42f),0,false,true);
                manB=set.Person(V(.74f,0,18.42f),0,false,true);
                manA.localScale=manB.localScale=V(1.09f,1.135f,1.09f);
                beat++;
            }
            if(beat>0) {
                float t=clock-1.65f;
                float z=18.41f-Min(1.05f,t*1.21f)-Max(0,t-.86f)*1.13f;
                float x=Lerp(.74f,.57f,Clamp01(t/6));
                float y=-.69f+.69f*SmoothStep(0,1,t/.84f)+.037f*Abs(Sin(t*6));
                manA.position=V(-x,y,z);manB.position=V(x,y,z+.28f);
                manA.localEulerAngles=V(0,Sin(t*6)*4,Sin(t*6)*2);
                manB.localEulerAngles=V(0,-Sin(t*6)*4,-Sin(t*6)*2);
                player.Tape.unrest=Clamp01(t*.11f);
            }
            if(clock>=8.33f) {
                scene=Scene.Black;clock=0;set.root.gameObject.SetActive(false);
                sound.Cue("sting");
            }
        } else if(scene==Scene.Black && clock>3.1f) {
            shot=0; sound.Cue("outro"); NextShot();
        } else if(scene==Scene.Credits && clock>9) {
            if(++shot==3) Card("end",()=>Change(0),4.6f);
            else NextShot();
        }
    }

    void NextShot()
    {
        ResetSet(Scene.Credits);
        if(shot==1) {
            set.Diner(true);
            player.Place(V(0,0,-.53f),0,4);
        } else {
            set.Outside(shot==2);
            player.Place(shot==0?V(-3,0,13):V(4,0,19.47f),shot==0?34:0);
        }
        player.Eye.fieldOfView=shot==0?57:47;
        player.Tape.unrest=.29f;
        caption=shot==0?"street":shot==1?"dinerboard":"pole";
    }

    void Center(string s,float y,int size,Color c)
    {
        Text(55,y,1170,64,s,size,c,TextAnchor.MiddleCenter);
    }
    void OnGUI()
    {
        var old=GUI.matrix;
        float scale=Min(Screen.width/1280f,Screen.height/720f);
        GUI.matrix=Matrix4x4.TRS(V((Screen.width-1280*scale)*.5f,(Screen.height-720*scale)*.5f,0),Quaternion.identity,V(scale,scale,1));
        if(scene==Scene.Title || paused) Menu();
        else if(cardTime>0 || scene==Scene.Black) {
            Panel(-3000,-3000,7200,7200,scene==Scene.Black?1:Clamp01((cardLength-cardTime)*1.8f));
            if(card!="") Center(T(card).ToUpperInvariant().Substring(0,CardLetters()),313,31,Color.white);
        } else if(talk.Active && talk.ActionKey=="") talk.Draw();
        else {
            if(dressed && scene!=Scene.Credits) {
                Panel(-1800,-100,4800,138,.96f); Panel(-1800,682,4800,190,.96f);
            }
            if(objective!="") {
                string progress=objective=="prep"?"   "+papers+"/3  ·  "+((lamp?1:0)+(cloth?1:0))+"/2":"";
                Text(48,42,914,75,T(objective)+progress,19,Color.white);
                Center("·",327,33,gold);
            }
            if(stealth.Hidden) Text(987,56,240,42,T("hidden"),18,gold,TextAnchor.MiddleRight);
            float danger=Max(stealth.Exposure,scene==Scene.Hunt?stress:0);
            if(danger>.04f) {
                Panel(509,107,262,9,.72f);
                GUI.color=new Color(1,.32f,.17f);
                GUI.DrawTexture(new Rect(510,108,260*danger,7),Texture2D.whiteTexture);GUI.color=Color.white;
            }
            if(hint!="") Center(hint,535,22,gold);
            if(caption!="") {
                Panel(111,573,1058,85,.76f);
                Center(T(caption),583,22,Color.white);
            }
        }
        if(fade>0&&!paused)Panel(-3000,-3000,7200,7200,fade/.56f);
        GUI.matrix=old;
    }
}
