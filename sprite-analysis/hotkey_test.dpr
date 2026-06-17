program hotkey_test;

uses
  Forms,
  hotkey_test_u in 'hotkey_test_u.pas' {Form1};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
