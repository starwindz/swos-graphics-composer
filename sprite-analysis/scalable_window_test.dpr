program scalable_window_test;

uses
  Forms,
  scalable_window_test_u in 'scalable_window_test_u.pas' {Form1};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
