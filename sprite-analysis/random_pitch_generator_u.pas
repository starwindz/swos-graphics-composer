unit random_pitch_generator_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, ComCtrls, StdCtrls, CheckLst, ExtCtrls, Menus;

type
  TfrmRandomPitchGenerator = class(TForm)
    btnGenerate: TSpeedButton;
    SpeedButton7: TSpeedButton;
    SpeedButton8: TSpeedButton;
    GroupBox1: TGroupBox;
    btnBenchesAll: TSpeedButton;
    btnBenchesDefault: TSpeedButton;
    btnCoachingLinesAll: TSpeedButton;
    btnCoachingLinesDefault: TSpeedButton;
    btnBenchStaffsAll: TSpeedButton;
    btnBenchStaffsDefault: TSpeedButton;
    btnGoalNetAll: TSpeedButton;
    btnGoalNetDefault: TSpeedButton;
    ckbBenches: TCheckListBox;
    Panel5: TPanel;
    Panel6: TPanel;
    ckbCoachingLines: TCheckListBox;
    Panel7: TPanel;
    ckbBenchStaffs: TCheckListBox;
    Panel8: TPanel;
    ckbGoalNet: TCheckListBox;
    GroupBox2: TGroupBox;
    btnCrowdAll: TSpeedButton;
    btnCrowdDefault: TSpeedButton;
    btnStaffsTopAll: TSpeedButton;
    btnStaffsTopDefault: TSpeedButton;
    btnStaffsBottomAll: TSpeedButton;
    btnStaffsBottomDefault: TSpeedButton;
    btnShadowAll: TSpeedButton;
    btnShadowDefault: TSpeedButton;
    ckbCrowd: TCheckListBox;
    Panel9: TPanel;
    Panel10: TPanel;
    ckbStaffsTop: TCheckListBox;
    Panel11: TPanel;
    ckbStaffsBottom: TCheckListBox;
    Panel12: TPanel;
    ckbShadow: TCheckListBox;
    btnAllRandom: TSpeedButton;
    btnAllDefault: TSpeedButton;
    btnClose: TSpeedButton;
    Image4: TImage;
    Image5: TImage;
    Image6: TImage;
    Image7: TImage;
    Image8: TImage;
    Image9: TImage;
    Image10: TImage;
    Image11: TImage;
    Button1: TButton;
    MainMenu1: TMainMenu;
    Action1: TMenuItem;
    Generate1: TMenuItem;
    chkExcludeLongBench: TCheckBox;
    cmbSideProb: TComboBox;
    Panel4: TPanel;
    Panel13: TPanel;
    cmbShadowProb: TComboBox;
    grpName: TGroupBox;
    btnPatternAll: TSpeedButton;
    btnPatternDefault: TSpeedButton;
    btnOuterAll: TSpeedButton;
    btnOuterDefault: TSpeedButton;
    btnAdboardsAll: TSpeedButton;
    btnAdboardsDefault: TSpeedButton;
    Image1: TImage;
    Image2: TImage;
    Image3: TImage;
    Image12: TImage;
    btnOuter2All: TSpeedButton;
    btnOuter2Default: TSpeedButton;
    ckbPattern: TCheckListBox;
    Panel1: TPanel;
    Panel2: TPanel;
    ckbOuter: TCheckListBox;
    Panel3: TPanel;
    ckbAdboards: TCheckListBox;
    Panel14: TPanel;
    ckbOuter2: TCheckListBox;
    Panel15: TPanel;
    cmbTrackProb: TComboBox;

    procedure btnGenerateClick(Sender: TObject);
    procedure btnCloseClick(Sender: TObject);
    procedure btnAllRandomClick(Sender: TObject);
    procedure btnAllDefaultClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure btnPatternAllClick(Sender: TObject);
    procedure btnOuterAllClick(Sender: TObject);
    procedure btnAdboardsAllClick(Sender: TObject);
    procedure btnBenchesAllClick(Sender: TObject);
    procedure btnCoachingLinesAllClick(Sender: TObject);
    procedure btnBenchStaffsAllClick(Sender: TObject);
    procedure btnGoalNetAllClick(Sender: TObject);
    procedure btnCrowdAllClick(Sender: TObject);
    procedure btnStaffsTopAllClick(Sender: TObject);
    procedure btnStaffsBottomAllClick(Sender: TObject);
    procedure btnShadowAllClick(Sender: TObject);
    procedure btnPatternDefaultClick(Sender: TObject);
    procedure btnOuterDefaultClick(Sender: TObject);
    procedure btnAdboardsDefaultClick(Sender: TObject);
    procedure btnBenchesDefaultClick(Sender: TObject);
    procedure btnCoachingLinesDefaultClick(Sender: TObject);
    procedure btnBenchStaffsDefaultClick(Sender: TObject);
    procedure btnGoalNetDefaultClick(Sender: TObject);
    procedure btnCrowdDefaultClick(Sender: TObject);
    procedure btnStaffsTopDefaultClick(Sender: TObject);
    procedure btnStaffsBottomDefaultClick(Sender: TObject);
    procedure btnShadowDefaultClick(Sender: TObject);
    procedure ckbPatternMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure Button1Click(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure Generate1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure setAllCheckListBox(ckb : TCheckListBox);
    procedure setDefaultListBox(ckb : TCheckListBox);
    procedure setAtLeastDefaultListBox(ckb : TCheckListBox);

    procedure setAllRandom;
    procedure setAllDefault;
    procedure setAllAtLeastDefault;

    procedure addLayerFiles(idx: integer; ckb: TCheckListBox);
    procedure getLayerFiles;
    procedure makeRandomPitch;
    procedure makePitch;
    function getRandomLayer(idx : integer) : string;

    procedure setRandomAdboards(pIdx: integer);
    procedure setRandomAdboardsSub(pIdx, lIdx : integer; randOpt : boolean);
  end;

var
  frmRandomPitchGenerator: TfrmRandomPitchGenerator;
  gRPGFlag : boolean;

implementation
uses
  Math, preview_random_pitches_u, analysis_u;

{$R *.dfm}

procedure TfrmRandomPitchGenerator.addLayerFiles(idx: integer; ckb: TCheckListBox);
var
  i, j : integer;
  msk : string;
begin
  for i := 0 to ckb.Count - 1 do begin
    if ckb.Checked[i] = True then begin

      msk := gCurDir + '\engine\component\' +
             gPitchLayerSetup[0, idx].folder + '\' + gPitchLayerSetup[0, idx].subFolder + '\' +
             gPitchLayerSetup[0, idx].subFolder + '-' + ckb.Items[i] + '*.bmp';

      frmMain.fileTemp.Mask := msk;
      frmMain.fileTemp.Update;
      for j := 0 to frmMain.fileTemp.Count - 1 do begin
        gLayerFiles[idx].Add(frmMain.fileTemp.Items[j]);
      end;

    end;
  end;
end;

procedure TfrmRandomPitchGenerator.getLayerFiles;
var
  i : integer;
begin
  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    if gPitchLayerSetup[0, i].randomOption = 'enabled' then begin
      gLayerFiles[i].Clear;

      if gPitchLayerSetup[0, i].subFolder = 'pattern-1' then begin
        addLayerFiles(i, ckbPattern);
      end;
      if gPitchLayerSetup[0, i].subFolder = 'outer-1' then begin
        addLayerFiles(i, ckbOuter);
      end;
      if gPitchLayerSetup[0, i].subFolder = 'outer-2' then begin
        addLayerFiles(i, ckbOuter2);
      end;
      if gPitchLayerSetup[0, i].subFolder = 'benches' then begin
        addLayerFiles(i, ckbBenches);
      end;
      if gPitchLayerSetup[0, i].subFolder = 'coaching-lines' then begin
        addLayerFiles(i, ckbCoachingLines);
      end;
      if gPitchLayerSetup[0, i].subFolder = 'bench-staffs' then begin
        addLayerFiles(i, ckbBenchStaffs);
      end;
      if gPitchLayerSetup[0, i].subFolder = 'goal-net' then begin
        addLayerFiles(i, ckbGoalNet);
      end;
      if gPitchLayerSetup[0, i].subFolder = 'crowd' then begin
        addLayerFiles(i, ckbCrowd);
      end;
      if gPitchLayerSetup[0, i].subFolder = 'staffs-top' then begin
        addLayerFiles(i, ckbStaffsTop);
      end;
      if gPitchLayerSetup[0, i].subFolder = 'staffs-bottom' then begin
        addLayerFiles(i, ckbStaffsBottom);
      end;
      if gPitchLayerSetup[0, i].subFolder = 'shadow' then begin
        addLayerFiles(i, ckbShadow);
      end;

    end;
  end;
end;

procedure TfrmRandomPitchGenerator.makeRandomPitch;
begin
  Randomize;
  
  setAllAtLeastDefault;
  getLayerFiles;
  makePitch;
end;

procedure TfrmRandomPitchGenerator.btnGenerateClick(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  btnGenerate.Update;

  frmMain.pageMain.ActivePage := frmMain.tabPitches;
  //makeRandomPitch;
  frmMain.makePitchBmpFilesMute(True, -1);

  Screen.Cursor := crDefault;

  frmPreviewRandomPitches.ShowModal;

  if gRPGFlag = False then Close;
end;

procedure TfrmRandomPitchGenerator.btnCloseClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmRandomPitchGenerator.setAllDefault;
begin
  setDefaultListBox(ckbPattern);
  setDefaultListBox(ckbOuter);
  cmbTrackProb.ItemIndex := 0;
  setDefaultListBox(ckbAdboards);
  setDefaultListBox(ckbBenches);
  setDefaultListBox(ckbCoachingLines);
  setDefaultListBox(ckbBenchStaffs);
  setDefaultListBox(ckbGoalNet);
  //setDefaultListBox(ckbCrowd);
  cmbSideProb.ItemIndex := 0;
  setDefaultListBox(ckbStaffsTop);
  setDefaultListBox(ckbStaffsBottom);
  //setDefaultListBox(ckbShadow);
  cmbShadowProb.ItemIndex := 0;
end;

procedure TfrmRandomPitchGenerator.setAllAtLeastDefault;
begin
  setAtLeastDefaultListBox(ckbPattern);
  setAtLeastDefaultListBox(ckbOuter);
  setAtLeastDefaultListBox(ckbAdboards);
  setAtLeastDefaultListBox(ckbBenches);
  setAtLeastDefaultListBox(ckbCoachingLines);
  setAtLeastDefaultListBox(ckbBenchStaffs);
  setAtLeastDefaultListBox(ckbGoalNet);
  //setAtLeastDefaultListBox(ckbCrowd);
  setAtLeastDefaultListBox(ckbStaffsTop);
  setAtLeastDefaultListBox(ckbStaffsBottom);
  //setAtLeastDefaultListBox(ckbShadow);
end;

procedure TfrmRandomPitchGenerator.setAllRandom;
begin
  setAllCheckListBox(ckbPattern);
  setAllCheckListBox(ckbOuter);
  cmbTrackProb.ItemIndex := 2;
  setAllCheckListBox(ckbAdboards);
  setAllCheckListBox(ckbBenches);
  setAllCheckListBox(ckbCoachingLines);
  setAllCheckListBox(ckbBenchStaffs);
  setAllCheckListBox(ckbGoalNet);
  //setAllCheckListBox(ckbCrowd);
  cmbSideProb.ItemIndex := 2;
  setAllCheckListBox(ckbStaffsTop);
  setAllCheckListBox(ckbStaffsBottom);
  //setAllCheckListBox(ckbShadow);
  cmbShadowProb.ItemIndex := 2;
end;

procedure TfrmRandomPitchGenerator.btnAllRandomClick(Sender: TObject);
begin
  setAllRandom;
end;

procedure TfrmRandomPitchGenerator.setAllCheckListBox(ckb: TCheckListBox);
var
  i, n : integer;
begin
  n := ckb.Count;

  for i := 0 to n - 1 do begin
    ckb.Checked[i] := True;
  end;
end;

procedure TfrmRandomPitchGenerator.setDefaultListBox(ckb: TCheckListBox);
var
  i, n : integer;
begin
  n := ckb.Count;

  for i := 0 to n - 1 do begin
    ckb.Checked[i] := false;
  end;
  ckb.Checked[0] := true;
end;

procedure TfrmRandomPitchGenerator.btnAllDefaultClick(Sender: TObject);
begin
  setAllDefault;
end;

procedure TfrmRandomPitchGenerator.FormCreate(Sender: TObject);
var
  i : integer;
begin
  //exit;

  setAllRandom;
  //setAllDefault;

  setAllCheckListBox(ckbOuter2);
  setAllCheckListBox(ckbCrowd);
  setAllCheckListBox(ckbShadow);
end;

procedure TfrmRandomPitchGenerator.setAtLeastDefaultListBox(
  ckb: TCheckListBox);
var
  i, n : integer;
  cnt : integer;
begin
  n := ckb.Count;

  cnt := 0;
  for i := 0 to n - 1 do begin
    if ckb.Checked[i] = false then begin
      inc(cnt);
    end;
  end;

  if cnt = n then begin
    ckb.Checked[0] := true;
  end;
end;

procedure TfrmRandomPitchGenerator.btnPatternAllClick(Sender: TObject);
begin
  setAllCheckListBox(ckbPattern);
end;

procedure TfrmRandomPitchGenerator.btnOuterAllClick(Sender: TObject);
begin
  setAllCheckListBox(ckbOuter);
end;

procedure TfrmRandomPitchGenerator.btnAdboardsAllClick(Sender: TObject);
begin
  setAllCheckListBox(ckbAdboards);
  //lstAdboards.ItemIndex := 4;
end;

procedure TfrmRandomPitchGenerator.btnBenchesAllClick(Sender: TObject);
begin
  setAllCheckListBox(ckbBenches);
end;

procedure TfrmRandomPitchGenerator.btnCoachingLinesAllClick(
  Sender: TObject);
begin
  setAllCheckListBox(ckbCoachingLines);
end;

procedure TfrmRandomPitchGenerator.btnBenchStaffsAllClick(Sender: TObject);
begin
  setAllCheckListBox(ckbBenchStaffs);
end;

procedure TfrmRandomPitchGenerator.btnGoalNetAllClick(Sender: TObject);
begin
  setAllCheckListBox(ckbGoalnet);
end;

procedure TfrmRandomPitchGenerator.btnCrowdAllClick(Sender: TObject);
begin
  setAllCheckListBox(ckbCrowd);
end;

procedure TfrmRandomPitchGenerator.btnStaffsTopAllClick(Sender: TObject);
begin
  setAllCheckListBox(ckbStaffsTop);
end;

procedure TfrmRandomPitchGenerator.btnStaffsBottomAllClick(
  Sender: TObject);
begin
  setAllCheckListBox(ckbStaffsBottom);
end;

procedure TfrmRandomPitchGenerator.btnShadowAllClick(Sender: TObject);
begin
  setAllCheckListBox(ckbShadow);
end;

procedure TfrmRandomPitchGenerator.btnPatternDefaultClick(Sender: TObject);
begin
  setDefaultListBox(ckbPattern);
end;

procedure TfrmRandomPitchGenerator.btnOuterDefaultClick(Sender: TObject);
begin
  setDefaultListBox(ckbOuter);
end;

procedure TfrmRandomPitchGenerator.btnAdboardsDefaultClick(
  Sender: TObject);
begin
  setDefaultListBox(ckbAdboards);
  //lstAdboards.ItemIndex := 0;
end;

procedure TfrmRandomPitchGenerator.btnBenchesDefaultClick(Sender: TObject);
begin
  setDefaultListBox(ckbBenches);
end;

procedure TfrmRandomPitchGenerator.btnCoachingLinesDefaultClick(
  Sender: TObject);
begin
  setDefaultListBox(ckbCoachingLines);
end;

procedure TfrmRandomPitchGenerator.btnBenchStaffsDefaultClick(
  Sender: TObject);
begin
  setDefaultListBox(ckbBenchStaffs);
end;

procedure TfrmRandomPitchGenerator.btnGoalNetDefaultClick(Sender: TObject);
begin
  setDefaultListBox(ckbGoalnet);
end;

procedure TfrmRandomPitchGenerator.btnCrowdDefaultClick(Sender: TObject);
begin
  setDefaultListBox(ckbCrowd);
end;

procedure TfrmRandomPitchGenerator.btnStaffsTopDefaultClick(
  Sender: TObject);
begin
  setDefaultListBox(ckbStaffsTop);
end;

procedure TfrmRandomPitchGenerator.btnStaffsBottomDefaultClick(
  Sender: TObject);
begin
  setDefaultListBox(ckbStaffsBottom);
end;

procedure TfrmRandomPitchGenerator.btnShadowDefaultClick(Sender: TObject);
begin
  setDefaultListBox(ckbShadow);
end;

procedure TfrmRandomPitchGenerator.ckbPatternMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  //setAtLeastDefaultListBox(ckbPattern, ckbPattern.ItemIndex);
end;

procedure TfrmRandomPitchGenerator.Button1Click(Sender: TObject);
begin
  if frmRandomPitchGenerator.ckbPattern.Checked[1] = true then begin
    showmessage('true');
  end
  else begin
    showmessage('false');
  end;
end;

procedure TfrmRandomPitchGenerator.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
var
  i : integer;
begin

end;

procedure TfrmRandomPitchGenerator.makePitch;
var
  i, j, k, r, p : integer;
  dm : string;
  gn : string;
  pls : TPitchLayerSetup;
  tmp : string;
begin
  //gProgessStatus.init;
  if gPitchNoSelection[5] = True then begin
    gPitchLayerSetup[5,  0].selectedFile := getRandomlayer(0);
  end
  else begin
    gPitchLayerSetup[5,  0].selectedFile := 'training';
  end;
  gPitchLayerSetup[5,  1].selectedFile := 'blank';
  gPitchLayerSetup[5,  2].selectedFile := 'blank';
  gPitchLayerSetup[5,  3].selectedFile := 'default';
  gPitchLayerSetup[5,  4].selectedFile := 'blank';
  gPitchLayerSetup[5,  5].selectedFile := 'blank';
  gPitchLayerSetup[5,  6].selectedFile := 'blank';
  gPitchLayerSetup[5,  7].selectedFile := 'blank';
  gPitchLayerSetup[5,  8].selectedFile := 'blank';
  gPitchLayerSetup[5,  9].selectedFile := 'blank';
  gPitchLayerSetup[5, 10].selectedFile := 'blank';
  gPitchLayerSetup[5, 11].selectedFile := 'blank';
  gPitchLayerSetup[5, 12].selectedFile := 'blank';
  gPitchLayerSetup[5, 13].selectedFile := 'blank';
  gPitchLayerSetup[5, 14].selectedFile := 'default';
  gPitchLayerSetup[5, 15].selectedFile := 'blank';
  gPitchLayerSetup[5, 16].selectedFile := 'blank';
  gPitchLayerSetup[5, 17].selectedFile := 'default';
  gPitchLayerSetup[5, 18].selectedFile := 'no-animation';
  gPitchLayerSetup[5, 19].selectedFile := 'blank';
  gPitchLayerSetup[5, 20].selectedFile := 'blank';
  gPitchLayerSetup[5, 21].selectedFile := 'blank';
  gPitchLayerSetup[5, 22].selectedFile := 'blank';
  gPitchLayerSetup[5, 23].selectedFile := 'blank';

  for j := 0 to 4 do begin
    if gPitchNoSelection[j] = False then continue;
    //gProgessStatus.setPosition('Creating random pitches...', i+1, 5);
    for i := 0 to gPitchLayerSetupCnt - 1 do begin
      if gPitchLayerSetup[0, i].subFolder = 'pattern-1' then begin
        gPitchLayerSetup[j, i].selectedFile := getRandomlayer(i);
      end;

      if gPitchLayerSetup[0, i].subFolder = 'pattern-2' then begin
        gPitchLayerSetup[j, i].selectedFile := 'default';
      end;

      if gPitchLayerSetup[0, i].subFolder = 'pattern-3' then begin
        gPitchLayerSetup[j, i].selectedFile := 'default';
      end;

      if gPitchLayerSetup[0, i].subFolder = 'pitch-lines' then begin
        gPitchLayerSetup[j, i].selectedFile := 'default';
      end;

      if gPitchLayerSetup[0, i].subFolder = 'outer-1' then begin
        while (True) do begin
          dm := getRandomlayer(i);
          if pos('[', dm) = 0 then break;
        end;
        gPitchLayerSetup[j, i].selectedFile := dm;
      end;

      if gPitchLayerSetup[0, i].subFolder = 'outer-2' then begin
        tmp := gPitchLayerSetup[j, 4].selectedFile;
        if (pos('rounded-', tmp) > 0) or (pos('blunge-', tmp) > 0) or (pos('oval-', tmp) > 0) then begin
          p := cmbTrackProb.ItemIndex * 10;
          r := RandomRange(0, 100);

          if r <= p then begin
            while (True) do begin
              dm := getRandomlayer(i);
              if (pos('track-', dm) > 0) and (pos('[', dm) = 0) then begin
                break;
              end;
            end;
            gPitchLayerSetup[j, i].selectedFile := dm;
          end
          else begin
            gPitchLayerSetup[j, i].selectedFile := 'default';
          end;
        end
        else begin
          gPitchLayerSetup[j, i].selectedFile := 'default';
        end;
      end;

      if gPitchLayerSetup[0, i].subFolder = 'adboards-normal' then begin
        pls := gPitchLayerSetup[0, i];
        setRandomAdboards(j);
      end;

      if gPitchLayerSetup[0, i].subFolder = 'benches' then begin
        if chkExcludeLongBench.Checked = True then begin
          while (True) do begin
            dm := getRandomlayer(i);
            if (pos('long', dm) = 0) and (pos('[', dm) = 0) then begin
              break;
            end;
          end;
          gPitchLayerSetup[j, i].selectedFile := dm;
        end
        else begin
          while (True) do begin
            dm := getRandomlayer(i);
            if pos('[', dm) = 0 then break;
          end;
          gPitchLayerSetup[j, i].selectedFile := dm;
        end;
      end;

      if gPitchLayerSetup[0, i].subFolder = 'coaching-lines' then begin
        gPitchLayerSetup[j, i].selectedFile := getRandomlayer(i);
      end;

      if gPitchLayerSetup[0, i].subFolder = 'bench-staffs' then begin
        while (True) do begin
          dm := getRandomlayer(i);
          if pos('[', dm) = 0 then break;
        end;
        gPitchLayerSetup[j, i].selectedFile := dm;
      end;

      if gPitchLayerSetup[0, i].subFolder = 'goal-net' then begin
        (*
        if j = 0 then begin
          while (True) do begin
            dm := getRandomlayer(i);
            if pos('[', dm) = 0 then break;
          end;
          gn := dm;
        end;
        gPitchLayerSetup[j, i].selectedFile := gn;
        *)
        while (True) do begin
          dm := getRandomlayer(i);
          if pos('[', dm) = 0 then break;
        end;
        gn := dm;
        for k := 0 to 5 do begin
          gPitchLayerSetup[k, i].selectedFile := gn;
        end;
      end;

      if gPitchLayerSetup[0, i].subFolder = 'crowd' then begin
        if (pos('track', gPitchLayerSetup[j, 4].selectedFile) > 0) or
           (pos('track', gPitchLayerSetup[j, 5].selectedFile) > 0) then begin
          p := 0;
        end
        else begin
          p := cmbSideProb.ItemIndex * 10;
        end;
        
        r := RandomRange(0, 100);

        if r <= p then begin  // side crowd
          while (True) do begin
            dm := getRandomlayer(i);
            if (pos('side', dm) > 0) and (pos('[', dm) = 0) then begin
              break;
            end;
          end;
          gPitchLayerSetup[j, i].selectedFile := dm;
        end
        else begin            // normal crowd
          while (True) do begin
            dm := getRandomlayer(i);
            if (pos('side', dm) = 0) and (pos('[', dm) = 0) then begin
              break;
            end;
          end;
          gPitchLayerSetup[j, i].selectedFile := dm;
        end;
      end;

      if gPitchLayerSetup[0, i].subFolder = 'staffs-top' then begin
        if pos('big', gPitchLayerSetup[j, 18].selectedFile) = 0 then begin
          while (True) do begin
            dm := getRandomlayer(i);
            if pos('[', dm) = 0 then break;
          end;
        end
        else begin
          dm := 'blank';
        end;
        gPitchLayerSetup[j, i].selectedFile := dm;
      end;

      if gPitchLayerSetup[0, i].subFolder = 'staffs-bottom' then begin
        if pos('big', gPitchLayerSetup[j, 18].selectedFile) = 0 then begin
          while (True) do begin
            dm := getRandomlayer(i);
            if pos('[', dm) = 0 then break;
          end;
        end
        else begin
          dm := 'blank';
        end;
        gPitchLayerSetup[j, i].selectedFile := dm;
      end;

      if gPitchLayerSetup[0, i].subFolder = 'roof' then begin
        gPitchLayerSetup[j, i].selectedFile := 'default';
      end;

      if gPitchLayerSetup[0, i].subFolder = 'additional' then begin
        gPitchLayerSetup[j, i].selectedFile := 'default';
      end;

      if gPitchLayerSetup[0, i].subFolder = 'shadow' then begin
        p := cmbShadowProb.ItemIndex * 10;
        r := RandomRange(0, 100);

        if r <= p then begin  // shadow on
          while (True) do begin
            dm := getRandomlayer(i);
            if pos('default', dm) = 0 then begin
              break;
            end;
          end;
          gPitchLayerSetup[j, i].selectedFile := dm;
        end
        else begin            // shadow off
          gPitchLayerSetup[j, i].selectedFile := 'blank';
        end;
      end;
    end;

    if pos('side', gPitchLayerSetup[j, 18].selectedFile) > 0 then begin // if side crowd
      gPitchLayerSetup[j,  8].selectedFile := 'blank';
      gPitchLayerSetup[j,  9].selectedFile := 'blank';
      gPitchLayerSetup[j, 10].selectedFile := 'blank';
      gPitchLayerSetup[j, 11].selectedFile := 'blank';
    end;
  end;

  //gProgessStatus.close;
end;

function TfrmRandomPitchGenerator.getRandomLayer(idx: integer): string;
var
  min, max, rnum, ln, totLn : integer;
  st : string;
  header : string;
begin
  min := 0;
  max := gLayerFiles[idx].Count - 1;
  rnum := RandomRange(0, max + 1);

  st := gLayerFiles[idx].Strings[rnum];
  header := gPitchLayerSetup[0, idx].subFolder + '-';
  ln := length(header);
  totLn := length(st);

  result := copy(st, ln + 1, totLn - ln - 4);
end;

procedure TfrmRandomPitchGenerator.Generate1Click(Sender: TObject);
begin
  btnGenerateClick(nil);
end;

procedure TfrmRandomPitchGenerator.setRandomAdboards(pIdx: integer);
var
  r, adOpt : integer;
begin
  while (True) do begin
    r := RandomRange(0, 5);
    if ckbAdboards.Checked[r] = true then begin
      break;
    end;
  end;       
  adOpt := r;

  if      adOpt = 0 then begin  // default
    setRandomAdboardsSub(pIdx,  6, true);
    setRandomAdboardsSub(pIdx,  7, false);
    setRandomAdboardsSub(pIdx,  8, false);
    setRandomAdboardsSub(pIdx,  9, false);
    setRandomAdboardsSub(pIdx, 10, false);
    setRandomAdboardsSub(pIdx, 11, false);
    setRandomAdboardsSub(pIdx, 12, false);
    setRandomAdboardsSub(pIdx, 13, false);
  end
  else if adOpt = 1 then begin  // top-bottom-1
    setRandomAdboardsSub(pIdx,  6, true);
    setRandomAdboardsSub(pIdx,  7, false);
    setRandomAdboardsSub(pIdx,  8, false);
    setRandomAdboardsSub(pIdx,  9, false);
    setRandomAdboardsSub(pIdx, 10, false);
    setRandomAdboardsSub(pIdx, 11, false);
    setRandomAdboardsSub(pIdx, 12, false);
    setRandomAdboardsSub(pIdx, 13, true);
  end
  else if adOpt = 2 then begin  // top-bottom-2
    setRandomAdboardsSub(pIdx,  6, true);
    setRandomAdboardsSub(pIdx,  7, true);
    setRandomAdboardsSub(pIdx,  8, false);
    setRandomAdboardsSub(pIdx,  9, false);
    setRandomAdboardsSub(pIdx, 10, false);
    setRandomAdboardsSub(pIdx, 11, false);
    setRandomAdboardsSub(pIdx, 12, true);
    setRandomAdboardsSub(pIdx, 13, true);
  end
  else if adOpt = 3 then begin  // 4-way-1
    setRandomAdboardsSub(pIdx,  6, true);
    setRandomAdboardsSub(pIdx,  7, false);
    setRandomAdboardsSub(pIdx,  8, true);
    setRandomAdboardsSub(pIdx,  9, true);
    setRandomAdboardsSub(pIdx, 10, true);
    setRandomAdboardsSub(pIdx, 11, true);
    setRandomAdboardsSub(pIdx, 12, false);
    setRandomAdboardsSub(pIdx, 13, true);
  end
  else if adOpt = 4 then begin  // 4-way-2
    setRandomAdboardsSub(pIdx,  6, true);
    setRandomAdboardsSub(pIdx,  7, true);
    setRandomAdboardsSub(pIdx,  8, true);
    setRandomAdboardsSub(pIdx,  9, true);
    setRandomAdboardsSub(pIdx, 10, true);
    setRandomAdboardsSub(pIdx, 11, true);
    setRandomAdboardsSub(pIdx, 12, true);
    setRandomAdboardsSub(pIdx, 13, true);
  end;
end;

procedure TfrmRandomPitchGenerator.setRandomAdboardsSub(pIdx, lIdx: integer; randOpt : boolean);
var
  pls : TPitchLayerSetup;
  src, tar : string;
begin
  // set pls
  pls := gPitchLayerSetup[pIdx, lIdx];

  if randOpt = true then begin
    // make selectFile
    pls.selectedFile := gProject.projectName + '-' + 'pitch' + inttostr(pIdx + 1) + '-auto';

    // update listview
    gPitchLayerSetup[pIdx, lIdx].selectedFile := pls.selectedFile;

    // copy file
    src := gCurDir + '\engine\component\field\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + 'default.bmp';
    tar := gCurDir + '\engine\component\field\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + pls.selectedFile + '.bmp';
    CopyFile(pchar(src), pchar(tar), false);

    gAdboardEncoder.setup(pls);
    gAdboardEncoder.load;
    gAdboardEncoder.makeRandom;
    gAdboardEncoder.draw;
    gAdboardEncoder.save;
  end
  else begin
    // update listview
    gPitchLayerSetup[pIdx, lIdx].selectedFile := 'blank';
  end;
end;

end.
