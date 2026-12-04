; Inno Setup script. Built by scripts/package_windows.sh, which passes AppVersion.
; AppId identifies the app for upgrades and uninstall: never change it.
[Setup]
AppId={{9B83352E-A68C-4F1B-AB0C-C633F1A18410}
AppName=ImmunoAtlas
AppVersion={#AppVersion}
AppPublisher=reeper316099
DefaultDirName={autopf}\ImmunoAtlas
DisableProgramGroupPage=yes
; Installs for the current user, so no administrator prompt.
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist
OutputBaseFilename=ImmunoAtlas-{#AppVersion}-windows-setup
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\immunoatlas.exe
Compression=lzma2
SolidCompression=yes

[Tasks]
Name: desktopicon; Description: "Create a desktop shortcut"; Flags: unchecked

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{autoprograms}\ImmunoAtlas"; Filename: "{app}\immunoatlas.exe"
Name: "{autodesktop}\ImmunoAtlas"; Filename: "{app}\immunoatlas.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\immunoatlas.exe"; Description: "Open ImmunoAtlas"; Flags: nowait postinstall skipifsilent
