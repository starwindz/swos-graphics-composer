unit verify_u;

// Verification mode:  graphicsComposer.exe /verify
//
// Runs the generators without user input so that the files they write can be
// compared byte for byte with those of the C++ version (see
// src\scripts\verify.ps1). Without the /verify parameter this unit does nothing.
//
// Only start it in a throw-away copy of the program folder: files under engine,
// project and output are rewritten. The project names to publish are read from
// verify-projects.txt in the current folder. Nothing is copied to the SWOS folder.

interface

function VerificationRequested : boolean;
procedure InstallVerification;

implementation

uses
  Windows, SysUtils, Classes, Forms, ExtCtrls, analysis_u, crowd_setup_u;

type
  TVerifier = class
  private
    timer : TTimer;
    log : TStringList;
    projects : TStringList;
    root : string;
    procedure note(const s : string);
    procedure copyFiles(const srcDir, mask, tarDir : string);
    procedure openProject(const name : string);
    procedure clickLayer(p, j : integer);
    procedure runGenerator;
    procedure runAdboards;
    procedure runCrowd;
    procedure runPublish(const name : string);
    procedure runPublishAmiga(const name : string);
    procedure runShadow;
    procedure start(Sender : TObject);
  end;

var
  verifier : TVerifier;

function VerificationRequested : boolean;
begin
  result := SameText(ParamStr(1), '/verify');
end;

procedure InstallVerification;
begin
  // keep the "select your project" dialog from appearing
  frmMain.timMain.Enabled := False;

  verifier := TVerifier.Create;
  verifier.timer := TTimer.Create(frmMain);
  verifier.timer.Interval := 1500;
  verifier.timer.OnTimer := verifier.start;
end;

procedure TVerifier.note(const s : string);
begin
  log.Add(s);
  log.SaveToFile(root + '\verify.log');
end;

procedure TVerifier.copyFiles(const srcDir, mask, tarDir : string);
var
  sr : TSearchRec;
begin
  ForceDirectories(tarDir);
  if FindFirst(srcDir + '\' + mask, faAnyFile, sr) = 0 then begin
    repeat
      if (sr.Attr and faDirectory) = 0 then
        CopyFile(PChar(srcDir + '\' + sr.Name), PChar(tarDir + '\' + sr.Name), False);
    until FindNext(sr) <> 0;
    SysUtils.FindClose(sr);
  end;
end;

procedure TVerifier.openProject(const name : string);
var
  ini : TStringList;
begin
  ini := TStringList.Create;
  ini.Add(name);
  ini.SaveToFile(root + '\project\latest.ini');
  ini.Free;

  frmMain.loadProject;
end;

procedure TVerifier.clickLayer(p, j : integer);
begin
  frmMain.cmbPitchNo.ItemIndex := p;
  gVirtualTabControl.selectTab(p);
  frmMain.lvwPitchLayerSetup.ItemIndex := j;
  frmMain.lvwPitchLayerSetupClick(nil);
end;

procedure TVerifier.runGenerator;
begin
  frmMain.SpeedButton1Click(nil);
end;

procedure TVerifier.runAdboards;
var
  base, stem : string;
  dirs, files : TStringList;
  sr : TSearchRec;
  i, k : integer;
  pls : TPitchLayerSetup;
begin
  base := root + '\engine\component\field\';
  dirs := TStringList.Create;
  files := TStringList.Create;

  if FindFirst(base + 'adboards*', faDirectory, sr) = 0 then begin
    repeat
      if (sr.Attr and faDirectory) <> 0 then dirs.Add(sr.Name);
    until FindNext(sr) <> 0;
    SysUtils.FindClose(sr);
  end;
  dirs.Sort;

  for i := 0 to dirs.Count - 1 do begin
    files.Clear;
    if FindFirst(base + dirs[i] + '\*.ads', faAnyFile, sr) = 0 then begin
      repeat
        files.Add(sr.Name);
      until FindNext(sr) <> 0;
      SysUtils.FindClose(sr);
    end;
    files.Sort;

    for k := 0 to files.Count - 1 do begin
      stem := ChangeFileExt(files[k], '');
      if Pos(LowerCase(dirs[i]) + '-', LowerCase(stem)) <> 1 then continue;

      pls.folder := 'field';
      pls.subFolder := dirs[i];
      pls.selectedFile := Copy(stem, Length(dirs[i]) + 2, MaxInt);
      pls.randomOption := '';
      try
        gAdboardEncoder.setup(pls);
        gAdboardEncoder.load;
        gAdboardEncoder.draw;
        gAdboardEncoder.save;
      except
        on E : Exception do note('ERROR adboard ' + dirs[i] + '\' + files[k] + ': ' + E.Message);
      end;
    end;
    note('adboards ' + dirs[i] + ': ' + IntToStr(files.Count));
  end;

  files.Free;
  dirs.Free;
end;

procedure TVerifier.runCrowd;
var
  j, layer, s, sides, fences : integer;

  procedure make(side, fence : integer; const tag : string);
  var
    fn : string;
  begin
    with frmCrowdCreator do begin
      cmbCommonStageNum.ItemIndex := 0;
      cmbCommonCrowdSprite.ItemIndex := side mod cmbCommonCrowdSprite.Items.Count;
      cmbCommonFense.ItemIndex := fence;
      cmbCrowdTopStairNum.ItemIndex := side mod 3;
      cmbCrowdTopVIPStage.ItemIndex := side mod 3;
      cmbCrowdTopLowerPanel.ItemIndex := 0;
      cmbCrowdTopAdboardsEnabled.ItemIndex := side mod 2;
      cmbCrowdBottomStairNum.ItemIndex := (side + 1) mod 3;
      cmbCrowdSideStandType.ItemIndex := side;
      btnCreateClick(nil);
    end;
    fn := root + '\engine\component\' + gCurrentPitchLayerSetup.folder + '\' +
          gCurrentPitchLayerSetup.subFolder + '\' + gCurrentPitchLayerSetup.subFolder + '-' +
          gCurrentPitchLayerSetup.selectedFile + '.bmp';
    ForceDirectories(root + '\verify_out\crowd');
    CopyFile(PChar(fn), PChar(root + '\verify_out\crowd\' + tag + '.bmp'), False);
  end;

begin
  layer := -1;
  for j := 0 to gPitchLayerSetupCnt - 1 do begin
    if gPitchLayerSetup[0, j].subFolder = 'crowd' then layer := j;
  end;
  if layer < 0 then exit;

  clickLayer(0, layer);
  frmCrowdCreator.FormActivate(nil);

  sides := frmCrowdCreator.cmbCrowdSideStandType.Items.Count;
  fences := frmCrowdCreator.cmbCommonFense.Items.Count;
  for s := 0 to sides - 1 do begin
    make(s, s mod fences, 'side-' + IntToStr(s));
  end;
  for s := 0 to fences - 1 do begin
    make(1 mod sides, s, 'fence-' + IntToStr(s));
  end;
  note('crowd: ' + IntToStr(sides + fences));
end;

procedure TVerifier.runPublish(const name : string);
var
  i : integer;
  tar : string;
begin
  openProject(name);
  gGlobalOptions.editMode := 0;
  frmMain.setUserInterface;
  frmMain.pageMain.ActivePage := frmMain.tabPitches;

  frmMain.convertAllSpriteSheets;

  for i := 0 to 5 do begin
    frmMain.cmbPitchNo.ItemIndex := i;
    gVirtualTabControl.selectTab(i);
    gDrawGrid := False;
    frmMain.lvwPitchLayerSetupClick(nil);
    // TPitchDatBlkEncoder.make without copySpriteFiles (which writes into SWOS)
    gPitchDatBlkEncoder.makePitch(gPitchEncoder.bmpRender, i, false);
    gPitchDatBlkEncoder.makeGoalNet(gPitchEncoder.bmpRender);
    gPitchDatBlkEncoder.enableRevolvingAdboards;
    gPitchDatBlkEncoder.disableCornerFlags;
    Application.ProcessMessages;
  end;

  frmMain.cmbPitchNo.ItemIndex := 0;
  gVirtualTabControl.selectTab(0);
  frmMain.lvwPitchLayerSetupClick(nil);
  frmMain.makePitchBmpFilesMute(False, -1);

  tar := root + '\verify_out\publish\' + name;
  copyFiles(root + '\output\swos-2020', '*.dat', tar);
  copyFiles(root + '\output\swos-2020', '*.blk', tar);
  copyFiles(root + '\output', 'pitch*.bmp', tar);
  note('publish ' + name);
end;

procedure TVerifier.runPublishAmiga(const name : string);
var
  i : integer;
begin
  openProject(name);
  gGlobalOptions.editMode := 1;
  frmMain.setUserInterface;
  frmMain.pageMain.ActivePage := frmMain.tabPitches;

  frmMain.convertAllSpriteSheetsAmiga;

  for i := 0 to 5 do begin
    frmMain.cmbPitchNo.ItemIndex := i;
    gDrawGrid := False;
    frmMain.lvwPitchLayerSetupClick(nil);
    gSpriteEncoderAmiga.makeMap(gPitchEncoder.bmpRender, i, False);
    Application.ProcessMessages;
  end;

  copyFiles(root + '\output\amiga-swos\grafs', '*.*', root + '\verify_out\amiga\' + name);
  note('amiga ' + name);

  gGlobalOptions.editMode := 0;
  frmMain.setUserInterface;
end;

procedure TVerifier.runShadow;
var
  p, j, n : integer;
begin
  frmMain.pageMain.ActivePage := frmMain.tabPitches;
  n := 0;
  for p := 0 to 5 do begin
    for j := 0 to gPitchLayerSetupCnt - 1 do begin
      if gShadowMaker.layerCheckForAdjustColor(gPitchLayerSetup[p, j]) then begin
        clickLayer(p, j);
        frmMain.btnAdjustColorClick(nil);
        inc(n);
      end;
    end;
  end;
  note('shadow: ' + IntToStr(n));
end;

procedure TVerifier.start(Sender : TObject);
var
  i : integer;

  procedure failed(const stage : string; E : Exception);
  begin
    note('ERROR ' + stage + ': ' + E.Message);
  end;

begin
  timer.Enabled := False;
  root := gCurDir;
  log := TStringList.Create;
  projects := TStringList.Create;
  note('start');
  try
    projects.LoadFromFile(root + '\verify-projects.txt');

    // normally created by timMainTimer
    gRandomAdboardPool := TRandomAdboardPool.Create;
    gRandomAdboardPool.init;

    openProject(projects[0]);
    try runGenerator; note('generator'); except on E : Exception do failed('generator', E); end;
    try runAdboards; except on E : Exception do failed('adboards', E); end;
    try runCrowd; except on E : Exception do failed('crowd', E); end;
    for i := 0 to projects.Count - 1 do begin
      try runPublish(projects[i]); except on E : Exception do failed('publish ' + projects[i], E); end;
    end;
    for i := 0 to projects.Count - 1 do begin
      try runPublishAmiga(projects[i]); except on E : Exception do failed('amiga ' + projects[i], E); end;
    end;
    try openProject(projects[0]); runShadow; except on E : Exception do failed('shadow', E); end;
  except
    on E : Exception do failed('setup', E);
  end;
  note('DONE');
  Application.Terminate;
end;

end.
