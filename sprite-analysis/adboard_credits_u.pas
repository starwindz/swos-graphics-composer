unit adboard_credits_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, StdCtrls;

type
  TfrmAdboardCredits = class(TForm)
    memAdboardCredits: TMemo;
    SpeedButton1: TSpeedButton;
    procedure SpeedButton1Click(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmAdboardCredits: TfrmAdboardCredits;

implementation
uses
  analysis_u;

{$R *.dfm}

procedure TfrmAdboardCredits.SpeedButton1Click(Sender: TObject);
begin
  Close;
end;

procedure TfrmAdboardCredits.FormActivate(Sender: TObject);
begin
  memAdboardCredits.Lines.LoadFromFile(gCurDir + '\info\credits-for-adboard-creators.txt');
end;

end.
