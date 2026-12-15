# Windows x64, PowerShell 7, Node.js 22+. No account or license file required.
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
Set-Location (Split-Path -Parent $PSScriptRoot)
$base='https://github.com/godotengine/godot-builds/releases/download/4.5.1-stable/'
$work=New-Item -ItemType Directory -Force .checks/godot-build
function Get-VerifiedArchive($name,$hash) {
    $file=Join-Path $work.FullName $name
    if (!(Test-Path -LiteralPath $file)) {
        Invoke-WebRequest -Uri ($base+$name) -OutFile $file
    }
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $hash) {throw "Invalid SHA-256 for $file"}
    return $file
}
$editor=Get-VerifiedArchive 'Godot_v4.5.1-stable_win64.exe.zip' 'defccc78669e644861b4247626b01ae362cd9f23975edf19c8bfd2eb1f6a1783'
$tpz=Get-VerifiedArchive 'Godot_v4.5.1-stable_export_templates.tpz' '1998af37f1387684e2c211cdb483daf492fc64dc6b12096bddcdca25b6910c86'
Expand-Archive -LiteralPath $editor -DestinationPath $work.FullName -Force
New-Item -ItemType File -Force (Join-Path $work.FullName '_sc_') | Out-Null
$folder=New-Item -ItemType Directory -Force (Join-Path $work.FullName 'editor_data/export_templates/4.5.1.stable')
$archive=[IO.Compression.ZipFile]::OpenRead($tpz)
try {
    foreach ($entry in $archive.Entries | Where-Object Name -Match '^windows_(release|debug)_x86_64(_console)?\.exe$|^version\.txt$') {
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry,(Join-Path $folder.FullName $entry.Name),$true)
    }
} finally { $archive.Dispose() }
$godot=Join-Path $work.FullName 'Godot_v4.5.1-stable_win64_console.exe'
function Invoke-GameCheck([string[]]$Arguments) {
    $lines=& $godot --headless --path Godot @Arguments 2>&1
    $code=$LASTEXITCODE
    $lines | Select-Object -Last 8 | Write-Output
    if ($Arguments -contains '--script') {
        foreach ($lang in @('en','ru')) {
            if (!($lines -match "Completed $lang failures=0")) {throw "Incomplete story test for $lang"}
        }
    }
    if ($code -ne 0 -or ($lines -match 'SCRIPT ERROR:|^ERROR:')) { $lines | Write-Output; throw "Godot failed: $Arguments" }
    return
}
node Tools/prepare-godot.mjs
if ($LASTEXITCODE) {throw 'Material, sound or story preparation failed'}
Invoke-GameCheck @('--editor','--import','--quit')
Invoke-GameCheck @('--script','res://tests/play.gd','--quit-after','600')
Invoke-GameCheck @('--export-release','Windows Desktop','../Builds/Godot/BohemianGrove.exe')
Push-Location Builds/Godot
try {
    $app=(Resolve-Path BohemianGrove.exe).Path
    $process=Start-Process -FilePath $app -WindowStyle Hidden -PassThru -ArgumentList '--headless','--log-file','startup.log','--','--smoke-test'
    if (!$process.WaitForExit(35000) -or $process.ExitCode -ne 0 -or !(Select-String -Path startup.log -SimpleMatch 'Last Refill startup OK') -or (Select-String -Path startup.log -Pattern 'ERROR:')) {throw 'Player failed startup test'}
    Compress-Archive -LiteralPath $app -DestinationPath 'BohemianGrove-Windows-x64.zip' -Force -CompressionLevel Optimal
    $checks=foreach ($file in @('BohemianGrove.exe','BohemianGrove-Windows-x64.zip')) {
        (Get-FileHash $file -Algorithm SHA256).Hash.ToLowerInvariant()+'  '+$file
    }
    [IO.File]::WriteAllLines((Join-Path $PWD 'SHA256SUMS.txt'),$checks,[Text.Encoding]::ASCII)
    $checks
} finally { Pop-Location }
