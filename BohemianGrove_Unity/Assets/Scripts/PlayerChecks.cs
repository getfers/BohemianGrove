using UnityEngine;
using System.Collections;
using System.IO;
using static SetBuilder;
public sealed partial class NightStory
{
    bool testing,bootCheck;
    static int introLines;
    static FullScreenMode startupWindow;
    static Vector2Int startupSize;

    // Run the real display startup, dialogue clock and scene transition, without
    // the accelerated test's screen flags or manual scene changes.
    IEnumerator CheckStartup()
    {
        AudioListener.volume=0;
        yield return new WaitForSecondsRealtime(1);
        if(act==0){
            failed=false;introLines=0;
            startupWindow=Screen.fullScreenMode;
            startupSize=new Vector2Int(Screen.width,Screen.height);
            Verify(startupWindow!=FullScreenMode.ExclusiveFullScreen||PlayerPrefs.HasKey("displayRevision"),"legacy exclusive");
            BeginIntro();
            Pause(true);
            yield return new WaitForSecondsRealtime(.6f);
            Verify(talk.Current=="intro0"&&paused,"intro paused");
            Pause(false);
            float deadline=Time.realtimeSinceStartup+60;
            while(Time.realtimeSinceStartup<deadline){
                if(talk.Current=="intro"+introLines){
                    Debug.Log("CHECK "+talk.Current);
                    introLines++;
                }
                yield return null;
            }
            Debug.LogError("CHECK startup timed out");
            Application.Quit(1);
        }else{
            Verify(introLines==4&&scene==Scene.Diner&&talk.Current=="diner","intro to diner");
            Verify(startupWindow==Screen.fullScreenMode&&startupSize==new Vector2Int(Screen.width,Screen.height),"window unchanged");
            Debug.Log("CHECK startup success="+!failed);
            Application.Quit(failed?1:0);
        }
    }
    static bool failed;
    static float elapsed;
    static string Output=>Path.GetDirectoryName(Application.dataPath);
    void Verify(bool ok,string detail){
        if(!ok){failed=true;Debug.LogError("CHECK FAILED "+detail);}
    }
    IEnumerator Capture(string tag)
    {
        yield return null;
        yield return null;
        yield return new WaitForEndOfFrame();
        var img=ScreenCapture.CaptureScreenshotAsTexture();
        File.WriteAllBytes(Path.Combine(Output,tag+".png"),img.EncodeToPNG());
        Destroy(img);
        var target=new RenderTexture(Screen.width,Screen.height,24);
        player.Eye.targetTexture=target;
        yield return null;
        yield return new WaitForEndOfFrame();
        var old=RenderTexture.active;
        RenderTexture.active=target;
        var raw=new Texture2D(target.width,target.height,TextureFormat.RGB24,false);
        raw.ReadPixels(new Rect(0,0,target.width,target.height),0,0);
        raw.Apply();
        var bytes=raw.EncodeToPNG();
        Verify(bytes.Length>target.width*target.height*.03f,"render "+tag);
        File.WriteAllBytes(Path.Combine(Output,tag+"-world.png"),bytes);
        RenderTexture.active=old;player.Eye.targetTexture=null;
        target.Release();Destroy(target);Destroy(raw);
    }
    void Dialogue()
    {
        for(int i=0;i<16000&&talk.Active;i++){
            if(talk.CanChoose){talk.Reply(talk.Language=="en"?0:1);continue;}
            if(talk.ActionKey!=""){
                string key=talk.ActionKey;
                Verify(Target(key),"aim "+key);
                set.props[key].Use();talk.CompleteAction(key);continue;
            }
            talk.Tick(.05f);elapsed+=.05f;
        }
        Verify(!talk.Active,"dialogue");
    }
    bool Target(string key){
        var collider=set.props[key].GetComponent<Collider>();
        player.Eye.transform.LookAt(collider.bounds.center);
        return player.Aim()==set.props[key];
    }
    IEnumerator CheckPlayer()
    {
        talk.Load(System.Array.IndexOf(System.Environment.GetCommandLineArgs(),"-english")>=0?"en":"ru");
        var before=elapsed;
        yield return null;
        yield return null;
        fade=0;
        Debug.Log("CHECK scene "+act+" "+UnityEngine.SceneManagement.SceneManager.GetActiveScene().name);
        if(act==0){
            failed=false;elapsed=0;
            yield return new WaitForSecondsRealtime(2.4f);
            yield return Capture("menu");
            page=1;yield return Capture("settings");page=0;
            foreach(string k in new[]{"wind","horn","chant","fire","idle","suv","diner","tick"})
                Verify(Resources.Load<AudioClip>("Audio/"+k)!=null,k);
            BeginIntro();
            for(int i=0;i<4;i++){
                string id="intro"+i;
                Verify(talk.Current==id,"expected "+id);
                if(talk.Current!=id)break;
                talk.Tick(1.3f);elapsed+=1.3f;
                if(i==0)yield return Capture("intro");
                for(int f=0;f<500 && talk.Current==id;f++){talk.Tick(.05f);elapsed+=.05f;}
            }
            Verify(card=="place"&&!talk.Active,"intro location card");
            elapsed+=cardTime;
        }else if(act==1){
            talk.Tick(1);talk.Tick(1);
            yield return Capture("diner");
            Dialogue();
            Verify(set.props["bite"].uses==0&&set.props["sip"].uses==0&&card=="later","pancakes and week");
            elapsed+=cardTime;
        }else if(act==2){
            Dialogue();yield return Capture("house");
            foreach(string k in new[]{"map","letter","print","cloth","lamp"}){
                player.Place(V(set.props[k].transform.position.x,3.04f,-1.34f));
                Verify(Target(k),"aim "+k);set.props[k].Use();
                talk.Play(k);Dialogue();
            }
            player.Place(V(0,.04f,8));
            Verify(Target("out"),"exit");talk.Play("out");Dialogue();
            EnterGate();Dialogue();yield return null;
            player.Place(V(Gate+6,.04f,-5),-65,6);
            player.Walk(.02f,0,true,true);Gates(.02f);
            Verify(convoy,"cover");
            clock=7;Gates(.02f);yield return Capture("gate");
            clock=32;Gates(.02f);Dialogue();Verify(passed,"convoy");
            elapsed+=31+Mathf.Abs(Gate+6)/1.88f+15;
        }else if(act==3){
            Dialogue();yield return Capture("trail");
            for(int z=2;z<Trail;z+=2){
                player.Place(V(PathX(z),.04f,z));
                Forest(.02f);Dialogue();
                elapsed+=Vector3.Distance(V(PathX(z),0,z),V(PathX(z+2),0,z+2))/3.04f;
            }
            talk.Play("worn");Dialogue();
            scene=Scene.Ceremony;objective="";dressed=true;player.Lit=false;
            player.Place(V(0,.08f,Trail),0,-6);
            for(int j=1;j<=114;j++){
                clock=j;Ceremony(1);
                if(j==74)yield return Capture("ritual");
                if(j==108)yield return Capture("witness");
            }
            elapsed+=114;Dialogue();Verify(scene==Scene.Hunt,"chase");
            for(int z=(int)Trail-4;z>=0;z-=2){
                player.Place(V(PathX(z),.04f,z),180);
                if(z==0)player.Walk(.01f,0,true,true);
                Forest(.01f);
                elapsed+=Vector3.Distance(V(PathX(z),0,z),V(PathX(z+2),0,z+2))/5.3f;
            }
            Verify(card=="tonight","return");
        }else{
            Dialogue();
            player.Place(V(0,3.04f,.4f));
            Verify(Target("window"),"window");
            WindowView();talk.Play("car");Dialogue();
            yield return Capture("sedan");
            Watch(30);Verify(downstairs,"watch");Dialogue();
            player.Place(V(0,.036f,8.17f),0,3);
            Verify(Target("open"),"door");set.props["open"].Use();
            set.props["open"].enabled=false;objective="";
            set.props["open"].movingPart.localEulerAngles=V(0,101,0);
            scene=Scene.Porch;clock=6;Finale(.02f);yield return Capture("porch");
            clock=9;Finale(.02f);clock=4;Finale(.02f);
            for(int n=0;n<3;n++){yield return Capture("outro"+n);clock=10;Finale(.01f);}
            Verify(card=="end","posters");
            elapsed+=30+8.33f+3.1f+27+4.6f+9;
        }
        Debug.Log("CHECK time "+act+" "+(elapsed-before)+" total "+elapsed);
        if(act<4)Change(act+1);
        else{Debug.Log("CHECK complete success="+!failed);Application.Quit(failed?1:0);}
    }
}
