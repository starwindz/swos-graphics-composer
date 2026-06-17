unit new_pf_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Buttons;

type
  TfrmNewProjectFile = class(TForm)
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
  frmNewProjectFile: TfrmNewProjectFile;

implementation
uses
  analysis_u, project_file_man_u;

{$R *.dfm}

procedure TfrmNewProjectFile.btnOKClick(Sender: TObject);
var
  src, tar : string;
  idx : integer;
  itm : string;
  header : string;
begin
  // check validity of name
  if (frmMain.checkValidName(edtName.Text) = false) then begin
    showmessage('Invalid project name');
    exit;
  end;
  gDlgRetValue := Trim(edtName.Text);
  gDlgRetStatus := 'OK';

  // copy a file
  idx := frmProjectFileManagement.filePFList.ItemIndex;
  itm := frmProjectFileManagement.filePFList.Items[idx];
  header := gCurDir + '\project';
  src := header + '\' + 'default.prj';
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

  gProject.setProjectName('default');
  gProject.init;
  gProject.save;

  CopyFile(pchar(src), pchar(tar), false);
  frmMain.syncAdboardLayerFiles(gDlgRetValue);

  // update file list
  frmProjectFileManagement.setProjectFileList;
  frmMain.searchAndSelectFileList(frmProjectFileManagement.filePFList, gDlgRetValue + '.prj');

  //gProject.setProjectName( ChangeFileExt(gDlgRetValue + '.prj', '') );

  Close;
end;

procedure TfrmNewProjectFile.btnCancelClick(Sender: TObject);
begin
  gDlgRetValue := '';
  gDlgRetStatus := 'Cancel';
  Close;
end;

procedure TfrmNewProjectFile.FormActivate(Sender: TObject);
begin
  //grpName.Caption := ' ' + gCurrentPitchLayerSetup.subFolder + '- ';
end;

procedure TfrmNewProjectFile.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  gDlgRetValue := '';
  gDlgRetStatus := 'Cancel';
end;

procedure TfrmNewProjectFile.edtNameKeyPress(Sender: TObject;
  var Key: Char);
begin
  if ord(Key) = VK_RETURN then begin
    Key := #0;
    btnOKClick(nil);
  end;
end;

end.
