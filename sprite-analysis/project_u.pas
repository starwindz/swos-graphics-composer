unit project_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, StdCtrls, FileCtrl, ExtCtrls;

type
  TfrmProjectManagement = class(TForm)
    ntnNewPL: TSpeedButton;
    btnRenamePL: TSpeedButton;
    btnSaveAsPL: TSpeedButton;
    btnDeletePL: TSpeedButton;
    Panel11: TPanel;
    filePLList0: TFileListBox;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmProjectManagement: TfrmProjectManagement;

implementation

{$R *.dfm}

end.
