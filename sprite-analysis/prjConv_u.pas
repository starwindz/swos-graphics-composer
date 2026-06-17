unit prjConv_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, FileCtrl, IniFiles, util_u;

type
  TPrjConv = class
  public
    memBuffer : TMemo;
    lstIni, lstPrj : TListBox;
    lstSrcFolder : array[0..1] of TListBox;
    lstTarFolder : array[0..1] of TListBox;
    fileTemp : TFileListBox;
    srcBaseFolder, tarBaseFolder : string;
    projectName : string;
    createNew : boolean;

  public
    procedure init(lst0, lst1, lst2, lst3 : TListBox; flst : TFileListBox);
    function convert(prj, a : string) : string;
    procedure run;
  end;

  TForm1 = class(TForm)
    btnRun: TButton;
    lstSrcFolder1: TListBox;
    lstSrcFolder2: TListBox;
    lstTarFolder1: TListBox;
    lstTarFolder2: TListBox;
    fileTemp: TFileListBox;
    cmbProjectName: TComboBox;
    lstIni: TListBox;
    lstPrj: TListBox;
    memBuffer: TMemo;
    chkCreateNew: TCheckBox;
    procedure btnRunClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure updateProjectList;
  end;

var
  Form1: TForm1;
  gCurDir : string;
  oldEditorDir : string;

implementation

{$R *.dfm}

procedure TPrjConv.init(lst0, lst1, lst2, lst3: TListBox; flst : TFileListBox);
begin
  lstSrcFolder[0] := lst0;
  lstSrcFolder[1] := lst1;
  lstTarFolder[0] := lst2;
  lstTarFolder[1] := lst3;
  fileTemp := flst;
end;

function TPrjConv.convert(prj, a: string): string;
begin
  prj := lowercase(prj);
  a := lowercase(a);
  a := StringReplace(a, ' - ', '-', [rfReplaceAll]);
  a := StringReplace(a, '.bmp', '<BMP>', [rfReplaceAll]);
  a := StringReplace(a, prj + ' ', '', [rfReplaceAll]);
  a := StringReplace(a, prj, '', [rfReplaceAll]);
  a := StringReplace(a, ' ', '-', [rfReplaceAll]);
  a := StringReplace(a, '.', '-', [rfReplaceAll]);
  a := StringReplace(a, '<BMP>', '.bmp', [rfReplaceAll]);
  a := StringReplace(a, '_', '-', [rfReplaceAll]);
  result := a;
end;

procedure TPrjConv.run;
var
  i, j, m, n : integer;
  src, tar : string;
  fn, srcFn, tarFn : string;
  appINI : TIniFile;
  dummy : string;
  idx : integer;
  p : integer;
  flag : integer;
begin
  // copy component files
  n := lstSrcFolder[0].Count;
  for i := 0 to n - 1 do begin
    fileTemp.Directory := srcBaseFolder + '\engine\' + lstSrcFolder[0].Items[i] + '\' + lstSrcFolder[1].Items[i];
    fileTemp.Mask := '*.bmp';
    fileTemp.Update;
    for j := 0 to fileTemp.Count - 1 do begin
      src := fileTemp.items[j];
      tar := lstTarFolder[1].Items[i] + '-' + lowercase(projectName) + '-' + convert(projectName, fileTemp.items[j]);
      srcFn := fileTemp.Directory + '\' + src;
      tarFn := tarBaseFolder + '\engine\' + lstTarFolder[0].Items[i] + '\' + lstTarFolder[1].Items[i] + '\' + tar;
      copyfile(pchar(srcFn), pchar(tarFn), false);
    end;
  end;

  // copy base project file
  srcFn := tarBaseFolder + '\project\blank.prj';
  tarFn := tarBaseFolder + '\project\' + projectName + '.prj';
  if createNew then begin
    copyfile(pchar(srcFn), pchar(tarFn), false);
  end
  else begin
    if FileExists(tarFn) = false then begin
      copyfile(pchar(srcFn), pchar(tarFn), false);
    end;
  end;

  memBuffer.Lines.Clear;
  memBuffer.Lines.LoadFromFile(tarFn);
  appINI := TIniFile.Create(srcBaseFolder + '\ini\new1.ini');

  // processing component except for pitch-lines
  for i := 0 to 5 do begin
    for j := 0 to 10 do begin
      if j = 0 then begin
        dummy := appINI.ReadString('common', 'goal_net', 'blank');
        flag := -1;
      end
      else begin
        dummy := appINI.ReadString(inttostr(i), lstIni.Items[j], 'blank');
        flag := appINI.ReadInteger(inttostr(i), lstIni.Items[j] + '_enabled', 0);
      end;

      idx := strtoint(lstPrj.Items[j]) + i * 24 - 1;
      if flag = -1 then begin
        dummy := lowercase(projectName) + '-' + convert(projectName, dummy);
        p := pos('.bmp', dummy);
        dummy := copy(dummy, 1, p - 1);
      end
      else begin
        dummy := 'blank';
      end;
      memBuffer.Lines[idx] := dummy;
    end;
  end;

  // processing pitch-lines
  for i := 0 to 5 do begin
    flag := appINI.ReadInteger(inttostr(i), 'pitch_lines_enabled', 0);
    if (flag = -1) then begin
      dummy := 'clear';
    end
    else begin
      dummy := 'blank';
    end;
    idx := 66 + i * 24 - 1;
    memBuffer.Lines[idx] := dummy;
  end;

  appINI.Free;
  memBuffer.Lines.SaveToFile(tarFn);
end;

procedure TForm1.btnRunClick(Sender: TObject);
var
  prjConv : TPrjConv;
begin
  prjConv := TPrjConv.Create;

  Screen.Cursor := crHourGlass;
  prjConv.lstIni := lstIni;
  prjConv.lstPrj := lstPrj;
  memBuffer.Clear;
  prjConv.memBuffer := memBuffer;
  prjConv.init(lstSrcFolder1, lstSrcFolder2, lstTarFolder1, lstTarFolder2, fileTemp);
  prjConv.createNew := chkCreateNew.Checked;

  prjConv.projectName := cmbProjectName.Text;

  prjConv.srcBaseFolder := oldEditorDir + '\' + prjConv.projectName;
  prjConv.tarBaseFolder := gCurDir; // 'D:\swos\01_dev\00_amiga_mode\02_research\06_sprite_data_analysis\sprite-analysis';
  prjConv.run;
  Screen.Cursor := crDefault;

  prjConv.Free;
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  d : string;
begin
  gCurDir := GetCurrentDir;
  //oldEditorDir := 'D:\swos\01_dev\00_amiga_mode\02_research\06_sprite_data_analysis\carling';
  d := ExpandFileName('..\carling');
  oldEditorDir := d;

  updateProjectList;
end;

procedure TForm1.updateProjectList;
var
  sl : TStringList;
  i : integer;
begin
  sl := TStringList.Create;
  cmbProjectName.Clear;

  TUtil.getSubDirs(oldEditorDir, sl);
  for i := 0 to sl.Count - 1 do begin
    cmbProjectName.Items.add(sl[i]);
  end;
  cmbProjectName.ItemIndex := 0;
  sl.Free;
end;

end.
