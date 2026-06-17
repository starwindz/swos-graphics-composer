unit opd_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, ComCtrls, GR32_Image, Buttons;

type
  TPitchInfo = record
    name : string;
    author : string;
    year : string;
    rev : string;
    desc : string;
    downloaded : string;
  end;

  TfrmMain = class(TForm)
    lvwPitchInfo: TListView;
    Panel1: TPanel;
    imgPitch1: TImage32;
    imgPitch2: TImage32;
    imgPitch3: TImage32;
    imgPitch4: TImage32;
    imgPitch5: TImage32;
    imgPitch6: TImage32;
    Panel2: TPanel;
    SpeedButton3: TSpeedButton;
    SpeedButton4: TSpeedButton;
    procedure FormCreate(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure lvwPitchInfoData(Sender: TObject; Item: TListItem);
    procedure lvwPitchInfoExit(Sender: TObject);
    procedure lvwPitchInfoClick(Sender: TObject);
    procedure lvwPitchInfoKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure loadPitchInfo;
    procedure fillPitchInfo;
  end;

var
  frmMain: TfrmMain;
  gCurDir : string;
  gPitchInfo : array of TPitchInfo;
  gPitchInfoCnt : integer;
  gProgramStarted : boolean;

implementation

{$R *.dfm}

{ TfrmMain }

procedure SplitDelimitedText(const Value: string; List: TStrings; StrictDelimiter: Boolean = True);
var
  P, P1: PChar;
  S: string;
begin
  if not StrictDelimiter then
  begin
    List.DelimitedText := Value;
    Exit;
  end;

  List.BeginUpdate;
  try
    List.Clear;
    P := PChar(Value);
    while P^ <> #0 do
    begin
      if P^ = List.QuoteChar then
        S := AnsiExtractQuotedStr(P, List.QuoteChar)
      else
      begin
        P1 := P;
        while (P^ <> #0) and (P^ <> List.Delimiter) do
          P := CharNext(P);
        SetString(S, P1, P - P1);
      end;
      List.Add(S);

      if P^ = List.Delimiter then
      begin
        P1 := P;
        if CharNext(P1)^ = #0 then
          List.Add('');
        P := CharNext(P);
      end;
    end;
  finally
    List.EndUpdate;
  end;
end;

procedure TfrmMain.loadPitchInfo;
var
  fp : TextFile;
  fn : string;
  dm : string;
  ts : tstringlist;
  i, cnt : integer;
begin
  ts := tstringlist.Create;;

  fn := gCurDir + '\pitch-info.csv';
  assignfile(fp, fn);
  reset(fp);

  readln(fp, dm);
  cnt := 0;
  while not eof(fp) do begin
    readln(fp, dm);
    SplitDelimitedText(dm, ts, True);
    inc(cnt);

    SetLength(gPitchInfo, cnt);
    gPitchInfo[cnt - 1].name := ts[0];
    gPitchInfo[cnt - 1].author := ts[1];
    gPitchInfo[cnt - 1].year := ts[2];
    gPitchInfo[cnt - 1].rev := ts[3];
    gPitchInfo[cnt - 1].desc := ts[4];
    gPitchInfo[cnt - 1].downloaded := '';
  end;

  gPitchInfoCnt := cnt;
  closefile(fp);
  ts.Free;
end;

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  gProgramStarted := false;
  gCurDir := GetCurrentDir;
end;

procedure TfrmMain.FormActivate(Sender: TObject);
begin
  if gProgramStarted = false then begin
    loadPitchInfo;
    fillPitchInfo;
    gProgramStarted := true;
  end;
end;

procedure TfrmMain.fillPitchInfo;
var
  litm : TListItem;
  i : integer;
begin
  lvwPitchInfo.Items.BeginUpdate;
  lvwPitchInfo.Clear;
  for i := 0 to gPitchInfoCnt - 1 do begin
    litm := lvwPitchInfo.Items.add;
  end;
  lvwPitchInfo.Repaint;
  lvwPitchInfo.Items.EndUpdate;
end;

procedure TfrmMain.lvwPitchInfoData(Sender: TObject; Item: TListItem);
var
  idx, p : integer;
  ts : string;
begin
  idx := Item.Index;
  if idx < 0 then exit;

  Item.Caption := gPitchInfo[idx].name;
  Item.Checked := False;
  Item.SubItems.Add(gPitchInfo[idx].author);
  Item.SubItems.Add(gPitchInfo[idx].year);
  Item.SubItems.Add(gPitchInfo[idx].rev);
  Item.SubItems.Add(gPitchInfo[idx].desc);
  Item.SubItems.Add(gPitchInfo[idx].downloaded);
end;

procedure TfrmMain.lvwPitchInfoExit(Sender: TObject);
var
  litm : TListItem;
  r : TRect;
begin
  if TListView(Sender).itemindex < 0 then exit;
  litm := TListView(Sender).Items[ TListView(Sender).itemindex ];
  r := litm.DisplayRect(drBounds);

  TListView(Sender).Canvas.Brush.Color := clRed;
  TListView(Sender).Canvas.FrameRect(r);
end;

procedure TfrmMain.lvwPitchInfoClick(Sender: TObject);
var
  idx : integer;
  fn : string;
begin
  idx := lvwPitchInfo.ItemIndex;

  fn := gCurDir + '\pitches\' + gPitchInfo[idx].name + '\pitch1.bmp';
  imgPitch1.Bitmap.LoadFromFile(fn);

  fn := gCurDir + '\pitches\' + gPitchInfo[idx].name + '\pitch2.bmp';
  imgPitch2.Bitmap.LoadFromFile(fn);

  fn := gCurDir + '\pitches\' + gPitchInfo[idx].name + '\pitch3.bmp';
  imgPitch3.Bitmap.LoadFromFile(fn);

  fn := gCurDir + '\pitches\' + gPitchInfo[idx].name + '\pitch4.bmp';
  imgPitch4.Bitmap.LoadFromFile(fn);

  fn := gCurDir + '\pitches\' + gPitchInfo[idx].name + '\pitch5.bmp';
  imgPitch5.Bitmap.LoadFromFile(fn);

  fn := gCurDir + '\pitches\' + gPitchInfo[idx].name + '\pitch6.bmp';
  imgPitch6.Bitmap.LoadFromFile(fn);
end;

procedure TfrmMain.lvwPitchInfoKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  lvwPitchInfoClick(nil);
end;

end.
