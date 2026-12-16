using UnityEngine;
using System.Linq;
using static UnityEngine.Mathf;
using static SetBuilder;
using static TapeUI;

public sealed partial class NightStory
{
    static readonly int[] Limits={30,60,120,144,-1};
    int page,mode,resolution,limit;
    bool sync;
    Vector2Int[] sizes;
    float cardLength,fade;
    Vector2 scroll;
    string L(string en,string ru)=>talk.Language=="ru"?ru:en;
    int CardLetters()=>card==""?0:Clamp((int)((cardLength-cardTime-.64f)*16),0,T(card).Length);
    void InitializeOptions()
    {
        testing=System.Array.IndexOf(System.Environment.GetCommandLineArgs(),"-groveTest")>=0;
        bootCheck=System.Array.IndexOf(System.Environment.GetCommandLineArgs(),"-groveBootCheck")>=0;
        if(testing||bootCheck)Application.runInBackground=true;
        var native=new Vector2Int(Screen.currentResolution.width,Screen.currentResolution.height);
        sizes=Screen.resolutions.Select(r=>new Vector2Int(r.width,r.height))
            .Where(s=>s.x>=1024 && s.y>=640).Append(native).Append(new Vector2Int(1280,720))
            .Distinct().OrderBy(s=>s.x).ThenBy(s=>s.y).ToArray();
        var preferred=new Vector2Int(PlayerPrefs.GetInt("width",native.x),PlayerPrefs.GetInt("height",native.y));
        resolution=System.Array.IndexOf(sizes,preferred);
        if(resolution<0)resolution=System.Array.IndexOf(sizes,native);
        limit=Clamp(PlayerPrefs.GetInt("limit",1),0,4);
        sync=PlayerPrefs.GetInt("sync",0)!=0;
        mode=Clamp(PlayerPrefs.GetInt("mode",1),0,2);
        // Versions before 2.0.1 wrote exclusive mode even if it never succeeded.
        if(mode==0&&!PlayerPrefs.HasKey("displayRevision"))mode=1;
        FirstPersonRig.Fov=PlayerPrefs.GetFloat("fov",69);
        FirstPersonRig.Sensitivity=PlayerPrefs.GetFloat("sensitivity",1);
        if(testing)AudioListener.pause=true;
        AudioListener.volume=PlayerPrefs.GetFloat("volume",.78f);
        if(!testing)ApplyFramePacing();
        if(act==0&&!testing&&!displayInitialized){
            displayInitialized=true;
            StartCoroutine(FirstDisplay());
        }
    }
    static bool displayInitialized;
    System.Collections.IEnumerator FirstDisplay()
    {
        // Unity restores the last native window itself. Respect launch flags and avoid
        // resetting swap chains when changing scenes or changing only the FPS cap.
        yield return null;
        yield return null;
        var args=System.Environment.GetCommandLineArgs();
        if(!args.Contains("-screen-fullscreen")&&!args.Contains("-screen-width")&&
            !PlayerPrefs.HasKey("displayRevision")&&Screen.fullScreenMode==FullScreenMode.ExclusiveFullScreen){
            var desktop=Screen.currentResolution;
            Debug.Log("DISPLAY migrating old exclusive settings to borderless");
            Screen.SetResolution(desktop.width,desktop.height,FullScreenMode.FullScreenWindow);
            yield return null;
            yield return null;
        }
        Debug.Log($"DISPLAY startup {SystemInfo.graphicsDeviceType} {Screen.fullScreenMode} {Screen.width}x{Screen.height}");
        ReadWindow();
    }
    void ReadWindow()
    {
        mode=Screen.fullScreenMode==FullScreenMode.ExclusiveFullScreen?0:
            Screen.fullScreenMode==FullScreenMode.Windowed?2:1;
        int i=System.Array.IndexOf(sizes,new Vector2Int(Screen.width,Screen.height));
        if(i>=0)resolution=i;
    }
    void ApplyFramePacing()
    {
        QualitySettings.vSyncCount=sync?1:0;
        Application.targetFrameRate=Limits[limit];
    }
    void ApplyDisplay()
    {
        var size=sizes[resolution];
        var window=new[]{FullScreenMode.ExclusiveFullScreen,FullScreenMode.FullScreenWindow,FullScreenMode.Windowed}[mode];
        if(Screen.width!=size.x||Screen.height!=size.y||Screen.fullScreenMode!=window){
            Debug.Log($"DISPLAY requested {window} {size.x}x{size.y}");
            Screen.SetResolution(size.x,size.y,window);
        }
        ApplyFramePacing();
        PlayerPrefs.SetInt("displayRevision",1);
        PlayerPrefs.SetInt("width",size.x);PlayerPrefs.SetInt("height",size.y);
        PlayerPrefs.SetInt("limit",limit);PlayerPrefs.SetInt("mode",mode);
        PlayerPrefs.SetInt("sync",sync?1:0);
        PlayerPrefs.Save();
    }
    bool Button(float x,float y,float w,string label,int size=25)
    {
        Rect r=new Rect(x,y,w,45);
        bool over=r.Contains(Event.current.mousePosition);
        Text(x,y,w,45,(over?"›  ":"   ")+label,size,over?gold:Color.white);
        return GUI.Button(r,GUIContent.none,GUIStyle.none);
    }
    void Cycle(float y,string label,string value,ref int index,int count)
    {
        Text(262,y,385,44,label,21,Color.white);
        Text(635,y,305,44,value,20,gold,TextAnchor.MiddleCenter);
        if(Button(569,y,90,"‹",19))index=(index+count-1)%count;
        if(Button(921,y,90,"›",19))index=(index+1)%count;
    }
    float Slider(float y,string label,string key,float value,float lo,float hi,float scale=100)
    {
        Text(262,y,398,44,label,21,Color.white);
        var amount=InverseLerp(lo,hi,value);
        GUI.color=new Color(.37f,.38f,.42f);
        GUI.DrawTexture(new Rect(630,y+21,280,3),Texture2D.whiteTexture);
        GUI.color=gold;
        GUI.DrawTexture(new Rect(630,y+21,280*amount,3),Texture2D.whiteTexture);
        GUI.DrawTexture(new Rect(627+280*amount,y+14,6,17),Texture2D.whiteTexture);
        GUI.color=Color.white;
        var next=GUI.HorizontalSlider(new Rect(630,y+16,280,26),value,lo,hi,GUIStyle.none,GUIStyle.none);
        Text(918,y,100,44,RoundToInt(next*scale)+(scale==1?"°":"%"),19,gold,TextAnchor.MiddleCenter);
        if(next!=value)PlayerPrefs.SetFloat(key,next);
        return next;
    }
    void Menu()
    {
        Panel(-3000,-3000,7200,7200,page!=0?.87f:paused?.67f:.13f);
        if(page==2){
            Text(209,56,900,60,L("CREDITS","АВТОРЫ"),37,gold);
            scroll=GUI.BeginScrollView(new Rect(212,137,866,442),scroll,new Rect(0,0,830,1720));
            Text(6,0,812,1700,Resources.Load<TextAsset>("Credits").text,18,Color.white,TextAnchor.UpperLeft);
            GUI.EndScrollView();
            if(Button(206,595,370,L("Back","Назад")))page=0;
            return;
        }
        if(page==1){
            Text(262,53,800,65,L("SETTINGS","НАСТРОЙКИ"),40,gold);
            Cycle(130,L("Window mode","Режим экрана"),new[]{L("Fullscreen","Полный экран"),L("Borderless","Без рамки"),L("Windowed","Оконный")}[mode],ref mode,3);
            Cycle(183,L("Resolution","Разрешение"),sizes[resolution].x+" × "+sizes[resolution].y,ref resolution,sizes.Length);
            Cycle(236,L("FPS limit","Ограничение FPS"),limit==4?L("Unlimited","Без лимита"):Limits[limit].ToString(),ref limit,5);
            int toggle=sync?1:0;
            Cycle(289,"V-Sync",sync?L("On","Вкл."):L("Off","Выкл."),ref toggle,2);
            sync=toggle==1;
            if(sync)Text(264,328,805,32,L("V-Sync overrides the FPS limit.","При V-Sync частоту кадров задаёт монитор."),15,gold);
            FirstPersonRig.Fov=Slider(367,L("Field of view","Угол обзора"),"fov",FirstPersonRig.Fov,55,96,1);
            FirstPersonRig.Sensitivity=Slider(420,L("Mouse sensitivity","Чувствительность мыши"),"sensitivity",FirstPersonRig.Sensitivity,.2f,2.4f);
            player.Tape.intensity=Slider(473,L("VHS filter","Фильтр VHS"),"tape.fx",player.Tape.intensity,0,1);
            AudioListener.volume=Slider(526,L("Volume","Громкость"),"volume",AudioListener.volume,0,1);
            if(Button(233,604,315,L("Apply","Применить"))){
                if(!testing)ApplyDisplay();
                if(paused&&!looking&&scene!=Scene.Diner&&scene!=Scene.Ceremony)player.Eye.fieldOfView=FirstPersonRig.Fov;
                page=0;
            }
            if(Button(753,604,280,L("Back","Назад")))page=0;
            return;
        }
        if(!paused){
            if(Button(1024,27,105,"EN",20)&&talk.Language!="en")talk.Load("en");
            Text(1130,27,24,45,"/",19,gold);
            if(Button(1145,27,105,"RU",20)&&talk.Language!="ru")talk.Load("ru");
        }
        Text(81,259,700,34,T("place"),18,gold);
        Text(74,288,843,120,T(paused?"pause":"title"),74,new Color(1,.38f,.34f));
        Text(82,537,780,118,T(paused?"controls":"fiction"),16,Color.white);
        if(Button(894,219,358,paused?T("resume"):L("Play","Играть"))){
            if(paused)Pause(false);else BeginIntro();
        }
        if(Button(894,289,358,L("Settings","Настройки"))){
            ReadWindow();
            limit=Clamp(PlayerPrefs.GetInt("limit",1),0,4);
            sync=QualitySettings.vSyncCount!=0;
            page=1;
        }
        if(Button(894,359,364,paused?T("menu"):L("Credits","Авторы"))){
            if(paused){Pause(false);Change(0);}else page=2;
        }
        if(Button(894,429,345,L("Exit","Выход"))){PlayerPrefs.Save();Application.Quit();}
    }
}
