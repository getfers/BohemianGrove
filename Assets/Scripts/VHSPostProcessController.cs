using UnityEngine;

[RequireComponent(typeof(Camera))]
public sealed class VHSPostProcessController : MonoBehaviour
{
    [Range(0,1)] public float intensity=.65f;
    [Range(0,1)] public float unrest;
    Material effect;
    void Awake()
    {
        Shader shader=Resources.Load<Shader>("Tape");
        if(shader && shader.isSupported) effect=new Material(shader);
        else Debug.LogWarning("Tape shader unavailable. Falling back to clean image.");
    }
    void OnRenderImage(RenderTexture src,RenderTexture dst)
    {
        if(!effect || intensity<=0) {Graphics.Blit(src,dst); return;}
        effect.SetVector("_Tape",new Vector4(intensity,unrest,Time.unscaledTime,src.width/(float)src.height));
        Graphics.Blit(src,dst,effect);
    }
    void OnDestroy() { if(effect) Destroy(effect); }
}
