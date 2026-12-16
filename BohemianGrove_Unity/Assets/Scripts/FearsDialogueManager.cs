using System;
using System.Collections.Generic;
using UnityEngine;

public sealed class FearsDialogueManager : MonoBehaviour
{
    [Serializable] public class Label { public string id, text; }
    [Serializable] public class Choice { public string text, next; }
    [Serializable] public class Line
    {
        public string id, who, text, next, action;
        public Choice[] choices;
    }
    [Serializable] public class Book { public Label[] labels; public Line[] nodes; }

    readonly Dictionary<string,string> labels = new Dictionary<string,string>();
    readonly Dictionary<string,Line> lines = new Dictionary<string,Line>();
    public string Language { get; private set; }
    public bool Active => line != null;
    public string ActionKey => Active && shown == line.text.Length ? line.action : "";
    public string T(string id) => labels.TryGetValue(id, out var value) ? value : "[" + id + "]";
    public event Action<string> Chosen;
    public float lettersPerSecond = 34;
    Line line;
    int shown, selected;
    float delay,hold,clickDelay;
    public string Current=>line?.id;
    public bool CanChoose=>Active && shown>=line.text.Length && line.choices.Length>0;
    public void Reply(int n){
        string next=line.choices[n].next;
        Chosen?.Invoke(next);
        Show(next);
    }
    Action finished;
    AudioSource blips;
    AudioClip tick;
    bool ownsTick;

    public void Init()
    {
        Load(PlayerPrefs.GetString("tape.lang", Application.systemLanguage == SystemLanguage.Russian ? "ru" : "en"));
        blips = gameObject.AddComponent<AudioSource>();
        blips.volume = .48f;
        tick = Resources.Load<AudioClip>("Audio/tick");
        if (!tick)
        {
            ownsTick = true;
            float[] data = new float[410];
            for (int i=0;i<data.Length;i++)
                data[i] = Mathf.Sin(i*.21f)*Mathf.Exp(-i*.016f);
            tick = AudioClip.Create("Text key",data.Length,1,24000,false);
            tick.SetData(data,0);
        }
    }

    void OnDestroy() { if (ownsTick) Destroy(tick); }

    public void Load(string lang)
    {
        var asset = Resources.Load<TextAsset>("Story/"+lang);
        if (!asset) throw new InvalidOperationException("Missing Story/"+lang);
        var book = JsonUtility.FromJson<Book>(asset.text);
        labels.Clear(); lines.Clear();
        foreach(var l in book.labels) labels.Add(l.id,l.text);
        foreach(var n in book.nodes) lines.Add(n.id,n);
        Language = lang;
        if (Active) Show(line.id);
        if(System.Array.IndexOf(System.Environment.GetCommandLineArgs(),"-groveTest")<0)PlayerPrefs.SetString("tape.lang",lang);
    }

    public void Play(string id, Action done=null) { finished=done; Show(id); }
    public void Cancel() { line=null; finished=null; }

    void Show(string id)
    {
        if (string.IsNullOrEmpty(id)) {
            var done=finished; Cancel(); done?.Invoke(); return;
        }
        line=lines[id]; shown=selected=0; delay=0;
        float rate=Language=="ru"?.488f:.418f;
        if(UnityEngine.SceneManagement.SceneManager.GetActiveScene().buildIndex==1)rate*=1.078f;
        hold=Mathf.Max(1.7f,.58f+rate*line.text.Split(' ').Length);
    }

    public void CompleteAction(string id)
    {
        if (!string.IsNullOrEmpty(id) && ActionKey==id) Show(line.next);
    }

    public void Tick(float dt)
    {
        hold-=dt;clickDelay-=dt;
        bool go=Input.GetKeyDown(KeyCode.Space)||Input.GetKeyDown(KeyCode.Return)||Input.GetMouseButtonDown(0);
        if (shown<line.text.Length) {
            if (go) { shown=line.text.Length; return; }
            delay-=dt;
            bool click=false;
            while(delay<=0 && shown<line.text.Length) {
                char c=line.text[shown++];
                delay+=1f/Mathf.Max(1,lettersPerSecond)+(char.IsPunctuation(c)?.105f:0);
                if (char.IsLetterOrDigit(c)) click=true;
            }
            if(click&&clickDelay<=0) {
                clickDelay=.085f;
                blips.pitch=line.who=="M"?1.1f:.88f;
                blips.PlayOneShot(tick);
            }
            return;
        }
        if(ActionKey.Length>0) return;
        int count=line.choices.Length;
        if(count==0) { if(hold<=0) Show(line.next); return; }
        if(Input.GetKeyDown(KeyCode.UpArrow)||Input.GetKeyDown(KeyCode.W)) selected=(selected+count-1)%count;
        if(Input.GetKeyDown(KeyCode.DownArrow)||Input.GetKeyDown(KeyCode.S)) selected=(selected+1)%count;
        for(int i=0;i<count;i++) if(Input.GetKeyDown(KeyCode.Alpha1+i)) {selected=i; go=true;}
        if(go)Reply(selected);
    }

    public void Draw()
    {
        if (!Active || ActionKey.Length>0) return;
        bool choose=shown==line.text.Length && line.choices.Length>0;
        float y=choose?430:524;

        TapeUI.Text(208,y+9,750,28,T(line.who).ToUpperInvariant(),17,TapeUI.gold);
        TapeUI.Text(208,y+37,860,84,line.text.Substring(0,shown),21,Color.white);
        if(choose) for(int i=0;i<line.choices.Length;i++) {
            bool on=selected==i;
            TapeUI.Text(210,y+124+i*46,850,48,(on?"■  ":"    ")+(i+1)+"  "+line.choices[i].text,18,on?TapeUI.gold:Color.gray);
        }
        if(choose)TapeUI.Text(741,y+211,330,24,T("select"),14,Color.gray,TextAnchor.MiddleRight);
    }
}

public static class TapeUI
{
    public static readonly Color gold=new Color(1,.8f,.48f);
    static GUIStyle style;
    public static void Panel(float x,float y,float w,float h,float a)
    {
        GUI.color=new Color(.018f,.015f,.013f,a);
        GUI.DrawTexture(new Rect(x,y,w,h),Texture2D.whiteTexture);
        GUI.color=Color.white;
    }
    public static void Text(float x,float y,float w,float h,string s,int size,Color color,TextAnchor align=TextAnchor.MiddleLeft)
    {
        if(style==null) {
            style=new GUIStyle(GUI.skin.label);
            style.font=Font.CreateDynamicFontFromOSFont(new[]{"Consolas","Courier New","DejaVu Sans Mono","Arial"},24);
            style.fontStyle=FontStyle.Bold;
            style.wordWrap=true;
            style.richText=false;
        }
        style.fontSize=size;
        style.alignment=align;
        style.normal.textColor=Color.black;
        GUI.Label(new Rect(x+2,y+2,w,h),s,style);
        style.normal.textColor=color;
        GUI.Label(new Rect(x,y,w,h),s,style);
    }
}
