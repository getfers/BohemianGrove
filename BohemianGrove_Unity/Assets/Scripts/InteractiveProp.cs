using UnityEngine;
using System;

public sealed class InteractiveProp : MonoBehaviour
{
    public enum Kind { Inspect, Eat, Drink, Take, EquipRobe, Door, Position }
    public Kind type;
    public string key;
    public int uses=1;
    public Transform movingPart;
    public GameObject[] portions;
    public bool Equipped { get; private set; }
    public event Action<InteractiveProp> Used;
    float angle;
    Quaternion start;
    public bool Use()
    {
        if(uses<=0) return false;
        uses--;
        switch(type) {
            case Kind.Eat:
                if(portions!=null && uses<portions.Length) portions[uses].SetActive(false);
                break;
            case Kind.Drink:
                if(movingPart) movingPart.localPosition-=Vector3.up*.034f;
                break;
            case Kind.Take: gameObject.SetActive(false); break;
            case Kind.EquipRobe: Equipped=true; break;
            case Kind.Door:
                start=movingPart.localRotation;
                angle=0; enabled=true; break;
        }
        Used?.Invoke(this);
        return true;
    }
    void Update()
    {
        if(type!=Kind.Door || uses>0) { enabled=false; return; }
        angle=Mathf.MoveTowards(angle,100,Time.deltaTime*92);
        movingPart.localRotation=start*Quaternion.Euler(0,angle,0);
        if(angle>=100) enabled=false;
    }
}
