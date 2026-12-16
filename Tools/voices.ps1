# Optional. Shipped WAVs are ready for import. Run from repository root with Windows PowerShell.
$ErrorActionPreference='Stop'
$script=Get-Content Godot/broadcasts.json -Raw -Encoding UTF8 | ConvertFrom-Json
$out=New-Item -ItemType Directory -Force Godot/audio
$voice=New-Object -ComObject SAPI.SpVoice
foreach($lang in 'en','ru'){
 foreach($scene in $script.$lang.psobject.Properties){
  $who=if($lang -eq 'ru'){'Irina'}elseif($scene.Name -eq 'intro'){'David'}else{'Zira'}
  $token=$voice.GetVoices()|Where-Object {$_.GetDescription() -match $who}|Select-Object -First 1
  if(!$token){throw "Missing SAPI voice $who"}
  $voice.Voice=$token
  $voice.Rate=if($scene.Name -eq 'intro'){-1}else{0}
  $i=0
  foreach($text in $scene.Value){
   $file=Join-Path $out.FullName "$($lang)_$($scene.Name)_$i.wav"
   $stream=New-Object -ComObject SAPI.SpFileStream
   $format=New-Object -ComObject SAPI.SpAudioFormat
   $format.Type=22
   $stream.Format=$format
   $stream.Open($file,3,$false)
   try {$voice.AudioOutputStream=$stream; $null=$voice.Speak($text,0)}
   finally {$stream.Close()}
   $i++
  }
 }
}
