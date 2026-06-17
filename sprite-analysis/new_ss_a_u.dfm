object frmNewSpriteSheetAmiga: TfrmNewSpriteSheetAmiga
  Left = 376
  Top = 175
  BorderIcons = []
  BorderStyle = bsSingle
  Caption = 'New Sprite Sheet'
  ClientHeight = 160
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
    Top = 112
    Width = 105
    Height = 30
    Caption = 'OK'
    OnClick = btnOKClick
  end
  object btnCancel: TSpeedButton
    Left = 232
    Top = 112
    Width = 105
    Height = 30
    Caption = 'Cancel'
    OnClick = btnCancelClick
  end
  object grpName: TGroupBox
    Left = 24
    Top = 16
    Width = 385
    Height = 81
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
    object edtName: TEdit
      Left = 24
      Top = 32
      Width = 337
      Height = 23
      TabOrder = 0
      Text = 'noname-1'
      OnKeyPress = edtNameKeyPress
    end
  end
end
