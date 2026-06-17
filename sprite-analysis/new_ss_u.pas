unit new_ss_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Buttons;

type
  TfrmNewSpriteSheet = class(TForm)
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
  frmNewSpriteSheet: TfrmNewSpriteSheet;

implementation
uses
  analysis_u;

{$R *.dfm}

procedure TfrmNewSpriteSheet.btnOKClick(Sender: TObject);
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
  idx := frmMain.fileSSList.ItemIndex;
  itm := gCurrentSpriteSheetSetup.fileName + '-' + frmMain.fileSSList.Items[idx] + '.bmp';
  header := gCurDir + '\engine\sprite-sheet\' + gCurrentSpriteSheetSetup.folderName + '\' +
            gCurrentSpriteSheetSetup.fileName;
  src := header + '\' + gCurrentSpriteSheetSetup.fileName + '-' + 'default.bmp';
  tar := header + '\' + gCurrentSpriteSheetSetup.fileName + '-' + gDlgRetValue + '.bmp';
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
  frmMain.setSpriteSheetFileList(gCurrentSpriteSheetSetup);
  frmMain.searchAndSelectFileList(frmMain.fileSSList, gDlgRetValue);
  frmMain.fileSSListClick(nil);

  Close;
end;

procedure TfrmNewSpriteSheet.btnCancelClick(Sender: TObject);
begin
  gDlgRetValue := '';
  gDlgRetStatus := 'Cancel';
  Close;
end;

procedure TfrmNewSpriteSheet.FormActivate(Sender: TObject);
begin
  grpName.Caption := ' ' + gCurrentSpriteSheetSetup.fileName + '- ';
end;

procedure TfrmNewSpriteSheet.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  gDlgRetValue := '';
  gDlgRetStatus := 'Cancel';
end;

procedure TfrmNewSpriteSheet.edtNameKeyPress(Sender: TObject;
  var Key: Char);
begin
  if ord(Key) = VK_RETURN then begin
    Key := #0;
    btnOKClick(nil);
  end;
end;

end.
