unit adboards_layout_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, GR32_Image, StdCtrls, analysis_u;

type
  TfrmAdboardsLayout = class(TForm)
    imgLayout: TImage32;
    chkAdboardsNormal: TCheckBox;
    chkAdboardsTop: TCheckBox;
    chkAdboardsLeftTop: TCheckBox;
    chkAdboardsRightTop: TCheckBox;
    chkAdboardsLeftBottom: TCheckBox;
    chkAdboardsRightBottom: TCheckBox;
    chkAdboardsBottom: TCheckBox;
    chkAdboardsBottom2: TCheckBox;
    GroupBox1: TGroupBox;
    btnSetDefault: TSpeedButton;
    btnSetTopBottom1: TSpeedButton;
    btnSetTopBottom2: TSpeedButton;
    btnSet4Way1: TSpeedButton;
    btnSet4Way2: TSpeedButton;
    GroupBox2: TGroupBox;
    btnSetLayout: TSpeedButton;
    btnClose: TSpeedButton;
    procedure SpeedButton1Click(Sender: TObject);
    procedure btnCloseClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure btnSetDefaultClick(Sender: TObject);
    procedure btnSetTopBottom1Click(Sender: TObject);
    procedure btnSetTopBottom2Click(Sender: TObject);
    procedure btnSet4Way1Click(Sender: TObject);
    procedure btnSet4Way2Click(Sender: TObject);
    procedure btnSetLayoutClick(Sender: TObject);
    procedure chkAdboardsNormalClick(Sender: TObject);
    procedure chkAdboardsTopClick(Sender: TObject);
    procedure chkAdboardsLeftTopClick(Sender: TObject);
    procedure chkAdboardsRightTopClick(Sender: TObject);
    procedure chkAdboardsLeftBottomClick(Sender: TObject);
    procedure chkAdboardsRightBottomClick(Sender: TObject);
    procedure chkAdboardsBottomClick(Sender: TObject);
    procedure chkAdboardsBottom2Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure layoutPutToUI;
    procedure layoutGetFromUI;

    procedure setCheckbox(pls : TPitchLayerSetup; chk : TCheckbox);
    procedure randomizeAdboards;
    procedure randomizeAdboardsSub_Backup(pls: TPitchLayerSetup; idx : integer; chk: boolean);

    procedure showAdboardsLayout;
    procedure showAdboardsLayoutSub(chk : TCheckBox; tarBmp : TBitmap; fnHeader : string);
  end;

var
  frmAdboardsLayout: TfrmAdboardsLayout;

implementation


{$R *.dfm}

procedure TfrmAdboardsLayout.SpeedButton1Click(Sender: TObject);
begin
  Close;
end;

procedure TfrmAdboardsLayout.btnCloseClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmAdboardsLayout.layoutGetFromUI;
var
  pls : TPitchLayerSetup;
  pitchNo : integer;
  plsIdx  : integer;
  i : integer;
  src, tar : string;
begin
  plsIdx := frmMain.lvwPitchLayerSetup.ItemIndex;
  if plsIdx < 0 then exit;
  pitchNo := frmMain.cmbPitchNo.ItemIndex;

  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    pls := gPitchLayerSetup[pitchNo, i];

    if pos('adboards-', pls.subFolder) > 0 then begin
      if pls.subFolder = 'adboards-normal'       then setCheckbox(pls, chkAdboardsNormal);
      if pls.subFolder = 'adboards-top'          then setCheckbox(pls, chkAdboardsTop);
      if pls.subFolder = 'adboards-left-top'     then setCheckbox(pls, chkAdboardsLeftTop);
      if pls.subFolder = 'adboards-right-top'    then setCheckbox(pls, chkAdboardsRightTop);
      if pls.subFolder = 'adboards-left-bottom'  then setCheckbox(pls, chkAdboardsLeftBottom);
      if pls.subFolder = 'adboards-right-bottom' then setCheckbox(pls, chkAdboardsRightBottom);
      if pls.subFolder = 'adboards-bottom'       then setCheckbox(pls, chkAdboardsBottom);
      if pls.subFolder = 'adboards-bottom-2'     then setCheckbox(pls, chkAdboardsBottom2);
    end;
  end;
end;

procedure TfrmAdboardsLayout.layoutPutToUI;
begin

end;

procedure TfrmAdboardsLayout.setCheckbox(pls: TPitchLayerSetup; chk: TCheckbox);
begin
  if (pls.selectedFile = 'blank') then begin
    chk.Checked := False;
  end
  else begin
    chk.Checked := True;
  end;
end;

procedure TfrmAdboardsLayout.FormActivate(Sender: TObject);
begin
  layoutGetFromUI;
  showAdboardsLayout;  
end;

procedure TfrmAdboardsLayout.btnSetDefaultClick(Sender: TObject);
begin
  chkAdboardsNormal.Checked      := True;
  chkAdboardsTop.Checked         := False;
  chkAdboardsLeftTop.Checked     := False;
  chkAdboardsRightTop.Checked    := False;
  chkAdboardsLeftBottom.Checked  := False;
  chkAdboardsRightBottom.Checked := False;
  chkAdboardsBottom.Checked      := False;
  chkAdboardsBottom2.Checked     := False;

  showAdboardsLayout;
end;

procedure TfrmAdboardsLayout.btnSetTopBottom1Click(Sender: TObject);
begin
  chkAdboardsNormal.Checked      := True;
  chkAdboardsTop.Checked         := False;
  chkAdboardsLeftTop.Checked     := False;
  chkAdboardsRightTop.Checked    := False;
  chkAdboardsLeftBottom.Checked  := False;
  chkAdboardsRightBottom.Checked := False;
  chkAdboardsBottom.Checked      := False;
  chkAdboardsBottom2.Checked     := True;

  showAdboardsLayout;
end;

procedure TfrmAdboardsLayout.btnSetTopBottom2Click(Sender: TObject);
begin
  chkAdboardsNormal.Checked      := True;
  chkAdboardsTop.Checked         := True;
  chkAdboardsLeftTop.Checked     := False;
  chkAdboardsRightTop.Checked    := False;
  chkAdboardsLeftBottom.Checked  := False;
  chkAdboardsRightBottom.Checked := False;
  chkAdboardsBottom.Checked      := True;
  chkAdboardsBottom2.Checked     := True;

  showAdboardsLayout;
end;

procedure TfrmAdboardsLayout.btnSet4Way1Click(Sender: TObject);
begin
  chkAdboardsNormal.Checked      := True;
  chkAdboardsTop.Checked         := False;
  chkAdboardsLeftTop.Checked     := True;
  chkAdboardsRightTop.Checked    := True;
  chkAdboardsLeftBottom.Checked  := True;
  chkAdboardsRightBottom.Checked := True;
  chkAdboardsBottom.Checked      := False;
  chkAdboardsBottom2.Checked     := True;

  showAdboardsLayout;
end;

procedure TfrmAdboardsLayout.btnSet4Way2Click(Sender: TObject);
begin
  chkAdboardsNormal.Checked      := True;
  chkAdboardsTop.Checked         := True;
  chkAdboardsLeftTop.Checked     := True;
  chkAdboardsRightTop.Checked    := True;
  chkAdboardsLeftBottom.Checked  := True;
  chkAdboardsRightBottom.Checked := True;
  chkAdboardsBottom.Checked      := True;
  chkAdboardsBottom2.Checked     := True;

  showAdboardsLayout;
end;

procedure TfrmAdboardsLayout.btnSetLayoutClick(Sender: TObject);
begin
  randomizeAdboards;
  frmMain.lvwPitchLayerSetupClick(nil);

  close;
end;

procedure TfrmAdboardsLayout.randomizeAdboards;
var
  pls : TPitchLayerSetup;
  pitchNo : integer;
  plsIdx  : integer;
  i : integer;
  src, tar : string;
begin
  plsIdx := frmMain.lvwPitchLayerSetup.ItemIndex;
  if plsIdx < 0 then exit;
  pitchNo := frmMain.cmbPitchNo.ItemIndex;

  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    pls := gPitchLayerSetup[pitchNo, i];

    if pos('adboards-', pls.subFolder) > 0 then begin
      if pls.subFolder = 'adboards-normal'       then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsNormal.Checked);
      if pls.subFolder = 'adboards-top'          then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsTop.Checked);
      if pls.subFolder = 'adboards-left-top'     then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsLeftTop.Checked);
      if pls.subFolder = 'adboards-right-top'    then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsRightTop.Checked);
      if pls.subFolder = 'adboards-left-bottom'  then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsLeftBottom.Checked);
      if pls.subFolder = 'adboards-right-bottom' then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsRightBottom.Checked);
      if pls.subFolder = 'adboards-bottom'       then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsBottom.Checked);
      if pls.subFolder = 'adboards-bottom-2'     then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsBottom2.Checked);
    end;
  end;
end;

procedure TfrmAdboardsLayout.randomizeAdboardsSub_Backup(pls: TPitchLayerSetup; idx : integer; chk: boolean);
var
  pitchNo : integer;
  src, tar : string;
  selFile : string;
begin
  pitchNo := frmMain.cmbPitchNo.ItemIndex;

  if chk = False then begin
    // make selectFile
    pls.selectedFile := 'blank';

    // update listview
    gPitchLayerSetup[pitchNo, idx].selectedFile := pls.selectedFile;
    frmMain.lvwPitchLayerSetup.items[idx].Update;
  end
  else begin
    // make selectFile
    selFile := gProject.projectName + '-' + 'pitch' + inttostr(frmMain.cmbPitchNo.itemIndex + 1) + '-auto';
    if pls.selectedFile <> selFile then begin
      pls.selectedFile := selFile;

      // update listview
      gPitchLayerSetup[pitchNo, idx].selectedFile := pls.selectedFile;
      frmMain.lvwPitchLayerSetup.items[idx].Update;

      // copy file
      src := gCurDir + '\engine\component\field\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + 'default.bmp';
      tar := gCurDir + '\engine\component\field\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + pls.selectedFile + '.bmp';
      CopyFile(pchar(src), pchar(tar), false);

      gAdboardEncoder.setup(pls);
      gAdboardEncoder.load;
      gAdboardEncoder.makeRandom;
      gAdboardEncoder.draw;
      gAdboardEncoder.save;
    end;
  end;
end;

procedure TfrmAdboardsLayout.showAdboardsLayout;
var
  baseBmp : TBitmap;
  baseDir : string;
begin
  baseBmp := TBitmap.Create;
  baseDir := gCurDir + '\engine\adboards\layout';
  baseBmp.LoadFromFile(baseDir + '\' + 'base.bmp');

  showAdboardsLayoutSub(chkAdboardsNormal, baseBmp, 'normal');
  showAdboardsLayoutSub(chkAdboardsTop, baseBmp, 'top');
  showAdboardsLayoutSub(chkAdboardsLeftTop, baseBmp, 'left-top');
  showAdboardsLayoutSub(chkAdboardsRightTop, baseBmp, 'right-top');
  showAdboardsLayoutSub(chkAdboardsLeftBottom, baseBmp, 'left-bottom');
  showAdboardsLayoutSub(chkAdboardsRightBottom, baseBmp, 'right-bottom');
  showAdboardsLayoutSub(chkAdboardsBottom, baseBmp, 'bottom');
  showAdboardsLayoutSub(chkAdboardsBottom2, baseBmp, 'bottom-2');

  imgLayout.Bitmap.assign(baseBmp);
  baseBmp.Free;
end;

procedure TfrmAdboardsLayout.showAdboardsLayoutSub(chk: TCheckBox; tarBmp: TBitmap; fnHeader: string);
var
  srcBmp : TBitmap;
  baseDir : string;
begin
  if chk.checked then begin
    baseDir := gCurDir + '\engine\adboards\layout';
    srcBmp := TBitmap.Create;
    srcBmp.LoadFromFile(baseDir + '\' + fnHeader + '.bmp');
    TransparentBlt(
      tarBmp.Canvas.Handle, 0, 0, 672, 880,
      srcBmp.Canvas.Handle, 0, 0, 672, 880, RGB(112, 144, 0)
    );
    srcBmp.Free;
  end;
end;

procedure TfrmAdboardsLayout.chkAdboardsNormalClick(Sender: TObject);
begin
  showAdboardsLayout;
end;

procedure TfrmAdboardsLayout.chkAdboardsTopClick(Sender: TObject);
begin
  showAdboardsLayout;
end;

procedure TfrmAdboardsLayout.chkAdboardsLeftTopClick(Sender: TObject);
begin
  showAdboardsLayout;
end;

procedure TfrmAdboardsLayout.chkAdboardsRightTopClick(Sender: TObject);
begin
  showAdboardsLayout;
end;

procedure TfrmAdboardsLayout.chkAdboardsLeftBottomClick(Sender: TObject);
begin
  showAdboardsLayout;
end;

procedure TfrmAdboardsLayout.chkAdboardsRightBottomClick(Sender: TObject);
begin
  showAdboardsLayout;
end;

procedure TfrmAdboardsLayout.chkAdboardsBottomClick(Sender: TObject);
begin
  showAdboardsLayout;
end;

procedure TfrmAdboardsLayout.chkAdboardsBottom2Click(Sender: TObject);
begin
  showAdboardsLayout;
end;

end.
