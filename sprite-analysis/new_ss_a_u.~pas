unit new_ss_a_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Buttons;

type
  TfrmNewSpriteSheetAmiga = class(TForm)
    btnOK: TSpeedButton;
    btnCancel: TSpeedButton;
    grpName: TGroupBox;
    edtName: TEdit;
    procedure btnOKClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure edtNameKeyPress(Sender: TObject; var Key: Char);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmNewSpriteSheetAmiga: TfrmNewSpriteSheetAmiga;

implementation
uses
  analysis_u;

{$R *.dfm}

procedure TfrmNewSpriteSheetAmiga.btnOKClick(Sender: TObject);
var
  src, tar : string;
  idx : integer;
  itm : string;
  header : string;
begin
  // check validity of name
  if (frmMain.checkValidName(edtName.Text) = false) then begin
    showmessage('Invalid sprite sheet name');
    exit;
  end;
  gDlgRetValue := Trim(edtName.Text);
  gDlgRetStatus := 'OK';

  // copy a file
  idx := frmMain.fileSSListAmiga.ItemIndex;
  itm := frmMain.fileSSListAmiga.Items[idx];
  header := gCurDir + '\engine\sprite-sheet-amiga\' + gCurrentSpriteSheetSetupAmiga.folder + '\' +
            gCurrentSpriteSheetSetupAmiga.subFolder;
  src := header + '\' + gCurrentSpriteSheetSetupAmiga.subFolder + '-' + 'default.bmp';
  tar := header + '\' + gCurrentSpriteSheetSetupAmiga.subFolder + '-' + gDlgRetValue + '.bmp';
  if trim(src) = trim(tar) then begin
    ShowMessage('File names are same. Please enter another name.');
    exit;
  end;
  if FileExists(tar) = true then begin
    if messagedlg('File already exists. Are you sure to continue?', mtConfirmation , mbOKCancel, 0) <> mrOK then begin
      exit;
    end;
  end;
  CopyFile(pchar(src), pchar(tar), false);

  // update file list
  frmMain.setSpriteSheetFileListAmiga(gCurrentSpriteSheetSetupAmiga);
  frmMain.searchAndSelectFileList(frmMain.fileSSListAmiga, gCurrentSpriteSheetSetupAmiga.subFolder + '-' + gDlgRetValue + '.bmp');
  frmMain.fileSSListAmigaClick(nil);

  Close;
end;

procedure TfrmNewSpriteSheetAmiga.btnCancelClick(Sender: TObject);
begin
  gDlgRetValue := '';
  gDlgRetStatus := 'Cancel';
  Close;
end;

procedure TfrmNewSpriteSheetAmiga.FormActivate(Sender: TObject);
begin
  grpName.Caption := ' ' + gCurrentSpriteSheetSetupAmiga.subFolder + '- ';
end;

procedure TfrmNewSpriteSheetAmiga.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  gDlgRetValue := '';
  gDlgRetStatus := 'Cancel';
end;

procedure TfrmNewSpriteSheetAmiga.edtNameKeyPress(Sender: TObject;
  var Key: Char);
begin
  if ord(Key) = VK_RETURN then begin
    Key := #0;
    btnOKClick(nil);
  end;
end;

end.
