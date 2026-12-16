using UnityEngine;
using System.Collections.Generic;

public sealed class Soundstage : MonoBehaviour
{
    readonly Dictionary<string,AudioClip> clips=new Dictionary<string,AudioClip>();
    readonly List<AudioClip> made=new List<AudioClip>();
    AudioSource channel;

    public void Init()
    {
        channel=gameObject.AddComponent<AudioSource>();
        Compose("sting",3,false);
        Compose("outro",32,true);
    }
    AudioClip Get(string key)
    {
        key=key switch{
            "floor"=>"wood0"+Random.Range(1,4),"needles" or "gravel"=>"leaves0"+Random.Range(1,3),
            "shout"=>"sting","cloth"=>"paper","switch"=>"click","carDoor"=>"door",
            "cutlery"=>"bite","ignite"=>"creak","house"=>"room",_=>key
        };
        if(!clips.TryGetValue(key,out var clip))
            clips[key]=clip=Resources.Load<AudioClip>("Audio/"+key);
        return clip;
    }
    public void Cue(string key,float amount=1)
    {
        var clip=Get(key);
        if(clip) channel.PlayOneShot(clip,amount);
    }
    public void Loop(GameObject owner,string key,float volume,float radius=0)
    {
        var clip=Get(key);
        if(!clip) return;
        var source=owner.AddComponent<AudioSource>();
        if(key=="idle"||key=="suv")source.pitch=.68f;
        source.clip=clip; source.loop=true; source.volume=volume;
        if(radius>0) {
            source.spatialBlend=1; source.rolloffMode=AudioRolloffMode.Linear;
            source.minDistance=radius*.16f; source.maxDistance=radius;
        }
        source.Play();
    }
    // Only the two non-diegetic cues are synthesized. Recorded overrides take precedence.
    void Compose(string key,int seconds,bool music)
    {
        if(Get(key)) return;
        const int sr=24000;
        float[] data=new float[sr*seconds];
        int[] notes={0,7,10,14, 3,10,15,19, -4,3,7,10, -2,5,8,12};
        for(int i=0;i<data.Length;i++) {
            float t=i/(float)sr;
            float v=0;
            if(music) {
                for(int j=0;j<4;j++) {
                    float age=t%4-j*.24f;
                    if(age<0) continue;
                    float hz=110*Mathf.Pow(2,notes[((int)t/4%4)*4+j]/12f);
                    float phase=6.283185f*hz*age+.15f*Mathf.Sin(12*t);
                    v+=(Mathf.Sin(phase)+.47f*Mathf.Sin(phase*1.004f))*Mathf.Min(1,age*5)*Mathf.Exp(-age*.64f)*.13f;
                }
                v*=Mathf.Clamp01((4-t%4)*3)*Mathf.Clamp01((seconds-t)*.33f);
            } else {
                v=Mathf.Sin(246*t+54*(1-Mathf.Exp(-18*t)))*Mathf.Exp(-2.7f*t)*.81f;
            }
            data[i]=v;
        }
        var c=AudioClip.Create(key,data.Length,1,sr,false);
        c.SetData(data,0); made.Add(c); clips[key]=c;
    }
    void OnDestroy() { foreach(var clip in made) Destroy(clip); }
}
