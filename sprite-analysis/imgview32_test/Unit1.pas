unit Unit1;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, GR32_Image, ExtCtrls, GR32_Layers;

type
  TForm1 = class(TForm)
    ImgView321: TImgView32;
    Panel1: TPanel;
    Panel2: TPanel;
    procedure ImgView321MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer; Layer: TCustomLayer);
    procedure ImgView321Scroll(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.ImgView321MouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer; Layer: TCustomLayer);
var
  si: TScrollInfo;
  r : boolean;
  sy : integer;
begin
  si.cbSize := sizeof(si);
  si.fMask := SIF_POS;

  (*
  r := GetScrollInfo(ImgView321.Handle, SB_VERT, si);
  if r then begin
    Panel1.Caption := 'True';
    Panel2.Caption := inttostr(si.nPos);
  end
  else begin
    Panel1.Caption := 'False';
  end;
  *)

end;

procedure TForm1.ImgView321Scroll(Sender: TObject);
var
  sx, sy : integer;
begin
  sx := trunc(imgView321.HScroll.Position);
  Panel1.Caption := inttostr(sx);

  sy := trunc(imgView321.VScroll.Position);
  Panel2.Caption := inttostr(sy);
end;

end.
