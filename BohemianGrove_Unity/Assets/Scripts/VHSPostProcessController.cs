using UnityEngine;

public sealed class VHSPostProcessController : MonoBehaviour
{
    public float intensity=.64f, unrest;
    void LateUpdate()
    {
        Shader.SetGlobalFloat("_TapeLevel",intensity);
        Shader.SetGlobalFloat("_TapeFear",unrest);
    }
}
