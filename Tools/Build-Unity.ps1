param(
  [string]$Editor='C:\Program Files\Unity\Hub\Editor\6000.7.0f1\Editor\Unity.exe',
  [switch]$PackageOnly
)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$project=Join-Path $root 'BohemianGrove_Unity'
$builds=New-Item -ItemType Directory -Force (Join-Path $root 'Builds')
$player=Join-Path $builds.FullName 'Windows'
$log=Join-Path $builds.FullName 'Unity.log'
if(!$PackageOnly){
    $proc=Start-Process -FilePath $Editor -PassThru -WindowStyle Hidden -ArgumentList "-batchmode -nographics -quit -projectPath `"$project`" -executeMethod BuildScript.BuildAllAndCompile -logFile `"$log`""
    $proc.WaitForExit()
    if($proc.ExitCode -or (Select-String -Path $log -Pattern 'Shader error|error CS') -or !(Select-String -Path $log -SimpleMatch 'Build result Succeeded')){
        throw "Unity build failed. See $log"
    }
}
foreach($entry in 'BohemianGrove.exe','UnityPlayer.dll','BohemianGrove_Data/globalgamemanagers','MonoBleedingEdge'){
    if(!(Test-Path (Join-Path $player $entry))){throw "Missing $entry"}
}
$items=Get-ChildItem -LiteralPath $player |Where-Object {
    $_.Name -in 'BohemianGrove_Data','MonoBleedingEdge','D3D12','BohemianGrove.exe','UnityCrashHandler64.exe' -or $_.Extension -eq '.dll'
}
$zip=Join-Path $builds.FullName 'BohemianGrove_Win64.zip'
Compress-Archive -LiteralPath $items.FullName -DestinationPath $zip -Force -CompressionLevel Optimal
$hash=(Get-FileHash $zip -Algorithm SHA256).Hash.ToLowerInvariant()
Set-Content -LiteralPath "$zip.sha256" -Value "$hash  BohemianGrove_Win64.zip" -Encoding ascii
Write-Output "$zip  $hash"
