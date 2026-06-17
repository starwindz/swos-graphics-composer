object frmProjectManagement: TfrmProjectManagement
  Left = 455
  Top = 182
  BorderIcons = [biSystemMenu]
  BorderStyle = bsSingle
  Caption = 'Project File Management'
  ClientHeight = 374
  ClientWidth = 312
  Color = clBtnFace
  Font.Charset = ANSI_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Consolas'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  PixelsPerInch = 96
  TextHeight = 13
  object ntnNewPL: TSpeedButton
    Left = 29
    Top = 331
    Width = 60
    Height = 22
    Caption = 'New'
  end
  object btnRenamePL: TSpeedButton
    Left = 94
    Top = 331
    Width = 60
    Height = 22
    Caption = 'Rename'
  end
  object btnSaveAsPL: TSpeedButton
    Left = 159
    Top = 331
    Width = 60
    Height = 22
    Caption = 'Save as'
  end
  object btnDeletePL: TSpeedButton
    Left = 223
    Top = 331
    Width = 60
    Height = 22
    Caption = 'Delete'
  end
  object Panel11: TPanel
    Left = 28
    Top = 17
    Width = 256
    Height = 24
    Caption = 'Pitch Layer Files'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Consolas'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
  end
  object filePLList0: TFileListBox
    Left = 28
    Top = 41
    Width = 256
    Height = 281
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = []
    ItemHeight = 15
    Mask = '*.~123~'
    ParentFont = False
    TabOrder = 1
    Visible = False
  end
end
