unit crowd_setup_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, Buttons, ComCtrls, Math, FileCtrl;

type
  TfrmCrowdCreator = class(TForm)
    Panel6: TPanel;
    Panel11: TPanel;
    Panel12: TPanel;
    cmbCommonStageNum: TComboBox;
    Panel13: TPanel;
    cmbCommonCrowdSprite: TComboBox;
    Panel15: TPanel;
    Panel16: TPanel;
    Panel17: TPanel;
    cmbCrowdTopStairNum: TComboBox;
    Panel18: TPanel;
    cmbCrowdTopVIPStage: TComboBox;
    Panel19: TPanel;
    cmbCrowdTopLowerPanel: TComboBox;
    Panel21: TPanel;
    cmbCommonFense: TComboBox;
    Panel22: TPanel;
    Panel23: TPanel;
    Panel24: TPanel;
    cmbCrowdBottomStairNum: TComboBox;
    Panel25: TPanel;
    Panel26: TPanel;
    Panel27: TPanel;
    cmbCrowdSideStandType: TComboBox;
    btnCreate: TSpeedButton;
    btnRandomize: TSpeedButton;
    btnConfirm: TSpeedButton;
    Panel20: TPanel;
    cmbCrowdTopAdboardsEnabled: TComboBox;
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    btnChooseAnAdboardLeft: TSpeedButton;
    Panel3: TPanel;
    Panel2: TPanel;
    Panel1: TPanel;
    cmbAdboardSetupUpperBorderColorLeft: TComboBox;
    cmbAdboardSetupLowerBorderColorLeft: TComboBox;
    TabSheet2: TTabSheet;
    btnChooseAnAdboardCenter: TSpeedButton;
    Panel4: TPanel;
    Panel5: TPanel;
    Panel7: TPanel;
    cmbAdboardSetupUpperBorderColorCenter: TComboBox;
    cmbAdboardSetupLowerBorderColorCenter: TComboBox;
    TabSheet3: TTabSheet;
    btnChooseAnAdboardRight: TSpeedButton;
    Panel8: TPanel;
    Panel9: TPanel;
    Panel10: TPanel;
    cmbAdboardSetupUpperBorderColorRight: TComboBox;
    cmbAdboardSetupLowerBorderColorRight: TComboBox;
    fileTemp: TFileListBox;
    procedure FormActivate(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure btnConfirmClick(Sender: TObject);
    procedure btnCreateClick(Sender: TObject);
    procedure btnRandomizeClick(Sender: TObject);
    procedure cmbCommonStageNumClick(Sender: TObject);
    procedure cmbCommonCrowdSpriteClick(Sender: TObject);
    procedure cmbCommonStairColorClick(Sender: TObject);
    procedure cmbCommonFenseClick(Sender: TObject);
    procedure cmbCrowdSideStandTypeClick(Sender: TObject);
    procedure cmbCrowdTopStairNumClick(Sender: TObject);
    procedure cmbCrowdTopVIPStageClick(Sender: TObject);
    procedure cmbCrowdTopLowerPanelClick(Sender: TObject);
    procedure cmbCrowdBottomStairNumClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure randomizeCombobox(cmb : TCombobox);
    procedure fillFilelist;
  end;

var
  frmCrowdCreator: TfrmCrowdCreator;

implementation
uses
  analysis_u;

{$R *.dfm}

procedure TfrmCrowdCreator.FormActivate(Sender: TObject);
begin
  gAdboardEncoder.setToUI;
  fillFilelist;

  btnCreateClick(nil);

  //fillFilelist;
  //btnCreateClick(nil);
end;

procedure TfrmCrowdCreator.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  //gAdboardEncoder.getFromUI;
end;

procedure TfrmCrowdCreator.btnConfirmClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmCrowdCreator.btnCreateClick(Sender: TObject);
begin
  //showmessage(gCurrentPitchLayerSetup.selectedFile);
  //if cmbCrowdSideStandType.Text = 'blank' then begin
    //cmbCommonFense.Text := 'blank';
    //cmbCommonFense.ItemIndex := 1;
  //end;

  gCrowdMaker.pitchLayerSetup := gCurrentPitchLayerSetup;

  gCrowdMaker.getFromUI;
  gCrowdMaker.make;

  frmMain.lvwPitchLayerSetupClick(nil);

  //Close;
end;

procedure TfrmCrowdCreator.randomizeCombobox(cmb: TCombobox);
var
  idx, n : integer;
begin
  n := cmb.items.Count;
  idx := RandomRange(0, n);
  cmb.ItemIndex := idx;
end;

procedure TfrmCrowdCreator.btnRandomizeClick(Sender: TObject);
begin
  randomizeCombobox(cmbCommonStageNum);
  randomizeCombobox(cmbCommonCrowdSprite);
  randomizeCombobox(cmbCommonFense);

  randomizeCombobox(cmbCrowdTopStairNum);
  randomizeCombobox(cmbCrowdTopVIPStage);
  randomizeCombobox(cmbCrowdTopLowerPanel);

  randomizeCombobox(cmbCrowdBottomStairNum);
  randomizeCombobox(cmbCrowdSideStandType);

  btnCreateClick(nil);
end;

procedure TfrmCrowdCreator.fillFilelist;
var
  i, n, p : integer;
  itm, nameStr : string;
begin
  fileTemp.Mask := gCurDir + '\engine\crowd\fense\*.bmp';
  fileTemp.Update;
  n := fileTemp.Count;
  cmbCommonFense.Clear;
  for i := 0 to n - 1 do begin
    itm := fileTemp.Items[i];
    p := pos('.bmp', itm);
    nameStr := copy(itm, 1, p - 1);
    cmbCommonFense.Items.Add(nameStr);
  end;
  //cmbCommonFense.ItemIndex := 1;
  randomizeCombobox(cmbCommonFense);

  fileTemp.Mask := gCurDir + '\engine\crowd\side\*.bmp';
  fileTemp.Update;
  n := fileTemp.Count;
  cmbCrowdSideStandType.Clear;
  for i := 0 to n - 1 do begin
    itm := fileTemp.Items[i];
    p := pos('.bmp', itm);
    nameStr := copy(itm, 1, p - 1);
    cmbCrowdSideStandType.Items.Add(nameStr);
  end;
  //cmbCrowdSideStandType.ItemIndex := 1;
  randomizeCombobox(cmbCrowdSideStandType);  
end;

procedure TfrmCrowdCreator.cmbCommonStageNumClick(Sender: TObject);
begin
  btnCreateClick(nil);
end;

procedure TfrmCrowdCreator.cmbCommonCrowdSpriteClick(Sender: TObject);
begin
  btnCreateClick(nil);
end;

procedure TfrmCrowdCreator.cmbCommonStairColorClick(Sender: TObject);
begin
  btnCreateClick(nil);
end;

procedure TfrmCrowdCreator.cmbCommonFenseClick(Sender: TObject);
begin
  btnCreateClick(nil);
end;

procedure TfrmCrowdCreator.cmbCrowdSideStandTypeClick(Sender: TObject);
begin
  btnCreateClick(nil);
end;

procedure TfrmCrowdCreator.cmbCrowdTopStairNumClick(Sender: TObject);
begin
  btnCreateClick(nil);
end;

procedure TfrmCrowdCreator.cmbCrowdTopVIPStageClick(Sender: TObject);
begin
  btnCreateClick(nil);
end;

procedure TfrmCrowdCreator.cmbCrowdTopLowerPanelClick(Sender: TObject);
begin
  btnCreateClick(nil);
end;

procedure TfrmCrowdCreator.cmbCrowdBottomStairNumClick(Sender: TObject);
begin
  btnCreateClick(nil);
end;

end.
