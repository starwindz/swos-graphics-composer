program onlinePitchDownloader;

uses
  Forms,
  opd_u in 'opd_u.pas' {frmMain};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.
