object Form1: TForm1
  Left = 221
  Top = 94
  Width = 1017
  Height = 582
  BorderWidth = 5
  Caption = 'Form1'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  Menu = MainMenu1
  OldCreateOrder = False
  PixelsPerInch = 96
  TextHeight = 13
  object PageControl1: TPageControl
    Left = 0
    Top = 0
    Width = 991
    Height = 513
    ActivePage = TabSheet1
    Align = alClient
    TabOrder = 0
    object TabSheet1: TTabSheet
      BorderWidth = 5
      Caption = 'TabSheet1'
      object Panel1: TPanel
        Left = 0
        Top = 0
        Width = 393
        Height = 475
        Align = alLeft
        BorderWidth = 5
        Caption = 'Panel1'
        TabOrder = 0
        object Panel4: TPanel
          Left = 6
          Top = 6
          Width = 195
          Height = 463
          Align = alLeft
          Caption = 'Panel4'
          TabOrder = 0
          object Panel2: TPanel
            Left = 8
            Top = 16
            Width = 177
            Height = 97
            Caption = 'Panel2'
            TabOrder = 0
          end
        end
        object Panel5: TPanel
          Left = 201
          Top = 6
          Width = 186
          Height = 463
          Align = alClient
          Caption = 'Panel4'
          TabOrder = 1
        end
      end
      object Panel3: TPanel
        Left = 393
        Top = 0
        Width = 580
        Height = 475
        Align = alClient
        Caption = 'Panel2'
        TabOrder = 1
      end
    end
    object TabSheet2: TTabSheet
      Caption = 'TabSheet2'
      ImageIndex = 1
    end
  end
  object MainMenu1: TMainMenu
    Left = 940
    Top = 8
    object aaaa1: TMenuItem
      Caption = 'aaaa'
      object aaa1: TMenuItem
        Caption = 'aaa'
      end
    end
    object bbb1: TMenuItem
      Caption = 'bbb'
      object bbb2: TMenuItem
        Caption = 'bbb'
      end
    end
  end
end
