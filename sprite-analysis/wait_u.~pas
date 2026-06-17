unit wait_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ComCtrls, ExtCtrls; //GIFImage

type
  TfrmWait = class(TForm)
    prgStatus: TProgressBar;
    lblStatus: TLabel;
    procedure FormActivate(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure centerForm;
  end;

var
  frmWait: TfrmWait;

implementation
uses
  analysis_u;

{$R *.dfm}

procedure TfrmWait.centerForm;
var
  ml, mt, mw, mh : integer;
  fl, ft, fw, fh : integer;
  monID : integer;
begin
  (*
  monID := gSetting.monitorID;

  if monID > Screen.MonitorCount - 1 then begin
    monID := 0;
  end;

  fl := frmWait.Left;
  ft := frmWait.Top;
  fw := frmWait.Width;
  fh := frmWait.Height;

  ml := Screen.Monitors[monID].Left;
  mt := Screen.Monitors[monID].Top;
  mw := Screen.Monitors[monID].Width;
  mh := Screen.Monitors[monID].Height;

  frmWait.Left := ml + trunc((mw - fw) / 2);
  frmWait.Top := trunc((mh - fh) / 2);
  frmWait.Update;
  *)
end;

procedure TfrmWait.FormActivate(Sender: TObject);
begin
  //SetWindowPos(frmWait.Handle, HWND_TOPMOST, 0, 0, 0, 0, SWP_NoMove or SWP_NoSize);
  //centerForm;

  (*
  Image1.Picture.LoadFromFile(gCurDir + '\misc\PowerlessFatalAlabamamapturtle-max-1mb.gif');
  tg := (Image1.Picture.Graphic as TGifImage);
  tg.Animate := True;
  *)
end;

procedure TfrmWait.FormCreate(Sender: TObject);
begin
  //SetWindowPos(frmWait.Handle, HWND_TOPMOST, 0, 0, 0, 0, SWP_NoMove or SWP_NoSize);
end;

end.
