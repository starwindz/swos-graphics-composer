unit save_as_ss_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Buttons;

type
  TfrmSaveAsSpriteSheet = class(TForm)
    btnOK: TSpeedButton;
    btnCancel: TSpeedButton;
    grpName: TGroupBox;
    edtNameFrom: TEdit;
    edtNameTo: TEdit;
    Label1: TLabel;
    procedure btnOKClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure edtNameToKeyPress(Sender: TObject; var Key: Char);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmSaveAsSpriteSheet: TfrmSaveAsSpriteSheet;

implementation
uses
  analysis_u;

{$R *.dfm}

procedure TfrmSaveAsSpriteSheet.btnOKClick(Sender: TObject);
var
  src, tar : string;
  idx : integer;
  itm : string;
  header : string;
begin
  // check validity of name
  if (frmMain.checkValidName(edtNameTo.Text) = false) then begin
    showmessage('Invalid sprite sheet name');
    exit;
  end;
  gDlgRetValue := Trim(edtNameTo.Text);
  gDlgRetStatus := 'OK';

  // copy a file
  idx := frmMain.fileSSList.ItemIndex;
  itm := gCurrentSpriteSheetSetup.fileName + '-' + frmMain.fileSSList.Items[idx] + '.bmp';
  header := gCurDir + '\engine\sprite-sheet\' + gCurrentSpriteSheetSetup.folderName + '\' +
            gCurrentSpriteSheetSetup.fileName;
            
  src := header + '\' + itm;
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

  // delete src file
  //DeleteFile(pchar(src));     

  // update file list
  frmMain.setSpriteSheetFileList(gCurrentSpriteSheetSetup);
  frmMain.searchAndSelectFileList(frmMain.fileSSList, gDlgRetValue);
  frmMain.fileSSListClick(nil);

  Close;
end;

procedure TfrmSaveAsSpriteSheet.btnCancelClick(Sender: TObject);
begin
  gDlgRetValue := '';
  gDlgRetStatus := 'Cancel';
  Close;
end;

procedure TfrmSaveAsSpriteSheet.FormActivate(Sender: TObject);
var
  idx, len : integer;
  itm, header : string;
  nameFrom : string;
begin
  grpName.Caption := ' ' + gCurrentSpriteSheetSetup.fileName + '- ';

  idx := frmMain.fileSSList.ItemIndex;
  itm := gCurrentSpriteSheetSetup.fileName + '-' + frmMain.fileSSList.Items[idx] + '.bmp';
  header := gCurrentSpriteSheetSetup.fileName;

  len := length(header);
  nameFrom := copy(itm, len + 2, length(itm) - (len + 2) - 3);
  edtNameFrom.Text := nameFrom;
  edtNameTo.Text := nameFrom;  
end;

procedure TfrmSaveAsSpriteSheet.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  gDlgRetValue := '';
  gDlgRetStatus := 'Cancel';
end;

procedure TfrmSaveAsSpriteSheet.edtNameToKeyPress(Sender: TObject;
  var Key: Char);
begin
  if ord(Key) = VK_RETURN then begin
    Key := #0;
    btnOKClick(nil);
  end;
end;

end.
