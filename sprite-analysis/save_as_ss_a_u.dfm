object frmSaveAsSpriteSheetAmiga: TfrmSaveAsSpriteSheetAmiga
  Left = 376
  Top = 175
  BorderIcons = []
  BorderStyle = bsSingle
  Caption = 'Save as Sprite Sheet'
  ClientHeight = 200
  ClientWidth = 434
  Color = clBtnFace
  Font.Charset = ANSI_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Consolas'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnActivate = FormActivate
  OnCloseQuery = FormCloseQuery
  PixelsPerInch = 96
  TextHeight = 15
  object btnOK: TSpeedButton
    Left = 96
    Top = 152
    Width = 105
    Height = 30
    Caption = 'OK'
    OnClick = btnOKClick
  end
  object btnCancel: TSpeedButton
    Left = 232
    Top = 152
    Width = 105
    Height = 30
    Caption = 'Cancel'
    OnClick = btnCancelClick
  end
  object grpName: TGroupBox
    Left = 24
    Top = 16
    Width = 385
    Height = 121
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
    object Label1: TLabel
      Left = 168
      Top = 55
      Width = 41
      Height = 15
      Alignment = taCenter
      AutoSize = False
      Caption = 'To'
    end
    object edtNameFrom: TEdit
      Left = 24
      Top = 24
      Width = 337
      Height = 23
      Enabled = False
      ReadOnly = True
      TabOrder = 0
      Text = 'noname1'
    end
    object edtNameTo: TEdit
      Left = 24
      Top = 80
      Width = 337
      Height = 23
      TabOrder = 1
      Text = 'noname1'
      OnKeyPress = edtNameToKeyPress
    end
  end
end
