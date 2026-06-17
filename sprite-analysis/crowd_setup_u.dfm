object frmCrowdCreator: TfrmCrowdCreator
  Left = 287
  Top = 142
  BorderIcons = [biSystemMenu]
  BorderStyle = bsSingle
  Caption = 'Crowd Creator'
  ClientHeight = 292
  ClientWidth = 658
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
  object btnCreate: TSpeedButton
    Left = 528
    Top = 248
    Width = 97
    Height = 25
    Caption = 'Create'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = [fsBold]
    ParentFont = False
    Visible = False
    OnClick = btnCreateClick
  end
  object btnRandomize: TSpeedButton
    Left = 184
    Top = 248
    Width = 97
    Height = 25
    Caption = 'Randomize'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = [fsBold]
    ParentFont = False
    OnClick = btnRandomizeClick
  end
  object btnConfirm: TSpeedButton
    Left = 376
    Top = 248
    Width = 97
    Height = 25
    Caption = 'Confirm'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = [fsBold]
    ParentFont = False
    OnClick = btnConfirmClick
  end
  object Panel6: TPanel
    Left = 22
    Top = 13
    Width = 100
    Height = 21
    Caption = 'Common'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
  end
  object Panel11: TPanel
    Left = 22
    Top = 34
    Width = 300
    Height = 111
    TabOrder = 1
    object Panel12: TPanel
      Left = 8
      Top = 12
      Width = 98
      Height = 18
      Alignment = taRightJustify
      BevelOuter = bvNone
      Caption = 'No. of Stages '
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
    end
    object cmbCommonStageNum: TComboBox
      Left = 111
      Top = 10
      Width = 178
      Height = 23
      Style = csDropDownList
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ItemHeight = 15
      ItemIndex = 0
      ParentFont = False
      TabOrder = 1
      Text = '3'
      OnClick = cmbCommonStageNumClick
      Items.Strings = (
        '3')
    end
    object Panel13: TPanel
      Left = 8
      Top = 44
      Width = 98
      Height = 18
      Alignment = taRightJustify
      BevelOuter = bvNone
      Caption = 'Crowd Sprite '
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ParentFont = False
      TabOrder = 2
    end
    object cmbCommonCrowdSprite: TComboBox
      Left = 111
      Top = 42
      Width = 178
      Height = 23
      Style = csDropDownList
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ItemHeight = 15
      ItemIndex = 0
      ParentFont = False
      TabOrder = 3
      Text = 'Brown'
      OnClick = cmbCommonCrowdSpriteClick
      Items.Strings = (
        'Brown'
        'Brown-Gray'
        'Gray'
        'Yellow'
        'Custom 1'
        'Custom 2'
        'Custom 3')
    end
    object Panel21: TPanel
      Left = 8
      Top = 76
      Width = 98
      Height = 18
      Alignment = taRightJustify
      BevelOuter = bvNone
      Caption = 'Fense '
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ParentFont = False
      TabOrder = 4
    end
    object cmbCommonFense: TComboBox
      Left = 111
      Top = 74
      Width = 178
      Height = 23
      Style = csDropDownList
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ItemHeight = 15
      ItemIndex = 1
      ParentFont = False
      TabOrder = 5
      Text = 'Custom 1'
      OnClick = cmbCommonFenseClick
      Items.Strings = (
        'None'
        'Custom 1'
        'Custom 2'
        'Custom 3')
    end
  end
  object Panel15: TPanel
    Left = 334
    Top = 13
    Width = 100
    Height = 21
    Caption = 'Top Crowd'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 2
  end
  object Panel16: TPanel
    Left = 334
    Top = 34
    Width = 300
    Height = 111
    TabOrder = 3
    object Panel17: TPanel
      Left = 8
      Top = 12
      Width = 98
      Height = 18
      Alignment = taRightJustify
      BevelOuter = bvNone
      Caption = 'No. of Stairs '
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
    end
    object cmbCrowdTopStairNum: TComboBox
      Left = 111
      Top = 10
      Width = 178
      Height = 23
      Style = csDropDownList
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ItemHeight = 15
      ItemIndex = 1
      ParentFont = False
      TabOrder = 1
      Text = '3'
      OnClick = cmbCrowdTopStairNumClick
      Items.Strings = (
        '2'
        '3'
        '4')
    end
    object Panel18: TPanel
      Left = 8
      Top = 44
      Width = 98
      Height = 18
      Alignment = taRightJustify
      BevelOuter = bvNone
      Caption = 'VIP Stage '
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ParentFont = False
      TabOrder = 2
    end
    object cmbCrowdTopVIPStage: TComboBox
      Left = 111
      Top = 42
      Width = 178
      Height = 23
      Style = csDropDownList
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ItemHeight = 15
      ItemIndex = 1
      ParentFont = False
      TabOrder = 3
      Text = 'Upper'
      OnClick = cmbCrowdTopVIPStageClick
      Items.Strings = (
        'None'
        'Upper'
        'Lower')
    end
    object Panel19: TPanel
      Left = 8
      Top = 76
      Width = 98
      Height = 18
      Alignment = taRightJustify
      BevelOuter = bvNone
      Caption = 'Lower Panel '
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ParentFont = False
      TabOrder = 4
    end
    object cmbCrowdTopLowerPanel: TComboBox
      Left = 111
      Top = 74
      Width = 178
      Height = 23
      Style = csDropDownList
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ItemHeight = 15
      ItemIndex = 0
      ParentFont = False
      TabOrder = 5
      Text = 'Original'
      OnClick = cmbCrowdTopLowerPanelClick
      Items.Strings = (
        'Original')
    end
  end
  object Panel22: TPanel
    Left = 334
    Top = 165
    Width = 100
    Height = 21
    Caption = 'Bottom Crowd'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 4
  end
  object Panel23: TPanel
    Left = 334
    Top = 186
    Width = 300
    Height = 47
    TabOrder = 5
    object Panel24: TPanel
      Left = 4
      Top = 12
      Width = 102
      Height = 18
      Alignment = taRightJustify
      BevelOuter = bvNone
      Caption = 'No. of Stairs '
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
    end
    object cmbCrowdBottomStairNum: TComboBox
      Left = 111
      Top = 10
      Width = 178
      Height = 23
      Style = csDropDownList
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ItemHeight = 15
      ItemIndex = 1
      ParentFont = False
      TabOrder = 1
      Text = '3'
      OnClick = cmbCrowdBottomStairNumClick
      Items.Strings = (
        '2'
        '3'
        '4')
    end
  end
  object Panel25: TPanel
    Left = 22
    Top = 165
    Width = 100
    Height = 21
    Caption = 'Side Crowd'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 6
  end
  object Panel26: TPanel
    Left = 22
    Top = 186
    Width = 300
    Height = 47
    TabOrder = 7
    object Panel27: TPanel
      Left = 17
      Top = 12
      Width = 89
      Height = 18
      Alignment = taRightJustify
      BevelOuter = bvNone
      Caption = 'Stand Type '
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
    end
    object cmbCrowdSideStandType: TComboBox
      Left = 111
      Top = 10
      Width = 178
      Height = 23
      Style = csDropDownList
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ItemHeight = 15
      ItemIndex = 1
      ParentFont = False
      TabOrder = 1
      Text = 'Custom 1'
      OnClick = cmbCrowdSideStandTypeClick
      Items.Strings = (
        'None'
        'Custom 1'
        'Custom 2'
        'Custom 3'
        'Custom 4'
        'Custom 5'
        'Custom 6'
        'Custom 7'
        'Custom 8'
        'Custom 9')
    end
  end
  object Panel20: TPanel
    Left = 664
    Top = 36
    Width = 98
    Height = 18
    Alignment = taRightJustify
    BevelOuter = bvNone
    Caption = 'Adboards '
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    TabOrder = 8
  end
  object cmbCrowdTopAdboardsEnabled: TComboBox
    Left = 767
    Top = 34
    Width = 90
    Height = 23
    Style = csDropDownList
    Enabled = False
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = []
    ItemHeight = 15
    ItemIndex = 0
    ParentFont = False
    TabOrder = 9
    Text = 'Disabled'
    Items.Strings = (
      'Disabled'
      'Enabled')
  end
  object PageControl1: TPageControl
    Left = 690
    Top = 70
    Width = 217
    Height = 147
    ActivePage = TabSheet3
    Enabled = False
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 10
    object TabSheet1: TTabSheet
      Caption = 'Left'
      object btnChooseAnAdboardLeft: TSpeedButton
        Left = 24
        Top = 8
        Width = 161
        Height = 22
        Caption = 'Choose an adboard'
        Enabled = False
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Consolas'
        Font.Style = []
        ParentFont = False
      end
      object Panel3: TPanel
        Left = 15
        Top = 37
        Width = 177
        Height = 65
        TabOrder = 0
        object Panel2: TPanel
          Left = 5
          Top = 10
          Width = 87
          Height = 18
          Alignment = taRightJustify
          BevelOuter = bvNone
          Caption = 'Upper Border'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Consolas'
          Font.Style = []
          ParentFont = False
          TabOrder = 0
        end
        object Panel1: TPanel
          Left = 3
          Top = 40
          Width = 89
          Height = 18
          Alignment = taRightJustify
          BevelOuter = bvNone
          Caption = 'Lower Border'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Consolas'
          Font.Style = []
          ParentFont = False
          TabOrder = 1
        end
        object cmbAdboardSetupUpperBorderColorLeft: TComboBox
          Left = 97
          Top = 8
          Width = 74
          Height = 23
          Style = csDropDownList
          Enabled = False
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Consolas'
          Font.Style = []
          ItemHeight = 15
          ItemIndex = 1
          ParentFont = False
          TabOrder = 2
          Text = 'White'
          Items.Strings = (
            'None'
            'White'
            'Black'
            'White 2'
            'Gray'
            'Blue'
            'Red')
        end
        object cmbAdboardSetupLowerBorderColorLeft: TComboBox
          Left = 97
          Top = 37
          Width = 74
          Height = 23
          Style = csDropDownList
          Enabled = False
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Consolas'
          Font.Style = []
          ItemHeight = 15
          ItemIndex = 2
          ParentFont = False
          TabOrder = 3
          Text = 'Black'
          Items.Strings = (
            'None'
            'White'
            'Black'
            'White 2'
            'Gray'
            'Blue'
            'Red')
        end
      end
    end
    object TabSheet2: TTabSheet
      Caption = 'Center'
      ImageIndex = 1
      object btnChooseAnAdboardCenter: TSpeedButton
        Left = 24
        Top = 8
        Width = 161
        Height = 22
        Caption = 'Choose an adboard'
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Consolas'
        Font.Style = []
        ParentFont = False
      end
      object Panel4: TPanel
        Left = 15
        Top = 37
        Width = 178
        Height = 68
        TabOrder = 0
        object Panel5: TPanel
          Left = 5
          Top = 10
          Width = 87
          Height = 18
          Alignment = taRightJustify
          BevelOuter = bvNone
          Caption = 'Upper Border'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Consolas'
          Font.Style = []
          ParentFont = False
          TabOrder = 0
        end
        object Panel7: TPanel
          Left = 3
          Top = 40
          Width = 89
          Height = 18
          Alignment = taRightJustify
          BevelOuter = bvNone
          Caption = 'Lower Border'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Consolas'
          Font.Style = []
          ParentFont = False
          TabOrder = 1
        end
        object cmbAdboardSetupUpperBorderColorCenter: TComboBox
          Left = 97
          Top = 8
          Width = 74
          Height = 23
          Style = csDropDownList
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Consolas'
          Font.Style = []
          ItemHeight = 15
          ItemIndex = 1
          ParentFont = False
          TabOrder = 2
          Text = 'White'
          Items.Strings = (
            'None'
            'White'
            'Black'
            'White 2'
            'Gray'
            'Blue'
            'Red')
        end
        object cmbAdboardSetupLowerBorderColorCenter: TComboBox
          Left = 97
          Top = 37
          Width = 74
          Height = 23
          Style = csDropDownList
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Consolas'
          Font.Style = []
          ItemHeight = 15
          ItemIndex = 2
          ParentFont = False
          TabOrder = 3
          Text = 'Black'
          Items.Strings = (
            'None'
            'White'
            'Black'
            'White 2'
            'Gray'
            'Blue'
            'Red')
        end
      end
    end
    object TabSheet3: TTabSheet
      Caption = 'Right'
      ImageIndex = 2
      object btnChooseAnAdboardRight: TSpeedButton
        Left = 24
        Top = 8
        Width = 161
        Height = 22
        Caption = 'Choose an adboard'
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Consolas'
        Font.Style = []
        ParentFont = False
      end
      object Panel8: TPanel
        Left = 15
        Top = 37
        Width = 178
        Height = 68
        TabOrder = 0
        object Panel9: TPanel
          Left = 5
          Top = 10
          Width = 87
          Height = 18
          Alignment = taRightJustify
          BevelOuter = bvNone
          Caption = 'Upper Border'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Consolas'
          Font.Style = []
          ParentFont = False
          TabOrder = 0
        end
        object Panel10: TPanel
          Left = 3
          Top = 40
          Width = 89
          Height = 18
          Alignment = taRightJustify
          BevelOuter = bvNone
          Caption = 'Lower Border'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Consolas'
          Font.Style = []
          ParentFont = False
          TabOrder = 1
        end
        object cmbAdboardSetupUpperBorderColorRight: TComboBox
          Left = 97
          Top = 8
          Width = 74
          Height = 23
          Style = csDropDownList
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Consolas'
          Font.Style = []
          ItemHeight = 15
          ItemIndex = 1
          ParentFont = False
          TabOrder = 2
          Text = 'White'
          Items.Strings = (
            'None'
            'White'
            'Black'
            'White 2'
            'Gray'
            'Blue'
            'Red')
        end
        object cmbAdboardSetupLowerBorderColorRight: TComboBox
          Left = 97
          Top = 37
          Width = 74
          Height = 23
          Style = csDropDownList
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Consolas'
          Font.Style = []
          ItemHeight = 15
          ItemIndex = 2
          ParentFont = False
          TabOrder = 3
          Text = 'Black'
          Items.Strings = (
            'None'
            'White'
            'Black'
            'White 2'
            'Gray'
            'Blue'
            'Red')
        end
      end
    end
  end
  object fileTemp: TFileListBox
    Left = 688
    Top = 224
    Width = 89
    Height = 57
    ItemHeight = 15
    TabOrder = 11
  end
end
