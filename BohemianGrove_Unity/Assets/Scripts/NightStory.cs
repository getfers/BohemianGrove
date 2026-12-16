using UnityEngine;
using static UnityEngine.Mathf;
using static SetBuilder;
using static TapeUI;

public sealed partial class NightStory : MonoBehaviour
{
    public int act;
    enum Scene { Title, Intro, Diner, House, Gate, Woods, Ceremony, Hunt, Home, Porch, Black, Credits }
    Scene scene;
    SetBuilder set;
    FearsDialogueManager talk;
    StealthAndHiding stealth;
    Soundstage sound;
    FirstPersonRig player;
    string objective="",hint="",card="",caption="";
    bool paused, lamp, cloth, dressed, convoy, passed, firstStop, secondStop, looking, downstairs;
    int papers,beat,shot;
    float clock,cardTime,watch,checkpoint,stress;
    System.Action afterCard;
    Transform manA,manB;
    Vector3 Pos=>player.transform.position;
    bool Use=>Input.GetKeyDown(KeyCode.E);
    string T(string id)=>talk.T(id);
    bool Outside=>scene>=Scene.Gate && scene<=Scene.Hunt;

    void Awake()
    {
        InitializeOptions();
        QualitySettings.pixelLightCount=8;
        talk=gameObject.AddComponent<FearsDialogueManager>(); talk.Init();
        sound=gameObject.AddComponent<Soundstage>(); sound.Init();
        player=new GameObject("Leo").AddComponent<FirstPersonRig>(); player.Init(sound);
        stealth=player.gameObject.AddComponent<StealthAndHiding>();
        talk.Chosen+=id=>{if(id=="promise") promise=true;};
        stealth.Spotted+=Caught;
        player.Tape.intensity=PlayerPrefs.GetFloat("tape.fx",.79f);
        switch(act){
            case 1:StartStory();break;
            case 2:Mouse(true);House(false);break;
            case 3:Mouse(true);lamp=cloth=true;EnterWoods();break;
            case 4:Mouse(true);House(true);break;
            default:Title();break;
        }
        Debug.Log($"STORY scene {act} ({scene}) {talk.Language} {Application.version}");
        if(testing)StartCoroutine(CheckPlayer());
        if(bootCheck)StartCoroutine(CheckStartup());
    }
    void Change(int index){
        UnityEngine.SceneManagement.SceneManager.LoadScene(index);
    }
    static bool promise;

    void OnDestroy()
    {
        if(set!=null) set.Clear();
        if(player) Destroy(player.gameObject);
        AudioListener.pause=false; Time.timeScale=1;
    }
    void Mouse(bool locked)
    {
        if(testing||bootCheck)return;
        Cursor.lockState=locked?CursorLockMode.Locked:CursorLockMode.None;
        Cursor.visible=!locked;
    }
    void Pause(bool value)
    {
        paused=value; AudioListener.pause=value;
        Time.timeScale=value?0:1;
        Mouse(!value && scene!=Scene.Title);
    }
    void ResetSet(Scene next)
    {
        talk.Cancel();
        stealth.ResetArea();
        if(set!=null) set.Clear();
        set=new SetBuilder(sound,stealth,talk);
        scene=next; clock=cardTime=0;
        objective=caption=card=hint="";
        player.Tape.unrest=0; player.Lit=false;
    }
    void Title()
    {
        ResetSet(Scene.Title);
        Pause(false);
        set.TitleView();
        player.Place(Vector3.zero,2,-6);
        player.Eye.fieldOfView=55;
    }
    void BeginIntro()
    {
        if(scene!=Scene.Title)return;
        scene=Scene.Intro;
        page=0;
        Mouse(true);
        Debug.Log("STORY starting Leo's account");
        talk.Play("intro0",()=>Card("place",()=>Change(1),3.7f));
    }
    void StartStory()
    {
        ResetSet(Scene.Diner);
        set.Diner();
        if(!testing&&!bootCheck)PlayerPrefs.Save();
        Mouse(true);
        promise=lamp=cloth=dressed=false;
        papers=0;
        player.Place(V(0,0,-1.035f),0,8,true);
        talk.Play("diner",()=>Card("later",()=>Change(2)));
    }
    void Card(string text,System.Action next,float seconds=3.6f)
    {
        hint=caption=objective="";
        card=text; cardLength=cardTime=seconds; afterCard=next;
    }
    void House(bool late)
    {
        ResetSet(late?Scene.Home:Scene.House);
        lamp=dressed=false;
        looking=downstairs=false; watch=0;
        set.House(late);
        player.Place(late?V(.22f,3.05f,-2.72f):V(-2.51f,3.05f,-1.61f),late?34:0,late?3:22);
        talk.Play(late?"night":"week");
    }
    void EnterGate()
    {
        ResetSet(Scene.Gate);
        passed=convoy=false;
        set.Perimeter();
        player.Place(V(Gate+6,.04f,-10.51f),-8,6);
        talk.Play("arrival");
    }
    void EnterWoods()
    {
        ResetSet(Scene.Woods);
        firstStop=secondStop=false;
        set.Grove();
        player.Place(V(0,.04f,1.66f),29);
        player.Lit=true;
        talk.Play("inside");
    }
    void Caught()
    {
        if(cardTime>0) return;
        sound.Cue("shout");
        if(scene==Scene.Hunt) Card("lost",RestartHunt,1.9f);
        else Card("lost",EnterGate,1.9f);
    }

    void Update()
    {
#if UNITY_EDITOR
        if(Input.GetKeyDown(KeyCode.F1)) {Title();return;}
        if(Input.GetKeyDown(KeyCode.F2)) {
            Pause(false); Mouse(true); papers=0; lamp=cloth=dressed=false;
            House(false);return;
        }
        if(Input.GetKeyDown(KeyCode.F3)) {
            Pause(false); Mouse(true); lamp=cloth=true; dressed=false;
            EnterGate();return;
        }
        if(Input.GetKeyDown(KeyCode.F4)) {
            Pause(false); Mouse(true); lamp=cloth=true; dressed=false;
            EnterWoods();talk.Cancel();firstStop=secondStop=true;
            player.Place(V(PathX(Trail-7),.04f,Trail-7),43,2); return;
        }
        if(Input.GetKeyDown(KeyCode.F5)) {
            Pause(false); Mouse(true); lamp=cloth=true; dressed=false;
            EnterWoods(); talk.Cancel();checkpoint=Trail-4;RestartHunt();return;
        }
        if(Input.GetKeyDown(KeyCode.F6)) {
            Pause(false); Mouse(true); lamp=dressed=false;
            House(true);return;
        }
#endif
        if(Input.GetKeyDown(KeyCode.Escape)&&page!=0){page=0;return;}
        if(scene==Scene.Title||scene==Scene.Intro){
            if(!paused)set.Flicker(Time.time);
            player.Eye.transform.rotation=Quaternion.Euler(-6+.5f*Sin(Time.time*.28f),2+Sin(Time.time*.17f),0);
            if(scene==Scene.Title)return;
        }
        if(Input.GetKeyDown(KeyCode.Escape)) {Pause(!paused);return;}
        if(paused||testing) return;
        float dt=Time.deltaTime;
        hint="";
        fade=Max(0,fade-dt);
        if(cardTime>0) {
            int last=CardLetters();
            cardTime-=dt;
            if(CardLetters()>last)sound.Cue("tick",.55f);
            if(cardTime<=0) {
                var advance=afterCard; afterCard=null; card=""; fade=.56f; advance?.Invoke();
            }
            return;
        }
        if(scene==Scene.Intro){
            talk.Tick(dt);
            return;
        }
        if(Outside && scene!=Scene.Gate) set.Flicker(Time.time);
        if(scene==Scene.Diner)player.Eye.fieldOfView=Lerp(player.Eye.fieldOfView,talk.ActionKey.Length>0?60:34,dt*6);
        if(scene==Scene.Diner&&set.friend)
            set.friend.localRotation=Quaternion.Euler(0,2.4f*Sin(Time.time*.93f),.65f*Sin(Time.time*.73f));
        if(talk.Active) {
            if(talk.ActionKey.Length>0) Meal(dt);
            else talk.Tick(dt);
            return;
        }
        clock+=dt;
        if(scene==Scene.Ceremony) {Ceremony(dt);return;}
        if(scene==Scene.Porch || scene==Scene.Black || scene==Scene.Credits) {Finale(dt);return;}
        player.Look(dt);
        if(looking) {Watch(dt);return;}
        if(lamp && !dressed && Input.GetKeyDown(KeyCode.F)) {player.Lit=!player.Lit; sound.Cue("switch");}
        bool running=scene==Scene.Hunt && Input.GetKey(KeyCode.LeftShift);
        player.Walk(dt,running?5.3f:scene==Scene.Woods?3.04f:Outside?1.88f:1.75f,Outside,false);
        switch(scene) {
            case Scene.House: case Scene.Home: Interior();break;
            case Scene.Gate: Gates(dt);break;
            case Scene.Woods: case Scene.Hunt: Forest(dt);break;
        }
    }

    void Meal(float dt)
    {
        player.Look(dt);
        string key=talk.ActionKey;
        objective=key;
        var item=player.Aim();
        if(!item || item.key!=key) return;
        hint="[E]";
        if(!Use || !item.Use()) return;
        if(key=="bite") sound.Cue("cutlery",.38f);
        sound.Cue(key); talk.CompleteAction(key);
        player.yaw=0; player.pitch=8; player.Pose(0,true);
        objective=hint="";
    }

    void Interior()
    {
        bool late=scene==Scene.Home;
        bool ready=papers==3 && lamp && cloth;
        objective=late?(downstairs?"door":"look"):(ready?"ready":"prep");
        var item=player.Aim();
        if(!item || item.uses==0) return;
        string k=item.key;
        if((k=="out"&&!ready)||(k=="open"&&!downstairs)) return;
        hint="[E]  "+T(k);
        if(!Use || !item.Use()) return;
        hint=objective="";
        switch(k) {
            case "map": case "letter": case "print":
                papers++; sound.Cue("paper"); talk.Play(k);break;
            case "lamp": lamp=true;sound.Cue("switch");talk.Play(k);break;
            case "cloth":cloth=true;sound.Cue("cloth");talk.Play(k);break;
            case "out":
                sound.Cue("door");talk.Play("out",()=>Card("road",EnterGate));break;
            case "window":
                WindowView();
                looking=true;
                talk.Play("car");break;
            case "open":
                sound.Cue("door");
                player.Place(V(0,.036f,8.17f),0,3);
                player.Eye.fieldOfView=57; scene=Scene.Porch;clock=0;beat=0;
                break;
        }
    }
    void WindowView(){
        player.Place(V(0,3.023f,1.32f),0,28);
        player.Eye.transform.position=V(0,4.64f,12.16f);
        player.Eye.fieldOfView=45;
    }
    void Watch(float dt)
    {
        objective="watch";
        player.Eye.transform.position=V(0,4.64f,12.16f);
        Vector3 toCar=set.car.position+Vector3.up-player.Eye.transform.position;
        if(Vector3.Angle(player.Eye.transform.forward,toCar)<17) watch+=dt;
        bool blink=watch>=12&&watch<14.64f&&(watch-12)%.91f<.35f;
        set.signal.intensity=blink?4.7f:0;
        if(watch>=30) {
            looking=false; downstairs=true;player.pitch=12;player.yaw=55;player.Pose(0,true); player.Eye.fieldOfView=FirstPersonRig.Fov;
            talk.Play("waited");
        }
    }
    void Gates(float dt)
    {
        var p=Pos;
        p.x=Clamp(p.x,Gate-8,7);
        p.z=Clamp(p.z,-12,passed && player.Crouched && Abs(p.x)<1.48f ? 2:-.53f);
        player.Limit(p);
        var beam=set.guards[0];
        beam.rotation=Quaternion.Euler(12,convoy?135+Sin(clock*.93f)*19:177+Sin(clock*.93f)*9,0);
        stealth.Tick(player.Crouched,dt);
        if(cardTime>0) return;
        if(!convoy && stealth.Hidden) {
            convoy=true;clock=0; sound.Cue("gravel");
        }
        objective=passed?"hole":convoy?"convoy":"hide";
        if(!convoy) return;
        if(!passed) {
            if(!stealth.Hidden) {Caught();return;}
            for(int j=0;j<set.trucks.Count;j++)
                set.trucks[j].position=V(Gate,0,-26-16*j+clock*3.1f);
            if(clock>=31) {
                passed=true;
                beam.gameObject.SetActive(false);
                foreach(var t in set.trucks)t.gameObject.SetActive(false);
                talk.Play("passed");
            }
        }
        if(Pos.z>1.17f) Change(3);
    }
    void Forest(float dt)
    {
        var p=Pos;
        p.z=Clamp(p.z,.02f,Trail+.63f);
        p.x=Clamp(p.x,PathX(p.z)-3.36f,PathX(p.z)+3.36f);
        player.Limit(p);
        if(scene==Scene.Hunt) {
            objective="chase";
            foreach(var g in set.guards)
                g.rotation=Quaternion.Euler(11, -32+Sin(clock*1.72f+g.position.z)*37,0);
            stealth.Tick(player.Crouched,dt);
            if(cardTime>0) return;
            stress=Clamp01(stress+dt*(stealth.Hidden?-.22f:.027f)+(p.z-lastZ)*.009f);
            lastZ=p.z;
            player.Tape.unrest=.36f+stress*.56f;
            if(stress>=1){Caught();return;}
            if(checkpoint-p.z>98 && checkpoint>127) checkpoint-=98;
            if(p.z<1.38f && Abs(p.x)<1.58f && player.Crouched)
                Card("tonight",()=>Change(4),4.4f);
            return;
        }
        objective="woods";
        if(p.z>116 && !firstStop) {
            firstStop=true; sound.Cue("horn"); talk.Play("hollow");
        } else if(p.z>354 && !secondStop) {
            secondStop=true; talk.Play("ridge");
        } else if(p.z>Trail-18 && !dressed) {
            objective="robe";
            if(Input.GetKeyDown(KeyCode.R) && set.props["robe"].Use()) {
                dressed=true; player.Lit=false; sound.Cue("cloth"); talk.Play("worn");
            }
        } else if(dressed) {
            objective="row";
            if(Vector3.Distance(p,V(0,0,Trail))<2.66f) {
                hint="[E]  "+T("join");
                if(Use && set.props["join"].Use()) {
                    scene=Scene.Ceremony;clock=0;beat=0;hint=objective="";
                    player.Place(V(0,.08f,Trail),0,-6);
                    player.Eye.fieldOfView=48;
                    sound.Cue("horn");
                }
            }
        }
    }
    float lastZ;
    void RestartHunt()
    {
        clock=0;stress=.12f; lastZ=checkpoint;
        scene=Scene.Hunt; dressed=false;
        stealth.BeginChase();
        foreach(var g in set.guards) g.gameObject.SetActive(true);
        float heading=Quaternion.LookRotation(V(PathX(checkpoint-5)-PathX(checkpoint),0,-5)).eulerAngles.y;
        player.Place(V(PathX(checkpoint),.04f,checkpoint),heading,5);
        player.Lit=true;
        sound.Cue("shout");
    }
}
