unit project_file_management_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, StdCtrls, FileCtrl, ExtCtrls;

type
  TfrmProjectFileManagement = class(TForm)
    ntnNewPL: TSpeedButton;
    btnRenamePL: TSpeedButton;
    btnSaveAsPL: TSpeedButton;
    btnDeletePL: TSpeedButton;
    Panel11: TPanel;
    filePFList0: TFileListBox;
    filePFList: TListBox;
    procedure FormActivate(Sender: TObject);
    procedure ntnNewPLClick(Sender: TObject);
    procedure btnRenamePLClick(Sender: TObject);
    procedure btnSaveAsPLClick(Sender: TObject);
    procedure btnDeletePLClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure setProjectFileList;
  end;

var
  frmProjectFileManagement: TfrmProjectFileManagement;

implementation
uses
  analysis_u, new_pf_u, rename_pf_u, save_as_pf_u;

{$R *.dfm}

{ TfrmProjectFileManagement }

procedure TfrmProjectFileManagement.setProjectFileList;
var
  i : integer;
begin
  filePFList0.Mask := gCurDir + '\project\*.prj';
  filePFList0.Update;

  filePFList.Clear;
  for i := 0 to filePFList0.Count - 1 do begin
    if lowercase(filePFList0.Items[i]) = 'default.prj' then begin
      filePFList.Items.Add(filePFList0.Items[i]);
      break;
    end;
  end;

  for i := 0 to filePFList0.Count - 1 do begin
    if lowercase(filePFList0.Items[i]) <> 'default.prj' then begin
      filePFList.Items.Add(filePFList0.Items[i]);
    end;
  end;
  filePFList.Refresh;

  filePFList.ItemIndex := frmMain.searchItemIndexInListBox(filePFList, gProject.projectName + '.prj');  
end;

procedure TfrmProjectFileManagement.FormActivate(Sender: TObject);
begin
  setProjectFileList;
end;

procedure TfrmProjectFileManagement.ntnNewPLClick(Sender: TObject);
begin
  if filePFList.ItemIndex < 0 then exit;
  frmNewProjectFile.ShowModal;
end;

procedure TfrmProjectFileManagement.btnRenamePLClick(Sender: TObject);
begin
  if filePFList.ItemIndex < 0 then exit;
  if lowercase(filePFList.Items[filePFList.ItemIndex]) = 'default.prj' then begin
    ShowMessage('Warning! Default project file cannot be renamed.');
    exit;
  end;

  frmRenameProjectFile.ShowModal;
end;

procedure TfrmProjectFileManagement.btnSaveAsPLClick(Sender: TObject);
begin
  if filePFList.ItemIndex < 0 then exit;
  frmSaveAsProjectFile.ShowModal;
end;

procedure TfrmProjectFileManagement.btnDeletePLClick(Sender: TObject);
var
  fn : string;
  idx : integer;
  itm : string;
begin
  idx := filePFList.ItemIndex;
  if idx < 0 then exit;
  itm := filePFList.Items[idx];

  if lowercase(filePFList.Items[filePFList.ItemIndex]) = 'default.prj' then begin
    ShowMessage('Warning! Default project file cannot be deleted.');
    exit;
  end;

  if MessageDlg('Are you sure to delete ' + itm + '?', mtConfirmation, mbOkCancel, 0) = mrOk then begin
    fn := gCurDir + '\project\' + itm;
    DeleteFile(pchar(fn));

    // update file list
    setProjectFileList;
  end;
end;

end.
