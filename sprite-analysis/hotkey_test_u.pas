unit hotkey_test_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs;

type
  TForm1 = class(TForm)
    procedure FormCreate(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  private
    { Private declarations }
  public
    hotkey1, hotkey2: Integer;

    { Public declarations }
    procedure registerMyHotkeys;
    procedure unregisterMyHotkeys;
    procedure WMHotKey(var Msg : TWMHotKey); message WM_HOTKEY;    
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.registerMyHotkeys;
const
  MOD_CONTROL = 0;
  VK_1 = 49;
  VK_2 = 50;
begin
  hotkey1 := GlobalAddAtom('Hotkey1');
  RegisterHotKey(handle, hotkey1, MOD_CONTROL,VK_1);
  hotkey2 := GlobalAddAtom('Hotkey2');
  RegisterHotKey(handle, hotkey2, MOD_CONTROL,VK_2);
end;

procedure TForm1.unregisterMyHotkeys;
begin
  UnRegisterHotKey(handle, hotkey1);
  UnRegisterHotKey(handle, hotkey2);
end;

procedure TForm1.WMHotKey(var Msg: TWMHotKey);
begin
  if msg.HotKey = hotkey1 then ShowMessage('1 pressed');
  if msg.HotKey = hotkey2 then ShowMessage('2 pressed');
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  registerMyHotkeys;
end;

procedure TForm1.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  unregisterMyHotkeys;
end;

end.
