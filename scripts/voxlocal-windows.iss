#define MyAppName "VoxLocal"
#define MyAppVersion "1.0.0"
#define MyAppExeName "voxlocal.exe"

[Setup]
AppId={{A9B1A587-6DF2-4F47-BECA-1020B0D1388C}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
DefaultDirName={localappdata}\Programs\VoxLocal
DefaultGroupName={#MyAppName}
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\voxlocal\build
OutputBaseFilename=VoxLocal-Setup-x64
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\{#MyAppExeName}

[Files]
Source: "..\voxlocal\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\VoxLocal"; Filename: "{app}\{#MyAppExeName}"

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch VoxLocal"; Flags: nowait postinstall skipifsilent
