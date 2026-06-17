unit adboard_selector_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms, DateUtils,
  Dialogs, StdCtrls, ExtCtrls,
  Buttons, GR32_Image, GR32, GR32_Layers;

const
  crMyDefault = 5;
  crMyHourGlass = 6;
  crMyLink = 8;

type
  TAdboard = record
    bmp_file : string;
    pos_x, pos_y : integer;
  end;

  TfrmAdboardSelector = class(TForm)
    imgAdboard: TImage;
    imgCursor: TImage;
    //panCursorInfo1: TsPanel;
    imgCurrentAdboard: TImage;
    SpeedButton1: TSpeedButton;
    cmbAdboard: TComboBox;
    procedure FormActivate(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure cmbAdboard1Click(Sender: TObject);
    procedure imgAdboard1MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure imgAdboard1Click(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure cmbAdboardClick(Sender: TObject);
    procedure imgAdboardClick(Sender: TObject);
    procedure imgAdboardMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer; Layer: TCustomLayer);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure LoadAdboardBMP;
    procedure LoadCursors;
    procedure MyLine(x1, y1, x2, y2, c : integer);
    procedure MyFillRect(x1, y1, x2, y2, c: integer);
    procedure MyRect(x1, y1, x2, y2, ci: integer);
  end;

var
  frmAdboardSelector: TfrmAdboardSelector;
  //gCurDir : string;
  //gUserDir : string;



implementation
uses
  analysis_u, set_adboard_revolving_u;

{$R *.dfm}

procedure TfrmAdboardSelector.FormActivate(Sender: TObject);
begin
  LoadAdboardBMP;
  gSelectedAdboard.srcBmpFilename := '';
  gSelectedAdboard.srcX := -1;
  gSelectedAdboard.srcY := -1;
end;

procedure TfrmAdboardSelector.LoadAdboardBMP;
var
  fn : string;
  idx : integer;
begin
  idx := cmbAdboard.ItemIndex;
  if idx < 0 then exit;

  fn := gCurDir + '\engine\adboards\' + cmbAdboard.Items[ idx ] + '.bmp';
  imgAdboard.Picture.LoadFromFile(fn);
end;

procedure TfrmAdboardSelector.LoadCursors;
var
  fn : string;
begin
  //fn := gCurDir + '\pointer.cur';
  fn := gCurDir + '\cursor\cursor1.cur';
  Screen.Cursors[ crMyDefault ] := LoadCursorFromFile(pchar(fn));

  fn := gCurDir + '\cursor\busy.cur';
  Screen.Cursors[ crMyHourGlass ] := LoadCursorFromFile(pchar(fn));

  fn := gCurDir + '\cursor\aero_link.cur';
  Screen.Cursors[ crMyLink ] := LoadCursorFromFile(pchar(fn));
end;

procedure TfrmAdboardSelector.FormCreate(Sender: TObject);
var
  searchResult : TSearchRec;
  root : string;
  idx : integer;
  itm : string;

  src, tar : string;
begin
  (*
  Screen.Cursor := crMyDefault;

  cmbAdboard.Clear;
  root := gCurDir + '\engine\input\pitches\Adboard\';
  if findfirst(root + '*.bmp', faAnyFile, searchResult) = 0 then begin
    repeat
      itm := searchResult.FindData.cFileName;
      if (itm <> '.') and (itm <> '..') then begin
        cmbAdboard.Items.Add(itm);
      end;
    until FindNext(searchResult) <> 0;
    FindClose(searchResult);
  end;

  if cmbAdboard.items.Count > 0 then begin
    cmbAdboard.ItemIndex := 1;
  end;
  *)
end;

procedure TfrmAdboardSelector.cmbAdboard1Click(Sender: TObject);
begin
  LoadAdboardBMP;
end;

procedure TfrmAdboardSelector.MyLine(x1, y1, x2, y2, c : integer);
begin
  imgAdboard.Canvas.Pen.Color := c;
  imgAdboard.Canvas.MoveTo(x1, y1);
  imgAdboard.Canvas.LineTo(x2, y2);
end;

procedure TfrmAdboardSelector.MyFillRect(x1, y1, x2, y2, c: integer);
begin
  imgAdboard.Canvas.Pen.Color := c;
  imgAdboard.Canvas.Brush.Color := c;
  imgAdboard.Canvas.Rectangle(x1, y1, x2, y2);
end;

procedure TfrmAdboardSelector.MyRect(x1, y1, x2, y2, ci: integer);
begin
  MyLine(x1, y1, x2, y1, ci);
  MyLine(x2, y1, x2, y2, ci);
  MyLine(x2, y2, x1, y2, ci);
  MyLine(x1, y2, x1, y1, ci);
end;

procedure TfrmAdboardSelector.imgAdboard1MouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  Pos, Pos2: TPoint;
  gap_x : integer;
  _x, _y : integer;
begin
  GetCursorPos(Pos);
  Pos := imgAdboard.ScreenToClient(Pos);
  //panCursorInfo1.Caption := Format(' Cursor position (%d, %d)', [Pos.x, Pos.y]);

  if Pos.X <= 287 then begin
    gap_x := 256 + 3;
    _x := 0;
  end
  else begin
    gap_x := 256 * 2 + 33;
    _x := trunc((256 + 32) / 2);
  end;
  _y := trunc(((Pos.Y + 3) div 12) * 12 / 2);

  Pos2 := imgAdboard.ClientToParent(Pos);
  imgCursor.Left := gap_x + 33 - 16;
  imgCursor.Top  := Pos2.Y;

  StretchBlt(
    imgCurrentAdboard.Canvas.Handle,
    0, 0, 256, 12,
    imgAdboard.Canvas.Handle,
    _x, _y, 128, 6,
    SRCCOPY
  );
  imgCurrentAdboard.Refresh;

  gSelectedAdboard.srcBmpFilename := cmbAdboard.Items[ cmbAdboard.ItemIndex ] + '.bmp';
  gSelectedAdboard.srcX := _x;
  gSelectedAdboard.srcY := _y;
end;

procedure TfrmAdboardSelector.imgAdboard1Click(Sender: TObject);
var
  r, c : integer;
  pcc, cc : integer;
  cnt : integer;
begin
  (*
  DLG_RES := 'OK';

  pcc := -1;
  cnt := 0;
  for r := 0 to 5 do begin
    for c := 0 to 127 do begin
      cc := imgAdboard.Canvas.Pixels[ga.pos_x + c, ga.pos_y + r];
      if (pcc <> cc) then begin
        inc(cnt);
        pcc := cc;
      end;
    end;
  end;

  if (cnt = 1) then begin
    showmessage('Blank adboard selected. Try again.');
    exit;
  end;
  *)
  Close;
end;

procedure TfrmAdboardSelector.btnCancelClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmAdboardSelector.SpeedButton1Click(Sender: TObject);
begin
  gSelectedAdboard.srcBmpFilename := '';
  gSelectedAdboard.srcX := -1;
  gSelectedAdboard.srcY := -1;


  gDlgRetStatus := 'Cancel';
  Close;
end;

procedure TfrmAdboardSelector.cmbAdboardClick(Sender: TObject);
begin
  LoadAdboardBMP;
end;

procedure TfrmAdboardSelector.imgAdboardClick(Sender: TObject);
var
  r, c : integer;
  pcc, cc : integer;
  cnt : integer;
begin
  gDlgRetStatus := 'OK';

  // for display
  StretchBlt(
    frmSetAdboards.imgAboards.Canvas.Handle,
    0, gAdboardSelection * 6, 128, 6,
    imgCurrentAdboard.Canvas.Handle,
    0, 0, 128*2, 6*2,
    SRCCOPY
  );
  frmSetAdboards.imgAboards.Repaint;

  if gAdboardSelection mod 5 = 0 then begin
    StretchBlt(
      frmSetAdboards.imgAboards.Canvas.Handle,
      0, (gAdboardSelection + 2) * 6, 128, 6,
      imgCurrentAdboard.Canvas.Handle,
      0, 0, 128*2, 6*2,
      SRCCOPY
    );
    frmSetAdboards.imgAboards.Repaint;
  end;

  if cmbAdboard.Items[cmbAdboard.ItemIndex] = 'SWOS' then begin
    close;
  end
  else begin
    // if gSelectedAdboard.srcY mod 12 = 0 then Close;
    Close;
  end;
end;

procedure TfrmAdboardSelector.imgAdboardMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
var
  Pos, Pos2: TPoint;
  gap_x : integer;
  _x, _y : integer;
begin
  GetCursorPos(Pos);
  Pos := imgAdboard.ScreenToClient(Pos);
  //panCursorInfo1.Caption := Format(' Cursor position (%d, %d)', [Pos.x, Pos.y]);
  if Pos.X <= 287 then begin
    gap_x := 256 + 3;
    _x := 0;
  end
  else begin
    gap_x := 256 * 2 + 33;
    _x := trunc((256 + 32) / 2);
  end;

  Pos2 := imgAdboard.ClientToParent(Pos);
  imgCursor.Left := gap_x + 33;
  imgCursor.Top  := Pos2.Y;
  _y := trunc((Pos.Y div 12) * 12 / 2);

  StretchBlt(
    imgCurrentAdboard.Canvas.Handle,
    0, 0, 256, 12,
    imgAdboard.Canvas.Handle,
    _x, _y, 128, 6,
    SRCCOPY
  );
  imgCurrentAdboard.Refresh;

  (*
  ga.bmp_file := cmbAdboard.Items[ cmbAdboard.ItemIndex ]; // + '.bmp';
  ga.pos_x := _x;
  ga.pos_y := _y;
  *)
end;

procedure TfrmAdboardSelector.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  gDlgRetStatus := 'Cancel';
end;

end.
