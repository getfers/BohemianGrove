using UnityEngine;
using static UnityEngine.Mathf;

public sealed class FirstPersonRig : MonoBehaviour
{
    public Camera Eye { get; private set; }
    public VHSPostProcessController Tape { get; private set; }
    public bool Crouched { get; private set; }
    public bool Seated;
    public bool Lit { get=>lightCone.enabled; set=>lightCone.enabled=value; }
    public static float Fov=69,Sensitivity=1;
    public float yaw,pitch;
    float fall,travel,step;
    CharacterController body;
    Light lightCone;
    Soundstage sound;
    public void Init(Soundstage s)
    {
        sound=s;
        gameObject.layer=2;
        body=gameObject.AddComponent<CharacterController>();
        body.radius=.281f; body.skinWidth=.035f; body.stepOffset=.265f;
        Eye=new GameObject("Eyes").AddComponent<Camera>();
        Eye.transform.SetParent(transform,false);
        Eye.tag="MainCamera";
        Eye.gameObject.AddComponent<AudioListener>();
        Eye.clearFlags=CameraClearFlags.SolidColor;
        Eye.nearClipPlane=.034f; Eye.farClipPlane=138;
        Eye.renderingPath=RenderingPath.Forward;
        Tape=Eye.gameObject.AddComponent<VHSPostProcessController>();
        lightCone=new GameObject("Handheld").AddComponent<Light>();
        lightCone.transform.SetParent(transform,false);
        lightCone.type=LightType.Spot;
        lightCone.spotAngle=51; lightCone.innerSpotAngle=27;
        lightCone.range=29; lightCone.intensity=13f;
        lightCone.color=new Color(1,.919f,.758f);
        lightCone.shadows=LightShadows.Soft;
        lightCone.shadowBias=.027f;
        lightCone.renderMode=LightRenderMode.ForcePixel;
        Lit=false;
    }

    public void Place(Vector3 feet,float y=0,float p=0,bool sit=false)
    {
        body.enabled=false;
        transform.position=feet; yaw=y; pitch=p;
        Seated=sit; Crouched=false; fall=travel=step=0;
        body.height=1.77f; body.center=Vector3.up*.885f;
        body.enabled=true;
        Eye.backgroundColor=RenderSettings.fogColor;
        Eye.fieldOfView=sit?34:Fov;
        Pose(0,true);
        Physics.SyncTransforms();
    }
    public void Pose(float dt,bool snap=false)
    {
        float h=Seated?1.291f:Crouched?.826f:1.602f;
        var cam=Eye.transform;
        cam.localPosition=Vector3.up*(snap?h:MoveTowards(cam.localPosition.y,h+.019f*Sin(travel*8),dt*4));
        cam.rotation=Quaternion.Euler(pitch,yaw,0);
        lightCone.transform.position=cam.position+cam.right*.167f-cam.up*.177f;
        lightCone.transform.rotation=snap?cam.rotation:Quaternion.Slerp(lightCone.transform.rotation,cam.rotation,1-Exp(-dt*12));
    }
    public void Look(float dt)
    {
        yaw+=Input.GetAxisRaw("Mouse X")*2.15f*Sensitivity;
        pitch=Clamp(pitch-Input.GetAxisRaw("Mouse Y")*2.15f*Sensitivity,-79,81);
        if(Seated) yaw=Clamp(yaw,-84,84);
        Pose(dt);
    }
    public void Walk(float dt,float speed,bool outside,bool forceLow)
    {
        Crouched=forceLow||Input.GetKey(KeyCode.LeftControl)||Input.GetKey(KeyCode.RightControl);
        body.height=Crouched?1.03f:1.77f;
        body.center=Vector3.up*(body.height*.5f);
        var move=Quaternion.Euler(0,yaw,0)*Vector3.ClampMagnitude(new Vector3(
            Input.GetAxisRaw("Horizontal"),0,Input.GetAxisRaw("Vertical")),1);
        if(Crouched) speed=1.28f;
        fall=body.isGrounded?-2:Max(-18,fall-dt*18);
        var before=transform.position;
        body.Move((speed*move+Vector3.up*fall)*dt);
        var delta=transform.position-before;
        delta.y=0; travel+=delta.magnitude; step+=delta.magnitude;
        if(step>.82f) {
            step=0;
            sound.Cue(outside?"needles":"floor",Crouched?.22f:.53f);
        }
    }
    public void Limit(Vector3 target)
    {
        var offset=target-transform.position;
        if(offset.sqrMagnitude>.000001f) body.Move(offset);
    }
    public InteractiveProp Aim()
    {
        if(Physics.Raycast(Eye.transform.position,Eye.transform.forward,out var hit,2.77f,1,QueryTriggerInteraction.Ignore))
            return hit.collider.GetComponentInParent<InteractiveProp>();
        return null;
    }
}
