unit save_as_pf_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Buttons;

type
  TfrmSaveAsProjectFile = class(TForm)
    btnOK: TSpeedButton;
    btnCancel: TSpeedButton;
    grpName: TGroupBox;
    edtNameFrom: TEdit;
    edtNameTo: TEdit;
    Label1: TLabel;
    procedure btnOKClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure edtNameToKeyPress(Sender: TObject; var Key: Char);
    procedure FormActivate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmSaveAsProjectFile: TfrmSaveAsProjectFile;

implementation
uses
  analysis_u, project_file_man_u;

{$R *.dfm}

procedure TfrmSaveAsProjectFile.btnOKClick(Sender: TObject);
var
  src, tar, tmp : string;
  idx : integer;
  itm : string;
  header : string;
begin
  // check validity of name
  if (frmMain.checkValidName(edtNameTo.Text) = false) then begin
    showmessage('Invalid project name');
    exit;
  end;
  gDlgRetValue := Trim(edtNameTo.Text);
  gDlgRetStatus := 'OK';

  // copy a file
  idx := frmProjectFileManagement.filePFList.ItemIndex;
  itm := frmProjectFileManagement.filePFList.Items[idx];
  header := gCurDir + '\project';
  src := header + '\' + itm;
  tar := header + '\' + gDlgRetValue + '.prj';
  if trim(src) = trim(tar) then begin
    ShowMessage('File names are same. Please enter another name.');
    exit;
  end;
  if FileExists(tar) = true then begin
    if messagedlg('File already exists. Are you sure to continue?', mtConfirmation , mbOKCancel, 0) <> mrOK then begin
      exit;
    end;
  end;

  // Preserve original file 
  tmp := gCurDir + '\project\project.tmp';
  CopyFile(pchar(src), pchar(tmp), false);
 
  // Save original file
  gProject.getFromUI;
  gProject.save;
 
  // Copy actual file
  CopyFile(pchar(src), pchar(tar), false);
 
  // Recover original file
  CopyFile(pchar(tmp), pchar(src), false);
  frmMain.syncAdboardLayerFiles(gDlgRetValue);

  // Delete tmp file
  DeleteFile(pchar(tmp)); 

  // update file list
  frmProjectFileManagement.setProjectFileList;
  frmMain.searchAndSelectFileList(frmProjectFileManagement.filePFList, gDlgRetValue + '.prj');

  Close;
end;

procedure TfrmSaveAsProjectFile.btnCancelClick(Sender: TObject);
begin
  gDlgRetValue := '';
  gDlgRetStatus := 'Cancel';
  Close;
end;

procedure TfrmSaveAsProjectFile.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  gDlgRetValue := '';
  gDlgRetStatus := 'Cancel';
end;

procedure TfrmSaveAsProjectFile.edtNameToKeyPress(Sender: TObject;
  var Key: Char);
begin
  if ord(Key) = VK_RETURN then begin
    Key := #0;
    btnOKClick(nil);
  end;
end;

procedure TfrmSaveAsProjectFile.FormActivate(Sender: TObject);
var
  idx, len : integer;
  itm, header : string;
  nameFrom : string;
begin
  idx := frmProjectFileManagement.filePFList.ItemIndex;
  itm := frmProjectFileManagement.filePFList.Items[idx];

  nameFrom := itm;
  edtNameFrom.Text := ChangeFileExt( nameFrom, '');
  edtNameTo.Text := ChangeFileExt( nameFrom, '');
end;

end.
