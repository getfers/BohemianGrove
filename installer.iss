#define GameName "Bohemian Grove - Last Refill"
#define GameExe "BohemianGrove.exe"
#define BuildDir "Builds\StandaloneWindows64"
#ifndef GameVersion
  #define GameVersion "0.1.0"
#endif

[Setup]
AppId={{D90B5EF7-1513-46AD-A669-85188C44D43D}
AppName={#GameName}
AppVersion={#GameVersion}
AppPublisher=getfers
AppPublisherURL=https://github.com/getfers/BohemianGrove
AppUpdatesURL=https://github.com/getfers/BohemianGrove/releases
DefaultDirName={localappdata}\Programs\BohemianGrove
DefaultGroupName={#GameName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=Builds
OutputBaseFilename=BohemianGrove_Setup
UninstallDisplayIcon={app}\{#GameExe}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#BuildDir}\{#GameExe}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildDir}\UnityPlayer.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildDir}\*"; Excludes: "\{#GameExe},\UnityPlayer.dll,*.pdb,*_BackUpThisFolder_ButDontShipIt\*,*_BurstDebugInformation_DoNotShip\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#GameName}"; Filename: "{app}\{#GameExe}"; WorkingDir: "{app}"
Name: "{autodesktop}\{#GameName}"; Filename: "{app}\{#GameExe}"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#GameExe}"; WorkingDir: "{app}"; Description: "{cm:LaunchProgram,{#StringChange(GameName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
