program prjConv;

uses
  Forms,
  prjConv_u in 'prjConv_u.pas' {Form1};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
