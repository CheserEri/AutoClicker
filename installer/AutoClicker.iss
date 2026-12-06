; 自动连点器安装包构建脚本 (Inno Setup 6)
; 编译: ISCC.exe AutoClicker.iss

#define AppName "自动连点器"
#define AppVersion "1.0.0"
#define AppPublisher "AutoClicker"
#define AppExeName "AutoClicker.exe"

[Setup]
AppId={{B1A7F3C2-9D64-4E58-9C3A-7F2E5D1B8A90}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={autopf}\AutoClicker
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
OutputDir=..\release
OutputBaseFilename=AutoClicker-Setup-{#AppVersion}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; 最低支持 Windows 7 SP1 (含 Win8/8.1/10/11)
MinVersion=6.1sp1
UninstallDisplayIcon={app}\{#AppExeName}
UninstallDisplayName={#AppName}
VersionInfoVersion={#AppVersion}
VersionInfoDescription={#AppName} 安装程序
VersionInfoProductName={#AppName}
VersionInfoProductVersion={#AppVersion}

[Languages]
Name: "chinesesimplified"; MessagesFile: "Languages\ChineseSimplified.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
; Win10/11 使用 Python 3.12 构建的版本
Source: "..\release\AutoClicker-Win10.exe"; DestDir: "{app}"; DestName: "{#AppExeName}"; Check: IsWin10OrLater; Flags: ignoreversion
; Win7/8/8.1 使用 Python 3.8 构建的版本
Source: "..\release\AutoClicker-Win7.exe"; DestDir: "{app}"; DestName: "{#AppExeName}"; Check: not IsWin10OrLater; Flags: ignoreversion
; 缺少 VC++ 运行时时才解压安装 (Win7 必需)
Source: "redist\vc_redist.x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall; Check: NeedsVCRedist

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExeName}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent

[Code]
function GetWindowsMajorVersion: Integer;
var
  WindowsVersion: TWindowsVersion;
begin
  GetWindowsVersionEx(WindowsVersion);
  Result := WindowsVersion.Major;
end;

function IsWin10OrLater: Boolean;
begin
  Result := GetWindowsMajorVersion >= 10;
end;

function VCRedistInstalled: Boolean;
var
  Installed: Cardinal;
begin
  Result := False;
  if RegQueryDWordValue(HKLM64, 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Installed', Installed) then
    Result := Installed = 1;
end;

function NeedsVCRedist: Boolean;
begin
  Result := not VCRedistInstalled;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  ResultCode: Integer;
begin
  { ssPostInstall 在 [Run] 之前执行，确保启动程序前运行时已就绪 }
  if (CurStep = ssPostInstall) and NeedsVCRedist then
  begin
    ResultCode := -1;
    if (not Exec(ExpandConstant('{tmp}\vc_redist.x64.exe'), '/install /quiet /norestart',
                 '', SW_HIDE, ewWaitUntilTerminated, ResultCode))
      or ((ResultCode <> 0) and (ResultCode <> 3010) and (ResultCode <> 1641)) then
    begin
      MsgBox('Visual C++ 运行时安装失败（错误码 ' + IntToStr(ResultCode) + '）。' + #13#10 +
             '如果程序无法启动，请手动安装：https://aka.ms/vs/17/release/vc_redist.x64.exe',
             mbError, MB_OK);
    end;
  end;
end;
