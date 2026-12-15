param([string]$Assemblies=".checks/unity/lib/net45")
$ErrorActionPreference='Stop'
Add-Type -Path "$PSHOME/Microsoft.CodeAnalysis.dll"
Add-Type -Path "$PSHOME/Microsoft.CodeAnalysis.CSharp.dll"
$parseOptions=[Microsoft.CodeAnalysis.CSharp.CSharpParseOptions]::Default.WithPreprocessorSymbols([string[]]@("UNITY_EDITOR"))
$trees = [Microsoft.CodeAnalysis.SyntaxTree[]]@(Get-ChildItem Assets/Scripts/*.cs | ForEach-Object {
  [Microsoft.CodeAnalysis.CSharp.CSharpSyntaxTree]::ParseText([IO.File]::ReadAllText($_.FullName),$parseOptions,$_.Name)
})
$fx = "$env:WINDIR/Microsoft.NET/Framework64/v4.0.30319"
$paths = @("$fx/mscorlib.dll","$fx/System.dll","$fx/System.Core.dll","$fx/netstandard.dll")
$paths += (Get-ChildItem "$Assemblies/UnityEngine*.dll").FullName
$refs = [Microsoft.CodeAnalysis.MetadataReference[]]@($paths | ForEach-Object {
  [Microsoft.CodeAnalysis.MetadataReference]::CreateFromFile($_)
})
$opts=[Microsoft.CodeAnalysis.CSharp.CSharpCompilationOptions]::new([Microsoft.CodeAnalysis.OutputKind]::DynamicallyLinkedLibrary)
$c=[Microsoft.CodeAnalysis.CSharp.CSharpCompilation]::Create("LastRefill",$trees,$refs,$opts)
$stream=[IO.MemoryStream]::new()
$result=$c.Emit($stream)
$result.Diagnostics | Where-Object Severity -ne Hidden | ForEach-Object { $_.ToString() }
if(!$result.Success){exit 1}
Write-Output "Runtime compiled: $($trees.Count) sources, $($stream.Length) bytes"
$stream.Dispose()
