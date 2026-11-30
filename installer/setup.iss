; per-user installer for مدیر دانلود
#ifndef MyAppVersion
  #define MyAppVersion "0.5.0"
#endif

#define MyAppName "مدیر دانلود"
#define MyAppExeName "download_manager.exe"

[Setup]
AppId={{A7C3E5B1-4D2F-4A88-9C1E-6B0D2F8A11C4}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher=Download Manager
DefaultDirName={localappdata}\Programs\DownloadManager
PrivilegesRequired=lowest
DisableProgramGroupPage=yes
OutputDir=..\build\installer
OutputBaseFilename=DownloadManager-Setup-{#MyAppVersion}
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayIcon={app}\{#MyAppExeName}
WizardStyle=modern

[Tasks]
Name: "desktopicon"; Description: "نماد روی دسکتاپ"; GroupDescription: "نمادها:"

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{userprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{userdesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "اجرای مدیر دانلود"; Flags: nowait postinstall skipifsilent
