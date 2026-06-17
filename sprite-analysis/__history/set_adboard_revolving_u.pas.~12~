unit set_adboard_revolving_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls,
  GR32_Image, Buttons, sprite_encoder_u;

type
  TfrmSetAdboards = class(TForm)
    imgAboards: TImage;
    btnOK: TSpeedButton;
    btnCancel: TSpeedButton;
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    btnAdboardLeft_0: TSpeedButton;
    btnAdboardLeft_1: TSpeedButton;
    btnAdboardLeft_2: TSpeedButton;
    btnAdboardCenter_0: TSpeedButton;
    btnAdboardCenter_1: TSpeedButton;
    btnAdboardCenter_2: TSpeedButton;
    btnAdboardRight_0: TSpeedButton;
    btnAdboardRight_1: TSpeedButton;
    btnAdboardRight_2: TSpeedButton;
    procedure FormActivate(Sender: TObject);
    procedure btnAdboardLeft0Click(Sender: TObject);
    procedure btnAdboardLeft1Click(Sender: TObject);
    procedure btnAdboardLeft2Click(Sender: TObject);
    procedure btnAdboardCenter0Click(Sender: TObject);
    procedure btnAdboardCenter1Click(Sender: TObject);
    procedure btnAdboardCenter2Click(Sender: TObject);
    procedure btnAdboardRight0Click(Sender: TObject);
    procedure btnAdboardRight1Click(Sender: TObject);
    procedure btnAdboardRight2Click(Sender: TObject);
    procedure btnOK1Click(Sender: TObject);
    procedure btnCancel1Click(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure btnOKClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure btnAdboardLeft_0Click(Sender: TObject);
    procedure btnAdboardLeft_1Click(Sender: TObject);
    procedure btnAdboardLeft_2Click(Sender: TObject);
    procedure btnAdboardCenter_0Click(Sender: TObject);
    procedure btnAdboardCenter_1Click(Sender: TObject);
    procedure btnAdboardCenter_2Click(Sender: TObject);
    procedure btnAdboardRight_0Click(Sender: TObject);
    procedure btnAdboardRight_1Click(Sender: TObject);
    procedure btnAdboardRight_2Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure SelectAdboard(b : TSpeedButton);
  end;

var
  frmSetAdboards: TfrmSetAdboards;

implementation
uses
  analysis_u, adboard_selector_u;

{$R *.dfm}

procedure TfrmSetAdboards.FormActivate(Sender: TObject);
var
  fn : string;
  i : integer;
begin
  (*
  fn := gCurDir + '\engine\sprite-sheet\' + gCurrentSpriteSheetSetup.folderName + '\' + gCurrentSpriteSheetSetup.fileName + '\' +
        frmMain.fileSSList.Items[frmMain.fileSSList.itemIndex];
  *)
  fn := gCurDir + '\engine\sprite-sheet\' + gCurrentSpriteSheetSetup.folderName + '\' + gCurrentSpriteSheetSetup.fileName + '\' +
        gCurrentSpriteSheetSetup.fileName + '-'  + gCurrentSpriteSheetSetup.selectedFile + '.bmp';
  imgAboards.Picture.LoadFromFile(fn);

  (*
  for i := 0 to 2 do begin
    gSelectedAdboards[i].srcBmpFilename := '';
    gSelectedAdboards[i].srcX := 0;
    gSelectedAdboards[i].srcY := 0;
  end;
  *)
  frmMain.loadSelectedAdboardsInfo;
end;

procedure TfrmSetAdboards.btnAdboardLeft0Click(Sender: TObject);
begin
  (*
  gAdboardSelection := 0;
  SelectAdboard(Sender as TsButton);

  if gSelectedAdboard.srcBmpFilename <> '' then begin
    gSelectedAdboards[0].srcBmpFilename := gSelectedAdboard.srcBmpFilename;
    gSelectedAdboards[0].srcX := gSelectedAdboard.srcX;
    gSelectedAdboards[0].srcY := gSelectedAdboard.srcY;
  end
  else begin
    gSelectedAdboards[0].srcBmpFilename := 'swos.bmp';
    gSelectedAdboards[0].srcX := 0;
    gSelectedAdboards[0].srcY := 0;
  end;
  *)
end;

procedure TfrmSetAdboards.btnAdboardLeft1Click(Sender: TObject);
begin
  (*
  gAdboardSelection := 1;
  SelectAdboard(Sender as TsButton);
  *)
end;

procedure TfrmSetAdboards.btnAdboardLeft2Click(Sender: TObject);
begin
  (*
  gAdboardSelection := 2;
  SelectAdboard(Sender as TsButton);
  *)
end;

procedure TfrmSetAdboards.btnAdboardCenter0Click(Sender: TObject);
begin
  (*
  gAdboardSelection := 5;
  SelectAdboard(Sender as TsButton);

  if gSelectedAdboard.srcBmpFilename <> '' then begin
    gSelectedAdboards[2].srcBmpFilename := gSelectedAdboard.srcBmpFilename;
    gSelectedAdboards[2].srcX := gSelectedAdboard.srcX;
    gSelectedAdboards[2].srcY := gSelectedAdboard.srcY;
  end
  else begin
    gSelectedAdboards[2].srcBmpFilename := 'swos.bmp';
    gSelectedAdboards[2].srcX := 0;
    gSelectedAdboards[2].srcY := 0;
  end;
  *)
end;

procedure TfrmSetAdboards.btnAdboardCenter1Click(Sender: TObject);
begin
  (*
  gAdboardSelection := 6;
  SelectAdboard(Sender as TsButton);
  *)
end;

procedure TfrmSetAdboards.btnAdboardCenter2Click(Sender: TObject);
begin
  (*
  gAdboardSelection := 7;
  SelectAdboard(Sender as TsButton);
  *)
end;

procedure TfrmSetAdboards.btnAdboardRight0Click(Sender: TObject);
begin
  (*
  gAdboardSelection := 10;
  SelectAdboard(Sender as TsButton);

  if gSelectedAdboard.srcBmpFilename <> '' then begin
    gSelectedAdboards[1].srcBmpFilename := gSelectedAdboard.srcBmpFilename;
    gSelectedAdboards[1].srcX := gSelectedAdboard.srcX;
    gSelectedAdboards[1].srcY := gSelectedAdboard.srcY;
  end
  else begin
    gSelectedAdboards[1].srcBmpFilename := 'swos.bmp';
    gSelectedAdboards[1].srcX := 0;
    gSelectedAdboards[1].srcY := 0;
  end;
  *)
end;

procedure TfrmSetAdboards.btnAdboardRight1Click(Sender: TObject);
begin
  (*
  gAdboardSelection := 11;
  SelectAdboard(Sender as TsButton);
  *)
end;

procedure TfrmSetAdboards.btnAdboardRight2Click(Sender: TObject);
begin
  (*
  gAdboardSelection := 12;
  SelectAdboard(Sender as TsButton);
  *)
end;

procedure TfrmSetAdboards.SelectAdboard(b: TSpeedButton);
//var
//  frm : TfrmAdboardSelector;
begin
  (*
  frm := TfrmAdboardSelector.Create(frmSetAdboards);
  frm.ShowModal;
  frm.free;
  *)
  frmAdboardSelector.ShowModal;
end;

procedure TfrmSetAdboards.btnOK1Click(Sender: TObject);
var
  bmp : TBitmap;
  fn : string;
begin
  gDlgRetStatus := 'OK';

  fn := frmMain.fileSSList.Items[frmMain.fileSSList.ItemIndex];
  gSpriteEncoder.createCustomSpriteSheetFile(gCurrentSpriteSheetSetup, imgAboards, fn);

  Close;
end;

procedure TfrmSetAdboards.btnCancel1Click(Sender: TObject);
begin
  gDlgRetStatus := 'Cancel';
  Close;
end;

procedure TfrmSetAdboards.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  //gDlgRetStatus := 'Cancel';
end;

procedure TfrmSetAdboards.btnOKClick(Sender: TObject);
var
  bmp : TBitmap;
  fn : string;
  i : integer;
begin
  gDlgRetStatus := 'OK';

  //fn := frmMain.fileSSList.Items[frmMain.fileSSList.ItemIndex];
  fn := gCurrentSpriteSheetSetup.fileName + '-' + gCurrentSpriteSheetSetup.selectedFile + '.bmp';
  gSpriteEncoder.createCustomSpriteSheetFile(gCurrentSpriteSheetSetup, imgAboards, fn);

  (*
  for i := 0 to 2 do begin
    if gSelectedAdboards[i].srcBmpFilename = '' then begin
      ShowMessage('Please select all revolving adboards.');
      exit;
    end;
  end;
  *)

  frmMain.saveSelectedAdboardsInfo;

  Close;
end;

procedure TfrmSetAdboards.btnCancelClick(Sender: TObject);
begin
  gDlgRetStatus := 'Cancel';
  Close;
end;

procedure TfrmSetAdboards.btnAdboardLeft_0Click(Sender: TObject);
begin
  gAdboardSelection := 0;
  SelectAdboard(Sender as TSpeedButton);

  if gSelectedAdboard.srcBmpFilename <> '' then begin
    gSelectedAdboards[0].srcBmpFilename := gSelectedAdboard.srcBmpFilename;
    gSelectedAdboards[0].srcX := gSelectedAdboard.srcX;
    gSelectedAdboards[0].srcY := gSelectedAdboard.srcY;
  end
  else begin
    gSelectedAdboards[0].srcBmpFilename := 'swos.bmp';
    gSelectedAdboards[0].srcX := 0;
    gSelectedAdboards[0].srcY := 0;
  end;
end;

procedure TfrmSetAdboards.btnAdboardLeft_1Click(Sender: TObject);
begin
  gAdboardSelection := 1;
  SelectAdboard(Sender as TSpeedButton);
end;

procedure TfrmSetAdboards.btnAdboardLeft_2Click(Sender: TObject);
begin
  gAdboardSelection := 2;
  SelectAdboard(Sender as TSpeedButton);
end;

procedure TfrmSetAdboards.btnAdboardCenter_0Click(Sender: TObject);
begin
  gAdboardSelection := 5;
  SelectAdboard(Sender as TSpeedButton);

  if gSelectedAdboard.srcBmpFilename <> '' then begin
    gSelectedAdboards[2].srcBmpFilename := gSelectedAdboard.srcBmpFilename;
    gSelectedAdboards[2].srcX := gSelectedAdboard.srcX;
    gSelectedAdboards[2].srcY := gSelectedAdboard.srcY;
  end
  else begin
    gSelectedAdboards[2].srcBmpFilename := 'swos.bmp';
    gSelectedAdboards[2].srcX := 0;
    gSelectedAdboards[2].srcY := 0;
  end;
end;

procedure TfrmSetAdboards.btnAdboardCenter_1Click(Sender: TObject);
begin
  gAdboardSelection := 6;
  SelectAdboard(Sender as TSpeedButton);
end;

procedure TfrmSetAdboards.btnAdboardCenter_2Click(Sender: TObject);
begin
  gAdboardSelection := 7;
  SelectAdboard(Sender as TSpeedButton);
end;

procedure TfrmSetAdboards.btnAdboardRight_0Click(Sender: TObject);
begin
  gAdboardSelection := 10;
  SelectAdboard(Sender as TSpeedButton);

  if gSelectedAdboard.srcBmpFilename <> '' then begin
    gSelectedAdboards[1].srcBmpFilename := gSelectedAdboard.srcBmpFilename;
    gSelectedAdboards[1].srcX := gSelectedAdboard.srcX;
    gSelectedAdboards[1].srcY := gSelectedAdboard.srcY;
  end
  else begin
    gSelectedAdboards[1].srcBmpFilename := 'swos.bmp';
    gSelectedAdboards[1].srcX := 0;
    gSelectedAdboards[1].srcY := 0;
  end;
end;

procedure TfrmSetAdboards.btnAdboardRight_1Click(Sender: TObject);
begin
  gAdboardSelection := 11;
  SelectAdboard(Sender as TSpeedButton);
end;

procedure TfrmSetAdboards.btnAdboardRight_2Click(Sender: TObject);
begin
  gAdboardSelection := 12;
  SelectAdboard(Sender as TSpeedButton);
end;

end.
