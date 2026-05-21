; ============================================================
;  Inno Setup — منصِّب نظام إدارة التمارين (LF Training Evaluation)
;  يُجمّع مجلد dist\LF_TrainingEvaluation الناتج من PyInstaller
;  في ملف منصّب واحد setup.exe قابل للتنصيب على أجهزة Windows.
; ============================================================

#define MyAppName "LF Training Evaluation"
#define MyAppNameAr "نظام إدارة التمارين"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "LF"
#define MyAppExeName "LF_TrainingEvaluation.exe"
#define MyAppPort "8005"

[Setup]
AppId={{8C4F2A1B-9D3E-4A6E-BD1F-7E5C8A4E2D90}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
OutputDir=dist_installer
OutputBaseFilename=LF_TrainingEvaluation_Setup_{#MyAppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
DisableProgramGroupPage=yes
DisableDirPage=no
UninstallDisplayName={#MyAppName} {#MyAppVersion}

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "arabic"; MessagesFile: "compiler:Languages\Arabic.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "firewall";    Description: "السماح بمنفذ {#MyAppPort} في جدار حماية Windows (لمشاركة الخادم على الشبكة المحلية)"; GroupDescription: "إعدادات الشبكة المحلية:"

[Files]
; حِزَم الناتج من PyInstaller — كل ما في dist\LF_TrainingEvaluation
Source: "dist\LF_TrainingEvaluation\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppNameAr}";   Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"
Name: "{group}\Uninstall {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppNameAr}"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
; فتح المنفذ في جدار الحماية لمشاركة الخادم مع باقي الأجهزة على الشبكة المحلية
Filename: "netsh"; Parameters: "advfirewall firewall add rule name=""{#MyAppName} ({#MyAppPort})"" dir=in action=allow protocol=TCP localport={#MyAppPort}"; Flags: runhidden; Tasks: firewall
; تشغيل البرنامج فور انتهاء التنصيب (اختياري للمستخدم)
Filename: "{app}\{#MyAppExeName}"; Description: "تشغيل {#MyAppNameAr} الآن"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "netsh"; Parameters: "advfirewall firewall delete rule name=""{#MyAppName} ({#MyAppPort})"""; Flags: runhidden

[Code]
function InitializeSetup(): Boolean;
begin
  Result := True;
end;
