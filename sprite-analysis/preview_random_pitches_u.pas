unit preview_random_pitches_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, Buttons, GR32_Image, GR32_Layers, random_pitch_generator_u, Menus,
  StdCtrls;

type
  TfrmPreviewRandomPitches = class(TForm)
    imgPitch1: TImage32;
    imgPitch2: TImage32;
    imgPitch3: TImage32;
    imgPitch4: TImage32;
    imgPitch5: TImage32;
    btnGenerateAgain: TSpeedButton;
    Panel5: TPanel;
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    Panel4: TPanel;
    btnClose: TSpeedButton;
    MainMenu1: TMainMenu;
    Action1: TMenuItem;
    Generate1: TMenuItem;
    SpeedButton1: TSpeedButton;
    shpCursor: TShape;
    imgPitch6: TImage32;
    Panel6: TPanel;
    chkPitch1: TCheckBox;
    chkPitch2: TCheckBox;
    chkPitch3: TCheckBox;
    chkPitch4: TCheckBox;
    chkPitch5: TCheckBox;
    chkPitch6: TCheckBox;
    mnuSelectAllPitches: TMenuItem;
    mnuUnselectAllPitches1: TMenuItem;
    procedure btnSelectClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure btnGenerateAgainClick(Sender: TObject);
    procedure Generate1Click(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure btnCloseClick(Sender: TObject);
    procedure imgPitch1MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer; Layer: TCustomLayer);
    procedure imgPitch2MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer; Layer: TCustomLayer);
    procedure imgPitch3MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer; Layer: TCustomLayer);
    procedure imgPitch4MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer; Layer: TCustomLayer);
    procedure imgPitch5MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer; Layer: TCustomLayer);
    procedure imgPitch1Click(Sender: TObject);
    procedure imgPitch2Click(Sender: TObject);
    procedure imgPitch3Click(Sender: TObject);
    procedure imgPitch4Click(Sender: TObject);
    procedure imgPitch5Click(Sender: TObject);
    procedure imgPitch6Click(Sender: TObject);
    procedure imgPitch6MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer; Layer: TCustomLayer);
    procedure mnuSelectAllPitchesClick(Sender: TObject);
    procedure mnuUnselectAllPitches1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure showBmpFiles;
    procedure getPitchNoSelection;
  end;

var
  frmPreviewRandomPitches: TfrmPreviewRandomPitches;

implementation
uses
  analysis_u;

{$R *.dfm}

procedure TfrmPreviewRandomPitches.btnSelectClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmPreviewRandomPitches.FormActivate(Sender: TObject);
begin
  showBmpFiles;
end;

procedure TfrmPreviewRandomPitches.btnGenerateAgainClick(Sender: TObject);
var
  i, cnt : integer;
begin
  getPitchNoSelection;
  cnt := 0;
  for i := 0 to 5 do begin
    if gPitchNoSelection[i] = True then inc(cnt);
  end;
  if cnt = 0 then exit;

  Screen.Cursor := crHourGlass;

  btnGenerateAgain.Update;
  frmMain.pageMain.ActivePage := frmMain.tabPitches;

  frmRandomPitchGenerator.makeRandomPitch;

  frmMain.makePitchBmpFilesMute(True, -1);
  showBmpFiles;
  
  Screen.Cursor := crDefault;
end;

procedure TfrmPreviewRandomPitches.showBmpFiles;
begin
  imgPitch1.Bitmap.LoadFromFile(gCurDir + '\output\pitch1.bmp');
  imgPitch2.Bitmap.LoadFromFile(gCurDir + '\output\pitch2.bmp');
  imgPitch3.Bitmap.LoadFromFile(gCurDir + '\output\pitch3.bmp');
  imgPitch4.Bitmap.LoadFromFile(gCurDir + '\output\pitch4.bmp');
  imgPitch5.Bitmap.LoadFromFile(gCurDir + '\output\pitch5.bmp');
  imgPitch6.Bitmap.LoadFromFile(gCurDir + '\output\pitch6.bmp');
end;

procedure TfrmPreviewRandomPitches.Generate1Click(Sender: TObject);
begin
  btnGenerateAgainClick(nil);
end;

procedure TfrmPreviewRandomPitches.SpeedButton1Click(Sender: TObject);
begin
  gRPGFlag := True;
  Close;
end;

procedure TfrmPreviewRandomPitches.btnCloseClick(Sender: TObject);
begin
  gRPGFlag := False;
  Close;
end;

procedure TfrmPreviewRandomPitches.imgPitch1MouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  shpCursor.Visible := True;
  shpCursor.Left    := imgPitch1.Left - 5;
  shpCursor.Top     := imgPitch1.Top - 5;
  shpCursor.Width   := imgPitch1.Width + 10;
  shpCursor.Height  := imgPitch1.Height + 10;
end;

procedure TfrmPreviewRandomPitches.imgPitch2MouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  shpCursor.Visible := True;
  shpCursor.Left    := imgPitch2.Left - 5;
  shpCursor.Top     := imgPitch2.Top - 5;
  shpCursor.Width   := imgPitch2.Width + 10;
  shpCursor.Height  := imgPitch2.Height + 10;
end;

procedure TfrmPreviewRandomPitches.imgPitch3MouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  shpCursor.Visible := True;
  shpCursor.Left    := imgPitch3.Left - 5;
  shpCursor.Top     := imgPitch3.Top - 5;
  shpCursor.Width   := imgPitch3.Width + 10;
  shpCursor.Height  := imgPitch3.Height + 10;
end;

procedure TfrmPreviewRandomPitches.imgPitch4MouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  shpCursor.Visible := True;
  shpCursor.Left    := imgPitch4.Left - 5;
  shpCursor.Top     := imgPitch4.Top - 5;
  shpCursor.Width   := imgPitch4.Width + 10;
  shpCursor.Height  := imgPitch4.Height + 10;
end;

procedure TfrmPreviewRandomPitches.imgPitch5MouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  shpCursor.Visible := True;
  shpCursor.Left    := imgPitch5.Left - 5;
  shpCursor.Top     := imgPitch5.Top - 5;
  shpCursor.Width   := imgPitch5.Width + 10;
  shpCursor.Height  := imgPitch5.Height + 10;
end;

procedure TfrmPreviewRandomPitches.imgPitch1Click(Sender: TObject);
begin
  gNote.save;

  frmMain.cmbPitchNo.ItemIndex := 0;
  frmMain.cmbPitchNoClick(nil);

  gRPGFlag := False;
  Close;
end;

procedure TfrmPreviewRandomPitches.imgPitch2Click(Sender: TObject);
begin
  frmMain.cmbPitchNo.ItemIndex := 1;
  frmMain.cmbPitchNoClick(nil);

  gRPGFlag := False;
  Close;
end;

procedure TfrmPreviewRandomPitches.imgPitch3Click(Sender: TObject);
begin
  gNote.save;

  frmMain.cmbPitchNo.ItemIndex := 2;
  frmMain.cmbPitchNoClick(nil);

  gRPGFlag := False;
  Close;
end;

procedure TfrmPreviewRandomPitches.imgPitch4Click(Sender: TObject);
begin
  gNote.save;

  frmMain.cmbPitchNo.ItemIndex := 3;
  frmMain.cmbPitchNoClick(nil);

  gRPGFlag := False;
  Close;
end;

procedure TfrmPreviewRandomPitches.imgPitch5Click(Sender: TObject);
begin
  gNote.save;

  frmMain.cmbPitchNo.ItemIndex := 4;
  frmMain.cmbPitchNoClick(nil);

  gRPGFlag := False;
  Close;
end;

procedure TfrmPreviewRandomPitches.imgPitch6Click(Sender: TObject);
begin
  gNote.save;

  frmMain.cmbPitchNo.ItemIndex := 5;
  frmMain.cmbPitchNoClick(nil);

  gRPGFlag := False;
  Close;
end;

procedure TfrmPreviewRandomPitches.imgPitch6MouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  shpCursor.Visible := True;
  shpCursor.Left    := imgPitch6.Left - 5;
  shpCursor.Top     := imgPitch6.Top - 5;
  shpCursor.Width   := imgPitch6.Width + 10;
  shpCursor.Height  := imgPitch6.Height + 10;
end;

procedure TfrmPreviewRandomPitches.getPitchNoSelection;
begin
  if chkPitch1.Checked then gPitchNoSelection[0] := True else gPitchNoSelection[0] := False;
  if chkPitch2.Checked then gPitchNoSelection[1] := True else gPitchNoSelection[1] := False;
  if chkPitch3.Checked then gPitchNoSelection[2] := True else gPitchNoSelection[2] := False;
  if chkPitch4.Checked then gPitchNoSelection[3] := True else gPitchNoSelection[3] := False;
  if chkPitch5.Checked then gPitchNoSelection[4] := True else gPitchNoSelection[4] := False;
  if chkPitch6.Checked then gPitchNoSelection[5] := True else gPitchNoSelection[5] := False;
end;

procedure TfrmPreviewRandomPitches.mnuSelectAllPitchesClick(
  Sender: TObject);
begin
  chkPitch1.Checked := True;
  chkPitch2.Checked := True;
  chkPitch3.Checked := True;
  chkPitch4.Checked := True;
  chkPitch5.Checked := True;
  chkPitch6.Checked := True;
end;

procedure TfrmPreviewRandomPitches.mnuUnselectAllPitches1Click(
  Sender: TObject);
begin
  chkPitch1.Checked := False;
  chkPitch2.Checked := False;
  chkPitch3.Checked := False;
  chkPitch4.Checked := False;
  chkPitch5.Checked := False;
  chkPitch6.Checked := False;
end;

end.
