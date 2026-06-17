unit project_file_man_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, StdCtrls, FileCtrl, ExtCtrls, ShellAPI;

type
  TfrmProjectFileManagement = class(TForm)
    ntnNewPL: TSpeedButton;
    btnRenamePL: TSpeedButton;
    btnSaveAsPL: TSpeedButton;
    btnDeletePL: TSpeedButton;
    Panel11: TPanel;
    filePFList0: TFileListBox;
    filePFList: TListBox;
    btnCancel: TSpeedButton;
    btnSelect: TSpeedButton;
    btnExport: TSpeedButton;
    btnImport: TSpeedButton;
    btnOpenFolder: TSpeedButton;
    procedure ntnNewPLClick(Sender: TObject);
    procedure btnRenamePLClick(Sender: TObject);
    procedure btnSaveAsPLClick(Sender: TObject);
    procedure btnDeletePLClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure btnSelectClick(Sender: TObject);
    procedure filePFListDblClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure btnExportClick(Sender: TObject);
    procedure btnImportClick(Sender: TObject);
    procedure btnOpenFolderClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure setProjectFileList;
  end;

var
  frmProjectFileManagement: TfrmProjectFileManagement;
  prjDeleted : boolean;

implementation
uses
  analysis_u, new_pf_u, rename_pf_u, save_as_pf_u, import_project_u;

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

procedure TfrmProjectFileManagement.ntnNewPLClick(Sender: TObject);
var
  frm : TfrmNewProjectFile;
begin
  if filePFList.ItemIndex < 0 then exit;

  frm := TfrmNewProjectFile.Create(frmProjectFileManagement);
  frm.ShowModal;
  frm.free;
end;

procedure TfrmProjectFileManagement.btnRenamePLClick(Sender: TObject);
var
  frm : TfrmRenameProjectFile;
begin
  if filePFList.ItemIndex < 0 then exit;
  if lowercase(filePFList.Items[filePFList.ItemIndex]) = 'default.prj' then begin
    ShowMessage('Warning! Default project file cannot be renamed.');
    exit;
  end;

  frm := TfrmRenameProjectFile.Create(frmProjectFileManagement);
  frm.ShowModal;
  frm.Free;
end;

procedure TfrmProjectFileManagement.btnSaveAsPLClick(Sender: TObject);
var
  frm : TfrmSaveAsProjectFile;
begin
  if filePFList.ItemIndex < 0 then exit;

  frm := TfrmSaveAsProjectFile.Create(frmProjectFileManagement);
  frm.ShowModal;
  frm.free;
end;

procedure TfrmProjectFileManagement.btnDeletePLClick(Sender: TObject);
var
  fn : string;
  idx : integer;
  itm : string;
  p : integer;
  _itm : string;
begin
  idx := filePFList.ItemIndex;
  if idx < 0 then exit;
  itm := filePFList.Items[idx];

  if lowercase(filePFList.Items[filePFList.ItemIndex]) = 'default.prj' then begin
    ShowMessage('Warning! Default project file cannot be deleted.');
    exit;
  end;

  if MessageDlg('Are you sure to delete ' + itm + '?', mtConfirmation, mbOkCancel, 0) = mrOk then begin
    p := pos('.prj', itm); _itm := copy(itm, 1, p - 1);
    frmMain.deleteAdboardLayerFiles(_itm);

    fn := gCurDir + '\project\' + itm;
    DeleteFile(pchar(fn));

    // update file list
    setProjectFileList;

    prjDeleted := True;
    btnCancel.Enabled := False;
  end;
end;

procedure TfrmProjectFileManagement.btnCancelClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmProjectFileManagement.btnSelectClick(Sender: TObject);
begin
  gProject.setProjectName(  ChangeFileExt( filePFList.Items[ filePFList.ItemIndex ], '') );

  gProject.load;
  gProject.putToUI;

  frmMain.pageMain.ActivePage := frmMain.tabPitches;
  frmMain.lvwPitchLayerSetup.ItemIndex := 0;
  frmMain.lvwPitchLayerSetupClick(nil);

  prjDeleted := False;
  btnCancel.Enabled := True;

  Close;
end;

procedure TfrmProjectFileManagement.filePFListDblClick(Sender: TObject);
begin
  btnSelectClick(nil);
end;

procedure TfrmProjectFileManagement.FormActivate(Sender: TObject);
begin
  setProjectFileList;
  
  prjDeleted := False;
  btnCancel.Enabled := True;
end;

procedure TfrmProjectFileManagement.btnExportClick(Sender: TObject);
var
  idx, p : integer;
  itm, curPrjName, selPrjName : string;
begin
  idx := filePFList.ItemIndex;
  if idx < 0 then exit;

  curPrjName := gProject.projectName;
  itm := filePFList.Items[idx];
  p := pos('.prj', itm);
  selPrjName := copy(itm, 1, p - 1);

  if MessageDlg('Are you sure to export ' + selPrjName + '.prj?', mtConfirmation, mbOkCancel, 0) = mrOk then begin
    if selPrjName = curPrjName then begin
      gProject.getFromUI;
      gProject.save;

      gProject.compressName := selPrjName;
      gProject.exportProject;
    end
    else begin
      gProject.projectName := selPrjName;
      gProject.load;

      gProject.compressName := selPrjName;
      gProject.exportProject;

      gProject.projectName := curPrjName;
      gProject.load;
    end;

    btnOpenFolderClick(nil);
  end;
end;

procedure TfrmProjectFileManagement.btnImportClick(Sender: TObject);
begin
  frmImportProject.ShowModal;
end;

procedure TfrmProjectFileManagement.btnOpenFolderClick(Sender: TObject);
var
  exe, param : string;
begin
  exe := gCurDir + '\share';
  param := '';
  ShellExecute(Application.Handle,
    nil,
    pChar(exe),
    PChar(param),
    nil,
    SW_NORMAL
  );
end;

procedure TfrmProjectFileManagement.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  if prjDeleted then begin
    //CloseQuery := True;
  end
  else begin
    //CloseQuery := False;
  end;
end;

end.
