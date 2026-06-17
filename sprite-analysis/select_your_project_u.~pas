unit select_your_project_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, project_file_man_u;

type
  TfrmSelectYourProject = class(TForm)
    btnContinueProject: TSpeedButton;
    btnNewOrLoadProject: TSpeedButton;
    procedure btnContinueProjectClick(Sender: TObject);
    procedure btnNewOrLoadProjectClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmSelectYourProject: TfrmSelectYourProject;

implementation

{$R *.dfm}

procedure TfrmSelectYourProject.btnContinueProjectClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmSelectYourProject.btnNewOrLoadProjectClick(Sender: TObject);
begin
  close;
  frmProjectFileManagement.ShowModal;
end;

end.
