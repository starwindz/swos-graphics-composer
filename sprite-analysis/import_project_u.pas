unit import_project_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, StdCtrls, ExtCtrls, FileCtrl;

type
  TfrmImportProject = class(TForm)
    Panel11: TPanel;
    filePFList: TListBox;
    btnImport: TSpeedButton;
    btnCancel: TSpeedButton;
    filePFList0: TFileListBox;
    procedure btnImportClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure filePFListDblClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure setProjectFileList;
    procedure importProject;
  end;

var
  frmImportProject: TfrmImportProject;

implementation
uses
  analysis_u, project_file_man_u; //, project_file_management_u;

{$R *.dfm}

function runExeAndWait(FileName : PChar; CommandLine : PChar; Visibility : Integer) : DWORD;
var
    zAppName:array[0..512] of char;
    zCurDir:array[0..255] of char;
    WorkDir:ShortString;
    StartupInfo:TStartupInfo;
    ProcessInfo:TProcessInformation;
begin
    StrCopy(zAppName, FileName);
    StrCat(zAppName, CommandLine);
    GetDir(0, WorkDir);
    StrPCopy(zCurDir, WorkDir);
    FillChar(StartupInfo, Sizeof(StartupInfo),#0);

    StartupInfo.cb := Sizeof(StartupInfo);
    StartupInfo.dwFlags := STARTF_USEPOSITION or STARTF_USESHOWWINDOW or STARTF_USECOUNTCHARS; // STARTF_USEPOSITION; // STARTF_USESHOWWINDOW;
    StartupInfo.wShowWindow := Visibility;
    StartupInfo.dwX := 0;

    if not CreateProcess(nil,
        zAppName,              { pointer to command line string }
        nil,                   { pointer to process security attributes}
        nil,                   { pointer to thread security attributes }
        false,                 { handle inheritance flag }
        CREATE_NEW_CONSOLE or  { creation flags }
        HIGH_PRIORITY_CLASS, {NORMAL_PRIORITY_CLASS, ...}
        nil,                   { pointer to new environment block }
        nil,                   { pointer to current directory name }
        StartupInfo,           { pointer to STARTUPINFO }
        ProcessInfo) then      { pointer to PROCESS_INF }
        Result := 0
    else begin
        WaitforSingleObject(ProcessInfo.hProcess,INFINITE);
        GetExitCodeProcess(ProcessInfo.hProcess,Result);
    end;
end;

procedure TfrmImportProject.btnImportClick(Sender: TObject);
begin
  importProject;
  Close;
end;

procedure TfrmImportProject.btnCancelClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmImportProject.setProjectFileList;
var
  i : integer;
begin
  filePFList0.Mask := gCurDir + '\share\*.7z';
  filePFList0.Update;

  filePFList.Clear;
  for i := 0 to filePFList0.Count - 1 do begin
    if lowercase(filePFList0.Items[i]) = 'default.prj' then begin
      filePFList.Items.Add(filePFList0.Items[i]);
      break;
    end;
  end;

  for i := 0 to filePFList0.Count - 1 do begin
    if lowercase(filePFList0.Items[i]) <> 'default.prj' then begin
      filePFList.Items.Add(filePFList0.Items[i]);
    end;
  end;
  filePFList.Refresh;

  filePFList.ItemIndex := 0;
end;

procedure TfrmImportProject.FormActivate(Sender: TObject);
begin
  setProjectFileList;
end;

procedure TfrmImportProject.importProject;
var
  exe, param : string;
  i, idx, p : integer;
  a7z : string;
  a7zHeader : string;
  found : boolean;
begin
  idx := filePFList.ItemIndex;
  if idx < 0 then exit;
  a7z := filePFList.Items[idx];
  p := pos('.7z', a7z);
  a7zHeader := copy(a7z, 1, p - 1);

  if MessageDlg('Are you sure to import ' + a7z + '?', mtConfirmation, mbOkCancel, 0) = mrOk then begin
    found := false;
    for i := 0 to frmProjectFileManagement.filePFList.Count - 1 do begin
      if frmProjectFileManagement.filePFList.Items[i] = a7zHeader + '.prj' then begin
        found := true;
        break;
      end;
    end;

    if found = true then begin
      if MessageDlg('Are you sure to overwrite the project?', mtConfirmation, mbOkCancel, 0) <> mrOk then begin
        exit;
      end;
    end;

    // extract .7z file
    Screen.Cursor := crHourGlass;
    SetCurrentDir(gCurDir);
    exe := 'tools\7z\7z.exe';
    param := ' x "share\' + a7z + '" -y';
    RunExeAndWait(pchar(exe), pchar(param), 0);
    Screen.Cursor := crDefault;

    // set ItemIndex
    frmProjectFileManagement.FormActivate(nil);
    for i := 0 to frmProjectFileManagement.filePFList.Count - 1 do begin
      if frmProjectFileManagement.filePFList.items[i] = a7zHeader + '.prj' then begin
        frmProjectFileManagement.filePFList.ItemIndex := i;
        break;
      end;
    end;

    // load project
    frmProjectFileManagement.btnSelectClick(nil);

    showmessage(a7z + ' has been imported.');
  end;
end;

procedure TfrmImportProject.filePFListDblClick(Sender: TObject);
begin
  btnImportClick(nil);
end;

end.
