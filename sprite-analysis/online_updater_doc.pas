procedure TfrmMain.timUpdaterTimer(Sender: TObject);
begin
  getAndShowCurrentVersion;
  checkVersion('Launcher');  
end;

procedure TfrmMain.getAndShowCurrentVersion;
begin
  panLauncherVersion.Caption := 'CURRENT VERSION: ' + getCurrentLauncherVersion + '';
end;

function TfrmMain.getCurrentLauncherVersion: string;
var
  fn : string;
  fp : textfile;
  s : string;
begin
  fn := gCurDir + '\' + 'launcher-version.txt';
  if FileExists(fn) = false then result := '';
  assignfile(fp, fn);
  reset(fp);
  readln(fp, s);
  result := getVerStr(s);
  closefile(fp);
end;

function TfrmMain.getServerLauncherVersion: string;
var
  fn : string;
  fp : textfile;
  s : string;
begin
  fn := gCurDir + '\temp\' + 'launcher-version.txt';
  if FileExists(fn) = false then result := '';
  assignfile(fp, fn);
  reset(fp);
  readln(fp, s);
  result := getVerStr(s);
  closefile(fp);
end;

procedure TfrmMain.checkVersion(versionMode : string);
var
  DownloadURL: TDownloadURL;
  i : integer;
  fn : string;
  exe, param : string;
  cnt : integer;
  URL : string;
  versionFile : string;
  data7zFile : string;
  speedButton : TSpeedButton;

  currentVersion, serverVersion : string;
begin
  Screen.Cursor := crHourGlass;

  // Download version.txt
  DeleteFile(gCurDir + '\temp\' + versionFile);
  URL := 'http://www.sensiblesoccer.de/swos2020/' + versionFile;
  DeleteUrlCacheEntry(PChar(URL));
  DownloadURL := TDownloadURL.Create(nil);
  try
    DownloadURL.URL := URL;
    DownloadURL.FileName := ExtractFilePath(Application.ExeName)+'\temp\' + versionFile;
    DownloadURL.OnDownloadProgress := URL_OnDownloadProgress;
    DownloadURL.Execute;
  finally
    if Assigned(DownloadURL) then begin
      FreeAndNil(DownloadURL);
      Screen.Cursor := 5;
    end;
  end;
  if FileExists(gCurDir + '\temp\' + versionFile) = false then begin
    Screen.Cursor := 5;
    setVersionButton(True);
    exit;
  end;

  // Version check
  if versionMode = 'Launcher' then begin
    currentVersion := getCurrentLauncherVersion;
    serverVersion := getServerLauncherVersion;
  end
  else if versionMode = 'Port' then begin
    currentVersion := getCurrentPortVersion;
    serverVersion := getServerPortVersion;
  end;
  if currentVersion = serverVersion then begin
    speedButton.Font.Color := clNavy;
    speedButton.Caption := 'LATEST VERSION: ' + '' + currentVersion + '';
    speedButton.Hint := 'Click here to see the detailed version info.';
    Screen.Cursor := 5;
    exit;
  end
  else begin
    speedButton.Font.Color := gRedColor;
    speedButton.Caption := 'NEW VERSION FOUND: ' + '' + serverVersion + '';
    speedButton.Hint := 'Click here to update to the latest version.';
  end;

  // Download data.7z
  DeleteFile(gCurDir + '\temp\' + data7zFile);
  URL := 'http://www.sensiblesoccer.de/swos2020/' + data7zFile;
  DeleteUrlCacheEntry(PChar(URL));
  DownloadURL := TDownloadURL.Create(nil);
  try
    DownloadURL.URL := URL;
    DownloadURL.FileName := ExtractFilePath(Application.ExeName)+'\temp\' + data7zFile;
    DownloadURL.OnDownloadProgress := URL_OnDownloadProgress;
    DownloadURL.Execute;
  finally
    if Assigned(DownloadURL) then begin
      FreeAndNil(DownloadURL);
      Screen.Cursor := 5;
    end;
  end;

  Screen.Cursor := 5;
end;

procedure TfrmMain.panLauncherVersionClick(Sender: TObject);
begin
  if gWaitActive = true then exit;
  if (pos('CURRENT VERSION', panLauncherVersion.Caption) <> 0) then begin
    gUpdateTimerTriggered := True;
    Screen.Cursor := crHourGlass;
    frmWait.Show;
    gWaitActive := True;

    checkVersion('Launcher');

    frmWait.Hide;
    gWaitActive := False;    
    Screen.Cursor := 5;
  end

  else if (pos('LATEST', panLauncherVersion.Caption) > 0) then begin
    //pageMain.ActivePage := tabAbout;
    viewReleaseNoteEx(gCurDir + '\temp\', 'launcher-version.txt');
  end

  else if (pos('NEW', panLauncherVersion.Caption) > 0) then begin
    viewReleaseNoteEx(gCurDir + '\temp\', 'launcher-version.txt');
    updateLauncherToLatest;
  end
end;

procedure TfrmMain.viewReleaseNoteEx(dir, fn: string);
var
  src, tar : string;
begin
  src := dir + fn;
  tar := gCurDir + '\temp\' + fn + '.view.txt';
  CopyFile(pchar(src), pchar(tar), false);
  gReleaseNoteFile := tar;

  frmReleaseNote.ShowModal;
  Screen.Cursor := 5;
end;

procedure TfrmMain.updateLauncherToLatest;
var
  exe, param : string;
begin
  exe := gCurDir + '\' + 'versionMaintainer.exe';
  param := ' --run';
  ShellExecute(0, 'open', PChar(exe), PChar(param), nil, SW_SHOWNORMAL);
  Application.Terminate;
end;