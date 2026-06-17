unit browse_pitches_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, Buttons, GR32_Image, GR32_Layers, random_pitch_generator_u, Menus;

type
  TfrmBrowsePitches = class(TForm)
    imgPitch1: TImage32;
    imgPitch2: TImage32;
    imgPitch3: TImage32;
    imgPitch4: TImage32;
    imgPitch5: TImage32;
    Panel5: TPanel;
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    Panel4: TPanel;
    btnClose: TSpeedButton;
    shpCursor: TShape;
    imgPitch6: TImage32;
    Panel6: TPanel;
    popBrowse: TPopupMenu;
    mnuCopy: TMenuItem;
    mnuSwap: TMenuItem;
    mnuPaste: TMenuItem;
    mnuPasteAll: TMenuItem;
    Panel7: TPanel;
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
    procedure FormCreate(Sender: TObject);
    procedure imgPitch6Click(Sender: TObject);
    procedure imgPitch6MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer; Layer: TCustomLayer);
    procedure imgPitch1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgPitch2MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgPitch3MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgPitch4MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgPitch5MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgPitch6MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgPitch1MouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgPitch2MouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgPitch3MouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgPitch4MouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgPitch5MouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgPitch6MouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure mnuCopyClick(Sender: TObject);
    procedure mnuSwapClick(Sender: TObject);
    procedure mnuPasteClick(Sender: TObject);
    procedure mnuPasteAllClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure showBmpFiles;
    procedure moveCursor(img : TImage32);
    procedure processPopupMenu(tarPitchNo : integer);
  end;

var
  frmBrowsePitches: TfrmBrowsePitches;
  gCurPitchNo, gSrcPitchNo, gtarPitchNo : integer;

implementation
uses
  analysis_u;

{$R *.dfm}

procedure TfrmBrowsePitches.btnSelectClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmBrowsePitches.FormActivate(Sender: TObject);
begin
  //gSrcPitchNo := -1;
  showBmpFiles;
end;

procedure TfrmBrowsePitches.btnGenerateAgainClick(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  frmRandomPitchGenerator.makeRandomPitch;
  frmMain.makePitchBmpFiles;
  showBmpFiles;
  Screen.Cursor := crDefault;
end;

procedure TfrmBrowsePitches.showBmpFiles;
begin
  imgPitch1.Bitmap.LoadFromFile(gCurDir + '\output\pitch1.bmp');
  imgPitch2.Bitmap.LoadFromFile(gCurDir + '\output\pitch2.bmp');
  imgPitch3.Bitmap.LoadFromFile(gCurDir + '\output\pitch3.bmp');
  imgPitch4.Bitmap.LoadFromFile(gCurDir + '\output\pitch4.bmp');
  imgPitch5.Bitmap.LoadFromFile(gCurDir + '\output\pitch5.bmp');
  imgPitch6.Bitmap.LoadFromFile(gCurDir + '\output\pitch6.bmp');
end;

procedure TfrmBrowsePitches.Generate1Click(Sender: TObject);
begin
  btnGenerateAgainClick(nil);
end;

procedure TfrmBrowsePitches.SpeedButton1Click(Sender: TObject);
begin
  gRPGFlag := True;
  Close;
end;

procedure TfrmBrowsePitches.btnCloseClick(Sender: TObject);
begin
  gRPGFlag := False;
  Close;
end;

procedure TfrmBrowsePitches.imgPitch1MouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  gCurPitchNo := 0;
  moveCursor(imgPitch1);
end;

procedure TfrmBrowsePitches.imgPitch2MouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  gCurPitchNo := 1;
  moveCursor(imgPitch2);
end;

procedure TfrmBrowsePitches.imgPitch3MouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  gCurPitchNo := 2;
  moveCursor(imgPitch3);
end;

procedure TfrmBrowsePitches.imgPitch4MouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  gCurPitchNo := 3;
  moveCursor(imgPitch4);
end;

procedure TfrmBrowsePitches.imgPitch5MouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  gCurPitchNo := 4;
  moveCursor(imgPitch5);
end;

procedure TfrmBrowsePitches.imgPitch6MouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  gCurPitchNo := 5;
  moveCursor(imgPitch6);
end;

procedure TfrmBrowsePitches.imgPitch1Click(Sender: TObject);
begin
  gNote.save;

  frmMain.cmbPitchNo.ItemIndex := 0;
  frmMain.cmbPitchNoClick(nil);

  gRPGFlag := False;
  Close;
end;

procedure TfrmBrowsePitches.imgPitch2Click(Sender: TObject);
begin
  gNote.save;

  frmMain.cmbPitchNo.ItemIndex := 1;
  frmMain.cmbPitchNoClick(nil);

  gRPGFlag := False;
  Close;
end;

procedure TfrmBrowsePitches.imgPitch3Click(Sender: TObject);
begin
  gNote.save;

  frmMain.cmbPitchNo.ItemIndex := 2;
  frmMain.cmbPitchNoClick(nil);

  gRPGFlag := False;
  Close;
end;

procedure TfrmBrowsePitches.imgPitch4Click(Sender: TObject);
begin
  gNote.save;

  frmMain.cmbPitchNo.ItemIndex := 3;
  frmMain.cmbPitchNoClick(nil);

  gRPGFlag := False;
  Close;
end;

procedure TfrmBrowsePitches.imgPitch5Click(Sender: TObject);
begin
  gNote.save;

  frmMain.cmbPitchNo.ItemIndex := 4;
  frmMain.cmbPitchNoClick(nil);

  gRPGFlag := False;
  Close;
end;

procedure TfrmBrowsePitches.FormCreate(Sender: TObject);
begin
  gSrcPitchNo := -1;
  frmMain.makePitchBmpFilesMute(False, -1);
end;

procedure TfrmBrowsePitches.imgPitch6Click(Sender: TObject);
begin
  gNote.save;

  frmMain.cmbPitchNo.ItemIndex := 5;
  frmMain.cmbPitchNoClick(nil);

  gRPGFlag := False;
  Close;
end;

procedure TfrmBrowsePitches.imgPitch1MouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  gCurPitchNo := 0;
  moveCursor(imgPitch1);
  if Button = mbRight then begin
    processPopupMenu(0);
  end;
end;

procedure TfrmBrowsePitches.imgPitch2MouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  gCurPitchNo := 1;
  moveCursor(imgPitch2);
  if Button = mbRight then begin
    processPopupMenu(1);
  end;
end;

procedure TfrmBrowsePitches.imgPitch3MouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  gCurPitchNo := 2;
  moveCursor(imgPitch3);
  if Button = mbRight then begin
    processPopupMenu(2);
  end;
end;

procedure TfrmBrowsePitches.imgPitch4MouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  gCurPitchNo := 3;
  moveCursor(imgPitch4);
  if Button = mbRight then begin
    processPopupMenu(3);
  end;
end;

procedure TfrmBrowsePitches.imgPitch5MouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  gCurPitchNo := 4;
  moveCursor(imgPitch5);
  if Button = mbRight then begin
    processPopupMenu(4);
  end;
end;

procedure TfrmBrowsePitches.imgPitch6MouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  gCurPitchNo := 5;
  moveCursor(imgPitch6);
  if Button = mbRight then begin
    processPopupMenu(5);
  end;
end;

procedure TfrmBrowsePitches.imgPitch1MouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  //showmessage('pitch1 mouseUp');
end;

procedure TfrmBrowsePitches.imgPitch2MouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  //showmessage('pitch2 mouseUp');
end;

procedure TfrmBrowsePitches.imgPitch3MouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  //showmessage('pitch3 mouseUp');
end;

procedure TfrmBrowsePitches.imgPitch4MouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  //showmessage('pitch4 mouseUp');
end;

procedure TfrmBrowsePitches.imgPitch5MouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  //showmessage('pitch5 mouseUp');
end;

procedure TfrmBrowsePitches.imgPitch6MouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  //showmessage('pitch6 mouseUp');
end;

procedure TfrmBrowsePitches.processPopupMenu(tarPitchNo : integer);
begin
  gtarPitchNo := tarPitchNo;
  mnuCopy.Caption := 'Copy Pitch ' + inttostr(gCurPitchNo + 1);

  if gSrcPitchNo = -1 then begin
    mnuSwap.Visible := False;
    mnuPaste.Visible := False;
    mnuPasteAll.Visible := False;
  end
  else begin
    mnuSwap.Caption     := 'Swap Pitch '  + inttostr(gSrcPitchNo + 1) + ' and ' + 'Pitch ' + inttostr(gTarPitchNo + 1);
    mnuPaste.Caption    := 'Paste Pitch ' + inttostr(gSrcPitchNo + 1) + ' to ' + 'Pitch ' + inttostr(gTarPitchNo + 1);
    mnuPasteAll.Caption := 'Paste Pitch ' + inttostr(gSrcPitchNo + 1) + ' to ' + 'all other pitches except for Pitch 6';

    if gSrcPitchNo <> gtarPitchNo then begin
      mnuSwap.Visible := True;
      mnuPaste.Visible := True;
    end
    else begin
      mnuSwap.Visible := False;
      mnuPaste.Visible := False;
    end;
    mnuPasteAll.Visible := True;
  end;

  popBrowse.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
end;

procedure TfrmBrowsePitches.moveCursor(img: TImage32);
begin
  shpCursor.Visible := True;
  shpCursor.Left    := img.Left - 5;
  shpCursor.Top     := img.Top - 5;
  shpCursor.Width   := img.Width + 10;
  shpCursor.Height  := img.Height + 10;
end;

procedure TfrmBrowsePitches.mnuCopyClick(Sender: TObject);
begin
  gSrcPitchNo := gCurPitchNo;
end;

procedure TfrmBrowsePitches.mnuSwapClick(Sender: TObject);
var
  i : integer;
  temp : TPitchLayerSetup;
begin
  for i := 0 to MAX_PITCH_LAYER - 1 do begin
    temp := gPitchLayerSetup[gSrcPitchNo, i];
    gPitchLayerSetup[gSrcPitchNo, i] := gPitchLayerSetup[gTarPitchNo, i];
    gPitchLayerSetup[gTarPitchNo, i] := temp;
  end;
  frmMain.makePitchBmpFilesMute(True, -1);
  showBmpFiles;
end;

procedure TfrmBrowsePitches.mnuPasteClick(Sender: TObject);
var
  i : integer;
begin
  for i := 0 to MAX_PITCH_LAYER - 1 do begin
    gPitchLayerSetup[gTarPitchNo, i] := gPitchLayerSetup[gSrcPitchNo, i];
  end;
  frmMain.makePitchBmpFilesMute(True, -1);
  showBmpFiles;
end;

procedure TfrmBrowsePitches.mnuPasteAllClick(Sender: TObject);
var
  i, j : integer;
begin
  for j := 0 to MAX_PITCH - 2 do begin
    for i := 0 to MAX_PITCH_LAYER - 1 do begin
      gPitchLayerSetup[j, i] := gPitchLayerSetup[gSrcPitchNo, i];
    end;
  end;
  frmMain.makePitchBmpFilesMute(True, -1);
  showBmpFiles;
end;

end.
