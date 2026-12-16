using System;
using System.Collections.Generic;
using UnityEngine;

public sealed class StealthAndHiding : MonoBehaviour
{
    public readonly List<Light> beams=new List<Light>();
    public readonly List<Collider> bushes=new List<Collider>();
    public event Action Spotted;
    public bool Hidden { get; private set; }
    public bool Chasing { get; private set; }
    public float Exposure { get; private set; }
    public void ResetArea()
    {
        bushes.Clear(); beams.Clear(); Hidden=Chasing=false; Exposure=0;
    }
    public void BeginChase() { Exposure=0; Chasing=true; }
    public void Tick(bool crouching,float dt)
    {
        Hidden=false;
        Vector3 target=transform.position+Vector3.up*(crouching?.68f:1.38f);
        if(crouching) foreach(var b in bushes)
            if(b && b.enabled && b.bounds.Contains(target)) { Hidden=true; break; }
        bool lit=false;
        if(!Hidden) foreach(var l in beams) {
            if(!l || !l.isActiveAndEnabled || l.type!=LightType.Spot) continue;
            var ray=target-l.transform.position;
            if(ray.sqrMagnitude>l.range*l.range) continue;
            if(Vector3.Dot(ray.normalized,l.transform.forward)<Mathf.Cos(l.spotAngle*Mathf.Deg2Rad*.5f)) continue;
            // World solids occlude the light. The player and triggers never block this query.
            if(!Physics.Linecast(l.transform.position,target,1<<0,QueryTriggerInteraction.Ignore)) {lit=true; break;}
        }
        Exposure=Mathf.Clamp01(Exposure+dt*(lit?(Chasing?.84f:1.25f):-1.6f));
        if(Exposure>=1) {
            Exposure=0;
            if(!Chasing) BeginChase();
            Spotted?.Invoke();
        }
    }
}
