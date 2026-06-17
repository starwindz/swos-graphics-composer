unit pitch_creation_wizard_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, ComCtrls, StdCtrls, CheckLst;

type
  TfrmPitchCreationWizard = class(TForm)
    lvwPitchCreationWizard: TListView;
    SpeedButton1: TSpeedButton;
    SpeedButton2: TSpeedButton;
    cb: TComboBox;
    lstNat: TCheckListBox;
    procedure lvwPitchCreationWizardClick(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure SpeedButton2Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure drawRowSelect;
  end;

var
  frmPitchCreationWizard: TfrmPitchCreationWizard;

implementation

{$R *.dfm}

procedure TfrmPitchCreationWizard.drawRowSelect;
var
  litm : TListItem;
  r : TRect;

  rr : TRect;
  i : integer;
begin
  if lvwPitchCreationWizard.itemindex < 0 then exit;

  // test
  litm := lvwPitchCreationWizard.Items[ lvwPitchCreationWizard.itemindex ];
  r := litm.DisplayRect(drBounds);

  lvwPitchCreationWizard.Canvas.Brush.Color := clRed;
  lvwPitchCreationWizard.Canvas.FrameRect(r);

  // actual comboxbox insert
  rr := litm.DisplayRect(drBounds);
  for i := 0 to 0 do begin
    rr.Left := rr.Left + lvwPitchCreationWizard.Columns.Items[i].Width;
    rr.Right := rr.Left + lvwPitchCreationWizard.Columns.Items[i+1].Width;
  end;

  cb.Visible := true;
  cb.Left := lvwPitchCreationWizard.Left + rr.Left;
  cb.Top := lvwPitchCreationWizard.Top + rr.Top;
  cb.Width := lvwPitchCreationWizard.Columns.Items[0].Width;
end;

procedure TfrmPitchCreationWizard.lvwPitchCreationWizardClick(
  Sender: TObject);
begin
  drawRowSelect;
end;

procedure TfrmPitchCreationWizard.SpeedButton1Click(Sender: TObject);
begin
  Close;
end;

procedure TfrmPitchCreationWizard.SpeedButton2Click(Sender: TObject);
begin
  Close;
end;

end.
