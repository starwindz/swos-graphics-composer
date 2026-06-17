unit util_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, GIFImage, ComCtrls, GR32, GR32_Image, GR32_Layers, Buttons, StdCtrls,
  Menus, AppEvnts, WinINet, ExtActns, FileCtrl, indy_download_u;

type
  TUtil = class
  public
    class function WinExecAndWait32(FileName : PChar; CommandLine : PChar; Visibility : Integer) : DWORD;
    class procedure delay(Time: Integer);
    class procedure SplitDelimitedText(const Value: string; List: TStrings; StrictDelimiter: Boolean = True);
    class procedure centerForm(frm : TForm; mId : integer);
    class function imageComposition(img1, img2, res : TBitmap; steps, stepno : integer) : boolean;

    class function internetConnected : boolean;
    class procedure deleteFiles(_dir : string);

    class function replaceSlashToUnderbar(s : string) : string;
    class function replaceUnderBarToSlash(s : string) : string;

    class function dosExecAndWait32(const FileName: string; var Output: string): DWORD;
    class function checkTwitchLive: string;
    class procedure deleteDir(const DirName: string);

    class function fileExistEx(_dir, _msk : string) : integer;
    class procedure xCopyEx(_srcDir, _tarDir, _msk : string; _overwrite : boolean);
    class function yesnoMsgBox(h: THANDLE; cap, txt: string): integer;

    //
    class procedure getSubDirs(const directory : string; list : TStringList);
    class procedure getFiles(const directory : string; list : TStringList);
    class procedure getFilesWithMask(const directory, msk : string; list: TStringList);    
    class procedure removeFiles(const directory : string);

    class procedure getDirsAndFill_Level0(d : string; lst : TListBox);
    class procedure getDirsAndFill_Level1(d : string; lst0 : TListBox; lst : TListBox);
    class procedure getDirsAndFill_Level2(d : string; lst0, lst1 : TListBox; lst : TListBox);

    //
    class function getRefreshRate(frm : TForm) : string;

    //
    class function indyDownloadFile(url, folder, fn: string; prg, prg2 : TProgressBar) : boolean;

    // page removing flickering
    class procedure pageChanging(Sender: TObject);
    class procedure pageChange(Sender: TObject);

    class procedure showHintOnImage32(frm : TForm; img : TImage32);
    class procedure hideHintOnImage32(frm : TForm; img : TImage32);

    class function getDosOutput(CommandLine: string; Work: string = 'C:\'): string;

    class function createStatusWindow(const Text: string) : THandle;
    class procedure removeStatusWindow(status : THandle);

    class function GetFileSize(FilePath: String): Int64;
    class function getAdvDeveloperKey : boolean;

    class procedure setProgressBar(prg : TProgressBar; v : int64);
  end;

implementation

{ TUtil }

(*
procedure TForm1.FormCreate(Sender: TObject);
begin
  TUtil.getDirsAndFill_Level0('test', Listbox1);
  TUtil.getDirsAndFill_Level1('test', Listbox1, Listbox2);
  TUtil.getDirsAndFill_Level2('test', Listbox1, Listbox2, ListBox3);
end;

procedure TForm1.ListBox1Click(Sender: TObject);
begin
  TUtil.getDirsAndFill_Level1('test', Listbox1, Listbox2);
  TUtil.getDirsAndFill_Level2('test', Listbox1, Listbox2, ListBox3);
end;

procedure TForm1.ListBox2Click(Sender: TObject);
begin
  TUtil.getDirsAndFill_Level2('test', Listbox1, Listbox2, ListBox3);
end;
*)

class function TUtil.getAdvDeveloperKey : boolean;
var
  fp : textfile;
  s : string;
begin
  result := false;
  if FileExists(GetCurrentDir + '\' + 'swos2020.developers.advanced.key') then begin
    assignfile(fp, GetCurrentDir + '\' + 'swos2020.developers.advanced.key');
    reset(fp);
    readln(fp, s);
    closefile(fp);
    if trim(s) = '1f0655835de871a7efcdc249662dea47 *swos2020.developers.advanced.key' then begin
      result := true;
    end;
  end;
end;

class function TUtil.GetFileSize(FilePath: String): Int64;
var SR: TSearchRec;
begin
  if FindFirst(FilePath, faAnyFile, SR)=0 then
    Result:=Int64(SR.FindData.nFileSizeHigh) shl Int64(32)+Int64(SR.FindData.nFileSizeLow)
  else
    Result:=-1;

  FindClose(SR);
end;

class function TUtil.createStatusWindow(const Text: string) : THandle;
var
  FormWidth,
  FormHeight : integer;
  hFontText : HWND;
begin
  FormWidth := 420;
  FormHeight := 164;
  result := CreateWindow('STATIC',
                         PChar(Text),
                         WS_OVERLAPPED or WS_POPUPWINDOW or WS_THICKFRAME or SS_CENTER or SS_CENTERIMAGE,
                         (Screen.Width - FormWidth) div 2,
                         (Screen.Height - FormHeight) div 2,
                         FormWidth,
                         FormHeight,
                         Application.MainForm.Handle,
                         0,
                         HInstance,
                         nil);
  hFontText := CreateFont(32,16,0,0,0,0,0,0,DEFAULT_CHARSET,OUT_DEFAULT_PRECIS,CLIP_DEFAULT_PRECIS,DEFAULT_QUALITY,VARIABLE_PITCH or FF_SWISS,'Consolas');
  SendMessage(result,WM_SETFONT,hFontText,0);
  ShowWindow(result, SW_SHOWNORMAL);
  UpdateWindow(result);
  DeleteObject(hFontText);
end;

class procedure TUtil.removeStatusWindow(status : THandle);
begin
  DestroyWindow(status);
end;

class procedure TUtil.getSubDirs(const directory : string; list : TStringList) ;
var
  sr : TSearchRec;
begin
  try
    if FindFirst(IncludeTrailingPathDelimiter(directory) + '\*.*', faDirectory, sr) < 0 then
      Exit
    else
    repeat
      if ((sr.Attr and faDirectory <> 0) AND (sr.Name <> '.') AND (sr.Name <> '..')) then
        List.Add(sr.Name);
    until FindNext(sr) <> 0;
  finally
    SysUtils.FindClose(sr);
  end;
end;

class procedure TUtil.getFiles(const directory: string; list: TStringList);
var
  sr : TSearchRec;
begin
  try
    if FindFirst(IncludeTrailingPathDelimiter(directory) + '\*.*', faArchive, sr) <> 0 then
      Exit
    else
    repeat
      if (sr.Attr and faArchive <> 0) then
        List.Add(sr.Name);
    until FindNext(sr) <> 0;
  finally
    SysUtils.FindClose(sr);
  end;
end;

class procedure TUtil.getFilesWithMask(const directory, msk : string; list: TStringList);
var
  sr : TSearchRec;
begin
  try
    if FindFirst(IncludeTrailingPathDelimiter(directory) + '\' + msk, faArchive, sr) <> 0 then
      Exit
    else
    repeat
      if (sr.Attr and faArchive <> 0) then
        List.Add(sr.Name);
    until FindNext(sr) <> 0;
  finally
    SysUtils.FindClose(sr);
  end;
end;

class procedure TUtil.removeFiles(const directory: string);
var
  sr : TSearchRec;
begin
  try
    if FindFirst(IncludeTrailingPathDelimiter(directory) + '\*.*', faArchive, sr) <> 0 then
      Exit
    else
    repeat
      if (sr.Attr and faArchive <> 0) then begin
        // List.Add(sr.Name);
        DeleteFile(directory + '\' + sr.Name);
      end;
    until FindNext(sr) <> 0;
  finally
    SysUtils.FindClose(sr);
  end;
end;

class procedure TUtil.getDirsAndFill_Level0(d: string; lst: TListBox);
var
   st : TStringList;
   i : integer;
begin
   st := TStringList.Create;
   getSubDirs(GetCurrentDir + '\' + d, st);

   lst.Clear;
   for i := 0 to st.Count - 1 do begin
       lst.Items.Add(st[i]);
   end;

   if lst.Count > 0 then lst.ItemIndex := 0;
   st.Free;
end;

class procedure TUtil.getDirsAndFill_Level1(d: string; lst0: TListBox; lst: TListBox);
var
   st : TStringList;
   i : integer;
   idx : integer;
   tmp : string;
begin
   idx := lst0.ItemIndex;
   if idx < 0 then exit;

   st := TStringList.Create;
   getSubDirs(GetCurrentDir + '\' + d + '\' + lst0.items[idx], st);

   for i := 0 to st.Count - 1 do begin
     if st[i] = 'generic' then begin
       tmp := st[i];
       st[i] := st[0];
       st[0] := tmp;
     end;
     if st[i] = 'national' then begin
       tmp := st[i];
       st[i] := st[1];
       st[1] := tmp;
     end;
   end;

   lst.Clear;
   for i := 0 to st.Count - 1 do begin
       lst.Items.Add(st[i]);
   end;

   if lst.Count > 0 then lst.ItemIndex := 0;
   st.Free;
end;

class procedure TUtil.getDirsAndFill_Level2(d: string; lst0, lst1: TListBox;
  lst: TListBox);
var
   st : TStringList;
   i : integer;
   idx0, idx1 : integer;
   tmp : string;
begin
   idx0 := lst0.ItemIndex;   if idx0 < 0 then exit;
   idx1 := lst1.ItemIndex;   if idx1 < 0 then exit;

   st := TStringList.Create;
   getFiles(GetCurrentDir + '\' + d + '\' + lst0.items[idx0] + '\' + lst1.items[idx1], st);

   lst.Clear;
   for i := 0 to st.Count - 1 do begin
       lst.Items.Add(st[i]);
   end;

   if lst.Count > 0 then lst.ItemIndex := 0;
   st.Free;
end;

class function TUtil.fileExistEx(_dir, _msk : string) : integer;
var
  flBox : TFileListBox;
  frm : TForm;
begin
  frm := TForm.Create(nil);

  flBox := TFileListBox.Create(frm);
  flBox.ParentWindow := frm.Handle;
  flBox.Directory := _dir;
  flBox.Mask := _msk;
  flBox.Update;

  result := flBox.Items.Count;
  
  flBox.Free;
  frm.Free;
end;

class procedure TUtil.xCopyEx(_srcDir, _tarDir, _msk : string; _overwrite : boolean);
var
  flBox : TFileListBox;
  frm : TForm;
  i, n : integer;
  itm, src, tar : string;
begin
  frm := TForm.Create(nil);

  flBox := TFileListBox.Create(frm);
  flBox.Directory := _srcDir;
  flBox.Mask := _msk;
  flBox.Update;

  n := flBox.Count;

  for i := 0 to n - 1 do begin
    itm := flBox.Items[i];
    src := _srcDir + '\' + itm;
    tar := _tarDir + '\' + itm;

    if FileExists(tar) = True then begin
       if _overwrite = true then begin
          CopyFile(pchar(src), pchar(tar), false);
       end;
    end
    else begin
        CopyFile(pchar(src), pchar(tar), false);
    end;
  end;

  flBox.Free;
  frm.Free;
end;

class procedure TUtil.deleteDir(const DirName: string);
var
  Path: string;
  F: TSearchRec;

begin
  Path:= DirName + '\*.*';
  if FindFirst(Path, faAnyFile, F) = 0 then begin
    try
      repeat
        if (F.Attr and faDirectory <> 0) then begin
          if (F.Name <> '.') and (F.Name <> '..') then begin
            DeleteDir(pchar(DirName + '\' + F.Name));
          end;
        end
        else begin
          DeleteFile(pchar(DirName + '\' + F.Name));
        end;
      until FindNext(F) <> 0;
    finally
      FindClose(F);
    end;
  end;
  RemoveDir(DirName);
end;

class function TUtil.GetDosOutput(CommandLine: string; Work: string = 'C:\'): string;
var
  SA: TSecurityAttributes;
  SI: TStartupInfo;
  PI: TProcessInformation;
  StdOutPipeRead, StdOutPipeWrite: THandle;
  WasOK: Boolean;
  Buffer: array[0..255] of AnsiChar;
  BytesRead: Cardinal;
  WorkDir: string;
  Handle: Boolean;
begin
  Result := '';
  with SA do begin
    nLength := SizeOf(SA);
    bInheritHandle := True;
    lpSecurityDescriptor := nil;
  end;
  CreatePipe(StdOutPipeRead, StdOutPipeWrite, @SA, 0);
  //Application.ProcessMessages;
  try
    with SI do
    begin
      FillChar(SI, SizeOf(SI), 0);
      cb := SizeOf(SI);
      dwFlags := STARTF_USESHOWWINDOW or STARTF_USESTDHANDLES;
      wShowWindow := SW_HIDE;
      hStdInput := GetStdHandle(STD_INPUT_HANDLE); // don't redirect stdin
      hStdOutput := StdOutPipeWrite;
      hStdError := StdOutPipeWrite;
    end;
    WorkDir := Work;
    Handle := CreateProcess(nil, PChar('cmd.exe /C ' + CommandLine),
                            nil, nil, True, 0, nil,
                            PChar(WorkDir), SI, PI);
    CloseHandle(StdOutPipeWrite);
    if Handle then
      try
        repeat
          WasOK := ReadFile(StdOutPipeRead, Buffer, 255, BytesRead, nil);
          if BytesRead > 0 then
          begin
            Buffer[BytesRead] := #0;
            Result := Result + Buffer;
          end;
          //Application.ProcessMessages;
        until not WasOK or (BytesRead = 0);
        WaitForSingleObject(PI.hProcess, INFINITE);
      finally
        CloseHandle(PI.hThread);
        CloseHandle(PI.hProcess);
      end;
  finally
    CloseHandle(StdOutPipeRead);
  end;
end;

{$define TWITCH_TEST_001}
//{$define TWITCH_TEST}
class function TUtil.checkTwitchLive: string;
var
  userLogin, clientId, clientSecret, authToken : string;
  cmd, output : string;
  cDir : string;
begin
  Screen.Cursor := crHourGlass;
  {$IfDef TWITCH_TEST}
  userLogin := 'starwindz';
  clientId  := 'ex1qhn3q2i9w45ig8nu5it57v9qz6t';
  clientSecret := 'criupcmvxfo8kf6srkqdlhf3w1zb7j';
  authToken := '30lgpuzs5o0hiuu48g8v42p7wxm9rk';
  {$Else}
  userLogin := 'playaveli';
  clientId  := 'fkr92ui2umd44ins1dy9hnfz17awc3';
  clientSecret := 'ovym4bmf91vend2q6uu3w7haw1jmob';
  authToken := 'sbx5u56jpvk04a1lhtxnmyrqe3dfse';
  {$EndIf}

  cmd := 'curl -X GET "https://api.twitch.tv/helix/streams?user_login=';
  cmd := cmd + userLogin;
  cmd := cmd + '" -H "Client-ID: ' + clientId;
  cmd := cmd + '" -H "Authorization: Bearer ';
  cmd := cmd + authToken;
  cmd := cmd + '" --ssl-no-revoke --insecure';

  cDir := GetCurrentDir;
  //if Win32MajorVersion < 10 then begin
    SetCurrentDir(cDir + '\tools\curl');
  //end;
  //TUtil.dosExecAndWait32(cmd, output);
  output := TUtil.getDosOutput(cmd, GetCurrentDir);
  //if Win32MajorVersion < 10 then begin
    SetCurrentDir(cDir);
  //end;

  //showmessage(output);

  if pos('{"data":[],"pagination":{}}', output) > 0 then begin
    result := 'false';
  end
  else if pos('503 No healthy backends', output) > 0 then begin
    result := 'error';
  end
  else if pos('Invalid', output) > 0 then begin
    result := 'false';
  end
  else begin
    result := 'true';
  end;
  Screen.Cursor := 5;
end;

class function TUtil.dosExecAndWait32(const FileName: string; var Output: string): DWORD;
{ func to execute a DOS app and pipe output to a string variable }
var
  zAppName: array[0..512] of Char;
  StartupInfo: TStartupInfo;
  SecurityAttrib: TSecurityAttributes;
  ProcessInfo: TProcessInformation;
  StdOutPipeWrite, StdOutPipeRead: THandle;
  bResult: boolean;
  Buffer: array[0..255] of Char;
  BytesRead: Cardinal;
  procedure WaitFor(processHandle: THandle);
  var
    msg: TMsg;
    ret: DWORD;
  begin
    repeat
      ret := MsgWaitForMultipleObjects(
        1, { 1 handle to wait on }
        processHandle, { the handle }
        False, { wake on any event }
        INFINITE, { wait without timeout }
        QS_PAINT or { wake on paint messages }
        QS_SENDMESSAGE { or messages from other threads }
        );
      if ret = WAIT_FAILED then Exit; { can do little here }
      if ret = (WAIT_OBJECT_0 + 1) then
        begin
          { Woke on a message, process paint messages only. Calling
            PeekMessage gets messages send from other threads processed. }
          while PeekMessage(msg, 0, WM_PAINT, WM_PAINT, PM_REMOVE) do
            DispatchMessage(msg);
        end;
    until ret = WAIT_OBJECT_0;
  end;
begin
  with SecurityAttrib do
    begin
      nLength := SizeOf(SecurityAttrib);
      bInheritHandle := True;
      lpSecurityDescriptor := nil;
    end;
  // create pipe for standard output redirection
  CreatePipe(StdOutPipeRead, // read handle
    StdOutPipeWrite, // write handle
    @SecurityAttrib, // security attributes
    0 // number of bytes reserved for pipe - 0default
    );
  FillChar(zAppName, Sizeof(zAppName), #0);
  StrPCopy(zAppName, FileName);
  FillChar(StartupInfo, Sizeof(StartupInfo), #0);
  with StartupInfo do
    begin
      cb := Sizeof(StartupInfo);
      dwFlags := STARTF_USESHOWWINDOW or STARTF_USESTDHANDLES;
      wShowWindow := SW_HIDE;
      hStdInput := GetStdHandle(STD_INPUT_HANDLE); // don't redirect stdinput
      hStdOutput := StdOutPipeWrite;
      hStdError := StdOutPipeWrite;
    end;
  if not CreateProcess(nil,
    zAppName, { pointer to command line string }
    nil, { pointer to process security attributes }
    nil, { pointer to thread security attributes }
    True, { handle inheritance flag }
    CREATE_NEW_CONSOLE or { creation flags }
    HIGH_PRIORITY_CLASS,
    nil, { pointer to new environment block }
    nil, { pointer to current directory name }
    StartupInfo, { pointer to STARTUPINFO }
    ProcessInfo) { pointer to PROCESS_INF } then
    Result := DWORD(-1) { failed, GetLastError has error code }
  else
    begin
      CloseHandle(StdOutPipeWrite);
      // get all output until dos app finishes
      repeat
        // read block of characters (might contain carriage returns and line feeds)
        bResult := ReadFile(StdOutPipeRead, Buffer, 255, BytesRead, nil);
        // has anything been read?
        if BytesRead > 0 then
          begin
            // finish buffer to PChar
            Buffer[BytesRead] := #0;
            // combine the buffer with the rest of the last run
            Output := Output + Buffer;
          end;
      until not(bResult) or (BytesRead = 0);
      Waitfor(ProcessInfo.hProcess);
      GetExitCodeProcess(ProcessInfo.hProcess, Result);
      CloseHandle(ProcessInfo.hProcess);
      CloseHandle(ProcessInfo.hThread);
      CloseHandle(StdOutPipeRead);
    end;
end;

(*
procedure TForm1.Button1Click(Sender: TObject);
var
  output: string;
begin
  DosExecAndWait32('IPConfig.exe', output);
  Memo1.Lines.Text := output;
end;
*)

class function TUtil.imageComposition(img1, img2, res : TBitmap; steps, stepno : integer) : boolean;
var
  x, y, height, width:integer;
  pimg1, pimg2, pres:PByteArray;

  ret : boolean;
begin
  //ret := true;
  //exit;

  //ret := False;

  if img1.Height < img2.Height then height := img2.Height
                               else height := img1.Height;
  if img1.Width  < img1.Width then width := img2.Width
                               else width := img1.Width;

  img1.PixelFormat := pf24bit;
  img2.PixelFormat := pf24bit;
  res.PixelFormat  := pf24bit;
  res.Width := width;
  res.Height := height;

  for y := 0 to height - 1 do begin
    pimg1 := img1.ScanLine[y];
    pimg2 := img2.ScanLine[y];
    pres  :=  res.ScanLine[y];

    for x := 0 to width - 1 do begin
      pres^[x*3] := pimg1^[x*3]*(steps-stepno) div steps +
                    pimg2[x*3]*stepno div steps;
      pres^[x*3+1] := pimg1^[x*3+1]*(steps-stepno) div steps +
                      pimg2[x*3+1]*stepno div steps;
      pres^[x*3+2] := pimg1^[x*3+2]*(steps-stepno) div steps +
                      pimg2[x*3+2]*stepno div steps;

      (*
      if gFirstClicked then begin
        ret := False;
        result := ret;
        exit;
      end;
      *)
    end;
  end;
  ret := True;

  result := ret;
end;

class procedure TUtil.centerForm(frm : TForm; mId : integer);
var
  //ml, mt, mw, mh : integer;
  ml, mw, mh : integer;
  //fl, ft, fw, fh : integer;
  fw, fh : integer;
  monID : integer;
begin
  monID := mId;

  if monID > Screen.MonitorCount - 1 then begin
    monID := 0;
  end;

  //fl := frm.Left;
  //ft := frm.Top;
  fw := frm.Width;
  fh := frm.Height;

  ml := Screen.Monitors[monID].Left;
  //mt := Screen.Monitors[monID].Top;
  mw := Screen.Monitors[monID].Width;
  mh := Screen.Monitors[monID].Height;

  frm.Left := ml + trunc((mw - fw) / 2);
  frm.Top := trunc((mh - fh) / 2);
  frm.Update;
end;

class function TUtil.WinExecAndWait32(FileName, CommandLine: PChar; Visibility: Integer): DWORD;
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

class procedure TUtil.delay(Time: Integer);
var
  PastCount: LongInt;
begin
  PastCount := GetTickCount;
  repeat
    Application.ProcessMessages;
  until ((GetTickCount-PastCount) >= LongInt(Time));
end;

class procedure TUtil.SplitDelimitedText(const Value: string; List: TStrings; StrictDelimiter: Boolean = True);
var
  P, P1: PChar;
  S: string;
begin
  if not StrictDelimiter then
  begin
    List.DelimitedText := Value;
    Exit;
  end;

  List.BeginUpdate;
  try
    List.Clear;
    P := PChar(Value);
    while P^ <> #0 do
    begin
      if P^ = List.QuoteChar then
        S := AnsiExtractQuotedStr(P, List.QuoteChar)
      else
      begin
        P1 := P;
        while (P^ <> #0) and (P^ <> List.Delimiter) do
          P := CharNext(P);
        SetString(S, P1, P - P1);
      end;
      List.Add(S);

      if P^ = List.Delimiter then
      begin
        P1 := P;
        if CharNext(P1)^ = #0 then
          List.Add('');
        P := CharNext(P);
      end;
    end;
  finally
    List.EndUpdate;
  end;
end;

class function TUtil.internetConnected: boolean;
var
  state : Cardinal;
begin
  result := InternetGetConnectedState(@state, 0);
end;

class procedure TUtil.deleteFiles(_dir: string);
var
  fForm : TForm;
  fListbox : TFilelistbox;
  i : integer;
  itm : string;
begin
  fForm := TForm.Create(nil);
  fListbox := TFileListBox.Create(fForm);
  
  fListbox.ParentWindow := fForm.Handle; // _frm.Handle;
  fListbox.Visible := False;
  fListbox.Mask := _dir + '\*.*';
  fListbox.Update;

  for i := 0 to fListbox.Count - 1 do begin
    itm := fListbox.Items[i];
    DeleteFile(_dir + '\' + itm);
  end;

  fListbox.Free;
  fForm.Free;
end;

class function TUtil.replaceSlashToUnderbar(s: string): string;
begin
  result := StringReplace(s, '/', '_', [rfReplaceAll, rfIgnoreCase]);
  if result = 'CLUB TEAMS (1980-2010)' then begin
    result := 'BONUS - ' + result;
  end;
end;

class function TUtil.replaceUnderBarToSlash(s: string): string;
begin
  result := StringReplace(s, '_', '/', [rfReplaceAll, rfIgnoreCase]);
  if result = 'BONUS - CLUB TEAMS (1980-2010)' then begin
    result := copy(result, 9, length(result) - 8);
  end;
end;

(*
  if TUtil.yesnoMsgBox(Form1.handle, 'DLC has been downloaded. Are you sure to select this one?', 'Confirm') = IDYES then begin
    showmessage('Yes');
  end;   
*)
class function TUtil.yesnoMsgBox(h: THANDLE; cap, txt: string): integer;
begin
  result := MessageBox(h, pchar(cap), pchar(txt), MB_YESNO + MB_ICONQUESTION + MB_SETFOREGROUND + MB_TOPMOST);
end;

class function TUtil.getRefreshRate(frm : TForm) : string;
var
  r : string;
begin
   r := Format( '%d Hz',
      [ GetDeviceCaps( frm.Canvas.Handle, VREFRESH ) ]
   );
   result := r;
end;

class function TUtil.indyDownloadFile(url, folder, fn: string;
  prg, prg2 : TProgressBar) : boolean;
var
  iDownload : TIndyDownload;
  res : boolean;
begin
  iDownload := TIndyDownload.Create;
  res := iDownload.downloadFile(url, folder, fn, prg, prg2);
  iDownload.Free;

  result := res;
end;

class procedure TUtil.pageChange(Sender: TObject);
begin
  if Sender is TPageControl then LockWindowUpdate(0);
end;

class procedure TUtil.pageChanging(Sender: TObject);
begin
  if Sender is TPageControl then LockWindowUpdate(TPageControl(Sender).Handle);
end;

class procedure TUtil.setProgressBar(prg: TProgressBar; v: int64);
begin
  if v < prg.Max then begin
    prg.Position := v + 1;
    prg.Position := prg.Position - 1;
  end
  else begin
    prg.Max := prg.Max + 1;
    prg.Position := prg.Max;
    prg.Position := prg.Position - 1;
    prg.Max := prg.Max - 1;
  end;
  prg.Update;
end;

class procedure TUtil.showHintOnImage32(frm : TForm; img: TImage32);
var
  R : TRect;
  HW : THintWindow;
begin
  HW := THintWindow.Create(img);
  HW.Color := Application.HintColor;
  R := HW.CalcHintRect(255,img.Hint,nil);

  //R.Left   := R.Left   + frm.Left + img.Left;
  //R.Right  := R.Right  + frm.Left + img.Left;
  //R.Top    := R.Top    + frm.Top + img.Top;
  //R.Bottom := R.Bottom + frm.Top + img.Top;

  R.TopLeft := img.ClientToScreen(Point(0, 0-R.Bottom));
  R.BottomRight := img.ClientToScreen(Point(R.Right,0));

  HW.ActivateHint(R, img.Hint);
  //Application.ProcessMessages;
  //Sleep(5000);
  delay(5000);

  HW.ReleaseHandle;
end;

class procedure TUtil.hideHintOnImage32(frm : TForm; img: TImage32);
var
  R : TRect;
  HW : THintWindow;
begin
  HW := THintWindow.Create(img);
  HW.Hide;
  HW.ReleaseHandle;
end;

end.
