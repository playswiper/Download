#define MyAppName "Swiper"
#define MyAppVersion "2.1.0"
#define MyAppExeName "swiper.exe"
[Setup]
AppId={{7B3D1B51-9E1A-4D0A-9A4E-5C4F1A72B610}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher=Swiper
AppPublisherURL=https://www.playswiper.com/
DefaultDirName={localappdata}\Programs\Swiper
DefaultGroupName=Swiper
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=output
OutputBaseFilename=Swiper-Windows-Setup
SetupIconFile=swiper.ico
UninstallDisplayIcon={app}\swiper.exe
UninstallDisplayName=Swiper
UninstallStyle=modern
WizardStyle=modern dark hidebevels includetitlebar
WizardBackColor=black
WizardImageBackColor=black
WizardSmallImageBackColor=black
WizardResizable=no
WizardFontName=Fredoka
WizardFontSize=10
WizardTitleFontName=Fredoka
WizardTitleFontSize=18
WizardImageFile=swiper-installer.bmp
WizardSmallImageFile=swiper-small.bmp
Compression=lzma2
SolidCompression=yes
ArchitecturesInstallIn64BitMode=x64
ArchitecturesAllowed=x64
CloseApplications=yes
RestartApplications=no
SetupLogging=yes
Uninstallable=yes
[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
[Tasks]
Name: "desktopicon"; Description: "Create a Swiper desktop icon"; GroupDescription: "Shortcuts:"; Flags: unchecked
[Files]
Source: "..\..\native\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "Fredoka.ttf"; DestDir: "{app}"; Flags: ignoreversion
Source: "Fredoka.ttf"; Flags: dontcopy
[Icons]
Name: "{autoprograms}\Swiper"; Filename: "{app}\swiper.exe"; IconFilename: "{app}\swiper.exe"
Name: "{autodesktop}\Swiper"; Filename: "{app}\swiper.exe"; IconFilename: "{app}\swiper.exe"; Tasks: desktopicon
[Run]
Filename: "{app}\swiper.exe"; Description: "Launch Swiper"; Flags: postinstall nowait skipifsilent
[Code]
function AddFontResource(FileName: string): Integer; external 'AddFontResourceA@gdi32.dll stdcall';
function PrepareFredoka(const FontPath: string): Boolean;
begin
  Result := False;
  if FileExists(FontPath) then begin AddFontResource(FontPath); Result := True; end;
end;
function InitializeSetup(): Boolean;
begin
  ExtractTemporaryFile('Fredoka.ttf');
  PrepareFredoka(ExpandConstant('{tmp}\Fredoka.ttf'));
  Result := True;
end;
procedure InitializeWizard();
begin
  WizardForm.Font.Name := 'Fredoka';
  WizardForm.Caption := 'Swiper — Installer';
  WizardForm.WelcomeLabel1.Caption := 'WELCOME TO SWIPER';
  WizardForm.WelcomeLabel2.Caption := 'A clean install. A fresh run.' + #13#10 + 'Dodge. Survive. Repeat.';
  WizardForm.FinishedLabel.Caption := 'Swiper is ready.' + #13#10 + 'Launch the game and start your run.';
end;
function InitializeUninstall(): Boolean;
begin
  PrepareFredoka(ExpandConstant('{app}\Fredoka.ttf'));
  UninstallProgressForm.Font.Name := 'Fredoka';
  UninstallProgressForm.Caption := 'Swiper — Uninstaller';
  UninstallProgressForm.StatusLabel.Caption := 'Removing Swiper from this device...';
  Result := True;
end;