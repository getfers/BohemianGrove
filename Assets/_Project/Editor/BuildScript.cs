using System;
using System.IO;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEngine;
using Process = System.Diagnostics.Process;
using ProcessStartInfo = System.Diagnostics.ProcessStartInfo;

public static class BuildScript
{
    const string ScenePath = "Assets/Scenes/MonteRio.unity";
    const string PlayerFolder = "Builds/StandaloneWindows64";
    const string Exe = "BohemianGrove.exe";
    static string Root => Directory.GetParent(Application.dataPath).FullName;

    [MenuItem("Last Refill/Build Windows x64")]
    public static void BuildWindows()
    {
        if (!BuildPipeline.IsBuildTargetSupported(BuildTargetGroup.Standalone, BuildTarget.StandaloneWindows64))
            throw new BuildFailedException("Install Windows Build Support for Unity " + Application.unityVersion);
        foreach (var file in new[] { ScenePath, "Assets/Resources/Story/en.json",
            "Assets/Resources/Story/ru.json", "Assets/Resources/Tape.shader", "Assets/Resources/Surface.shader" })
            if (!File.Exists(Path.Combine(Root, file))) throw new BuildFailedException("Missing " + file);

        var folder = Path.Combine(Root, PlayerFolder);
        Directory.CreateDirectory(folder);
        var oldName = PlayerSettings.productName;
        var oldCompany = PlayerSettings.companyName;
        try
        {
            PlayerSettings.productName = "Bohemian Grove - Last Refill";
            PlayerSettings.companyName = "getfers";
            var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions {
                scenes = new[] { ScenePath },
                locationPathName = Path.Combine(folder, Exe),
                target = BuildTarget.StandaloneWindows64,
                options = BuildOptions.None
            });
            if (report.summary.result != BuildResult.Succeeded)
                throw new BuildFailedException("Windows build: " + report.summary.result +
                    " (" + report.summary.totalErrors + " errors). See Editor.log.");
        }
        finally
        {
            PlayerSettings.productName = oldName;
            PlayerSettings.companyName = oldCompany;
        }
        foreach (var file in new[] { Exe, "UnityPlayer.dll", "BohemianGrove_Data/globalgamemanagers" })
            if (!File.Exists(Path.Combine(folder, file))) throw new BuildFailedException("Incomplete player: " + file);
        Debug.Log("Player built in " + folder);
    }

    [MenuItem("Last Refill/Build Windows + Installer")]
    public static void BuildInstaller()
    {
        if (Application.platform != RuntimePlatform.WindowsEditor)
            throw new BuildFailedException("The Inno Setup compiler runs on Windows.");
        var compiler = FindCompiler();
        BuildWindows();
        var info = new ProcessStartInfo {
            FileName = compiler,
            Arguments = "/Qp \"" + Path.Combine(Root, "installer.iss") + "\"",
            WorkingDirectory = Root, UseShellExecute = false, CreateNoWindow = true
        };
        using (var process = Process.Start(info))
        {
            if (process == null) throw new BuildFailedException("Could not start ISCC.");
            process.WaitForExit();
            if (process.ExitCode != 0) throw new BuildFailedException("ISCC exited with " + process.ExitCode);
        }
        var setup = Path.Combine(Root, "Builds/BohemianGrove_Setup.exe");
        if (!File.Exists(setup)) throw new BuildFailedException("Installer missing at " + setup);
        Debug.Log("Installer ready: " + setup);
        if (!Application.isBatchMode) EditorUtility.RevealInFinder(setup);
    }

    static string FindCompiler()
    {
        var configured = Environment.GetEnvironmentVariable("INNO_ISCC");
        if (!string.IsNullOrEmpty(configured) && File.Exists(configured)) return configured;
        foreach (var location in new[] {
            Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86),
            Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Programs") })
        {
            var candidate = Path.Combine(location, "Inno Setup 6", "ISCC.exe");
            if (File.Exists(candidate)) return candidate;
        }
        throw new BuildFailedException("Install Inno Setup 6.3+ or set INNO_ISCC to the full path of ISCC.exe.");
    }
}
