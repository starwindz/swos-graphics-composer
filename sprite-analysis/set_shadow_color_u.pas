unit set_shadow_color_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls;

type
  TfrmSetShadowColor = class(TForm)
    Panel16: TPanel;
    cmbShadowColor: TComboBox;
    procedure FormActivate(Sender: TObject);
    procedure cmbShadowColorClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmSetShadowColor: TfrmSetShadowColor;

implementation
uses
  analysis_u;

{$R *.dfm}

procedure TfrmSetShadowColor.FormActivate(Sender: TObject);
begin
  cmbShadowColor.ItemIndex := frmMain.cmbShadowColor.ItemIndex;
end;

procedure TfrmSetShadowColor.cmbShadowColorClick(Sender: TObject);
begin
  frmMain.cmbShadowColor.ItemIndex := cmbShadowColor.ItemIndex;
  frmMain.cmbShadowColorClick(nil);
end;

end.
