using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using UnityEngine.SceneManagement;

public static class BuildScript
{
    static readonly string[] Names={"00_MainMenu","01_Diner","02_HouseAndPerimeter","03_OwlRitual","04_NextNightEnding"};
    public static void Stylize() => PhotoImport.Stylize();

    static void Pipeline()
    {
        const string path="Assets/MonteRio.asset";
        var urp=AssetDatabase.LoadAssetAtPath<UniversalRenderPipelineAsset>(path);
        if(!urp) {
            var renderer=ScriptableObject.CreateInstance<UniversalRendererData>();
            AssetDatabase.CreateAsset(renderer,"Assets/MonteRioRenderer.asset");
            var tape=new Material(AssetDatabase.LoadAssetAtPath<Shader>("Assets/Resources/VHS.shader"));
            AssetDatabase.CreateAsset(tape,"Assets/Tape.mat");
            var feature=ScriptableObject.CreateInstance<FullScreenPassRendererFeature>();
            feature.name="VHS colour bleed";
            feature.passMaterial=tape;
            feature.fetchColorBuffer=true;
            AssetDatabase.AddObjectToAsset(feature,renderer);
            renderer.rendererFeatures.Add(feature);
            feature.Create();
            EditorUtility.SetDirty(renderer);
            urp=UniversalRenderPipelineAsset.Create(renderer);
            AssetDatabase.CreateAsset(urp,path);
        }
        var config=new SerializedObject(urp);
        foreach(var field in new[]{"m_AdditionalLightShadowsSupported","m_SoftShadowsSupported","m_MainLightShadowsSupported"})
            config.FindProperty(field).boolValue=true;
        config.FindProperty("m_AdditionalLightsShadowmapResolution").intValue=4096;
        config.ApplyModifiedPropertiesWithoutUndo();
        urp.shadowDistance=55;
        urp.maxAdditionalLightsCount=8;
        urp.renderScale=1;
        GraphicsSettings.defaultRenderPipeline=urp;
        QualitySettings.renderPipeline=urp;
        QualitySettings.vSyncCount=0;
        EditorUtility.SetDirty(urp);
        PlayerSettings.SplashScreen.show=false;
        PlayerSettings.companyName="getfers";
        PlayerSettings.productName="Bohemian Grove - Last Refill Unity";
        PlayerSettings.bundleVersion="2.0.1";
        PlayerSettings.fullScreenMode=FullScreenMode.FullScreenWindow;
        PlayerSettings.SetUseDefaultGraphicsAPIs(BuildTarget.StandaloneWindows64,false);
        PlayerSettings.SetGraphicsAPIs(BuildTarget.StandaloneWindows64,new[]{GraphicsDeviceType.Direct3D11,GraphicsDeviceType.Direct3D12});
        PlayerSettings.defaultIsNativeResolution=true;
        PlayerSettings.resizableWindow=true;
        PlayerSettings.colorSpace=ColorSpace.Gamma;
        PlayerSettings.SetScriptingBackend(NamedBuildTarget.Standalone,ScriptingImplementation.Mono2x);
        AssetDatabase.SaveAssets();
    }
    [MenuItem("Last Refill/Build all scenes for Windows")]
    public static void BuildAllAndCompile()
    {
        Pipeline();
        Directory.CreateDirectory("Assets/Scenes");
        var paths=Names.Select(n=>"Assets/Scenes/"+n+".unity").ToArray();
        for(int i=0;i<paths.Length;i++) {
            var s=EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
            var controller=new GameObject(Names[i]).AddComponent<NightStory>();
            controller.act=i;
            RenderSettings.fog=true;
            RenderSettings.fogMode=FogMode.ExponentialSquared;
            if(!EditorSceneManager.SaveScene(s,paths[i]))throw new BuildFailedException(paths[i]);
        }
        EditorBuildSettings.scenes=paths.Select(p=>new EditorBuildSettingsScene(p,true)).ToArray();
        EditorSceneManager.OpenScene(paths[0]);
        AssetDatabase.SaveAssets();
        var output=Path.GetFullPath("../Builds/Windows");
        Directory.CreateDirectory(output);
        var report=BuildPipeline.BuildPlayer(new BuildPlayerOptions{
            scenes=paths,target=BuildTarget.StandaloneWindows64,
            locationPathName=Path.Combine(output,"BohemianGrove.exe"),
            options=BuildOptions.None
        });
        if(report.summary.result!=BuildResult.Succeeded)throw new BuildFailedException(report.summary.result.ToString());
        Debug.Log("Build result "+report.summary.result+" "+report.summary.totalSize);
    }
}
