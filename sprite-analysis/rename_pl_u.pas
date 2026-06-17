unit rename_pl_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Buttons;

type
  TfrmRenamePitchLayer = class(TForm)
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
  frmRenamePitchLayer: TfrmRenamePitchLayer;

implementation
uses
  analysis_u;

{$R *.dfm}

procedure TfrmRenamePitchLayer.btnOKClick(Sender: TObject);
var
  src, tar : string;
  idx : integer;
  itm : string;
  header : string;
begin
  // check validity of name
  if (frmMain.checkValidName(edtNameTo.Text) = false) then begin
    showmessage('Invalid pitch component name');
    exit;
  end;
  gDlgRetValue := Trim(edtNameTo.Text);
  gDlgRetStatus := 'OK';

  // copy a file
  idx := frmMain.filePLList.ItemIndex;
  itm := gCurrentPitchLayerSetup.subFolder + '-' + frmMain.filePLList.Items[idx] + '.bmp';
  header := gCurDir + '\engine\component\' + gCurrentPitchLayerSetup.folder + '\' +
            gCurrentPitchLayerSetup.subFolder;
            
  src := header + '\' + itm;
  tar := header + '\' + gCurrentPitchLayerSetup.subFolder + '-' + gDlgRetValue + '.bmp';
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
  DeleteFile(pchar(src));


  // update file list
  frmMain.filePLList.DoubleBuffered := true;
  frmMain.filePLList.Items.BeginUpdate;

  frmMain.setPitchLayerFileList(gCurrentPitchLayerSetup);
  frmMain.searchAndSelectFileList(frmMain.filePLList, gDlgRetValue);
  frmMain.filePLListClick(nil);

  frmMain.filePLList.Items.EndUpdate;
  frmMain.filePLList.DoubleBuffered := false;

  Close;
end;

procedure TfrmRenamePitchLayer.btnCancelClick(Sender: TObject);
begin
  gDlgRetValue := '';
  gDlgRetStatus := 'Cancel';
  Close;
end;

procedure TfrmRenamePitchLayer.FormActivate(Sender: TObject);
var
  idx, len : integer;
  itm, header : string;
  nameFrom : string;
begin
  grpName.Caption := ' ' + gCurrentPitchLayerSetup.subFolder + '- ';

  idx := frmMain.filePLList.ItemIndex;
  itm := gCurrentPitchLayerSetup.subFolder + '-' + frmMain.getUncoloredName( frmMain.filePLList.Items[idx] ) + '.bmp';
  header := gCurrentPitchLayerSetup.subFolder;

  len := length(header);
  nameFrom := copy(itm, len + 2, length(itm) - (len + 2) - 3);
  edtNameFrom.Text := nameFrom;
  edtNameTo.Text := nameFrom;
end;

procedure TfrmRenamePitchLayer.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  gDlgRetValue := '';
  gDlgRetStatus := 'Cancel';
end;

procedure TfrmRenamePitchLayer.edtNameToKeyPress(Sender: TObject;
  var Key: Char);
begin
  if ord(Key) = VK_RETURN then begin
    Key := #0;
    btnOKClick(nil);
  end;
end;

end.
