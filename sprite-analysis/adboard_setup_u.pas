unit adboard_setup_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, Buttons, ComCtrls;

type
  TfrmAdboardSetup = class(TForm)
    Panel7: TPanel;
    btnAdboardSetup0MoveUp: TSpeedButton;
    btnAdboardSetup0MoveLeft: TSpeedButton;
    btnAdboardSetup0MoveReset: TSpeedButton;
    btnAdboardSetup0MoveRight: TSpeedButton;
    btnAdboardSetup0MoveDown: TSpeedButton;
    Panel3: TPanel;
    Panel2: TPanel;
    Panel1: TPanel;
    Panel10: TPanel;
    Panel4: TPanel;
    Panel5: TPanel;
    cmbAdboardSetupUpperBorderColor: TComboBox;
    cmbAdboardSetupLowerBorderColor: TComboBox;
    cmbAdboardSetupShadowColor: TComboBox;
    cmbAdboardSetupTextColor: TComboBox;
    cmbAdboardSetupBackgroundColor: TComboBox;
    Panel6: TPanel;
    Panel8: TPanel;
    trkMoveSpeed: TTrackBar;
    Panel9: TPanel;
    procedure FormActivate(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure cmbAdboardSetupUpperBorderColorClick(Sender: TObject);
    procedure cmbAdboardSetupLowerBorderColorClick(Sender: TObject);
    procedure cmbAdboardSetupShadowColorClick(Sender: TObject);
    procedure cmbAdboardSetupBackgroundColorClick(Sender: TObject);
    procedure cmbAdboardSetupTextColorClick(Sender: TObject);
    procedure btnAdboardSetup0MoveUpClick(Sender: TObject);
    procedure btnAdboardSetup0MoveLeftClick(Sender: TObject);
    procedure btnAdboardSetup0MoveDownClick(Sender: TObject);
    procedure btnAdboardSetup0MoveRightClick(Sender: TObject);
    procedure btnAdboardSetup0MoveResetClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    //procedure updateShapeCursor(xx, yy : integer);
    procedure updateShapeCursor;
  end;

var
  frmAdboardSetup: TfrmAdboardSetup;
  aX, aY : integer;
  dX, dY : integer;

implementation
uses
  analysis_u;

{$R *.dfm}

procedure TfrmAdboardSetup.FormActivate(Sender: TObject);
var
  f : boolean;
begin
  dX := 0;  dY := 0;
  aX := 0;  aY := 0;

  if (frmMain.chkEnableRevolvingAdboards.Checked = True) and (gCurrentPitchLayerSetup.subFolder = 'adboards-normal') then begin
    f := False;
  end
  else begin
    f := True;
  end;

  trkMoveSpeed.Enabled := f;
  btnAdboardSetup0MoveUp.Enabled := f;
  btnAdboardSetup0MoveLeft.Enabled := f;
  btnAdboardSetup0MoveDown.Enabled := f;
  btnAdboardSetup0MoveRight.Enabled := f;
  btnAdboardSetup0MoveReset.Enabled := f;

  gAdboardEncoder.setToUI;
end;

procedure TfrmAdboardSetup.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  //gAdboardEncoder.getFromUI;
end;

procedure TfrmAdboardSetup.cmbAdboardSetupUpperBorderColorClick(
  Sender: TObject);
begin
  gAdboardEncoder.getFromUI;
  gAdboardEncoder.draw;
  gAdboardEncoder.save;

  frmMain.lvwPitchLayerSetupClick(nil);
end;

procedure TfrmAdboardSetup.cmbAdboardSetupLowerBorderColorClick(
  Sender: TObject);
begin
  gAdboardEncoder.getFromUI;
  gAdboardEncoder.draw;
  gAdboardEncoder.save;

  frmMain.lvwPitchLayerSetupClick(nil);
end;

procedure TfrmAdboardSetup.cmbAdboardSetupShadowColorClick(
  Sender: TObject);
begin
  gAdboardEncoder.getFromUI;
  gAdboardEncoder.draw;
  gAdboardEncoder.save;

  frmMain.lvwPitchLayerSetupClick(nil);
end;

procedure TfrmAdboardSetup.cmbAdboardSetupBackgroundColorClick(
  Sender: TObject);
begin
  gAdboardEncoder.getFromUI;
  gAdboardEncoder.draw;
  gAdboardEncoder.save;

  frmMain.lvwPitchLayerSetupClick(nil);
end;

procedure TfrmAdboardSetup.cmbAdboardSetupTextColorClick(Sender: TObject);
begin
  gAdboardEncoder.getFromUI;
  gAdboardEncoder.draw;
  gAdboardEncoder.save;

  frmMain.lvwPitchLayerSetupClick(nil);
end;

procedure TfrmAdboardSetup.btnAdboardSetup0MoveUpClick(Sender: TObject);
begin
  dX := 0;
  dY := -1 * trkMoveSpeed.Position;

  aX := aX + dX;
  aY := aY + dY;
  gAdboardEncoder.move(dX, dY);
  gAdboardEncoder.draw;
  gAdboardEncoder.save;

  updateShapeCursor;

  frmMain.lvwPitchLayerSetupClick(nil);
end;

procedure TfrmAdboardSetup.btnAdboardSetup0MoveLeftClick(Sender: TObject);
begin
  dX := -1 * trkMoveSpeed.Position;
  dY := 0;

  aX := aX + dX;
  aY := aY + dY;
  gAdboardEncoder.move(dX, dY);
  gAdboardEncoder.draw;
  gAdboardEncoder.save;

  updateShapeCursor;

  frmMain.lvwPitchLayerSetupClick(nil);
end;

procedure TfrmAdboardSetup.btnAdboardSetup0MoveDownClick(Sender: TObject);
begin
  dX := 0;
  dY := trkMoveSpeed.Position;

  aX := aX + dX;
  aY := aY + dY;
  gAdboardEncoder.move(dX, dY);
  gAdboardEncoder.draw;
  gAdboardEncoder.save;

  updateShapeCursor;

  frmMain.lvwPitchLayerSetupClick(nil);
end;

procedure TfrmAdboardSetup.btnAdboardSetup0MoveRightClick(Sender: TObject);
begin
  dX := trkMoveSpeed.Position;
  dY := 0;

  aX := aX + dX;
  aY := aY + dY;
  gAdboardEncoder.move(dX, dY);
  gAdboardEncoder.draw;
  gAdboardEncoder.save;

  updateShapeCursor;

  frmMain.lvwPitchLayerSetupClick(nil);
end;

procedure TfrmAdboardSetup.btnAdboardSetup0MoveResetClick(Sender: TObject);
begin
  dX := 0;  dY := 0;
  aX := 0;  aY := 0;

  gAdboardEncoder.moveReset;
  gAdboardEncoder.draw;
  gAdboardEncoder.save;

  updateShapeCursor;

  frmMain.lvwPitchLayerSetupClick(nil);
end;

procedure TfrmAdboardSetup.updateShapeCursor;
var
  sf : single;
  _xx, _yy : integer;
begin
  sf := frmMain.getScaleFactorFromCombobox(frmMain.cmbPreviewPitchScaleFactor);

  gAdboardsSelectorOnPitch.setup(0, frmMain.cmbPreviewPitchScaleFactor, frmMain.imgPitchPreview, frmMain.shpPitchPreview, frmMain.timPitchPreview, frmMain.cmbPitchNo.ItemIndex);
  gAdboardsSelectorOnPitch.getAdboard(round(gAdboardEncoder.outX * sf), round(gAdboardEncoder.outY * sf));
  //frmMain.panMaxTiles.Caption := inttostr(gAdboardEncoder.outX) + ', ' + inttostr(gAdboardEncoder.outY);
  (*
  exit;

  sf := frmMain.getScaleFactorFromCombobox(frmMain.cmbPreviewPitchScaleFactor);
  _xx := round(trunc(xx) * sf);
  _yy := round(trunc(yy) * sf);

  gAdboardsSelectorOnPitch.shapeCursor.Left := gAdboardsSelectorOnPitch.shapeCursor.Left + _xx;
  gAdboardsSelectorOnPitch.shapeCursor.Top  := gAdboardsSelectorOnPitch.shapeCursor.Top  + _yy;
  *)
end;

end.
