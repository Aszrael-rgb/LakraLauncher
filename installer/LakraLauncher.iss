#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif

[Setup]
AppId={{A57D8EE6-B9A8-42F5-9A19-A62128B35C7B}
AppName=LakraLauncher
AppVersion={#AppVersion}
AppVerName=LakraLauncher {#AppVersion}
AppPublisher=Aszrael-rgb
DefaultDirName={localappdata}\Programs\LakraLauncher
DefaultGroupName=LakraLauncher
UninstallDisplayName=LakraLauncher
UninstallDisplayIcon={app}\lakra_launcher.exe
SetupIconFile=..\windows\runner\resources\app_icon.ico
OutputDir=..\dist
OutputBaseFilename=LakraLauncher-Setup-x64
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
PrivilegesRequired=lowest
CloseApplications=yes
RestartApplications=no
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
VersionInfoVersion={#AppVersion}.0
VersionInfoProductName=LakraLauncher
VersionInfoProductVersion={#AppVersion}

[Tasks]
Name: "desktopicon"; Description: "Crear un acceso directo en el escritorio"; GroupDescription: "Accesos directos:"; Flags: unchecked

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\LakraLauncher"; Filename: "{app}\lakra_launcher.exe"
Name: "{autodesktop}\LakraLauncher"; Filename: "{app}\lakra_launcher.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\lakra_launcher.exe"; Description: "Iniciar LakraLauncher"; Flags: postinstall nowait skipifsilent

[UninstallRun]
; Tarea de inicio con Windows que registra la aplicación.
Filename: "{sys}\schtasks.exe"; Parameters: "/Delete /TN ""LakraLauncher ({username})"" /F"; Flags: runhidden; RunOnceId: "DeleteStartupTask"

[Code]
procedure CurStepChanged(CurStep: TSetupStep);
var
  ResultCode: Integer;
begin
  if (CurStep = ssPostInstall) and WizardSilent then
    Exec(ExpandConstant('{app}\lakra_launcher.exe'), '', '', SW_SHOWNORMAL, ewNoWait, ResultCode);
end;
