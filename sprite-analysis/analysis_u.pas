unit analysis_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms, Types,
  Dialogs, ExtCtrls, StdCtrls, ComCtrls, GR32_Image, GR32, GR32_Layers, GR32_Resamplers, FileCtrl, Buttons,
  Menus, ShellAPI, Registry, ImgList, CheckLst, wait_u, random_pitch_generator_u,
  AppEvnts, sprite_encoder_u, System.ImageList, util_u; //, System.ImageList;

const
  MAX_PITCH_LAYER  = 32;
  MAX_PITCH        = 6;
  MAX_POSITION     = 7;
  MAX_SECTION      = 3;

  DIR_HORIZONTAL  = 0;
  DIR_SIDE_LEFT   = 1;
  DIR_SIDE_RIGHT  = 2;

  COL_GREEN        = 0;
  COL_GRAY         = 1;
  COL_BLUE         = 2;
  COL_RED          = 3;

  MAX_TUTORIAL     = 32;

type
  // https://wiki.freepascal.org/Pascal_for_C_users

  TRGB = record
    r, g, b : integer;
  end;

  TLayerSelectorSetup = record
    _x, _y, _w, _h : integer;
    plsId : integer;
    plsSubFolder : string;
  end;

  TVirtualTabControl = class
  public
    tabs : array[0..5] of TPanel;
  public
    procedure init(frm : TForm; p0, p1, p2, p3, p4, p5 : TPanel);
    procedure selectTab(p : integer);
    procedure close;

    procedure setVisible(f : boolean);
  end;

  TMapping = packed record
    b1, b2, b3, b4 : byte;
  end;

  TPitchBitmapItem = packed record
    bit_array : array[0..15, 0..15] of byte;
  end;

  TPitchBitmapsItem = packed record
    bit_map : array[0..54, 0..41] of TPitchBitmapItem;
  end;

  TMousePanning = record
    oldMousePos : TPoint;
    mouseDragging : boolean;
  end;

  TPitchLayerSetup = record
    folder    : string;
    subFolder : string;
    selectedFile : string;
    randomOption : string;
  end;

  TSpriteSheetSetupAmiga = record
    folder : string;
    subFolder : string;

    selectedFile : string;
  end;

  TFourBytes = record
    b1, b2, b3, b4 : byte;
  end;
  TBlk = record
    cell_16x16 : array[0..15, 0..15] of byte;
  end;
  TDat = record
    cell_55x42 : array[0..54, 0..41] of TBlk;
  end;

  TAdboardSetup = record
    // source
    srcBmpFilename : string;
    srcX, srcY : integer;

    // target
    tarX, tarY : integer;
    offsetX, offsetY : integer;

    // colors
    textColor        : integer;
    backgroundColor  : integer;
    upperBorderColor : integer;
    lowerBorderColor : integer;
    shadowColor      : integer;
  end;

  TAdboardCharSetup = record
    no : integer;
    ch : string;
    width : integer;
    height : integer;
    xPos : integer;
    yPos : integer;
  end;

  { TProject }
  TProject = class
  public
    enableRevolvingAdboards, enableCornerFlags, improvedPitchPalette,
    recreateSpriteFiles, runSWOS : integer;

    projectName      : string;

    spriteSheetFiles    : array of string;
    spriteSheetFilesCnt : integer;

    spriteSheetFilesAmiga    : array of string;
    spriteSheetFilesCntAmiga : integer;

    pitchLayerFiles     : array[0..MAX_PITCH - 1] of array[0..MAX_PITCH_LAYER - 1] of string;
    pitchLayerFilesCnt  : integer;

    compressName : string;

    //notes : array[0..MAX_PITCH - 1] of array[0..MAX_PITCH_LAYER - 1] of TStringList;
    //notesCnt : array[0..MAX_PITCH - 1] of array[0..MAX_PITCH_LAYER - 1] of integer;

  public
    procedure setProjectName(pName : string);

    procedure alloc;
    procedure init;
    procedure close;

    procedure load;
    procedure save;

    procedure putToUI;
    procedure getFromUI;

    procedure loadLatestProjectName;
    procedure saveLatestProjectName;
    procedure setCaption;

    procedure exportProject;
  end;

  TPitchEncoder = class
  public
    bmpRender : TBitmap;
  public
    procedure init;
    procedure close;

    procedure reset;
    procedure clear;
    procedure render(lIdx : integer; pls : TPitchLayerSetup);
    procedure renderMute(pIdx, lIdx : integer; pls : TPitchLayerSetup);

    procedure putFlags;
  end;

  // adboard creation: .ads -> .bmp
  TAdboardEncoder = class
  public
    // for each adboard
    adboardSetups : array[0..2] of TAdboardSetup;
    currentAdboard : integer;
    workAdboard : integer;

    // interface
    pitchLayerSetup : TPitchLayerSetup;
    outX, outY : integer;
  public
    procedure init;
    procedure close;

    procedure setup(pls : TPitchLayerSetup);

    procedure initData;
    procedure load;
    procedure save;

    procedure draw;

    procedure setToUI;
    procedure getFromUI;
    procedure move(dx, dy : integer);
    procedure moveReset;

    procedure makeRandomOld;
    procedure makeRandom;

    procedure randomizeAdboardsSub(pls: TPitchLayerSetup; idx : integer; chk: boolean);
    procedure randomizeRevolvingAdboardsSub(pIdx, lIdx: integer; chk: boolean);

  private
    procedure drawPixel(bmp : TBitmap; x, y : integer; rgbc : TRGBTriple);
    procedure drawLine(bmp : TBitmap; x1, y1, x2, y2 : integer; rgbc : TRGBTriple);
    procedure drawRect(bmp : TBitmap; x1, y1, x2, y2 : integer; rgbc : TRGBTriple);
    procedure drawFillRect(bmp : TBitmap; x1, y1, x2, y2 : integer; rgbc : TRGBTriple);

    procedure drawUpperBorder(bmp : TBitmap; pls : TPitchLayerSetup);
    procedure drawLowerBorder(bmp : TBitmap; pls : TPitchLayerSetup);
    procedure drawShadow(bmp : TBitmap; pls : TPitchLayerSetup);
    procedure drawText(bmp : TBitmap; pls : TPitchLayerSetup);
    procedure drawBackground(bmp : TBitmap; pls : TPitchLayerSetup);

    function getUpperBorderColor : TRGBTriple;
    function getLowerBorderColor : TRGBTriple;
    function getShadowColor1 : TRGBTriple;
    function getShadowColor2 : TRGBTriple;
    function getShadowColor1Func(idx : integer) : TRGBTriple;
    function getShadowColor2Func(idx : integer) : TRGBTriple;
    function getTextColor : TRGBTriple;
    function getBackgroundColor : TRGBTriple;
    function getBorderColor(idx : integer) : TRGBTriple;

    procedure bitBltRotate(dBmp : TBitmap; dx, dy, w, h : integer; sBmp : TBitmap; sx, sy : integer; angle : integer);
    procedure transparentBltRotate(dBmp : TBitmap; dx, dy, w, h : integer; sBmp : TBitmap; sx, sy : integer; r, g, b : integer; angle : integer);

    function getWidth(pls : TPitchLayerSetup) : integer;
    function getHeight(pls : TPitchLayerSetup) : integer;
    function getAngle(pls : TPitchLayerSetup) : integer;
  end;

  TAdboardGenerator = class
  public
    adboardCharSetup : array[0..255] of TAdboardCharSetup;
    adboardCharSetupCnt : integer;
    adboardText : array of string;
    adboardTextCnt : integer;

    charSetupHeader : string;
    outFnHeader : string;
  public
    procedure loadAdboardText(fn : string);
    procedure loadAdboardCharSetup(fn : string);
    procedure generate(fnHeader : string);

    function getAdboardCharSetup(ch : string) : TAdboardCharSetup;
  end;

  TRandomAdboardPool = class
  public
    adboardBmpFiles : array of string;
    adboardBmpFilesCnt : integer;
    adboardPoolSetup : array of TAdboardSetup;
    adboardPoolSetupCnt : integer;
  public
    procedure init;
    procedure close;
    procedure makeAdboardPoolSetup;
  end;

  TPaletteChanger = class
  public
    pitchPalettes : array[0..6] of TMaxLogPalette;
  public
    procedure load;
    procedure setPalette(bmp : TBitmap; idx : integer);
  end;

  TShadowEncoder = class
  private
    pitchPalette : TMaxLogPalette;
    function searchPalNo(c: integer): integer;
    function getColor(p: integer): integer;
    procedure loadPalette;
  public
    procedure draw(bmp : TBitmap; pls : TPitchLayerSetup);
    procedure drawQuick(bmp : TBitmap; pls : TPitchLayerSetup);
  end;

  TPitchDatBlkEncoder = class
  private
    // Variables for bitmap
    pixels_buffer : array[0..879, 0..671] of byte;
    pitch_dat_blk : TDat;

    // Variables for pitch.dat and pitch.blk
    pitch_dat         : array[0..54, 0..41] of TFourBytes;
    pitch_dat_integer : array[0..54, 0..41] of integer;
    pitch_blk : array of TBlk;
    pitch_blk_num : integer;

    pitchPalette : TMaxLogPalette;

    procedure loadPalette;
    function isSameBlk(za, zb: TBlk): boolean;    
    function pitchMatrixProcessing(zj, zi: integer): integer;
    procedure copySpriteFiles;
  public
    procedure make(bmp : TBitmap; pIdx : integer; testMode : boolean);
    procedure makePitch(bmp : TBitmap; pIdx : integer; testMode : boolean);
    procedure makeGoalNet(bmp : TBitmap);
    procedure enableRevolvingAdboards;
    procedure disableCornerFlags;
    procedure createRevolvingAdboardsLayerFile;
  end;

  TGlobalOptions = class
  public
    appName : string;
    appVer  : string;

    programName : string;
    gridSpacing : integer;
    gridSnap : integer;
    editMode : integer;
    openFolderAfter : integer;
    monitorID : integer;
    maximizeWindow : integer;
  public
    procedure getFromUI;
    procedure putToUI;
    procedure load;
    procedure save;

    procedure setUsentiOptions(mode : string; sss : TSpriteSheetSetup);
    procedure setGIMPOptions(mode : string; sss : TSpriteSheetSetup);
  end;

  TShadowMaker = class
  public
    shadowColor : integer;
    enabled : boolean;

    // interface
    pitchLayerSetup : TPitchLayerSetup;
  public
    procedure setup(pls : TPitchLayerSetup);
    procedure initData;
    procedure load;  // load from .sdc (sdc = ShaDow Color)
    procedure save(lIdx : integer; uiUpdate : boolean);  // save to .sdc
    procedure saveMute(pIdx, lIdx : integer; uiUpdate : boolean);  // save to .sdc

    procedure shadowBlt(pls : TPitchLayerSetup; tarBmp, srcBmp : TBitmap);
    procedure setToUI;
    procedure getFromUI;

    function layerCheck(pls : TPitchLayerSetup) : boolean;
    function layerCheckForAdjustColor(pls : TPitchLayerSetup) : boolean;
    procedure replaceShadowColorInBitmap(var Bitmap : TBitmap; pIdx : integer);
    procedure adjustColor;
  end;

  TSpriteEncoderAmiga = class
  public
    pitch_matrix_byte : array[0..54, 0..41] of integer;
    pitch_matrix : array[0..54, 0..41] of TMapping;
    pitch_bitmap : TPitchBitmapsItem;
    pitch_sprite : array of TPitchBitmapItem;
    pitch_sprite_cnt : integer;

    input_pixel : array[0..15] of byte;
    output_byte : array[0..7] of byte;
    proc_bin : string;

    w, w2, w8, wb, h : integer;
    //, sizePixel, sizeBitmap : integer;
    buffer : array of array of byte;
  public
    procedure makeRaw(sss : TSpriteSheetSetupAmiga);
    procedure makeMap(bmp : TBitmap; pIdx : integer; testMode : boolean);

    function dec2bin(DEC : LONGINT; len : integer): string;
    function bin2dec(BIN : string): LONGINT;

    function pitchMatrixProcessing(zj, zi: integer): integer;
    function isSameMatrix(za : TPitchBitmapItem; zb : TPitchBitmapItem) : boolean;
    procedure makeWord;

    procedure rncPack(fn : string);

    procedure getPixelsFromBmp(fn : string);
  end;

  TAmigaPaletteConverter = class
  private
    pal256 : TMaxLogPalette;
    pal16 : TMaxLogPalette;
    convTable : array[0..255] of integer;
    convTableCreated : boolean;
  public
    procedure init;
    procedure close;

    procedure loadPalette;
    function getDistance(p1, p2 : tagPALETTEENTRY) : integer;
    function getNearestPal(i : integer) : integer;
    function searchPal256Index(c : integer): integer;
    function searchPal256IndexRGB(r, g, b : integer): integer;

    procedure convertOld1(bmp256 : TBitmap32; bmp16 : TBitmap32);
    procedure convertOld2(bmp16 : TBitmap32);
    procedure convert(bmp16 : TBitmap32);
  end;

  TProgressStatus = class
  private
    frm : TfrmWait;
  public
    procedure init;
    procedure setPosition(lbl : string; c : integer; tot : integer);
    procedure close;
  end;

  TCrowdCommonSetup = record
    stageNum, crowdSprite : integer;
   	fense : integer;
  end;

  TCrowdTopSetup = record
    stairNum, vipStage, lowerPanel : integer;
    adboardsEnabled : integer;
    adboardSetups : array[0..2] of TAdboardSetup;
  end;

  TCrowdBottomSetup = record
    stairNum : integer;
  end;

  TCrowdSideSetup = record
    standType : integer;
  end;

  TCrowdMaker = class
  public
    pitchLayerSetup : TPitchLayerSetup;

    commonSetup : TCrowdCommonSetup;
    topSetup    : TCrowdTopSetup;
    bottomSetup : TCrowdBottomSetup;
    sideSetup   : TCrowdSideSetup;
  public
    procedure initData;

    procedure save;
    procedure load;
    procedure make;

    procedure getFromUI;
    procedure blt(bmpTar, bmpSrc : TBitmap; row, col, arrIdx : integer);
  end;

  TAdboardsSelectorOnPitch = class
  public
    adboardsPosInfo : array[0..7] of TAdboardEncoder; 
    scaleFactor : single;
    imgView : TImgView32;
    shapeCursor : TShape;
    timer : TTimer;

    selectedLayerIndex : integer;
    selectedAdboardIndex : integer;
    selectedOtherLayerIndex : integer;
    selectedOtherLayerSubFolder : string;

    colorArray : array[0..11] of TRGBTriple;
    cnt : integer;

    //
    layerSelectorSetup : array[0..19] of TLayerSelectorSetup;
    layerSelectorSetupCnt : integer;
  public
    procedure init;
    procedure setup(sFactor : single; cmb : TCombobox; img : TImgView32; shape : TShape; tim : TTimer; pIdx : integer);
    procedure close;

    procedure getAdboard(cx, cy : integer);
    procedure animateCursor;
  end;

  TTutorialItem = record
    group : string;
    name : string;
    page1, page2 : integer;
    totPages : integer;
    curPage : integer;
  end;

  TTutorial = class
  public
    tutorials : array[0..MAX_TUTORIAL - 1] of TTutorialItem;
    tutorialsCnt : integer;

    totPages : integer;
    curTutorial : integer;
  public
    procedure setInit(_group, _name : string; _pages : integer);
    procedure init;
    procedure show(cur : integer);
    procedure moveRight(cur : integer);
    procedure moveLeft(cur : integer);
  end;

  TNote = class
  public
    curNote : integer;
  public
    procedure load;
    procedure save;
  end;

  { TfrmMain }
  TfrmMain = class(TForm)
    pageMain: TPageControl;
    tabDefaultSprites: TTabSheet;
    tabSprites: TTabSheet;
    tabPitches: TTabSheet;
    menuMain: TMainMenu;
    mnuProject: TMenuItem;
    mnuCreate: TMenuItem;
    mnuProjectManagement: TMenuItem;
    mnuQuit: TMenuItem;
    mnuCreateSpritesDatFiles: TMenuItem;
    mnuOption: TMenuItem;
    mnuPixelEditorProgram: TMenuItem;
    mnuHelp: TMenuItem;
    mnuAbout: TMenuItem;
    mnuCreateCurrentPitchDatBlkFiles: TMenuItem;
    fileTemp: TFileListBox;
    tabDebug: TTabSheet;
    memDebug: TMemo;
    imgDebug: TImage;
    btnTest0: TButton;
    btnTest1: TButton;
    edtSprIdx: TEdit;
    Button6: TButton;
    mnuUsenti: TMenuItem;
    mnuGIMP: TMenuItem;
    SpeedButton1: TSpeedButton;
    SpeedButton2: TSpeedButton;
    N1: TMenuItem;
    mnuCreateAndPublish: TMenuItem;
    mnuOpenOutputFolder: TMenuItem;
    mnuSaveProjectFile: TMenuItem;
    N2: TMenuItem;
    Manual1: TMenuItem;
    Button1: TButton;
    tabTemp: TTabSheet;
    panSpriteLeft: TPanel;
    Panel8: TPanel;
    Panel11: TPanel;
    Panel2: TPanel;
    lvwSpriteSheetSetup: TListView;
    Panel12: TPanel;
    btnCreateSpriteDatFiles: TSpeedButton;
    Panel9: TPanel;
    Panel13: TPanel;
    panSpriteSheetFiles: TPanel;
    fileSSList0: TFileListBox;
    fileSSList: TListBox;
    Panel14: TPanel;
    btnNew: TSpeedButton;
    btnRename: TSpeedButton;
    btnSaveAs: TSpeedButton;
    btnDelete: TSpeedButton;
    btnConvert: TSpeedButton;
    btnOpenFolder: TSpeedButton;
    btnRefresh: TSpeedButton;
    btnEdit: TSpeedButton;
    panSpriteRight: TPanel;
    Panel3: TPanel;
    Panel10: TPanel;
    Label1: TLabel;
    cmbSpriteSheetPreviewScaleFactor: TComboBox;
    imgSpriteSheetPreviewCopy: TImgView32;
    panPitchesLeft: TPanel;
    panPitchesLeft_1: TPanel;
    panPitches_Left3: TPanel;
    panPitches_Left4: TPanel;
    Panel6: TPanel;
    chkEnableRevolvingAdboards: TCheckBox;
    chkEnableExtendedGoalNet: TCheckBox;
    chkEnableCornerFlags: TCheckBox;
    chkImprovedPitchPalette: TCheckBox;
    panPitches_Left5: TPanel;
    panPitches_Left6: TPanel;
    panPitches_Left7: TPanel;
    cmbPitchNo: TComboBox;
    lvwPitchLayerSetup: TListView;
    panPitchesLeft_2: TPanel;
    panPitchesLeft_8: TPanel;
    panPitchesLeft_10: TPanel;
    btnNewPL: TSpeedButton;
    btnRenamePL: TSpeedButton;
    btnSaveAsPL: TSpeedButton;
    btnDeletePL: TSpeedButton;
    btnEditPL: TSpeedButton;
    btnRefreshPL: TSpeedButton;
    btnOpenFolderPL: TSpeedButton;
    btnRedrawPL: TSpeedButton;
    panPitchesLeft_9: TPanel;
    panPitchLayerFiles: TPanel;
    filePLList0: TFileListBox;
    filePLList: TListBox;
    panPitchesRight: TPanel;
    pagePitchesPreview: TPageControl;
    tabLayerPreview: TTabSheet;
    imgLayerPreview: TImgView32;
    tabPitchPreview: TTabSheet;
    imgPitchPreview: TImgView32;
    panPitchesRight_1: TPanel;
    panPitchesRight_2: TPanel;
    Panel4: TPanel;
    panPitchesRight_4: TPanel;
    panMaxTiles: TPanel;
    panPitchesRight_3: TPanel;
    cmbPreviewPitchType: TComboBox;
    panPitchType: TPanel;
    cmbPreviewPitchScaleFactor: TComboBox;
    panDefaultSpritesLeft: TPanel;
    panDefaultSpritesLeft_2: TPanel;
    btnCreateSpriteSheet: TSpeedButton;
    btnCreateAllSpriteSheet: TSpeedButton;
    panDefaultSpritesLeft_3: TPanel;
    lvwSpriteSheetSetupDefault: TListView;
    panDefaultSpritesRight: TPanel;
    imgSpriteSheetPreview: TImgView32;
    Panel1: TPanel;
    Panel5: TPanel;
    Panel7: TPanel;
    Panel15: TPanel;
    Panel17: TPanel;
    cmbPreviewLayerScaleFactor: TComboBox;
    imlTabs: TImageList;
    mnuPixeleditorGridspacing: TMenuItem;
    mnuGridSpacingOn: TMenuItem;
    mnuGridSpacingOff: TMenuItem;
    Pixeledito1: TMenuItem;
    mnuGridSnap: TMenuItem;
    mnuGridSnapOn: TMenuItem;
    mnuGridSnapOff: TMenuItem;
    panCheckTiles: TPanel;
    btnCheckTiles: TSpeedButton;
    SpeedButton3: TSpeedButton;
    imgDebugNew: TImgView32;
    tabSpritesAmiga: TTabSheet;
    Panel18: TPanel;
    Panel19: TPanel;
    Panel20: TPanel;
    Panel21: TPanel;
    lvwSpriteSheetSetupAmiga: TListView;
    Panel22: TPanel;
    btnCreateSpriteDatFilesAmiga: TSpeedButton;
    Panel23: TPanel;
    Panel24: TPanel;
    panSpriteSheetFilesAmiga: TPanel;
    fileSSList0Amiga: TFileListBox;
    fileSSListAmiga: TListBox;
    Panel26: TPanel;
    btnNewAmiga: TSpeedButton;
    btnRenameAmiga: TSpeedButton;
    btnSaveAsAmiga: TSpeedButton;
    btnDeleteAmiga: TSpeedButton;
    btnConvertAmiga: TSpeedButton;
    btnOpenFolderAmiga: TSpeedButton;
    btnRefreshAmiga: TSpeedButton;
    btnEditAmiga: TSpeedButton;
    Panel27: TPanel;
    Panel28: TPanel;
    Panel29: TPanel;
    Label3: TLabel;
    cmbSpriteSheetPreviewScaleFactorAmiga: TComboBox;
    imgSpriteSheetPreviewAmiga: TImgView32;
    Button2: TButton;
    tabPitchPreviewAmiga: TTabSheet;
    Panel25: TPanel;
    Panel30: TPanel;
    Panel31: TPanel;
    cmbPreviewPitchScaleFactorAmiga: TComboBox;
    Panel32: TPanel;
    panMaxTilesAmiga: TPanel;
    Panel34: TPanel;
    ComboBox2: TComboBox;
    Panel35: TPanel;
    Panel36: TPanel;
    btnCheckTilesAmiga: TSpeedButton;
    imgPitchPreviewAmiga: TImgView32;
    Editmode1: TMenuItem;
    mnuEditModeSWOS2020: TMenuItem;
    mnuEditModeAmigaSWOS: TMenuItem;
    SpeedButton5: TSpeedButton;
    SpeedButton6: TSpeedButton;
    mnuOpenOutputFolderAfter: TMenuItem;
    N3: TMenuItem;
    mnuDisplayMonitor: TMenuItem;
    mnu1st: TMenuItem;
    mnu2nd: TMenuItem;
    mnuMaximizeWindow: TMenuItem;
    chkShowTileInfo: TCheckBox;
    chkShowTileInfoAmiga: TCheckBox;
    mnuRandomPitchGenerator: TMenuItem;
    btnBrowsePitches: TSpeedButton;
    GroupBox2: TGroupBox;
    btnCreateAndTest: TSpeedButton;
    chkRecreateSpriteFiles: TCheckBox;
    chkRunSWOS: TCheckBox;
    Creditsofadboardscreators1: TMenuItem;
    timMain: TTimer;
    panHideFilePLList: TPanel;
    panHideFilePLList1: TPanel;
    lblHideFilePLList: TLabel;
    panPitch1: TPanel;
    panPitch2: TPanel;
    panPitch3: TPanel;
    panPitch4: TPanel;
    panPitch5: TPanel;
    Panel33: TPanel;
    btnBrowse2: TSpeedButton;
    panPitch6: TPanel;
    btnRevAdsSetup: TSpeedButton;
    mnuEditModePCDOS: TMenuItem;
    N4: TMenuItem;
    N5: TMenuItem;
    mnuSetSWOSDirectories: TMenuItem;
    mnuSWOS20201Dir: TMenuItem;
    mnuPCDOSDir: TMenuItem;
    mnuAmigaSWOSDir: TMenuItem;
    timAnimation: TTimer;
    imgAdboard1: TImage;
    imgAdboard2: TImage;
    imgAdboard3: TImage;
    btnSetAdboardsLayout: TSpeedButton;
    ApplicationEvents1: TApplicationEvents;
    shpPitchPreview: TShape;
    timPitchPreview: TTimer;
    Button3: TButton;
    pagePitchLayerOptions: TPageControl;
    tabAdboardsSetup: TTabSheet;
    btnAdboardSetupSet0: TSpeedButton;
    btnAdboardSetupSet2: TSpeedButton;
    btnAdboardSetupSet1: TSpeedButton;
    btnAdboardSetupOption2: TSpeedButton;
    btnAdboardSetupOption0: TSpeedButton;
    btnAdboardSetupOption1: TSpeedButton;
    btnRandomizeCurrentAdboard: TSpeedButton;
    btnRandomizeAdboards: TSpeedButton;
    tabNoOptions: TTabSheet;
    Label2: TLabel;
    tabShadowColorOption: TTabSheet;
    btnAdjustColor: TSpeedButton;
    Panel16: TPanel;
    cmbShadowColor: TComboBox;
    imgLayout: TImage32;
    chkAdboardsNormal: TCheckBox;
    chkAdboardsTop: TCheckBox;
    chkAdboardsLeftTop: TCheckBox;
    chkAdboardsRightTop: TCheckBox;
    chkAdboardsLeftBottom: TCheckBox;
    chkAdboardsRightBottom: TCheckBox;
    chkAdboardsBottom: TCheckBox;
    chkAdboardsBottom2: TCheckBox;
    GroupBox1: TGroupBox;
    btnSetDefault: TSpeedButton;
    btnSetTopBottom1: TSpeedButton;
    btnSetTopBottom2: TSpeedButton;
    btnSet4Way1: TSpeedButton;
    btnSet4Way2: TSpeedButton;
    GroupBox3: TGroupBox;
    btnSetLayout: TSpeedButton;
    popAdboardsOption: TPopupMenu;
    mnuSelectAnAdboard: TMenuItem;
    mnuSetOptions: TMenuItem;
    mnuRandomizeCurrentAdboardsGroup: TMenuItem;
    N6: TMenuItem;
    mnuAdjustColor: TMenuItem;
    mnuAdjustColorAll: TMenuItem;
    popOtherLayerOption: TPopupMenu;
    mnuAdjustShadowColor: TMenuItem;
    mnuCreateAndPublishToGamelauncher: TMenuItem;
    N7: TMenuItem;
    N1X1: TMenuItem;
    Zoom2X1: TMenuItem;
    Zoom3X1: TMenuItem;
    Zoom4X1: TMenuItem;
    Zoom5X1: TMenuItem;
    lvwPitchLayerSetupVirtual: TListView;
    mnuRunCrowdCreator: TMenuItem;
    tabTutorial: TTabSheet;
    imgTutorial: TImgView32;
    panTutorialPageMoveBG: TPanel;
    Introduction1: TMenuItem;
    BasicConcept1: TMenuItem;
    GeneralProgramInformation1: TMenuItem;
    UserInterface1: TMenuItem;
    ProgramScreenLayoutandButtons1: TMenuItem;
    PulldownMenu1: TMenuItem;
    PitchComponentCreation1: TMenuItem;
    pattern11: TMenuItem;
    pattern21: TMenuItem;
    pitchlines1: TMenuItem;
    outer11: TMenuItem;
    outer21: TMenuItem;
    adboards1: TMenuItem;
    benches1: TMenuItem;
    coachinglines1: TMenuItem;
    benchstaffs1: TMenuItem;
    goalnet1: TMenuItem;
    crowd1: TMenuItem;
    staffstop1: TMenuItem;
    staffsbottom1: TMenuItem;
    roof1: TMenuItem;
    additional1: TMenuItem;
    shadow1: TMenuItem;
    ComponentPixelEditing1: TMenuItem;
    EditingwithUsenti1: TMenuItem;
    EditingwithGIMP1: TMenuItem;
    tabNote: TTabSheet;
    panTutorialPageMoveInfo: TPanel;
    btnTutorialLeft: TSpeedButton;
    btnTutorialRight: TSpeedButton;
    pattern31: TMenuItem;
    btnSpriteCreationTest: TButton;
    memNote: TMemo;
    mnuPhotoshop: TMenuItem;
    timAutoPitch1Button: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure lvwSpriteSheetSetupDefaultDblClick(Sender: TObject);
    procedure btnTest0Click(Sender: TObject);
    procedure btnTest1Click(Sender: TObject);
    procedure Button6Click(Sender: TObject);
    procedure lvwSpriteSheetSetupDefaultData(Sender: TObject; Item: TListItem);
    procedure lvwSpriteSheetSetupData(Sender: TObject;
      Item: TListItem);
    procedure btnCreateSpriteSheetClick(Sender: TObject);
    procedure btnCreateAllSpriteSheetClick(Sender: TObject);
    procedure lvwSpriteSheetSetupExit(Sender: TObject);
    procedure mnuQuitClick(Sender: TObject);
    procedure fileSSList0Click(Sender: TObject);
    procedure btnNewClick(Sender: TObject);
    procedure lvwSpriteSheetSetupClick(Sender: TObject);
    procedure btnConvertClick(Sender: TObject);
    procedure btnEditClick(Sender: TObject);
    procedure fileSSListClick(Sender: TObject);
    procedure lvwSpriteSheetSetupCustomDrawItem(
      Sender: TCustomListView; Item: TListItem; State: TCustomDrawState;
      var DefaultDraw: Boolean);
    procedure btnRenameClick(Sender: TObject);
    procedure btnSaveAsClick(Sender: TObject);
    procedure btnDeleteClick(Sender: TObject);
    procedure btnRefreshClick(Sender: TObject);
    procedure btnOpenFolderClick(Sender: TObject);
    procedure lvwSpriteSheetSetupKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure btnEditRevAdboardClick(Sender: TObject);
    procedure btnEditGoalNetClick(Sender: TObject);
    procedure btnEdtCornerFlagsClick(Sender: TObject);
    procedure lvwPitchLayerSetupData(Sender: TObject; Item: TListItem);
    procedure cmbPitchNoClick(Sender: TObject);
    procedure lvwPitchLayerSetupClick(Sender: TObject);
    procedure filePLListClick(Sender: TObject);
    procedure lvwPitchLayerSetupExit(Sender: TObject);
    procedure lvwPitchLayerSetupCustomDrawItem(Sender: TCustomListView;
      Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure lvwPitchLayerSetupKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure btnNewPLClick(Sender: TObject);
    procedure btnRenamePLClick(Sender: TObject);
    procedure btnSaveAsPLClick(Sender: TObject);
    procedure btnDeletePLClick(Sender: TObject);
    procedure btnEditPLClick(Sender: TObject);
    procedure btnRefreshPLClick(Sender: TObject);
    procedure btnOpenFolderPLClick(Sender: TObject);
    procedure tabPitchesEnter(Sender: TObject);
    procedure tabSpritesEnter(Sender: TObject);
    procedure cmbSpriteSheetPreviewScaleFactorClick(Sender: TObject);
    procedure cmbPreviewLayerScaleFactorClick(Sender: TObject);
    procedure tabLayerPreviewShow(Sender: TObject);
    procedure tabPitchPreviewShow(Sender: TObject);
    procedure cmbPreviewPitchScaleFactorClick(Sender: TObject);
    procedure imgPitchPreviewMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
      Layer: TCustomLayer);
    procedure imgPitchPreviewMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer; Layer: TCustomLayer);
    procedure imgPitchPreviewMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgLayerPreviewMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
      Layer: TCustomLayer);
    procedure imgLayerPreviewMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer; Layer: TCustomLayer);
    procedure imgLayerPreviewMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure chkEnableCornerFlagsClick(Sender: TObject);
    procedure imgSpriteSheetPreviewCopyMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
      Layer: TCustomLayer);
    procedure imgSpriteSheetPreviewCopyMouseMove(Sender: TObject;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgSpriteSheetPreviewCopyMouseUp(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
      Layer: TCustomLayer);
    procedure cmbAdboardSetupColorsGroupClick(Sender: TObject);
    procedure cmbAdboardSetupColorShadowChange(Sender: TObject);
    procedure cmbAdboardSetupColorUpperBorderChange(Sender: TObject);
    procedure cmbAdboardSetupColorLowerBorderChange(Sender: TObject);
    procedure btnAdboardSetupSet0Click(Sender: TObject);
    procedure btnAdboardSetupSet2Click(Sender: TObject);
    procedure btnAdboardSetupSet1Click(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure btnAdboardSetupOption0Click(Sender: TObject);
    procedure btnAdboardSetupOption1Click(Sender: TObject);
    procedure btnAdboardSetupOption2Click(Sender: TObject);
    procedure SpeedButton2Click(Sender: TObject);
    procedure cmbPreviewPitchTypeClick(Sender: TObject);
    procedure btnRedrawPLClick(Sender: TObject);
    procedure btnRandomizeAdboardsClick(Sender: TObject);
    procedure btnDrawShadowEffectClick(Sender: TObject);
    procedure btnCreateAndTestClick(Sender: TObject);
    procedure btnCreateSpriteDatFilesClick(Sender: TObject);
    procedure mnuCreateSpritesDatFilesClick(Sender: TObject);
    procedure mnuCreateCurrentPitchDatBlkFilesClick(Sender: TObject);
    procedure mnuProjectManagementClick(Sender: TObject);
    procedure mnuSaveProjectFileClick(Sender: TObject);
    procedure mnuCreateAndPublishClick(Sender: TObject);
    procedure mnuOpenOutputFolderClick(Sender: TObject);
    procedure chkImprovedPitchPaletteClick(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure mnuUsentiClick(Sender: TObject);
    procedure mnuGIMPClick(Sender: TObject);
    procedure mnuGridSpacingOnClick(Sender: TObject);
    procedure mnuGridSpacingOffClick(Sender: TObject);
    procedure mnuGridSnapOnClick(Sender: TObject);
    procedure mnuGridSnapOffClick(Sender: TObject);
    procedure btnResetAdboardsClick(Sender: TObject);
    procedure btnAddAllAdboardsClick(Sender: TObject);
    procedure btnCheckTilesClick(Sender: TObject);
    procedure cmbShadowColorClick(Sender: TObject);
    procedure SpeedButton3Click(Sender: TObject);
    procedure lvwSpriteSheetSetupAmigaData(Sender: TObject;
      Item: TListItem);
    procedure lvwSpriteSheetSetupAmigaClick(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure lvwSpriteSheetSetupAmigaExit(Sender: TObject);
    procedure fileSSListAmigaClick(Sender: TObject);
    procedure imgSpriteSheetPreviewAmigaMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
      Layer: TCustomLayer);
    procedure imgSpriteSheetPreviewAmigaMouseMove(Sender: TObject;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgSpriteSheetPreviewAmigaMouseUp(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
      Layer: TCustomLayer);
    procedure cmbSpriteSheetPreviewScaleFactorAmigaClick(Sender: TObject);
    procedure btnNewAmigaClick(Sender: TObject);
    procedure btnRenameAmigaClick(Sender: TObject);
    procedure btnSaveAsAmigaClick(Sender: TObject);
    procedure btnDeleteAmigaClick(Sender: TObject);
    procedure btnEditAmigaClick(Sender: TObject);
    procedure btnRefreshAmigaClick(Sender: TObject);
    procedure btnOpenFolderAmigaClick(Sender: TObject);
    procedure btnConvertAmigaClick(Sender: TObject);
    procedure mnuEditModeSWOS2020Click(Sender: TObject);
    procedure mnuEditModeAmigaSWOSClick(Sender: TObject);
    procedure imgPitchPreviewAmigaMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
      Layer: TCustomLayer);
    procedure imgPitchPreviewAmigaMouseMove(Sender: TObject;
      Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
    procedure imgPitchPreviewAmigaMouseUp(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
      Layer: TCustomLayer);
    procedure SpeedButton5Click(Sender: TObject);
    procedure cmbPreviewPitchScaleFactorAmigaClick(Sender: TObject);
    procedure btnCheckTilesAmigaClick(Sender: TObject);
    procedure btnCreateSpriteDatFilesAmigaClick(Sender: TObject);
    procedure SpeedButton6Click(Sender: TObject);
    procedure Manual1Click(Sender: TObject);
    procedure mnuAboutClick(Sender: TObject);
    procedure mnuOpenOutputFolderAfterClick(Sender: TObject);
    procedure mnuMaximizeWindowClick(Sender: TObject);
    procedure mnu1stClick(Sender: TObject);
    procedure mnu2ndClick(Sender: TObject);
    procedure mnuRandomPitchGeneratorClick(Sender: TObject);
    procedure btnBrowsePitchesClick(Sender: TObject);
    procedure btnAdjustColorClick(Sender: TObject);
    procedure Creditsofadboardscreators1Click(Sender: TObject);
    procedure timMainTimer(Sender: TObject);
    procedure btnSetAdboardsLayoutClick(Sender: TObject);
    procedure btnRandomizeCurrentAdboardClick(Sender: TObject);
    procedure filePLListDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure panPitch1Click(Sender: TObject);
    procedure panPitch2Click(Sender: TObject);
    procedure panPitch3Click(Sender: TObject);
    procedure panPitch4Click(Sender: TObject);
    procedure panPitch5Click(Sender: TObject);
    procedure panPitch6Click(Sender: TObject);
    procedure tabSpritesShow(Sender: TObject);
    procedure tabPitchesShow(Sender: TObject);
    procedure chkEnableRevolvingAdboardsClick(Sender: TObject);
    procedure btnRevAdsSetupClick(Sender: TObject);
    procedure timAnimationTimer(Sender: TObject);
    procedure imgPitchPreviewMouseWheelUp(Sender: TObject;
      Shift: TShiftState; MousePos: TPoint; var Handled: Boolean);
    procedure imgPitchPreviewMouseWheelDown(Sender: TObject;
      Shift: TShiftState; MousePos: TPoint; var Handled: Boolean);
    procedure imgPitchPreviewMouseWheel(Sender: TObject;
      Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint;
      var Handled: Boolean);
    procedure ApplicationEvents1Message(var Msg: tagMSG;
      var Handled: Boolean);
    procedure timPitchPreviewTimer(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure btnSetDefaultClick(Sender: TObject);
    procedure btnSetTopBottom1Click(Sender: TObject);
    procedure btnSet4Way1Click(Sender: TObject);
    procedure btnSet4Way2Click(Sender: TObject);
    procedure btnSetTopBottom2Click(Sender: TObject);
    procedure btnSetLayoutClick(Sender: TObject);
    procedure chkAdboardsNormalClick(Sender: TObject);
    procedure chkAdboardsTopClick(Sender: TObject);
    procedure chkAdboardsLeftTopClick(Sender: TObject);
    procedure chkAdboardsRightTopClick(Sender: TObject);
    procedure chkAdboardsLeftBottomClick(Sender: TObject);
    procedure chkAdboardsRightBottomClick(Sender: TObject);
    procedure chkAdboardsBottomClick(Sender: TObject);
    procedure chkAdboardsBottom2Click(Sender: TObject);
    procedure filePLListMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure fileSSListMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure fileSSListAmigaMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure shpPitchPreviewMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure mnuSelectAnAdboardClick(Sender: TObject);
    procedure mnuSetOptionsClick(Sender: TObject);
    procedure mnuRandomizeCurrentAdboardsGroupClick(Sender: TObject);
    procedure lvwPitchLayerSetupVirtualData(Sender: TObject;
      Item: TListItem);
    procedure lvwPitchLayerSetupVirtualClick(Sender: TObject);
    procedure lvwPitchLayerSetupVirtualExit(Sender: TObject);
    procedure lvwPitchLayerSetupVirtualCustomDrawItem(
      Sender: TCustomListView; Item: TListItem; State: TCustomDrawState;
      var DefaultDraw: Boolean);
    procedure mnuAdjustColorAllClick(Sender: TObject);
    procedure mnuAdjustColorClick(Sender: TObject);
    procedure mnuAdjustShadowColorClick(Sender: TObject);
    procedure mnuCreateAndPublishToGamelauncherClick(Sender: TObject);
    procedure N1X1Click(Sender: TObject);
    procedure Zoom2X1Click(Sender: TObject);
    procedure Zoom3X1Click(Sender: TObject);
    procedure Zoom4X1Click(Sender: TObject);
    procedure Zoom5X1Click(Sender: TObject);
    procedure chkAdboardsNormalMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure chkAdboardsTopMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure chkAdboardsLeftTopMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure chkAdboardsRightTopMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure chkAdboardsLeftBottomMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure chkAdboardsBottomMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure chkAdboardsRightBottomMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure chkAdboardsBottom2MouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure imgPitchPreviewMouseLeave(Sender: TObject);
    procedure lvwPitchLayerSetupVirtualMouseMove(Sender: TObject;
      Shift: TShiftState; X, Y: Integer);
    procedure mnuRunCrowdCreatorClick(Sender: TObject);
    procedure btnTutorialLeftClick(Sender: TObject);
    procedure btnTutorialRightClick(Sender: TObject);
    procedure imgTutorialClick(Sender: TObject);
    procedure GeneralProgramInformation1Click(Sender: TObject);
    procedure BasicConcept1Click(Sender: TObject);
    procedure ProgramScreenLayoutandButtons1Click(Sender: TObject);
    procedure PulldownMenu1Click(Sender: TObject);
    procedure pattern11Click(Sender: TObject);
    procedure pattern21Click(Sender: TObject);
    procedure pitchlines1Click(Sender: TObject);
    procedure outer11Click(Sender: TObject);
    procedure outer21Click(Sender: TObject);
    procedure adboards1Click(Sender: TObject);
    procedure benches1Click(Sender: TObject);
    procedure coachinglines1Click(Sender: TObject);
    procedure benchstaffs1Click(Sender: TObject);
    procedure goalnet1Click(Sender: TObject);
    procedure crowd1Click(Sender: TObject);
    procedure staffstop1Click(Sender: TObject);
    procedure staffsbottom1Click(Sender: TObject);
    procedure roof1Click(Sender: TObject);
    procedure additional1Click(Sender: TObject);
    procedure shadow1Click(Sender: TObject);
    procedure EditingwithUsenti1Click(Sender: TObject);
    procedure EditingwithGIMP1Click(Sender: TObject);
    procedure pattern31Click(Sender: TObject);
    procedure lvwPitchLayerSetupVirtualMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure synNoteMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure synNoteMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure synNoteMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure btnSpriteCreationTestClick(Sender: TObject);
    procedure mnuPhotoshopClick(Sender: TObject);
    procedure timAutoPitch1ButtonTimer(Sender: TObject);
  private
    function getPreviewImageScale: integer;
    { Private declarations }
  public
    { Public declarations }
    procedure loadSpriteSheetSetup;
    procedure loadSpriteSheetSetupAmiga;
    procedure loadPitchLayerSetup;
    procedure loadProject;

    procedure fillSpriteSheetSetup;
    procedure fillSpriteSheetSetupAmiga;
    procedure fillPitchLayerSetup;
    procedure fillProject;

    function getSpriteSheetSetup(lvw : TListView; idx : integer) : TSpriteSheetSetup;
    function getSpriteSheetSetupAmiga(lvw : TListView; idx : integer) : TSpriteSheetSetupAmiga;
    procedure setSpriteSheetFileList(sss : TSpriteSheetSetup);
    procedure setSpriteSheetFileListAmiga(sss : TSpriteSheetSetupAmiga);
    function getPreviewImageScaleAmiga : integer;

    function checkValidName(s : string) : boolean;
    procedure searchAndSelectFileList(lst : TListBox; itm : string);

    procedure convertSpriteSheetFunc(sss : TSpriteSheetSetup; itm : string);
    procedure convertSpriteSheet(sss : TSpriteSheetSetup; itm : string);
    procedure convertSpriteSheetAmiga(sss : TSpriteSheetSetupAmiga);
    procedure convertCurrentSpriteSheet;
    procedure convertCurrentSpriteSheetAmiga;
    procedure convertAllSpriteSheets;
    procedure convertAllSpriteSheetsAmiga;

    procedure deleteFilesInFolder(folder : string; msk : string);
    procedure syncDuplicatedSpriteFolder(sss1, sss2 : TSpriteSheetSetup);

    function searchItemIndexInListBox(fileList : TListBox; itm : string) : integer;

    procedure setPitchLayerFileList(pls : TPitchLayerSetup);
    procedure horiScrollBar(ListBox: TListBox; MaxWidth: Integer);
    procedure setPitchLayerOptions;

    function getScrollPos(imgView : TImgView32) : TPoint;

    //procedure setAdboardSetupMovementButtons(m0, m1 : boolean);
    procedure setAdboardSetupColorCombobox;
    procedure randomizeAdboards_Old;
    procedure randomizeAdboards;
    procedure randomizeCurrentAdboards;
    procedure resetAdboards;
    procedure addAllAdboards;
    procedure createAllAndPublish(mode : string);
    procedure createAllAndPublishAmiga;

    procedure openOutputFolder;
    procedure openOutputFolderAmiga;

    procedure drawShadowEffect;
    procedure setUserInterface;

    procedure drawGrid;
    procedure makePitchBmpFiles;
    procedure makePitchBmpFilesMute(adjustObjectShadowColorFlag : boolean; testPitch : integer);

    procedure centerForm(frm : TForm);

    procedure syncAdboardLayerFiles(pjtName : string);
    procedure deleteAdboardLayerFiles(pjtName : string);

    function projectModified : boolean;

    procedure revolveAdboards(src_img : TImage; gap : integer; step : integer);
    //procedure revolveAdboards(var bg : TBitmap; src_img : TImage; gap : integer; step : integer);

    procedure saveSelectedAdboardsInfo;
    procedure loadSelectedAdboardsInfo;

    procedure activateRevAdboardsAnimation(f : boolean);

    procedure initImageScaleFactorCombobox;

    function getScaleFactorFromCombobox(cmb : TCombobox) : single;

    function PLS_Strip(pls : TPitchLayerSetup; itm : string) : string;
    function PLS_Restore(pls : TPitchLayerSetup; itm : string) : string;

    function SSS_Strip(sss : TSpriteSheetSetup; itm : string) : string;
    function SSS_Restore(sss : TSpriteSheetSetup; itm : string) : string;

    function SSSA_Strip(pls : TPitchLayerSetup; itm : string) : string;
    function SSSA_Restore(pls : TPitchLayerSetup; itm : string) : string;

    procedure setLayoutCheckboxes;
    procedure showAdboardsLayout;
    procedure showAdboardsLayoutSub(chk: TCheckBox; tarBmp: TBitmap; fnHeader: string);
    procedure setCheckbox(pls: TPitchLayerSetup; chk: TCheckbox);
    procedure randomizeAdboardsLayout;

    procedure updatePitchLayerSetupItem(idx : integer);
    procedure setPitchLayerFileListEx(pls: TPitchLayerSetup; fileListbox : TFileListBox; listbox : TListbox; pan : TPanel);

    function getUncoloredName(a : string) : string;

    procedure selectComponent(idx : integer);  
  public
    FDragging: Boolean;
    FFrom: TPoint;
    FOrgImgBounds: TRect;

    myHotkey : array[0..4] of integer;

    //procedure registerMyHotkeys;
    //procedure unregisterMyHotkeys;
    //procedure WMHotKey(var Msg : TWMHotKey); message WM_HOTKEY;
    procedure zoomControl(idx : integer);

    procedure backupAdboards;
    procedure restoreAdboards(idx : integer);
  end;

var
  frmMain: TfrmMain;

  gCurDir : string;
  gSpriteEncoder : TSpriteEncoder;
  gSpriteEncoderAmiga : TSpriteEncoderAmiga;

  gSpriteSheetSetupDefault : array of TSpriteSheetSetup;
  gSpriteSheetSetupDefaultCnt : integer;

  gSpriteSheetSetup : array of TSpriteSheetSetup;
  gSpriteSheetSetupCnt : integer;
  gCurrentSpriteSheetSetup : TSpriteSheetSetup;

  gSpriteSheetSetupAmiga : array of TSpriteSheetSetupAmiga;
  gSpriteSheetSetupCntAmiga : integer;
  gCurrentSpriteSheetSetupAmiga : TSpriteSheetSetupAmiga;

  gPitchLayerSetup : array[0..MAX_PITCH - 1] of array[0..MAX_PITCH_LAYER - 1] of TPitchLayerSetup;
  gPitchLayerSetupCnt : integer;
  gCurrentPitchLayerSetup : TPitchLayerSetup;

  gDlgRetStatus : string;
  gDlgRetValue : string;
  gAdboardSelection : integer;

  gPitchEncoder : TPitchEncoder;
  gAdboardEncoder : TAdboardEncoder;
  gSelectedAdboard : TAdboardSetup;
  gSelectedAdboards : array[0..2] of TAdboardSetup;
  gPaletteChanger : TPaletteChanger;

  gShadowEncoder : TShadowEncoder;
  gPitchDatBlkEncoder : TPitchDatBlkEncoder;

  gCrowdMaker : TCrowdMaker;

  gProject : TProject;
  sProject : TProject;
  cProject : TProject;

  gTutorial : TTutorial;
  gNote : TNote;

  gVirtualTabControl : TVirtualTabControl;

  //gDisableRevolvingAdboads : integer;
  //gEnableCornerFlags : integer;
  //gImprovedPitchPalette : integer;
  //gRunSWOS : integer;
  //gRecreateSpriteFiles : integer;

  gGlobalOptions : TGlobalOptions;

  gProgramStarted : boolean;
  gPitchBlkNum : integer;

  gShadowMaker : TShadowMaker;
  gAmigaPaletteConverter : TAmigaPaletteConverter;

  gEditMode : integer;
  gProgessStatus : TProgressStatus;
  gRandomAdboardPool : TRandomAdboardPool;

  panningSpriteSheetPreview : TMousePanning;
  panningSpriteSheetPreviewAmiga : TMousePanning;
  panningLayerPreview : TMousePanning;
  panningPitchPreview : TMousePanning;
  panningPitchPreviewAmiga : TMousePanning;

  gDrawGrid : boolean;
  gLayerFiles : array[0..23] of TStringList;

  gBmpCreation : boolean;
  gAdjustObjectShadowColor : boolean;
  gOuterColor : TRGBTriple;
  gAdjustedAdboardsShadowColor : integer;

  gPitchNoSelection : array[0..5] of boolean;
  gPos : integer;

  gAdboardsSelectorOnPitch : TAdboardsSelectorOnPitch;

  gEnableShowAdboardsLayout : boolean;
  gEnableAdboardCheckBoxClicked : boolean;

  DEFAULT_PROJECT_PROTECTED : boolean;


implementation

uses new_ss_u, set_adboard_revolving_u, DateUtils, rename_ss_u,
  save_as_ss_u, new_pl_u, rename_pl_u, save_as_pl_u, adboard_selector_u,
  adboard_setup_u, Math, project_file_man_u, new_ss_a_u, rename_ss_a_u,
  save_as_ss_a_u, browse_pitches_u, adboard_credits_u, adboards_layout_u,
  credits_u, crowd_setup_u, set_shadow_color_u,
  select_your_project_u;

{$R *.dfm}

procedure TAdboardsSelectorOnPitch.init;
var
  i : integer;
  rTbl : array[0..5] of single;
  gTbl : array[0..5] of single;
  bTbl : array[0..5] of single;
begin
  // init for adboard detection
  for i := 0 to 7 do begin
    adboardsPosInfo[i] := TAdboardEncoder.Create;
  end;

  cnt := 0;

  rTbl[0] := 0.0;
  rTbl[1] := 0.2;
  rTbl[2] := 0.4;
  rTbl[3] := 0.6;
  rTbl[4] := 0.8;
  rTbl[5] := 1.0;

  gTbl[0] := 1.0;
  gTbl[1] := 0.8;
  gTbl[2] := 0.6;
  gTbl[3] := 0.4;
  gTbl[4] := 0.2;
  gTbl[5] := 0.0;

  bTbl[0] := 1.0;
  bTbl[1] := 0.8;
  bTbl[2] := 0.6;
  bTbl[3] := 0.4;
  bTbl[4] := 0.2;
  bTbl[5] := 0.0;

  colorArray[0].rgbtRed := trunc(255 * rTbl[0]); colorArray[0].rgbtGreen := trunc(255 * gTbl[0]); colorArray[0].rgbtBlue := trunc(255 * bTbl[0]);
  colorArray[1].rgbtRed := trunc(255 * rTbl[1]); colorArray[1].rgbtGreen := trunc(255 * gTbl[1]); colorArray[1].rgbtBlue := trunc(255 * bTbl[1]);
  colorArray[2].rgbtRed := trunc(255 * rTbl[2]); colorArray[2].rgbtGreen := trunc(255 * gTbl[2]); colorArray[2].rgbtBlue := trunc(255 * bTbl[2]);
  colorArray[3].rgbtRed := trunc(255 * rTbl[3]); colorArray[3].rgbtGreen := trunc(255 * gTbl[3]); colorArray[3].rgbtBlue := trunc(255 * bTbl[3]);
  colorArray[4].rgbtRed := trunc(255 * rTbl[4]); colorArray[4].rgbtGreen := trunc(255 * gTbl[4]); colorArray[4].rgbtBlue := trunc(255 * bTbl[4]);
  colorArray[5].rgbtRed := trunc(255 * rTbl[5]); colorArray[5].rgbtGreen := trunc(255 * gTbl[5]); colorArray[5].rgbtBlue := trunc(255 * bTbl[5]);

  colorArray[6].rgbtRed := trunc(255 * rTbl[5]); colorArray[6].rgbtGreen := trunc(255 * gTbl[5]); colorArray[6].rgbtBlue := trunc(255 * bTbl[5]);
  colorArray[7].rgbtRed := trunc(255 * rTbl[4]); colorArray[7].rgbtGreen := trunc(255 * gTbl[4]); colorArray[7].rgbtBlue := trunc(255 * bTbl[4]);
  colorArray[8].rgbtRed := trunc(255 * rTbl[3]); colorArray[8].rgbtGreen := trunc(255 * gTbl[3]); colorArray[8].rgbtBlue := trunc(255 * bTbl[3]);
  colorArray[9].rgbtRed := trunc(255 * rTbl[2]); colorArray[9].rgbtGreen := trunc(255 * gTbl[2]); colorArray[9].rgbtBlue := trunc(255 * bTbl[2]);
  colorArray[10].rgbtRed := trunc(255 * rTbl[1]); colorArray[10].rgbtGreen := trunc(255 * gTbl[1]); colorArray[10].rgbtBlue := trunc(255 * bTbl[1]);
  colorArray[11].rgbtRed := trunc(255 * rTbl[0]); colorArray[11].rgbtGreen := trunc(255 * gTbl[0]); colorArray[11].rgbtBlue := trunc(255 * bTbl[0]);

  // init for other component detection
  layerSelectorSetupCnt := 11;

  with layerSelectorSetup[0] do begin
    plsId := 14;
    plsSubFolder := 'benches';
    _x  := 11; _y := 368;
    _w  := 21; _h := 68;
  end;
  with layerSelectorSetup[1] do begin
    plsId := 14;
    plsSubFolder := 'benches';
    _x  := 11; _y := 464;
    _w  := 21; _h := 68;
  end;

  with layerSelectorSetup[2] do begin
    plsId := 15;
    plsSubFolder := 'coaching-lines';
    _x  := 32; _y := 372;
    _w  := 32; _h := 64;
  end;
  with layerSelectorSetup[3] do begin
    plsId := 15;
    plsSubFolder := 'coaching-lines';
    _x  := 32; _y := 468;
    _w  := 32; _h := 64;
  end;

  with layerSelectorSetup[4] do begin
    plsId := 16;
    plsSubFolder := 'bench-staffs';
    _x  := 32; _y := 438;
    _w  := 32; _h := 30;
  end;

  with layerSelectorSetup[5] do begin
    plsId := 17;
    plsSubFolder := 'goal-net';
    _x  := 300; _y := 106;
    _w  := 73; _h := 24;
  end;
  with layerSelectorSetup[6] do begin
    plsId := 17;
    plsSubFolder := 'goal-net';
    _x  := 300; _y := 752;
    _w  := 73; _h := 24;
  end;

  with layerSelectorSetup[7] do begin
    plsId := 18;
    plsSubFolder := 'crowd';
    _x  := 0; _y := 16;
    _w  := 672; _h := 48;
  end;
  with layerSelectorSetup[8] do begin
    plsId := 18;
    plsSubFolder := 'crowd';
    _x  := 0; _y := 816;
    _w  := 672; _h := 48;
  end;

  with layerSelectorSetup[9] do begin
    plsId := 19;
    plsSubFolder := 'staffs-top';
    _x  := 0; _y := 64;
    _w  := 672; _h := 25;
  end;
  with layerSelectorSetup[10] do begin
    plsId := 20;
    plsSubFolder := 'staffs-bottom';
    _x  := 0; _y := 808;
    _w  := 672; _h := 8;
  end;

end;

procedure TAdboardsSelectorOnPitch.close;
var
  i : integer;
begin
  for i := 0 to 7 do begin
    adboardsPosInfo[i].Free;
  end;
end;

procedure TAdboardsSelectorOnPitch.setup(sFactor : single; cmb : TCombobox; img : TImgView32; shape : TShape; tim : TTimer; pIdx : integer);
var
  i : integer;
  itm : string;
  p : integer;
begin
  if sFactor = 0 then begin
    itm := cmb.items[cmb.ItemIndex];
    p := pos('X', itm); 
    scaleFactor := strtofloat(copy(itm, 1, p - 1));
  end
  else begin
    scaleFactor := sFactor;
  end;

  imgView := img;
  shapeCursor := shape;
  timer := tim;
 
  for i := 0 to 7 do begin
    adboardsPosInfo[i].setup(gPitchLayerSetup[pIdx, i + 6]);
    adboardsPosInfo[i].load;
  end; 
end;

procedure TAdboardsSelectorOnPitch.getAdboard(cx, cy : integer);
var
  i, j, num : integer;
  ox, oy : integer;
  w0, h0, w, h : integer;
  found : boolean;
  foundId : integer;
label
  exitProc;
begin
  selectedLayerIndex := -1;
  selectedAdboardIndex := -1;

  selectedOtherLayerIndex := -1;

  for i := 0 to 7 do begin
    if adboardsPosInfo[i].pitchLayerSetup.selectedFile <> 'blank' then begin
      if (i >= 2) and (i <= 5) then begin
        w0 := 6;   h0 := 128;
      end
      else begin
        w0 := 128; h0 := 6;
      end;

      if (i = 0) then num := 3;
      if (i = 1) then num := 2;
      if (i = 2) then num := 2;
      if (i = 3) then num := 2;
      if (i = 4) then num := 2;
      if (i = 5) then num := 2;
      if (i = 6) then num := 2;
      if (i = 7) then num := 3;

      for j := 0 to num - 1 do begin
        ox := adboardsPosInfo[i].adboardSetups[j].tarX + adboardsPosInfo[i].adboardSetups[j].offsetX;
        oy := adboardsPosInfo[i].adboardSetups[j].tarY + adboardsPosInfo[i].adboardSetups[j].offsetY;
       
        ox := trunc(ox * scaleFactor); oy := trunc(oy * scaleFactor);
        w  := trunc(w0 * scaleFactor);  h := trunc(h0 * scaleFactor);
       
        if ((cx >= ox) and (cx <= ox + w)) and ((cy >= oy) and (cy <= oy + h)) then begin
          selectedLayerIndex := i;
          selectedAdboardIndex := j;
          goto exitProc;
        end;
      end;

    end;
  end;
 
exitProc:
  //frmMain.panMaxTiles.Caption := inttostr(selectedLayerIndex) + ', ' + inttostr(selectedAdboardIndex);

  if (selectedLayerIndex <> -1) and (selectedAdboardIndex <> -1) then begin
    shapeCursor.Visible := True;
    shapeCursor.Hint := 'Adboard detected.' + #13 + #10 + 'Click right mouse button to select this component.';
    shapeCursor.ShowHint := True;
    timer.Enabled := true;

    shapeCursor.Left   := ox - 2 - trunc(imgView.HScroll.position);
    shapeCursor.Top    := oy - 2 - trunc(imgView.VScroll.position);
    shapeCursor.Width  := w + 4;
    shapeCursor.Height := h + 4;
  end
  else begin
    // other component search
    found := false;
    foundId := -1;
    for i := 0 to layerSelectorSetupCnt - 1 do begin
      ox := layerSelectorSetup[i]._x;
      oy := layerSelectorSetup[i]._y;
      w0 := layerSelectorSetup[i]._w;
      h0 := layerSelectorSetup[i]._h;

      ox := trunc(ox * scaleFactor); oy := trunc(oy * scaleFactor);
      w  := trunc(w0 * scaleFactor);  h := trunc(h0 * scaleFactor);

      if ((cx >= ox) and (cx <= ox + w)) and ((cy >= oy) and (cy <= oy + h)) then begin
         found := true;
         foundId := i;
         selectedOtherLayerIndex := layerSelectorSetup[i].plsId;
         selectedOtherLayerSubFolder := layerSelectorSetup[i].plsSubFolder;
         break;
      end;
    end;

    if found = true then begin
      shapeCursor.Visible := True;
      shapeCursor.Hint := selectedOtherLayerSubFolder + ' detected.' + #13 + #10 + 'Click right mouse button to select this component.';
      shapeCursor.ShowHint := True;
      timer.Enabled := true;

      shapeCursor.Left   := ox - 2 - trunc(imgView.HScroll.position);
      shapeCursor.Top    := oy - 2 - trunc(imgView.VScroll.position);
      shapeCursor.Width  := w + 4;
      shapeCursor.Height := h + 4;
    end
    else begin
      shapeCursor.Visible := False;
      shapeCursor.ShowHint := False;
      timer.Enabled := False;
    end;
  end;
  shapeCursor.refresh;
end;

procedure getSubDirectories(const directory : string; list : TStrings) ;
var
   sr : TSearchRec;
begin
   try
     if FindFirst(IncludeTrailingPathDelimiter(directory) + '*.*', faDirectory, sr) < 0 then
       Exit
     else
     repeat
       if ((sr.Attr and faDirectory <> 0) AND (sr.Name <> '.') AND (sr.Name <> '..')) then
         List.Add(sr.Name) ;
     until FindNext(sr) <> 0;
   finally
     SysUtils.FindClose(sr) ;
   end;
end;

function getLastCreatedDirectory(const directory: string): string;
var
  list : TStrings;
  arr : array of integer;
  tmp : integer;
  tmpS : string;
  i, j : integer;
  p, num1, num2 : integer;
begin
  list := TStringList.Create;

  getSubDirectories(directory, list);
  setlength(arr, list.Count);

  for i := 0 to list.count - 1 do begin
    p := pos('.', list[i]);
    num1 := strtoint(copy(list[i], 1, p - 1));
    num2 := strtoint(copy(list[i], p + 1, length(list[i]) - p));
    arr[i] := num1 * 100 + num2;
  end;

  for i := 0 to list.count - 1 do begin
    for j := 0 to list.count - 1 do begin
      if i <> j then begin
        if arr[i] > arr[j] then begin
          tmp := arr[i];
          arr[i] := arr[j];
          arr[j] := tmp;

          tmpS := list[i];
          list[i] := list[j];
          list[j] := tmpS;
        end;
      end;
    end;
  end;

  result := list[0];

  list.Free;
end;

function saveToReg(root: HKEY; path, name : string; value: integer): Boolean;
var
  Reg : TRegistry;
begin
  Reg := TRegistry.Create;
  try
    Reg.RootKey := root;
    if Reg.OpenKey(path, True) then begin
      Reg.WriteInteger(name, value);
      Reg.CloseKey;
    end;
  finally
    Reg.Free;
  end;
end;

(*
function loadFromReg(root: HKEY; path, name : string): string;
var
  Reg : TRegistry;
begin
  result := '';
  Reg := TRegistry.Create;
  try
    Reg.RootKey := root;
    if Reg.OpenKey(path, True) then begin
      result := Reg.ReadString(name);
      Reg.CloseKey;
      exit;
    end;
  finally
    Reg.Free;
  end;
end;
*)

function loadFromReg(root: HKEY; path, name : string): string;
var
  Reg : TRegistry;
begin
  result := '';
  Reg := TRegistry.Create;
  Reg.RootKey := root;
  Reg.OpenKeyReadOnly(path);
  result := Reg.ReadString(name);
  Reg.CloseKey;
  Reg.Free;
end;

function getGIMPPrefDirectory : string;
var
  userDir : string;
begin
  userDir := GetEnvironmentVariable('USERPROFILE');

  if DirectoryExists(userDir + '\AppData\Roaming\GIMP') then begin
    result := userDir + '\AppData\Roaming\GIMP\' + getLastCreatedDirectory(userDir + '\AppData\Roaming\GIMP');
  end
  else begin
    result := '-not-found-';
  end;
end;

function getGIMPExe : string;
var
  userDir : string;
  exe, regStr : string;
  p : integer;
begin
  userDir := GetEnvironmentVariable('USERPROFILE');

  if DirectoryExists(userDir + '\AppData\Roaming\GIMP\') = true then begin
    exe := 'gimp-' + getLastCreatedDirectory(userDir + '\AppData\Roaming\GIMP\') + '.exe';
  end
  else begin
    exe := '-not-found-';
  end;
  result := exe;
end;

function getGIMPDir : string;
var
  userDir : string;
  exe, regStr : string;
  p : integer;
begin
  userDir := GetEnvironmentVariable('USERPROFILE');

  exe := getGIMPExe;
  regStr := loadFromReg(HKEY_CLASSES_ROOT, '\Applications\' + exe + '\shell\open\command', '');
  p := pos(exe, regStr);

  result := copy(regStr, 2, p - 3);
end;

function getPhotoshopDir : string;
var
  exe, regStr : string;
  p : integer;
begin
  exe := 'Photoshop.exe';
  regStr := loadFromReg(HKEY_CLASSES_ROOT, '\Applications\' + exe + '\shell\open\command', '');
  p := pos(exe, regStr);

  result := copy(regStr, 2, p - 3);
end;

function Uppercase0(s : string) : string;
begin
  if s = '' then begin
    result := '';
  end
  else begin
    result := uppercase(copy(s, 1, 1)) + copy(s, 2, length(s) - 1);
  end;
end;

function getSWOSDir : string;
var
  fn : string;
  fp : textfile;
  s : string;
begin
  fn := gCurDir + '\swos-path.txt';
  if FileExists(fn) = true then begin
    assignfile(fp, fn);
    reset(fp);
    readln(fp, s);
    result := s;
    closefile(fp);
  end
  else begin
    result := gCurDir + '\SWOS';
  end;
end;

(*
function getSWOS2020Directory : string;
var
  regStr : string;
  p : integer;
begin
  regStr := loadFromReg(HKEY_LOCAL_MACHINE, 'SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\SWOS 2020 Ver.1.2.5', '');

  p := pos('vcredist_x86.exe', regStr);
  if p > 0 then begin
    result := copy(regStr, 1, p - 2);
  end
  else begin
    result := '';
  end;
  result := 'c:\games\swos 2020';
end;
*)

function getBit(x, n : integer) : integer;
begin
  Result := (x and (1 shl n)) shr n;
end;

function setBit(x, n : integer) : integer;
begin
  Result := (x or (1 shl n));
end;

function getBitmapWidth(w : integer) : integer;
begin
  result := (((w - 1) div 4) + 1) * 4;
end;

function runExeAndWait(FileName : PChar; CommandLine : PChar; Visibility : Integer) : DWORD;
var
    zAppName:array[0..512] of char;
    zCurDir:array[0..255] of char;
    WorkDir:ShortString;
    StartupInfo:TStartupInfo;
    ProcessInfo:TProcessInformation;
begin
    StrCopy(zAppName, FileName);
    StrCat(zAppName, CommandLine);
    GetDir(0, WorkDir);
    StrPCopy(zCurDir, WorkDir);
    FillChar(StartupInfo, Sizeof(StartupInfo),#0);

    StartupInfo.cb := Sizeof(StartupInfo);
    StartupInfo.dwFlags := STARTF_USEPOSITION or STARTF_USESHOWWINDOW or STARTF_USECOUNTCHARS; // STARTF_USEPOSITION; // STARTF_USESHOWWINDOW;
    StartupInfo.wShowWindow := Visibility;
    StartupInfo.dwX := 0;

    if not CreateProcess(nil,
        zAppName,              { pointer to command line string }
        nil,                   { pointer to process security attributes}
        nil,                   { pointer to thread security attributes }
        false,                 { handle inheritance flag }
        CREATE_NEW_CONSOLE or  { creation flags }
        HIGH_PRIORITY_CLASS, {NORMAL_PRIORITY_CLASS, ...}
        nil,                   { pointer to new environment block }
        nil,                   { pointer to current directory name }
        StartupInfo,           { pointer to STARTUPINFO }
        ProcessInfo) then      { pointer to PROCESS_INF }
        Result := 0
    else begin
        WaitforSingleObject(ProcessInfo.hProcess,INFINITE);
        GetExitCodeProcess(ProcessInfo.hProcess,Result);
    end;
end;

procedure addFilesToHDF;
var
  fn : string;
  fp : textfile;
  i, j, n : integer;

  hdf_file_blank : string;
  hdf_file : string;
  hdf_dir  : array[0..4] of string;
  pc_dir   : array[0..4] of string;
  msk : string;

  exe, param : string;
begin
  hdf_dir[0] := '.';
  hdf_dir[1] := 'data';
  hdf_dir[2] := 'grafs';
  hdf_dir[3] := 's';
  hdf_dir[4] := 'sound';

  hdf_file_blank := gCurDir + '\test\amiga-swos\disks\_swos_blank.hdf';
  hdf_file := gCurDir + '\test\amiga-swos\disks\swos2020.hdf';
  copyfile(pchar(hdf_file_blank), pchar(hdf_file), false);
  for i := 0 to 4 do begin
    if hdf_dir[i] = '.' then begin
      pc_dir[i] := gCurDir + '\output\amiga-swos';
    end
    else begin
      pc_dir[i] := gCurDir + '\output\amiga-swos\' + hdf_dir[i];
    end;
    msk := pc_dir[i] + '\*.*';

    frmMain.fileTemp.Mask := msk;
    frmMain.fileTemp.Update;

    fn := gCurDir + '\tools\adftool\adftool.in';
    assignfile(fp, fn);   rewrite(fp);

    n := frmMain.fileTemp.Count;
    writeln(fp, hdf_file);         writeln(fp, hdf_dir[i]);
    writeln(fp, pc_dir[i] + '\');  writeln(fp, trim(inttostr(n)));
    for j := 0 to n - 1 do begin
      writeln(fp, frmMain.fileTemp.Items[j]);
    end;
    closefile(fp);

    SetCurrentDir(gCurDir + '\tools\adftool\');
    exe := 'adftool.exe';   param := '';
    RunExeAndWait(pchar(exe), pchar(param), 0);
    SetCurrentDir(gCurDir);
  end;
end;


procedure TAmigaPaletteConverter.init;
begin
  convTableCreated := False;
end;

procedure TAmigaPaletteConverter.close;
begin
end;
   
procedure TAmigaPaletteConverter.loadPalette;
var
  bmp : TBitmap;
  i : integer;
begin
  bmp := TBitmap.Create;

  bmp.LoadFromFile(gCurDir + '\engine\palettes\normal.bmp');
  GetPaletteEntries(bmp.Palette, 0, 256, pal256.palPalEntry);

  bmp.LoadFromFile(gCurDir + '\engine\palettes\amiga\template.bmp');
  GetPaletteEntries(bmp.Palette, 0, 16, pal16.palPalEntry);

  bmp.free;

  for i := 0 to 255 do begin
    convTable[i] := getNearestPal(i);
  end;
  convTable[80] := 8;
  convTable[81] := 8;
end;

function TAmigaPaletteConverter.getDistance(p1, p2 : tagPALETTEENTRY) : integer;
var
  r1, g1, b1 : integer;
  r2, g2, b2 : integer;
begin
  r1 := p1.peRed;
  g1 := p1.peGreen;
  b1 := p1.peBlue;

  r2 := p2.peRed;
  g2 := p2.peGreen;
  b2 := p2.peBlue;
 
  result := trunc( power(abs(r1 - r2), 2) + power(abs(g1 - g2), 2) + power(abs(b1 - b2), 2) );
end;

function TAmigaPaletteConverter.getNearestPal(i : integer) : integer;
var
  distance, minDistance : integer;
  pIndex, j : integer;
begin
  minDistance := 200000;
  for j := 0 to 15 do begin
    distance := getDistance(pal256.palPalEntry[i], pal16.palPalEntry[j]);
    if distance <= minDistance then begin
      pIndex := j;
      minDistance := distance;
    end; 
  end;
  result := pIndex;
end;

function TAmigaPaletteConverter.searchPal256Index(c : integer): integer;
var
  r1, g1, b1 : integer;
  r2, g2, b2 : integer;
  k : integer;
  res : integer;
begin
  r1 := GetRValue(c);
  g1 := GetGValue(c);
  b1 := GetBValue(c);

  res := 0;
  for k := 0 to 255 do begin
    r2 := pal256.palPalEntry[k].peRed;
    g2 := pal256.palPalEntry[k].peGreen;
    b2 := pal256.palPalEntry[k].peBlue;

    if (r1 = r2) and (g1 = g2) and (b1 = b2) then begin
       res := k;
       break;
    end;
  end;

  result := res;
end;

function TAmigaPaletteConverter.searchPal256IndexRGB(r, g, b: integer): integer;
var
  r1, g1, b1 : integer;
  r2, g2, b2 : integer;
  k : integer;
  res : integer;
begin
  r1 := r;
  g1 := g;
  b1 := b;

  res := 0;
  for k := 0 to 255 do begin
    r2 := pal256.palPalEntry[k].peRed;
    g2 := pal256.palPalEntry[k].peGreen;
    b2 := pal256.palPalEntry[k].peBlue;

    if (r1 = r2) and (g1 = g2) and (b1 = b2) then begin
       res := k;
       break;
    end;
  end;

  result := res;
end;

procedure TAmigaPaletteConverter.convertOld1(bmp256 : TBitmap32; bmp16 : TBitmap32);
var
  x, y : integer;
  c, p256Index, p16Index : integer;
  r, g, b : integer;
  row16, row256 : PColor32Array;
begin
  bmp16.LoadFromFile(gCurDir + '\engine\palettes\amiga\normal.bmp');

  // Convert palette
  for y := 0 to 880 - 1 do begin
    row256 := bmp256.Scanline[y];
    row16  := bmp16.Scanline[y];
    for x := 0 to 672 - 1 do begin
      (*
      c := bmp256.Canvas.Pixels[x, y];
      p256Index := searchPal256Index(c);

      p16Index := convTable[p256Index];
      r := pal16.palPalEntry[p16Index].peRed;
      g := pal16.palPalEntry[p16Index].peGreen;
      b := pal16.palPalEntry[p16Index].peBlue;

      bmp16.Canvas.Pixels[x, y] := RGB(r, g, b);
      *)

      (*
      p256Index := row256[x];
      p16Index := convTable[p256Index];
      row16[x] := p16Index;
      *)

      r := TColor32Entry(row256[x]).R;
      g := TColor32Entry(row256[x]).g;
      b := TColor32Entry(row256[x]).b;

      p256Index := searchPal256IndexRGB(r, g, b);

      p16Index := convTable[p256Index];
      r := pal16.palPalEntry[p16Index].peRed;
      g := pal16.palPalEntry[p16Index].peGreen;
      b := pal16.palPalEntry[p16Index].peBlue;

      TColor32Entry(row16[x]).R := r;
      TColor32Entry(row16[x]).g := g;
      TColor32Entry(row16[x]).b := b;

      //bmp16.Canvas.Pixels[x, y] := RGB(r, g, b);
    end;
  end;
end;

procedure TAmigaPaletteConverter.convertOld2(bmp16 : TBitmap32);
var
  x, y : integer;
  c, p256Index, p16Index : integer;
  r, g, b : integer;

  bmp : TBitmap;
  row256 : PByteArray;
  row : PByteArray;
begin
  bmp := TBitmap.Create;

  bmp.LoadFromFile(gCurDir + '\engine\palettes\amiga\template.bmp');

  // Convert palette
  for y := 0 to 880 - 1 do begin
    row256 := gPitchEncoder.bmpRender.Scanline[y];
    row := bmp.Scanline[y];
    for x := 0 to 672 - 1 do begin
      p256Index := row256[x];
      p16Index := convTable[p256Index];

      row[x] := p16Index;
    end;
  end;
  //bmp.SaveToFile(gCurDir + '\aaa.bmp');

  gPitchEncoder.bmpRender.Assign(bmp);
  bmp16.Assign(bmp);
  bmp.Free;
end;

procedure TAmigaPaletteConverter.convert(bmp16 : TBitmap32);
var
  x, y : integer;
  c, p256Index, p16Index : integer;
  r, g, b : integer;

  row : PByteArray;
begin
  // Convert palette
  for y := 0 to 880 - 1 do begin
    row := gPitchEncoder.bmpRender.Scanline[y];
    for x := 0 to 672 - 1 do begin
      p256Index := row[x];
      p16Index := convTable[p256Index];

      row[x] := p16Index;
    end;
  end;
  //gPitchEncoder.bmpRender.SaveToFile(gCurDir + '\aaa.bmp');

  bmp16.Assign(gPitchEncoder.bmpRender);
end;

function TSpriteEncoderAmiga.dec2bin(DEC: LONGINT; len : integer): string;
var
  BIN: string;
  I, J: LONGINT;
  ln : integer;
begin
  if DEC = 0 then
    BIN := '0'
  else begin
    BIN := '';
    I := 0;
    while (1 shl (I + 1)) <= DEC do
      I := I + 1;
      { (1 SHL (I + 1)) = 2^(I + 1) }
    for J := 0 to I do begin
      if (DEC shr (I - J)) = 1 then
        BIN := BIN + '1'
        { (DEC SHR (I - J)) = DEC DIV 2^(I - J) }
      else
        BIN := BIN + '0';

      DEC := DEC and ((1 shl (I - J)) - 1);
      { DEC AND ((1 SHL (I - J)) - 1) = DEC MOD 2^(I - J) }
    end;
  end;

  ln := length(trim(BIN));
  if ln >= len then begin
  end
  else begin
    for i := 1 to len - ln do begin
      BIN := '0' + BIN;
    end;
  end;
  result := BIN;
end;

function TSpriteEncoderAmiga.bin2dec(BIN: string): LONGINT;
var
  J: LONGINT;
  Error: BOOLEAN;
  DEC: LONGINT;
begin
  DEC := 0;
  Error := False;

  for J := 1 to Length(BIN) do begin
    if (BIN[J] <> '0') and (BIN[J] <> '1') then
      Error := True;
    if BIN[J] = '1' then
      DEC := DEC + (1 shl (Length(BIN) - J));
    { (1 SHL (Length(BIN) - J)) = 2^(Length(BIN)- J) }
  end;

  if Error then
    result := 0
  else
    result := DEC;
end;

procedure TSpriteEncoderAmiga.rncPack(fn : string);
var
  exe, param : string;
  toolPath : string;
begin
  toolPath := gCurDir + '\tools\rnc';
  exe := toolPath + '\rnc-tool.exe';
  param := ' p ' + '"' + fn + '"' + ' ' + '"' + toolPath + '\temp.dat' + '"';

  runExeAndWait(pchar(exe), pchar(param), 0);
  CopyFile(pchar(toolPath + '\temp.dat'), pchar(fn), false);
end;

procedure TSpriteEncoderAmiga.makeRaw(sss : TSpriteSheetSetupAmiga);
var
  row : pByteArray;
  i, j, x, y, b : integer;

  bin : string;
  bpp : array[0..3] of string;
  bin8 : array of string;
  array8 : array of byte;

  ms : TMemoryStream;
  fn : string;
begin
  fn := gCurDir + '\engine\sprite-sheet-amiga\' + sss.folder + '\' + sss.subFolder + '\' + sss.subFolder + '-' + sss.selectedFile + '.bmp';

  // init buffer
  getPixelsFromBmp(fn);

  // set dimension
  setlength(bin8, w8);
  setlength(array8, w8);

  // Create memory stream
  ms := TMemoryStream.Create;
  ms.Clear;

  // make .raw
  for j := 0 to h - 1 do begin
    bin := '';
    for i := 0 to w2 - 1 do begin
      bin := bin + dec2bin(buffer[j, i], 4);
    end;

    for b := 0 to 3 do begin
      bpp[b] := '';
      for i := 0 to w2 - 1 do begin
        bpp[b] := bpp[b] + copy(bin, 3 - b + i * 4 + 1, 1);
      end;
    end;

    for b := 0 to 3 do begin
      for x := 0 to w8 - 1 do begin
        bin8[x] := '';
        for y := 0 to 7 do begin
          bin8[x] := bin8[x] + copy(bpp[b], y + x * 8 + 1, 1);
        end;
      end;
      for x := 0 to w8 - 1 do begin
        array8[x] := bin2dec(bin8[x]);
      end;
      ms.write(array8[0], w8);
    end;
  end;

  // save to .raw
  fn := gCurDir + '\output\amiga-swos\grafs\' + sss.folder + '.RAW';
  ms.SaveToFile(fn);
  ms.Free;

  // run rnc pack
  rncPack(fn);
end;

function TSpriteEncoderAmiga.isSameMatrix(za, zb: TPitchBitmapItem): boolean;
var
  i, j, cnt : integer;
  ret : boolean;
begin
  ret := false;
  cnt := 0;
  for j := 0 to 15 do begin
    for i := 0 to 15 do begin
      if za.bit_array[j, i] = zb.bit_array[j, i] then begin
        inc(cnt);
      end;
    end;
  end;

  if cnt = 256 then begin
    ret := true;
  end
  else begin
    ret := false;
  end;

  result := ret;
end;

function TSpriteEncoderAmiga.pitchMatrixProcessing(zj, zi: integer): integer;
var
  i, j : integer;
  find : boolean;
  a, b : TPitchBitmapItem;
  cnt, find_number : integer;
begin
  a := pitch_bitmap.bit_map[zj, zi];
  find := false;

  for i := 0 to pitch_sprite_cnt - 1 do begin
    b := pitch_sprite[i];
    if IsSameMatrix(a, b) = True then begin
      find := true;
      find_number := i;
      break;
    end;
  end;

  if find = True then begin
    result := find_number;
  end
  else begin // New
    inc(pitch_sprite_cnt);
    setlength(pitch_sprite, pitch_sprite_cnt);
    pitch_sprite[pitch_sprite_cnt - 1] := a;
    find_number := pitch_sprite_cnt - 1;

    result := find_number;
  end;
end;

procedure TSpriteEncoderAmiga.makeWord;
var
  i : integer;
  b : string;
begin
  proc_bin := '';
  for i := 0 to 15 do begin
     proc_bin := proc_bin + dec2bin(input_pixel[i], 4);
  end;

  b := '';
  for i := 0 to 7 do begin
    b := b + copy(proc_bin, 3 + i * 4 + 1, 1);
  end;
  output_byte[0] := bin2dec(b);

  b := '';
  for i := 0 to 7 do begin
    b := b + copy(proc_bin, 35 + i * 4 + 1, 1);
  end;
  output_byte[1] := bin2dec(b);

  b := '';
  for i := 0 to 7 do begin
    b := b + copy(proc_bin, 2 + i * 4 + 1, 1);
  end;
  output_byte[2] := bin2dec(b);

  b := '';
  for i := 0 to 7 do begin
    b := b + copy(proc_bin, 34 + i * 4 + 1, 1);
  end;
  output_byte[3] := bin2dec(b);

  b := '';
  for i := 0 to 7 do begin
    b := b + copy(proc_bin, 1 + i * 4 + 1, 1);
  end;
  output_byte[4] := bin2dec(b);

  b := '';
  for i := 0 to 7 do begin
    b := b + copy(proc_bin, 33 + i * 4 + 1, 1);
  end;
  output_byte[5] := bin2dec(b);

  b := '';
  for i := 0 to 7 do begin
    b := b + copy(proc_bin, 0 + i * 4 + 1, 1);
  end;
  output_byte[6] := bin2dec(b);

  b := '';
  for i := 0 to 7 do begin
    b := b + copy(proc_bin, 32 + i * 4 + 1, 1);
  end;
  output_byte[7] := bin2dec(b);
end;

procedure TSpriteEncoderAmiga.makeMap(bmp : TBitmap; pIdx : integer; testMode : boolean);
var
  w, h : integer;
  row : pByteArray;
  i, j, k, x, y, b : integer;
  j_st, j_en, i_st, i_en, kj, ki, aj, ai : integer;
  mat, idx : integer;
  p, p2, pr, h80, _b : integer;

  buffer : array of array of byte;
  bin : string;
  bpp : array[0..3] of string;
  buffer256 : array[0..255] of byte;
  buffer128 : array[0..127] of byte;

  ms : TMemoryStream;
  fn : string;
begin
  if testMode = true then begin
    gProgessStatus.init;
  end;
  //else begin
  //  gProgessStatus.show('Pitch ' + inttostr(pIdx + 1) + ' files are being created...');
  //end;

  // set dimension
  w := bmp.Width;
  h := bmp.Height;
  setlength(buffer, h, w);

  // init buffer
  for j := 0 to h - 1 do begin
    row := bmp.ScanLine[j];
    for i := 0 to w - 1 do begin
      buffer[j, i] := row[i];
    end;
  end;

  // make pitch_bitmap
  for j := 0 to 54 do begin
    j_st := j * 16;
    j_en := 15 + j * 16;
    for i := 0 to 41 do begin
      i_st := i * 16;
      i_en := 15 + i * 16;

      aj := -1;
      for kj := j_st to j_en do begin
        inc(aj);
        ai := -1;
        for ki := i_st to i_en do begin
          inc(ai);
          pitch_bitmap.bit_map[j, i].bit_array[aj, ai] := buffer[kj, ki];
        end;
      end;
    end;
  end;
  if testMode = true then gProgessStatus.setPosition('Pitch files are being created...', 25, 100);

  // make pitch_matrix
  // -- init
  for j := 0 to 54 do begin
    for i := 0 to 41 do begin
      pitch_matrix_byte[j, i] := 0;
      pitch_matrix[j, i].b1 := 0;
      pitch_matrix[j, i].b2 := 0;
      pitch_matrix[j, i].b3 := 0;
      pitch_matrix[j, i].b4 := 0;
    end;
  end;
  pitch_sprite_cnt := 0;
  setlength(pitch_sprite, 0);

  // -- make
  for j := 0 to 54 do begin
    for i := 0 to 41 do begin
      mat := pitchMatrixProcessing(j, i);
      pitch_matrix_byte[j, i] := mat;
    end;
  end;
  if testMode = true then gProgessStatus.setPosition('Pitch files are being created...', 50, 100);

  // Create memory stream
  ms := TMemoryStream.Create;
  ms.Clear;

  // make .map
  // -- step 1 (index : .blk)
  for j := 0 to 54 do begin
    for i := 0 to 41 do begin
      p := pitch_matrix_byte[j, i];
      p2 := p div 2;
      pr := p mod 2;
      if pr = 0 then begin
        h80 := 0;
      end
      else begin
        h80 := 128;
      end;
      pitch_matrix[j, i].b1 := 0;
      pitch_matrix[j, i].b2 := 0;
      pitch_matrix[j, i].b3 := p2;
      pitch_matrix[j, i].b4 := h80;
    end;
  end;
  ms.Write(pitch_matrix, sizeof(pitch_matrix));

  if testMode = true then gProgessStatus.setPosition('Pitch files are being created...', 75, 100);

  // -- step 2 (pixel: .dat)
  for k := 0 to pitch_sprite_cnt - 1 do begin
    _b := -1;
    for j := 0 to 15 do begin
      for i := 0 to 15 do begin
        inc(_b);
        buffer256[_b] := pitch_sprite[k].bit_array[j, i];
      end;
    end;
    for i := 0 to 15 do begin
      for j := 0 to 15 do begin
        input_pixel[j] := buffer256[i * 16 + j];
      end;
      makeWord;
      ms.Write(output_byte, sizeof(output_byte));
    end;
  end;
  frmMain.panMaxTilesAmiga.Caption := 'Max Tiles : ' + inttostr(pitch_sprite_cnt);

  if testMode = true then gProgessStatus.setPosition('Pitch files are being created...', 100, 100);

  // save to .map
  if testMode = True then begin
    for i := 0 to 5 do begin
      fn := gCurDir + '\output\amiga-swos\grafs\SWCPICH' + inttostr(i + 1) + '.MAP';
      ms.SaveToFile(fn);
    end;
  end
  else begin
    fn := gCurDir + '\output\amiga-swos\grafs\SWCPICH' + inttostr(pIdx + 1) + '.MAP';
    ms.SaveToFile(fn);
  end;
  ms.Free;

  // run rnc pack
  rncPack(fn);

  if testMode = true then gProgessStatus.close;
end;

procedure TPitchEncoder.init;
begin
  bmpRender := TBitmap.Create;
end;

procedure TPitchEncoder.close;
begin
  bmpRender.Free;
end;

procedure TPitchEncoder.clear;
begin
  //bmpRender.Assign(nil);
  bmpRender.LoadFromFile(gCurDir + '\engine\component\blank.bmp');
end;

procedure TPitchEncoder.render(lIdx : integer; pls : TPitchLayerSetup);
var
  i, j : integer;
  bmp : TBitmap;
  fn : string;
  c : TRGBTriple;
begin
  fn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + frmMain.getUncoloredName( pls.selectedFile ) + '.bmp';
  if FileExists(fn) = False then begin
    ShowMessage('File not found: ' + fn);
    exit;
  end;

  bmp := TBitmap.Create;
  bmp.LoadFromFile(fn);

  if      bmp.Width = 672 then begin
    // for `field\crowd`
    if pls.subFolder = 'crowd' then begin

      // Adjust object shadow color (outer-1, adboards*, benches, bench-staffs, crowd, staffs-top, staffs-bottom)
      // - Change color to (0, 0) pixel color of outer-1 layer
      if gAdjustObjectShadowColor = True then begin
        if gShadowMaker.layerCheckForAdjustColor(pls) = True then begin
          gShadowMaker.setup(pls);
          gShadowMaker.load;

          gShadowMaker.adjustColor;
          gShadowMaker.setup(pls);
          gShadowMaker.save(lIdx, false);
          pls := gShadowMaker.pitchLayerSetup;
          fn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + pls.selectedFile + '.bmp';
          bmp.LoadFromFile(fn);

          //frmMain.lvwPitchLayerSetup.items[lIdx].Update;
          frmMain.updatePitchLayerSetupItem(lIdx);
        end;
      end;

      if gShadowMaker.layerCheck(pls) = True then begin
        gShadowMaker.setup(pls);
        gShadowMaker.load;
        gShadowMaker.replaceShadowColorInBitmap(bmp, gShadowMaker.shadowColor);
      end;

      BitBlt(bmpRender.Canvas.Handle, 0, 0, 672, 16, bmp.Canvas.Handle, 0, 0, SRCCOPY);
      TransparentBlt(bmpRender.Canvas.Handle, 0, 16, 672, 880-16, bmp.Canvas.Handle, 0, 16, 672, 880-16, RGB(112, 144, 0));
    end
    else begin

      // Adjust object shadow color (outer-1, adboards*, benches, bench-staffs, crowd, staffs-top, staffs-bottom)
      // - Change color to (0, 0) pixel color of outer-1 layer
      if gAdjustObjectShadowColor = True then begin
        if gShadowMaker.layerCheckForAdjustColor(pls) = True then begin
          gShadowMaker.setup(pls);
          gShadowMaker.load;

          gShadowMaker.adjustColor;
          gShadowMaker.setup(pls);
          gShadowMaker.save(lIdx, false);
          pls := gShadowMaker.pitchLayerSetup;
          fn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + pls.selectedFile + '.bmp';
          bmp.LoadFromFile(fn);

          //frmMain.lvwPitchLayerSetup.items[lIdx].Update;
          frmMain.updatePitchLayerSetupItem(lIdx);
        end;

        // change shadow color of adboards
        if pos('adboards-', pls.subFolder) > 0 then begin
          gAdboardEncoder.setup(pls);
          gAdboardEncoder.load;
          gAdboardEncoder.draw;
          gAdboardEncoder.save;
        end;
      end;

      // fill rect for full scale style layers
      if (pls.subFolder = 'pattern-1') or  (pls.subFolder = 'pattern-2') or (pls.subFolder = 'pattern-3') or
         (pls.subFolder = 'outer-1') or  (pls.subFolder = 'outer-2') then begin
         //c.rgbtRed := 112; c.rgbtGreen := 144; c.rgbtBlue := 0;
         //gAdboardEncoder.drawFillRect(bmp, 0, 16*1, 672, 16*4, c);
      end;

      if gShadowMaker.layerCheck(pls) = True then begin
        gShadowMaker.setup(pls);
        gShadowMaker.load;
        gShadowMaker.replaceShadowColorInBitmap(bmp, gShadowMaker.shadowColor);
      end;

      TransparentBlt(bmpRender.Canvas.Handle, 0, 0, 672, 880, bmp.Canvas.Handle, 0, 0, 672, 880, RGB(112, 144, 0));
    end;
  end
  // for `background\pattern-1`
  else if bmp.Width = 96 then begin
    for j := 0 to 8 do begin
      for i := 0 to 6 do begin
        TransparentBlt(bmpRender.Canvas.Handle, 0 + i * 96, 16*4 + j * 96, 96, 96, bmp.Canvas.Handle, 0, 0, 96, 96, RGB(112, 144, 0));
      end;
    end;
    //bmpRender.SaveToFile(gCurDir + '\a.bmp');
  end
  else begin
    for j := 0 to 13 do begin
      for i := 0 to 10 do begin
        TransparentBlt(bmpRender.Canvas.Handle, 0 + i * 64, 16*4 + j * 64, 64, 64, bmp.Canvas.Handle, 0, 0, 64, 64, RGB(112, 144, 0));
      end;
    end;
    //bmpRender.SaveToFile(gCurDir + '\a.bmp');
  end;

  bmp.Free;
end;

{ TProject }
procedure TProject.setProjectName(pName : string);
begin
  projectName := pName; // 'default';
  setCaption;
end;

procedure TProject.init;
var
  i, j, k : integer;
begin
  enableRevolvingAdboards := 1;
  enableCornerFlags := 1;
  improvedPitchPalette := 1;
  recreateSpriteFiles := 1;
  runSWOS := 1;

  spriteSheetFilesCnt := gSpriteSheetSetupCnt; // 36;
  setlength(spriteSheetFiles, spriteSheetFilesCnt);
  for i := 0 to spriteSheetFilesCnt - 1 do begin
    spriteSheetFiles[i] := 'default';
  end;

  spriteSheetFilesCntAmiga := gSpriteSheetSetupCntAmiga; // 18;
  setlength(spriteSheetFilesAmiga, spriteSheetFilesCntAmiga);
  for i := 0 to spriteSheetFilesCntAmiga - 1 do begin
    spriteSheetFilesAmiga[i] := 'default';
  end;

  pitchLayerFilesCnt := gPitchLayerSetupCnt;
  for j := 0 to MAX_PITCH - 1 do begin
    for i := 0 to pitchLayerFilesCnt - 1 do begin
      pitchLayerFiles[j, i] := 'default';
    end;
    for i := 6 to 13 do begin
      pitchLayerFiles[j, i] := 'blank';
    end;
    if j = 5 then begin
      pitchLayerFiles[j, 4] := 'blank';
      pitchLayerFiles[j,18] := 'no-animation';
      pitchLayerFiles[j,19] := 'blank';
      pitchLayerFiles[j,20] := 'blank';
    end;
  end;

  (*
  for j := 0 to MAX_PITCH - 1 do begin
    for i := 0 to MAX_PITCH_LAYER - 1 do begin
      notes[j, i].Clear;
      notesCnt[j, i] := 0;
    end;
  end;
  *)
end;

procedure TProject.load;
var
  fn : string;
  fp : textfile;
  i, j, k : integer;
  dm : string;
begin
  fn := gCurDir + '\project\' + projectName + '.prj';
  if FileExists(fn) = false then begin
    init;
    save;
    exit;
  end;

  assignfile(fp, fn);
  reset(fp);

  readln(fp, dm);
  enableRevolvingAdboards := strtoint(dm);
  readln(fp, dm);
  enableCornerFlags := strtoint(dm);
  readln(fp, dm);
  improvedPitchPalette := strtoint(dm);

  readln(fp, dm);
  recreateSpriteFiles := strtoint(dm);
  readln(fp, dm);
  runSWOS := strtoint(dm);

  readln(fp, dm);
  spriteSheetFilesCnt := strtoint(dm);
  setlength(spriteSheetFiles, spriteSheetFilesCnt);
  for i := 0 to spriteSheetFilesCnt - 1 do begin
    readln(fp, dm);
    spriteSheetFiles[i] := dm;
  end;

  readln(fp, dm);
  spriteSheetFilesCntAmiga := strtoint(dm);
  setlength(spriteSheetFilesAmiga, spriteSheetFilesCntAmiga);
  for i := 0 to spriteSheetFilesCntAmiga - 1 do begin
    readln(fp, dm);
    spriteSheetFilesAmiga[i] := dm;
  end;

  readln(fp, dm);
  pitchLayerFilesCnt := strtoint(dm);
  for j := 0 to MAX_PITCH - 1 do begin
    for i := 0 to pitchLayerFilesCnt - 1 do begin
      readln(fp, dm);
      pitchLayerFiles[j, i] := dm;
    end;
  end;

  (*
  for j := 0 to MAX_PITCH - 1 do begin
    for i := 0 to MAX_PITCH_LAYER - 1 do begin
      readln(fp, dm);
      notesCnt[j, i] := strtoint(dm);
      for k := 0 to notesCnt[j, i] - 1 do begin
        readln(fp, dm);
        notes[j, i].Add(dm)
      end;
    end;
  end;
  *)

  closefile(fp);
end;

procedure TProject.save;
var
  fn : string;
  fp : textfile;
  i, j, k : integer;
  dm : string;
begin
  fn := gCurDir + '\project\' + projectName + '.prj';
  assignfile(fp, fn);
  rewrite(fp);

  dm := inttostr(enableRevolvingAdboards);
  writeln(fp, dm);
  dm := inttostr(enableCornerFlags);
  writeln(fp, dm);
  dm := inttostr(improvedPitchPalette);
  writeln(fp, dm);

  dm := inttostr(recreateSpriteFiles);
  writeln(fp, dm);
  dm := inttostr(runSWOS);
  writeln(fp, dm);

  dm := inttostr(spriteSheetFilesCnt);
  writeln(fp, dm);
  for i := 0 to spriteSheetFilesCnt - 1 do begin
    dm := spriteSheetFiles[i];
    writeln(fp, dm);
  end;

  dm := inttostr(spriteSheetFilesCntAmiga);
  writeln(fp, dm);
  for i := 0 to spriteSheetFilesCntAmiga - 1 do begin
    dm := spriteSheetFilesAmiga[i];
    writeln(fp, dm);
  end;

  dm := inttostr(pitchLayerFilesCnt);
  writeln(fp, dm);
  for j := 0 to MAX_PITCH - 1 do begin
    for i := 0 to pitchLayerFilesCnt - 1 do begin
      dm := pitchLayerFiles[j, i];
      writeln(fp, dm);
    end;
  end;

  (*
  for j := 0 to MAX_PITCH - 1 do begin
    for i := 0 to MAX_PITCH_LAYER - 1 do begin
      dm := inttostr(notesCnt[j, i]);
      writeln(fp, dm);
      for k := 0 to notesCnt[j, i] - 1 do begin
        dm := notes[j, i].Strings[k];
        writeln(fp, dm);
      end;
    end;
  end;
  *)

  closefile(fp);
end;

procedure TProject.putToUI;
var
  i, j : integer;
begin
  if enableRevolvingAdboards = 1 then
    frmMain.chkEnableRevolvingAdboards.Checked := true
  else
    frmMain.chkEnableRevolvingAdboards.Checked := false;

  if enableCornerFlags = 1 then
    frmMain.chkEnableCornerFlags.Checked := true
  else
    frmMain.chkEnableCornerFlags.Checked := false;

  if improvedPitchPalette = 1 then
    frmMain.chkImprovedPitchPalette.Checked := true
  else
    frmMain.chkImprovedPitchPalette.Checked := false;

  if recreateSpriteFiles = 1 then
    frmMain.chkRecreateSpriteFiles.Checked := true
  else
    frmMain.chkRecreateSpriteFiles.Checked := false;
  if runSWOS = 1 then
    frmMain.chkRunSWOS.Checked := true
  else
    frmMain.chkRunSWOS.Checked := false;

  for i := 0 to spriteSheetFilesCnt - 1 do begin
    gSpriteSheetSetup[i].selectedFile := spriteSheetFiles[i];
  end;

  for i := 0 to spriteSheetFilesCntAmiga - 1 do begin
    gSpriteSheetSetupAmiga[i].selectedFile := spriteSheetFilesAmiga[i];
  end;

  for j := 0 to MAX_PITCH - 1 do begin
    for i := 0 to pitchLayerFilesCnt - 1 do begin
      gPitchLayerSetup[j, i].selectedFile  := pitchLayerFiles[j, i];
    end;
  end;

  frmMain.chkEnableRevolvingAdboardsClick(Nil);
end;

procedure TProject.getFromUI;
var
  i, j : integer;
begin
  if frmMain.chkEnableRevolvingAdboards.Checked = true then
    enableRevolvingAdboards := 1
  else
    enableRevolvingAdboards := 0;

  if frmMain.chkEnableCornerFlags.Checked = true then
    enableCornerFlags := 1
  else
    enableCornerFlags := 0;

  if frmMain.chkImprovedPitchPalette.Checked = true then
    improvedPitchPalette := 1
  else
    improvedPitchPalette := 0;

  if frmMain.chkRecreateSpriteFiles.Checked = true then
    recreateSpriteFiles := 1
  else
    recreateSpriteFiles := 0;

  if frmMain.chkRunSWOS.Checked = true then
    runSWOS := 1
  else
    runSWOS := 0;

  for i := 0 to spriteSheetFilesCnt - 1 do begin
    spriteSheetFiles[i] := gSpriteSheetSetup[i].selectedFile;
  end;
  for i := 0 to spriteSheetFilesCntAmiga - 1 do begin
    spriteSheetFilesAmiga[i] := gSpriteSheetSetupAmiga[i].selectedFile;
  end;

  for j := 0 to MAX_PITCH - 1 do begin
    for i := 0 to pitchLayerFilesCnt - 1 do begin
      pitchLayerFiles[j, i] := gPitchLayerSetup[j, i].selectedFile;
    end;
  end;
end;

procedure TfrmMain.centerForm(frm : TForm);
var
  ml, mt, mw, mh : integer;
  fl, ft, fw, fh : integer;
  monID : integer;
begin
  monID := gGlobalOptions.monitorID;

  if monID > Screen.MonitorCount - 1 then begin
    monID := 0;
  end;

  fl := frm.Left;
  ft := frm.Top;
  fw := frm.Width;
  fh := frm.Height;

  ml := Screen.Monitors[monID].Left;
  mt := Screen.Monitors[monID].Top;
  mw := Screen.Monitors[monID].Width;
  mh := Screen.Monitors[monID].Height;

  frm.Left := ml + trunc((mw - fw) / 2);
  frm.Top := trunc((mh - fh) / 2);
  frm.Update;
end;

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  gEnableShowAdboardsLayout := True;
  gEnableAdboardCheckBoxClicked := True;

  Application.HintColor := clLime;
  Application.HintPause := 500;
  Application.HintHidePause := 4500;

  gCurDir := GetCurrentDir;

  gSpriteEncoder := TSpriteEncoder.Create;
  gSpriteEncoder.curDir := GetCurrentDir;
  gSpriteEncoder.setDebugConsole(memDebug, False);
  gSpriteEncoder.setPreviewImage(imgSpriteSheetPreview, True);

  gSpriteEncoder.setWorkDir(gCurDir + '\output\swos-2020');
  gSpriteEncoder.setImageSpriteSheet(imgDebug);
  gSpriteEncoder.loadSpriteInfo;
  gSpriteEncoder.loadSpriteIndex;

  gSpriteEncoderAmiga := TSpriteEncoderAmiga.Create;

  gPitchEncoder := TPitchEncoder.Create;
  gPitchEncoder.init;
  gPitchEncoder.clear;

  gAdboardEncoder := TAdboardEncoder.Create;
  gAdboardEncoder.init;

  gPaletteChanger := TPaletteChanger.Create;

  gProject := TProject.Create;  gProject.alloc;
  sProject := TProject.Create;  sProject.alloc;
  cProject := TProject.Create;  cProject.alloc;

  gTutorial := TTutorial.Create;
  gTutorial.init;
  gNote := TNote.Create;
  gNote.load;

  gShadowEncoder := TShadowEncoder.Create;

  gCrowdMaker := TCrowdMaker.Create;

  gPitchDatBlkEncoder := TPitchDatBlkEncoder.Create;
  gGlobalOptions := TGlobalOptions.Create;
  gGlobalOptions.load;
  gGlobalOptions.putToUI;

  gShadowMaker := TShadowMaker.Create;
  gAmigaPaletteConverter := TAmigaPaletteConverter.Create;
  gAmigaPaletteConverter.loadPalette;

  gProgessStatus := TProgressStatus.Create;

  gVirtualTabControl := TVirtualTabControl.Create;
  gVirtualTabControl.init(frmMain, panPitch1, panPitch2, panPitch3, panPitch4, panPitch5, panPitch6);
  gVirtualTabControl.selectTab(0);

  gProgramStarted := False;
  gBmpCreation := False;
  gAdjustObjectShadowColor := False;
  //gPixelEditor := 'gimp';

  gAdboardsSelectorOnPitch := TAdboardsSelectorOnPitch.Create;
  gAdboardsSelectorOnPitch.init;

  DEFAULT_PROJECT_PROTECTED := true;

  if FileExists(gCurDir + '\' + 'developers.key') then begin
    tabDefaultSprites.TabVisible := True;
    tabDebug.TabVisible := True;
    tabTemp.TabVisible := True;
  end
  else begin
    tabDefaultSprites.TabVisible := False;
    tabDebug.TabVisible := False;
    tabTemp.TabVisible := False;
  end;

  frmMain.DoubleBuffered := True;
  pageMain.DoubleBuffered := True;
  tabSprites.DoubleBuffered := True;
  tabSpritesAmiga.DoubleBuffered := True;
  tabPitches.DoubleBuffered := True;

  lvwSpriteSheetSetupDefault.DoubleBuffered := true;
  lvwSpriteSheetSetup.DoubleBuffered := true;
  lvwSpriteSheetSetupAmiga.DoubleBuffered := true;
  lvwPitchLayerSetup.DoubleBuffered := true;
  fileSSList.DoubleBuffered := true;
  fileSSList0.DoubleBuffered := true;
  fileSSListAmiga.DoubleBuffered := true;
  fileSSList0Amiga.DoubleBuffered := true;
  filePLList.DoubleBuffered := true;
  filePLList0.DoubleBuffered := true;

  chkAdboardsNormal.DoubleBuffered := True;
  chkAdboardsTop.DoubleBuffered := True;
  chkAdboardsLeftTop.DoubleBuffered := True;
  chkAdboardsRightTop.DoubleBuffered := True;
  chkAdboardsLeftBottom.DoubleBuffered := True;
  chkAdboardsRightBottom.DoubleBuffered := True;
  chkAdboardsBottom.DoubleBuffered := True;
  chkAdboardsBottom2.DoubleBuffered := True;

  //pageMain.ActivePage := tabPitches;
  //pageMain.ActivePage := tabSpritesAmiga;

  //SendMessage(filePLList.Handle, LB_SETHORIZONTALEXTENT, 300, 0);
  tabNoOptions.TabVisible := True;
  tabAdboardsSetup.TabVisible := False;
  tabShadowColorOption.TabVisible := False;

  initImageScaleFactorCombobox;
  pagePitchesPreview.ActivePage := tabPitchPreview;

  //registerMyHotkeys;  
end;

procedure TfrmMain.FormActivate(Sender: TObject);
var
  i : integer;
begin
  //showmessage( getSWOS2020Directory );

  if gProgramStarted = false then begin
    centerForm(TForm(frmMain));
    if gGlobalOptions.maximizeWindow = 1 then begin
      frmMain.WindowState := wsMaximized;
    end;

    loadSpriteSheetSetup;
    loadSpriteSheetSetupAmiga;
    loadPitchLayerSetup;

    for i := 0 to gPitchLayerSetupCnt - 1 do begin
      gLayerFiles[i] := TStringList.Create;
    end;

    fillSpriteSheetSetup;
    fillSpriteSheetSetupAmiga;
    fillPitchLayerSetup;

    loadProject;

    gProgramStarted := true;
  end;
  //panTutorialPageMove.Width := 75;
end;

procedure TfrmMain.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
var
  i : integer;
begin
  gProject.getFromUI;
  if projectModified then begin
    //if MessageDlg('Are you sure to save current project?', mtConfirmation, mbOkCancel, 0) = mrOk then begin
    if TUtil.yesnoMsgBox(frmMain.Handle, 'Are you sure to save current project?', 'Graphics Composer') = IDYES then begin
      gProject.save;
    end;
  end;

  //if TUtil.yesnoMsgBox(frmMain.Handle, 'Do you want to create and transfer to DLC?', 'Graphics Composer') = IDYES then begin
    mnuCreateAndPublishClick(nil);
  //end;

  gSpriteEncoder.free;

  gPitchEncoder.close;
  gPitchEncoder.free;

  gSpriteEncoderAmiga.Free;

  gAdboardEncoder.getFromUI;
  gAdboardEncoder.close;
  gAdboardEncoder.Free;

  gProject.saveLatestProjectName;

  gProject.close; gProject.free;
  sProject.close; sProject.free;
  cProject.close; cProject.free;

  gTutorial.Free;
  gNote.save;
  gNote.Free;

  gPaletteChanger.Free;
  gShadowEncoder.Free;

  gCrowdMaker.Free;

  gPitchDatBlkEncoder.Free;
  gGlobalOptions.getFromUI;
  gGlobalOptions.save;
  gGlobalOptions.Free;

  gShadowMaker.Free;
  gAmigaPaletteConverter.Free;
  gProgessStatus.Free;

  gRandomAdboardPool.Free;

  gAdboardsSelectorOnPitch.close;
  gAdboardsSelectorOnPitch.free;

  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    gLayerFiles[i].Free;
  end;

  //unregisterMyHotkeys;

  CanClose := True; 
end;

procedure TfrmMain.lvwSpriteSheetSetupDefaultDblClick(Sender: TObject);
begin
  btnCreateSpriteSheetClick(nil);
end;

procedure TfrmMain.btnTest0Click(Sender: TObject);
var
  i : integer;
begin
  memDebug.Lines.Clear;

  for i := 0 to MAX_SPRITES - 1 do begin
    //memDebug.Lines.Add(inttostr(i) + ' : ' + inttostr(gSpriteEncoder.spriteIndex[i]));
    memDebug.Lines.Add(inttostr(gSpriteEncoder.spriteIndex[i]));
  end;
end;

procedure TfrmMain.btnTest1Click(Sender: TObject);
var
  sss : TSpriteSheetSetup;
begin
  memDebug.Clear;

  convertCurrentSpriteSheet;

  (*
  Screen.Cursor := crHourGlass;
  gSpriteEncoder.setSpriteSheet('spr0000.bmp', 6, 6, 1, 1);
  //gSpriteEncoder.setSpriteSheet('spr0227.bmp', 16, 18, 1, 1);
  gSpriteEncoder.init(0, 0);
  //gSpriteEncoder.init(0, 227);
  gSpriteEncoder.encode;
  gSpriteEncoder.save;
  Screen.Cursor := crDefault;
  *)
end;

procedure TfrmMain.Button6Click(Sender: TObject);
begin
  //gSpriteEncoder.loadBitmapPixels(strtoint(edtSprIdx.Text));
end;

procedure TfrmMain.loadSpriteSheetSetup;
var
  fp : TextFile;
  fn : string;
  dm : string;
  ts : tstringlist;
  cntDefault, cnt : integer;
begin
  ts := tstringlist.Create;;

  fn := gCurDir + '\engine\' + 'sprite-sheet-setup.csv';
  assignfile(fp, fn);
  reset(fp);

  readln(fp, dm);
  cntDefault := 0;
  cnt := 0;
  while not eof(fp) do begin
    readln(fp, dm);
    ts.CommaText := dm;

    // default
    inc(cntDefault);
    SetLength(gSpriteSheetSetupDefault, cntDefault);
    with gSpriteSheetSetupDefault[cntDefault - 1] do  begin
      startIdx := strtoint(ts[0]);
      endIdx   := strtoint(ts[1]);
      count    := strtoint(ts[2]);
      width    := strtoint(ts[3]);
      height   := strtoint(ts[4]);
      cols     := strtoint(ts[5]);
      rows     := strtoint(ts[6]);
      folderName := ts[7];
      fileName   := ts[8];
    end;

    if (ts[9] <> 'hidden') then begin
      inc(cnt);
      SetLength(gSpriteSheetSetup, cnt);
      with gSpriteSheetSetup[cnt - 1] do  begin
        startIdx := strtoint(ts[0]);
        endIdx   := strtoint(ts[1]);
        count    := strtoint(ts[2]);
        width    := strtoint(ts[3]);
        height   := strtoint(ts[4]);
        cols     := strtoint(ts[5]);
        rows     := strtoint(ts[6]);
        folderName := ts[7];
        fileName   := ts[8];
      end;
    end;
  end;

  gSpriteSheetSetupDefaultCnt := cntDefault;
  gSpriteSheetSetupCnt := cnt;

  closefile(fp);
  ts.Free;
end;

procedure TfrmMain.lvwSpriteSheetSetupDefaultData(Sender: TObject;
  Item: TListItem);
var
  idx : integer;
begin
  idx := Item.Index;
  if idx < 0 then exit;
  
  Item.Caption := inttostr(gSpriteSheetSetupDefault[idx].startIdx);
  Item.SubItems.Add(inttostr(gSpriteSheetSetupDefault[idx].endIdx));
  Item.SubItems.Add(inttostr(gSpriteSheetSetupDefault[idx].count));
  Item.SubItems.Add(inttostr(gSpriteSheetSetupDefault[idx].width));
  Item.SubItems.Add(inttostr(gSpriteSheetSetupDefault[idx].height));
  Item.SubItems.Add(inttostr(gSpriteSheetSetupDefault[idx].cols));
  Item.SubItems.Add(inttostr(gSpriteSheetSetupDefault[idx].rows));
  Item.SubItems.Add(gSpriteSheetSetupDefault[idx].folderName);
  Item.SubItems.Add(gSpriteSheetSetupDefault[idx].fileName);
  Item.SubItems.Add(gSpriteSheetSetupDefault[idx].selectedFile);
end;

procedure TfrmMain.lvwSpriteSheetSetupData(Sender: TObject;
  Item: TListItem);
var
  idx : integer;
begin
  idx := Item.Index;
  if idx < 0 then exit;

  Item.Caption := inttostr(gSpriteSheetSetup[idx].startIdx);
  Item.SubItems.Add(inttostr(gSpriteSheetSetup[idx].endIdx));
  Item.SubItems.Add(inttostr(gSpriteSheetSetup[idx].count));
  Item.SubItems.Add(inttostr(gSpriteSheetSetup[idx].width));
  Item.SubItems.Add(inttostr(gSpriteSheetSetup[idx].height));
  Item.SubItems.Add(inttostr(gSpriteSheetSetup[idx].cols));
  Item.SubItems.Add(inttostr(gSpriteSheetSetup[idx].rows));
  Item.SubItems.Add(gSpriteSheetSetup[idx].folderName);
  Item.SubItems.Add(gSpriteSheetSetup[idx].fileName);
  Item.SubItems.Add(gSpriteSheetSetup[idx].selectedFile);
end;

procedure TfrmMain.btnCreateSpriteSheetClick(Sender: TObject);
var
   sss : TSpriteSheetSetup;
   idx : integer;
begin
   idx := lvwSpriteSheetSetupDefault.ItemIndex;
   if idx < 0 then exit;

   sss := getSpriteSheetSetup(lvwSpriteSheetSetupDefault, lvwSpriteSheetSetupDefault.ItemIndex);
   gSpriteEncoder.createSpriteSheetFile(sss);
end;

procedure TfrmMain.btnCreateAllSpriteSheetClick(Sender: TObject);
var
  i, n : integer;
begin
  Screen.Cursor := crHourGlass;

  n := lvwSpriteSheetSetupDefault.Items.Count;

  for i := 0 to n - 1 do begin
    lvwSpriteSheetSetupDefault.ItemIndex := i;
    btnCreateSpriteSheetClick(nil);
  end;

  Screen.Cursor := crDefault;
end;

procedure TfrmMain.lvwSpriteSheetSetupExit(Sender: TObject);
var
  litm : TListItem;
  r : TRect;
begin
  if TListView(Sender).itemindex < 0 then exit;
  litm := TListView(Sender).Items[ TListView(Sender).itemindex ];
  r := litm.DisplayRect(drBounds);

  TListView(Sender).Canvas.Brush.Color := clRed;
  TListView(Sender).Canvas.FrameRect(r);
end;

function TfrmMain.getSpriteSheetSetup(lvw : TListView; idx : integer) : TSpriteSheetSetup;
var
  sss : TSpriteSheetSetup;
begin
  sss.startIdx := strtoint( lvw.Items[idx].Caption );
  sss.endIdx   := strtoint( lvw.Items[idx].SubItems[0] );

  sss.width  := strtoint( lvw.Items[idx].SubItems[2] );
  sss.height := strtoint( lvw.Items[idx].SubItems[3] );

  sss.cols := strtoint( lvw.Items[idx].SubItems[4] );
  sss.rows := strtoint( lvw.Items[idx].SubItems[5] );

  sss.folderName := lvw.Items[idx].SubItems[6];
  sss.fileName   := lvw.Items[idx].SubItems[7];

  sss.selectedFile := lvw.Items[idx].SubItems[8];

  result := sss;
end;

procedure TfrmMain.mnuQuitClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmMain.setSpriteSheetFileList(sss: TSpriteSheetSetup);
var
  i : integer;
begin
  fileSSList0.Mask := gCurDir + '\engine\sprite-sheet\' + sss.folderName + '\' + sss.fileName + '\*.bmp';
  fileSSList0.Update;

  fileSSList.Clear;

  for i := 0 to fileSSList0.Count - 1 do begin
    if pos('-default.bmp', fileSSList0.Items[i]) > 0 then begin
      fileSSList.Items.Add(SSS_Strip(sss, fileSSList0.Items[i]));
      break;
    end;
  end;

  for i := 0 to fileSSList0.Count - 1 do begin
    if pos('-blank.bmp', fileSSList0.Items[i]) > 0 then begin
      fileSSList.Items.Add(SSS_Strip(sss, fileSSList0.Items[i]));
      break;
    end;
  end;

  for i := 0 to fileSSList0.Count - 1 do begin
    if (pos('-default.bmp', fileSSList0.Items[i]) = 0) and (pos('-blank.bmp', fileSSList0.Items[i]) = 0) then begin
      fileSSList.Items.Add(SSS_Strip(sss, fileSSList0.Items[i]));
    end;
  end;

  panSpriteSheetFiles.Caption := 'Sprite Sheet Files (' + inttostr(fileSSList.Count) + ')';
  fileSSList.Refresh;
end;

(*
procedure TfrmMain.setPitchLayerFileList(pls: TPitchLayerSetup);
var
  i : integer;
begin
  filePLList0.Mask := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\*.bmp';
  filePLList0.Update;

  filePLList.Clear;

  for i := 0 to filePLList0.Count - 1 do begin
    if pos('-default.bmp', filePLList0.Items[i]) > 0 then begin
      filePLList.Items.Add(PLS_Strip(pls, filePLList0.Items[i]));
      break;
    end;
  end;

  for i := 0 to filePLList0.Count - 1 do begin
    if pos('-blank.bmp', filePLList0.Items[i]) > 0 then begin
      filePLList.Items.Add(PLS_Strip(pls, filePLList0.Items[i]));
      break;
    end;
  end;

  for i := 0 to filePLList0.Count - 1 do begin
    if (pos('-default.bmp', filePLList0.Items[i]) = 0) and (pos('-blank.bmp', filePLList0.Items[i]) = 0) then begin
      filePLList.Items.Add(PLS_Strip(pls, filePLList0.Items[i]));
    end;
  end;

  if pos('adboards-', pls.subFolder) > 0 then begin
    panPitchLayerFiles.Caption := 'Adboards Layout'; //Pitch Component File';
  end
  else begin
    panPitchLayerFiles.Caption := 'Pitch Component Files' + ' (' + inttostr(filePLList.Count) + ')';
  end;

  filePLList.Refresh;

  //horiScrollBar(filePLList, 360);
end;
*)

procedure TfrmMain.setPitchLayerFileList(pls: TPitchLayerSetup);
begin
  setPitchLayerFileListEx(pls, filePLList0, filePLList, panPitchLayerFiles);
end;

procedure TfrmMain.fileSSList0Click(Sender: TObject);
var
  idx : integer;
  fn : string;
  w, h : integer;
begin
  idx := fileSSList.ItemIndex;
  if idx < 0 then exit;

  fn := gCurDir + '\engine\sprite-sheet\' + gCurrentSpriteSheetSetup.folderName + '\' + gCurrentSpriteSheetSetup.fileName + '\' +
        fileSSList.Items[idx];

  imgSpriteSheetPreviewCopy.Bitmap.LoadFromFile(fn);
  imgSpriteSheetPreviewCopy.Scale := getScaleFactorFromCombobox(cmbSpriteSheetPreviewScaleFactor); // getPreviewImageScale;
end;

function TfrmMain.getPreviewImageScale : integer;
begin
  Result := cmbSpriteSheetPreviewScaleFactor.ItemIndex + 1;
end;

function TfrmMain.getPreviewImageScaleAmiga : integer;
begin
  Result := cmbSpriteSheetPreviewScaleFactorAmiga.ItemIndex + 1;
end;

procedure TfrmMain.btnNewClick(Sender: TObject);
var
  frm : TfrmNewSpriteSheet;
begin
  if fileSSList.ItemIndex < 0 then exit;

  frm := TfrmNewSpriteSheet.Create(frmMain);
  frm.ShowModal;
  frm.Free;
end;

function TfrmMain.checkValidName(s: string): boolean;
begin
  s := lowercase(trim(s));
  result := true;

  if s = '' then result := false;
  //if s = 'default' then result := false;
  if (pos('.', s) > 0) or (pos('[', s) > 0) or (pos(']', s) > 0) then result := false;
end;

procedure TfrmMain.lvwSpriteSheetSetupClick(Sender: TObject);
var
   sss : TSpriteSheetSetup;
   idx : integer;
begin
   idx := lvwSpriteSheetSetup.ItemIndex;
   if idx < 0 then exit;

   fileSSList.DoubleBuffered := true;
   sss := getSpriteSheetSetup(lvwSpriteSheetSetup, lvwSpriteSheetSetup.ItemIndex);
   setSpriteSheetFileList(sss);
   fileSSList.DoubleBuffered := false;

   if gProgramStarted = true then begin
     fileSSList.SetFocus;
   end;

   gCurrentSpriteSheetSetup := sss;
   fileSSList.ItemIndex := searchItemIndexInListBox(fileSSList, sss.selectedFile);
   fileSSListClick(nil);
end;

procedure TfrmMain.searchAndSelectFileList(lst : TListBox; itm: string);
var
  i, n : integer;
begin
  n := lst.Count;

  for i := 0 to n - 1 do begin
    if lst.Items[i] = itm then begin
      lst.ItemIndex := i;
      exit;
    end;
  end;
end;

procedure TfrmMain.deleteFilesInFolder(folder : string; msk : string);
var
  i : integer;
begin
  fileTemp.Mask := folder + '\' + msk;
  fileTemp.Update;

  for i := 0 to fileTemp.Count - 1 do begin
    DeleteFile(pchar(folder + '\' + fileTemp.Items[i]));
  end;
end;

procedure TfrmMain.syncDuplicatedSpriteFolder(sss1, sss2 : TSpriteSheetSetup);
var
  fn : string;
  srcFolder, tarFolder : string;
  src, tar : string;
  i : integer;
begin
  // set src and tar folder
  srcFolder := gCurDir + '\engine\sprite-sheet' + '\' + sss1.folderName + '\' + sss1.fileName;
  tarFolder := gCurDir + '\engine\sprite-sheet' + '\' + sss2.folderName + '\' + sss2.fileName;

  // delete files in the sync foler
  deleteFilesInFolder(tarFolder, '*.bmp');

  // copy file
  fileTemp.Mask := srcFolder + '\*.bmp';
  fileTemp.Update;   
  for i := 0 to fileTemp.Count - 1 do begin
    src := srcFolder + '\' + fileTemp.Items[i];
    tar := tarFolder + '\' + StringReplace(fileTemp.Items[i], sss1.fileName, sss2.fileName, [rfReplaceAll, rfIgnoreCase]);
    CopyFile(pchar(src), pchar(tar), false);
  end;
end;

procedure TfrmMain.convertSpriteSheetFunc(sss: TSpriteSheetSetup; itm: string);
var
  fn : string;
  i : integer;
begin
  fn := gCurDir + '\engine\sprite-sheet\' +
        sss.folderName + '\' + sss.fileName + '\' + itm;
  gSpriteEncoder.setSpriteSheet(fn, sss.width, sss.height, sss.cols, sss.rows);
  gSpriteEncoder.open(sss);

  for i := sss.startIdx to sss.endIdx do begin
    gSpriteEncoder.init(i - sss.startIdx, i);
    gSpriteEncoder.encode;
    gSpriteEncoder.save;
  end;
  gSpriteEncoder.close(sss);
end;

procedure TfrmMain.convertSpriteSheet(sss: TSpriteSheetSetup; itm: string);
var
  sss2 : TSpriteSheetSetup;
  itm2 : string;
begin
  // primary
  convertSpriteSheetFunc(sss, itm);

  // duplication process
  if (sss.fileName = 'team1-set1') then begin
    sss2 := getSpriteSheetSetup(lvwSpriteSheetSetupDefault, 25);  // team1-set2
    syncDuplicatedSpriteFolder(sss, sss2);
    itm2 := StringReplace(itm, sss.fileName, sss2.fileName, [rfReplaceAll, rfIgnoreCase]);
    convertSpriteSheetFunc(sss2, itm2);

    sss2 := getSpriteSheetSetup(lvwSpriteSheetSetupDefault, 26);  // team1-set3
    syncDuplicatedSpriteFolder(sss, sss2);
    itm2 := StringReplace(itm, sss.fileName, sss2.fileName, [rfReplaceAll, rfIgnoreCase]);
    convertSpriteSheetFunc(sss2, itm2);
  end;

  if (sss.fileName = 'team2-set1') then begin
    sss2 := getSpriteSheetSetup(lvwSpriteSheetSetupDefault, 28);  // team2-set2
    syncDuplicatedSpriteFolder(sss, sss2);
    itm2 := StringReplace(itm, sss.fileName, sss2.fileName, [rfReplaceAll, rfIgnoreCase]);
    convertSpriteSheetFunc(sss2, itm2);

    sss2 := getSpriteSheetSetup(lvwSpriteSheetSetupDefault, 29);  // team2-set3
    syncDuplicatedSpriteFolder(sss, sss2);
    itm2 := StringReplace(itm, sss.fileName, sss2.fileName, [rfReplaceAll, rfIgnoreCase]);
    convertSpriteSheetFunc(sss2, itm2);
  end;

  if (sss.fileName = 'team3-set1') then begin
    sss2 := getSpriteSheetSetup(lvwSpriteSheetSetupDefault, 31);  // team3-set2
    syncDuplicatedSpriteFolder(sss, sss2);
    itm2 := StringReplace(itm, sss.fileName, sss2.fileName, [rfReplaceAll, rfIgnoreCase]);
    convertSpriteSheetFunc(sss2, itm2);

    sss2 := getSpriteSheetSetup(lvwSpriteSheetSetupDefault, 32);  // team3-set3
    syncDuplicatedSpriteFolder(sss, sss2);
    itm2 := StringReplace(itm, sss.fileName, sss2.fileName, [rfReplaceAll, rfIgnoreCase]);
    convertSpriteSheetFunc(sss2, itm2);
  end;

  if (sss.fileName = 'team1-main-goalkeeper') then begin
    sss2 := getSpriteSheetSetup(lvwSpriteSheetSetupDefault, 34);  // team1-reserved-goalkeeper
    syncDuplicatedSpriteFolder(sss, sss2);
    itm2 := StringReplace(itm, sss.fileName, sss2.fileName, [rfReplaceAll, rfIgnoreCase]);
    convertSpriteSheetFunc(sss2, itm2);

    sss2 := getSpriteSheetSetup(lvwSpriteSheetSetupDefault, 35);  // eam2-main-goalkeeper
    syncDuplicatedSpriteFolder(sss, sss2);
    itm2 := StringReplace(itm, sss.fileName, sss2.fileName, [rfReplaceAll, rfIgnoreCase]);
    convertSpriteSheetFunc(sss2, itm2);

    sss2 := getSpriteSheetSetup(lvwSpriteSheetSetupDefault, 36);  // team2-reserved-goalkeeper
    syncDuplicatedSpriteFolder(sss, sss2);
    itm2 := StringReplace(itm, sss.fileName, sss2.fileName, [rfReplaceAll, rfIgnoreCase]);
    convertSpriteSheetFunc(sss2, itm2);
  end;

  if (sss.fileName = 'head-types') then begin
    sss2 := getSpriteSheetSetup(lvwSpriteSheetSetupDefault, 49);  // head-types-2
    syncDuplicatedSpriteFolder(sss, sss2);
    itm2 := StringReplace(itm, sss.fileName, sss2.fileName, [rfReplaceAll, rfIgnoreCase]);
    convertSpriteSheetFunc(sss2, itm2);
  end;
end;

procedure TfrmMain.convertCurrentSpriteSheet;
var
  i : integer;
  idx : integer;
begin
  idx := fileSSList.ItemIndex;
  if idx < 0 then exit;

  convertSpriteSheet(gCurrentSpriteSheetSetup, SSS_Restore(gCurrentSpriteSheetSetup, fileSSList.Items[idx]));
end;

procedure TfrmMain.convertAllSpriteSheets;
var
  i : integer;
begin
  gProgessStatus.init;
  for i := 0 to gSpriteSheetSetupCnt - 1 do begin
    gProgessStatus.setPosition('Sprite files are being created...', i, gSpriteSheetSetupCnt - 1);
    convertSpriteSheet(gSpriteSheetSetup[i], gSpriteSheetSetup[i].fileName + '-' + gSpriteSheetSetup[i].selectedFile + '.bmp');
    Application.ProcessMessages;
  end;
  gProgessStatus.close;
end;

procedure TfrmMain.btnConvertClick(Sender: TObject);
begin
  convertCurrentSpriteSheet;
end;

procedure TfrmMain.btnEditClick(Sender: TObject);
var
  sss : TSpriteSheetSetup;
  exe, param : string;
  idx : integer;
  itm : string;
  defaultFile : boolean;
  src, tar : string;
  v : integer;
  //frm : TfrmSetAdboards;
begin
  // open revolving adboard selector
  sss := gCurrentSpriteSheetSetup;
  if sss.fileName = 'revolving-adboards' then begin
    if (pos('-default.bmp', sss.fileName + '-' + fileSSList.Items[fileSSList.ItemIndex] + '.bmp') > 0) or
       (pos('-blank.bmp', sss.fileName + '-' + fileSSList.Items[fileSSList.ItemIndex] + '.bmp') > 0)
     then begin
      ShowMessage('Warning! Default sprite sheet cannot be modified.');
      exit;
    end;

    (*
    frm := TfrmSetAdboards.Create(frmMain);
    frm.ShowModal;
    frm.Free;
    *)
    frmSetAdboards.ShowModal;

    fileSSListClick(nil);
    exit;
  end;

  if MessageDlg('Are you sure to run the pixel editor?', mtConfirmation, mbOkCancel, 0) <> mrOk then exit;

  // error check
  if (pos('-default.bmp', sss.fileName + '-' + fileSSList.Items[fileSSList.ItemIndex] + '.bmp') > 0) or
     (pos('-blank.bmp', sss.fileName + '-' + fileSSList.Items[fileSSList.ItemIndex] + '.bmp') > 0)
     then begin
    ShowMessage('Warning! Default sprite sheet cannot be modified.');
    defaultFile := true;
  end
  else begin
    defaultFile := false;
  end;

  // open usenti
  //  set parameters
  idx := frmMain.fileSSList.ItemIndex;
  if idx < 0 then exit;

  if gGlobalOptions.programName = 'usenti' then begin
    exe := gCurDir + '\' + '\tools\pixel-editor\' + 'usenti\usenti.exe';
    gGlobalOptions.setUsentiOptions('sprite', sss);
  end
  else if gGlobalOptions.programName = 'gimp' then begin
    exe := getGIMPDir + '\' + getGIMPExe;
    gGlobalOptions.setGIMPOptions('sprite', sss);
  end
  else if gGlobalOptions.programName = 'photoshop' then begin
    exe := getPhotoshopDir + '\' + 'Photoshop.exe';
  end;

  if FileExists(exe) = false then begin
    showmessage(uppercase0(gGlobalOptions.programName) + ' not found. Please check the installation of the pixel editor');
    exit;
  end;

  itm := sss.fileName + '-' + frmMain.fileSSList.Items[idx] + '.bmp';
  if defaultFile = false then begin
    param := gCurDir + '\engine\sprite-sheet\' + gCurrentSpriteSheetSetup.folderName + '\' + gCurrentSpriteSheetSetup.fileName + '\' + itm;
  end
  else begin
    src   := gCurDir + '\engine\sprite-sheet\' + gCurrentSpriteSheetSetup.folderName + '\' + gCurrentSpriteSheetSetup.fileName + '\' + itm;
    tar   := gCurDir + '\temp\temp-view.bmp';
    CopyFile(pchar(src), pchar(tar), false);
    param := tar;
  end;

  //  run pixel editor
  if gGlobalOptions.programName = 'gimp' then SetCurrentDir(getGIMPDir);
  ShellExecute(Application.Handle,
    nil,
    pChar(exe),
    PChar(param),
    nil,
    SW_NORMAL
  );
  SetCurrentDir(gCurDir);
end;

procedure TfrmMain.fileSSListClick(Sender: TObject);
var
  idx : integer;
  fn : string;
  w, h : integer;
  itm : string;

  header : string;
  len : integer;

  idx0 : integer;
begin
  idx := fileSSList.ItemIndex;
  if idx < 0 then exit;

  // update lvwSpriteSheetSetup
  header := gCurrentSpriteSheetSetup.fileName;
  len := length(header);
  //itm := copy(fileSSList.Items[idx], len + 2, length(fileSSList.Items[idx]) - (len + 2) + 1 - 4);
  itm := fileSSList.Items[idx];

  idx0 := lvwSpriteSheetSetup.ItemIndex;
  gSpriteSheetSetup[idx0].selectedFile := itm;
  lvwSpriteSheetSetup.items[idx0].Update;
  lvwSpriteSheetSetupExit(lvwSpriteSheetSetup);

  // show preview image
  fn := gCurDir + '\engine\sprite-sheet\' + gCurrentSpriteSheetSetup.folderName + '\' + gCurrentSpriteSheetSetup.fileName + '\' +
        gCurrentSpriteSheetSetup.fileName + '-' + fileSSList.Items[idx] + '.bmp';
  imgSpriteSheetPreviewCopy.Bitmap.LoadFromFile(fn);
  imgSpriteSheetPreviewCopy.Scale := getScaleFactorFromCombobox(cmbSpriteSheetPreviewScaleFactor); // getPreviewImageScale;
end;

procedure TfrmMain.lvwSpriteSheetSetupCustomDrawItem(
  Sender: TCustomListView; Item: TListItem; State: TCustomDrawState;
  var DefaultDraw: Boolean);
var
  sss : TSpriteSheetSetup;
  cnt : integer;
begin
  sss := getSpriteSheetSetup(lvwSpriteSheetSetup, Item.Index);

  (*
  fileTemp.Mask := gCurDir + '\engine\sprite-sheet\' + sss.folderName + '\' + sss.fileName + '\*.bmp';
  fileTemp.Update;
  cnt := fileTemp.Count;
  *)

  With lvwSpriteSheetSetup.Canvas.Brush do begin
    if sss.selectedFile <> 'default' then begin
      Color := RGB(208, 232, 255);
    end
    else begin
      Color := clWhite;
    end;
  end;
end;

procedure TfrmMain.btnRenameClick(Sender: TObject);
var
  frm : TfrmRenameSpriteSheet;
begin
  if fileSSList.ItemIndex < 0 then exit;
  if (pos('-default.bmp', gCurrentSpriteSheetSetup.fileName + '-' + fileSSList.Items[fileSSList.ItemIndex] + '.bmp') > 0) or
     (pos('-blank.bmp', gCurrentSpriteSheetSetup.fileName + '-' + fileSSList.Items[fileSSList.ItemIndex] + '.bmp') > 0)
     then begin
    ShowMessage('Warning! Default sprite sheet cannot be modified.');
    exit;
  end;

  frm := TfrmRenameSpriteSheet.Create(frmMain);
  frm.ShowModal;
  frm.Free;
end;

procedure TfrmMain.btnSaveAsClick(Sender: TObject);
var
  frm : TfrmSaveAsSpriteSheet;
begin
  if fileSSList.ItemIndex < 0 then exit;

  frm := TfrmSaveAsSpriteSheet.Create(frmMain);
  frm.ShowModal;
  frm.free;
end;

procedure TfrmMain.btnDeleteClick(Sender: TObject);
var
  fn : string;
  idx : integer;
  itm : string;
begin
  idx := frmMain.fileSSList.ItemIndex;
  if idx < 0 then exit;
  itm := gCurrentSpriteSheetSetup.fileName + '-' + frmMain.fileSSList.Items[idx] + '.bmp';

  if (pos('-default.bmp', gCurrentSpriteSheetSetup.fileName + '-' + fileSSList.Items[fileSSList.ItemIndex] + '.bmp') > 0) or
     (pos('-blank.bmp', gCurrentSpriteSheetSetup.fileName + '-' + fileSSList.Items[fileSSList.ItemIndex] + '.bmp') > 0)
     then begin
    ShowMessage('Warning! Default sprite sheet cannot be deleted.');
    exit;
  end;

  if MessageDlg('Are you sure to delete ' + itm + '?', mtConfirmation, mbOkCancel, 0) = mrOk then begin
    fn := gCurDir + '\engine\sprite-sheet\' + gCurrentSpriteSheetSetup.folderName + '\' + gCurrentSpriteSheetSetup.fileName + '\' + itm;
    DeleteFile(pchar(fn));

    // update file list
    frmMain.setSpriteSheetFileList(gCurrentSpriteSheetSetup);
    frmMain.searchAndSelectFileList(frmMain.fileSSList, 'default');
    frmMain.fileSSListClick(nil);
  end;
end;

procedure TfrmMain.btnRefreshClick(Sender: TObject);
begin
  // update file list
  (*
  frmMain.setSpriteSheetFileList(gCurrentSpriteSheetSetup);
  frmMain.searchAndSelectFileList(frmMain.fileSSList, gCurrentSpriteSheetSetup.fileName + '-' + 'default' + '.bmp');
  frmMain.fileSSListClick(nil);
  *)
  lvwSpriteSheetSetupClick(nil);
end;

procedure TfrmMain.btnOpenFolderClick(Sender: TObject);
var
  exe, param : string;
  fn : string;
  idx : integer;
  itm : string;
begin
  idx := frmMain.fileSSList.ItemIndex;
  if idx < 0 then exit;

  exe := gCurDir + '\engine\sprite-sheet\' + gCurrentSpriteSheetSetup.folderName + '\' + gCurrentSpriteSheetSetup.fileName;
  param := '';
  ShellExecute(Application.Handle,
    nil,
    pChar(exe),
    PChar(param),
    nil,
    SW_NORMAL
  );
end;

procedure TfrmMain.lvwSpriteSheetSetupKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  lvwSpriteSheetSetupClick(nil);
end;

procedure TfrmMain.btnEditRevAdboardClick(Sender: TObject);
begin
  lvwSpriteSheetSetup.ItemIndex := 13;
  lvwSpriteSheetSetupClick(nil);
  pageMain.ActivePage := tabSprites;
  //lvwSpriteSheetSetup.SetFocus;
end;

procedure TfrmMain.btnEditGoalNetClick(Sender: TObject);
begin
  lvwSpriteSheetSetup.ItemIndex := 26;
  lvwSpriteSheetSetupClick(nil);
  pageMain.ActivePage := tabSprites;
  //lvwSpriteSheetSetup.SetFocus;
end;

procedure TfrmMain.btnEdtCornerFlagsClick(Sender: TObject);
begin
  lvwSpriteSheetSetup.ItemIndex := 24;
  lvwSpriteSheetSetupClick(nil);
  pageMain.ActivePage := tabSprites;
  //lvwSpriteSheetSetup.SetFocus;
end;

procedure TfrmMain.loadPitchLayerSetup;
var
  fp : TextFile;
  fn : string;
  dm : string;
  ts : tstringlist;
  i, cnt : integer;
begin
  ts := tstringlist.Create;;

  fn := gCurDir + '\engine\' + 'component-setup.csv';
  assignfile(fp, fn);
  reset(fp);

  readln(fp, dm);
  cnt := 0;
  while not eof(fp) do begin
    readln(fp, dm);
    ts.CommaText := dm;

    if ts[0] = 'layers' then begin
      inc(cnt);
      for i := 0 to MAX_PITCH - 1 do begin
        with gPitchLayerSetup[i, cnt - 1] do  begin
          folder    := ts[1];
          subFolder := ts[2];
          randomOption := ts[3];
        end;
      end;
    end;
  end;

  gPitchLayerSetupCnt := cnt;
  closefile(fp);
  ts.Free;
end;

function TfrmMain.projectModified : boolean;
var
  i, j : integer;
begin
  if gProject.enableRevolvingAdboards <> cProject.enableRevolvingAdboards then begin
    result := true;
    exit;
  end;
 
  if gProject.enableCornerFlags <> cProject.enableCornerFlags then begin
    result := true;
    exit;
  end;

  if gProject.improvedPitchPalette <> cProject.improvedPitchPalette then begin
    result := true;
    exit;
  end;

  if gProject.recreateSpriteFiles <> cProject.recreateSpriteFiles then begin
    result := true;
    exit;
  end;

  if gProject.runSWOS <> cProject.runSWOS then begin
    result := true;
    exit;
  end;
 
  for i := 0 to gProject.spriteSheetFilesCnt - 1 do begin
    if gProject.spriteSheetFiles[i] <> cProject.spriteSheetFiles[i] then begin
      result := true;
      exit; 
    end;
  end;
 
  for i := 0 to gProject.spriteSheetFilesCntAmiga - 1 do begin
    if gProject.spriteSheetFilesAmiga[i] <> cProject.spriteSheetFilesAmiga[i] then begin
      result := true;
      exit; 
    end;
  end; 
 
  for j := 0 to MAX_PITCH - 1 do begin
    for i := 0 to gProject.pitchLayerFilesCnt - 1 do begin
      if gProject.pitchLayerFiles[j, i] <> cProject.pitchLayerFiles[j, i] then begin
        result := true;
        exit;
      end;
    end;
  end;

  result := false;
end;

procedure TfrmMain.loadProject;
begin
  gProject.loadLatestProjectName;
  gProject.load;

  cProject.projectName := gProject.projectName;
  cProject.load;
    
  gProject.putToUI;
  gPaletteChanger.load;

  setUserInterface;

  pageMain.ActivePage := tabSprites;
  lvwSpriteSheetSetup.ItemIndex := 0;
  lvwSpriteSheetSetupClick(nil);

  pageMain.ActivePage := tabSpritesAmiga;
  lvwSpriteSheetSetupAmiga.ItemIndex := 0;
  lvwSpriteSheetSetupAmigaClick(nil);

  pageMain.ActivePage := tabPitches;
  lvwPitchLayerSetup.ItemIndex := 0;
  lvwPitchLayerSetupVirtual.ItemIndex := 0;
  lvwPitchLayerSetupClick(nil);

  if gProject.enableRevolvingAdboards = 1 then begin
    activateRevAdboardsAnimation(True);
  end
  else begin
    activateRevAdboardsAnimation(False);
  end;

  gAdboardsSelectorOnPitch.setup(0, cmbPreviewPitchScaleFactor, imgPitchPreview, shpPitchPreview, timPitchPreview, cmbPitchNo.ItemIndex);
end;

procedure TfrmMain.fillSpriteSheetSetup;
var
  litm : TListItem;
  i : integer;
begin
  lvwSpriteSheetSetupDefault.Items.BeginUpdate;
  lvwSpriteSheetSetupDefault.Clear;
  for i := 0 to gSpriteSheetSetupDefaultCnt - 1 do begin
    litm := lvwSpriteSheetSetupDefault.Items.add;
  end;
  lvwSpriteSheetSetupDefault.Repaint;
  lvwSpriteSheetSetupDefault.Items.EndUpdate;

  lvwSpriteSheetSetup.Items.BeginUpdate;
  lvwSpriteSheetSetup.Clear;
  for i := 0 to gSpriteSheetSetupCnt - 1 do begin
    litm := lvwSpriteSheetSetup.Items.add;
  end;
  lvwSpriteSheetSetup.Repaint;
  lvwSpriteSheetSetup.Items.EndUpdate;
end;

procedure TfrmMain.fillSpriteSheetSetupAmiga;
var
  litm : TListItem;
  i : integer;
begin
  lvwSpriteSheetSetupAmiga.Items.BeginUpdate;
  lvwSpriteSheetSetupAmiga.Clear;
  for i := 0 to gSpriteSheetSetupCntAmiga - 1 do begin
    litm := lvwSpriteSheetSetupAmiga.Items.add;
  end;
  lvwSpriteSheetSetupAmiga.Repaint;
  lvwSpriteSheetSetupAmiga.Items.EndUpdate;
end;

procedure TfrmMain.fillPitchLayerSetup;
var
  litm : TListItem;
  i : integer;
begin
  lvwPitchLayerSetup.Items.BeginUpdate;
  lvwPitchLayerSetup.Clear;
  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    litm := lvwPitchLayerSetup.Items.add;
  end;
  lvwPitchLayerSetup.Repaint;
  lvwPitchLayerSetup.Items.EndUpdate;

  // added part
  lvwPitchLayerSetupVirtual.Items.BeginUpdate;
  lvwPitchLayerSetupVirtual.Clear;
  for i := 0 to gPitchLayerSetupCnt - 1 - 7 do begin
    litm := lvwPitchLayerSetupVirtual.Items.add;
  end;
  lvwPitchLayerSetupVirtual.Repaint;
  lvwPitchLayerSetupVirtual.Items.EndUpdate;   
end;

procedure TfrmMain.fillProject;
begin

end;

procedure TfrmMain.lvwPitchLayerSetupData(Sender: TObject;
  Item: TListItem);
var
  idx, p : integer;
  ts : string;
begin
  idx := Item.Index;
  if idx < 0 then exit;

  p := cmbPitchNo.ItemIndex;
  Item.Caption := gPitchLayerSetup[p, idx].folder;
  Item.SubItems.Add(gPitchLayerSetup[p, idx].subFolder);
  Item.SubItems.Add(gPitchLayerSetup[p, idx].selectedFile);
end;

function TfrmMain.searchItemIndexInListBox(fileList: TListBox;
  itm: string): integer;
var
  i : integer;
  ret : integer;
begin
  ret := 0;
  for i := 0 to fileList.Count - 1 do begin
    if fileList.Items[i] = itm then begin
      ret := i;
      break;
    end;
  end;
  result := ret;
end;

procedure TfrmMain.cmbPitchNoClick(Sender: TObject);
begin
  gVirtualTabControl.selectTab(cmbPitchNo.ItemIndex);
  gAdboardsSelectorOnPitch.setup(0, cmbPreviewPitchScaleFactor, imgPitchPreview, shpPitchPreview, timPitchPreview, cmbPitchNo.ItemIndex);

  lvwPitchLayerSetup.Repaint;
  lvwPitchLayerSetupClick(nil);
end;

procedure TfrmMain.lvwPitchLayerSetupClick(Sender: TObject);
var
  pls : TPitchLayerSetup;
  pitchNo : integer;
  plsIdx  : integer;
  halfHeight1, halfHeight2 : integer;
  halfWidth1, halfWidth2 : integer;
begin
  plsIdx := lvwPitchLayerSetup.ItemIndex;
  if plsIdx < 0 then exit;
  pitchNo := cmbPitchNo.ItemIndex;

  pls := gPitchLayerSetup[pitchNo, plsIdx];
  gCurrentPitchLayerSetup := pls;

  filePLList.DoubleBuffered := true;
  filePLList.Items.BeginUpdate;

  if pos('adboards-', gCurrentPitchLayerSetup.subFolder) > 0 then begin
    lblHideFilePLList.Caption := '';
    panHideFilePLList.Align := alClient;
    panHideFilePLList.Visible := True;

    gEnableAdboardCheckBoxClicked := False;
    setLayoutCheckboxes;
    gEnableAdboardCheckBoxClicked := True;
    showAdboardsLayout;
  end
  else begin
    panHideFilePLList.Visible := False;
  end;

  setPitchLayerFileList(pls);

  if gProgramStarted = True then begin
    filePLList.SetFocus;
  end;

  filePLList.ItemIndex := searchItemIndexInListBox(filePLList, pls.selectedFile);
  filePLListClick(nil);

  filePLList.Items.EndUpdate;
  filePLList.DoubleBuffered := false;

  gTutorial.show(lvwPitchLayerSetupVirtual.ItemIndex + 4);

  setPitchLayerOptions;
end;

procedure TfrmMain.filePLListClick(Sender: TObject);
var
  i, idx : integer;
  fn : string;
  w, h : integer;
  itm : string;

  header : string;
  len : integer;

  idx0 : integer;
  pitchNo : integer;
  pls : TPitchLayerSetup;
  bmp, bmp2 : TBitmap;
  c, p : integer;
begin
  (*
  if pos('adboards-', gCurrentPitchLayerSetup.subFolder) > 0 then begin
    //panHideFilePLList1.Caption := gCurrentPitchLayerSetup.subFolder;
    //panHideFilePLList2.Caption := gCurrentPitchLayerSetup.selectedFile;
    lblHideFilePLList.Caption := gCurrentPitchLayerSetup.subFolder + '-' + #13 + #10 + gCurrentPitchLayerSetup.selectedFile + '.bmp';
    panHideFilePLList.Align := alClient;
    panHideFilePLList.Visible := True;
  end
  else begin
    panHideFilePLList.Visible := False;
  end;
  *)

  gDrawGrid := False;

  idx := filePLList.ItemIndex;
  if idx < 0 then exit;
  pitchNo := cmbPitchNo.ItemIndex;

  // Adjust object shadow color (outer-1, adboards*, benches, bench-staffs, crowd, staffs-top, staffs-bottom)
  // - Load (0, 0) pixel color of outer-1 layer
  if gAdjustObjectShadowColor = True then begin
    bmp := TBitmap.Create;
    fn := gCurDir + '\engine\component\' + gPitchLayerSetup[pitchNo, 4].folder + '\' + gPitchLayerSetup[pitchNo, 4].subFolder + '\' +
          gPitchLayerSetup[pitchNo, 4].subFolder + '-' + gPitchLayerSetup[pitchNo, 4].selectedFile + '.bmp';
    bmp.LoadFromFile(fn);
    c := bmp.Canvas.Pixels[0, 0];
    gOuterColor.rgbtRed   := GetRValue(c);
    gOuterColor.rgbtGreen := GetGValue(c);
    gOuterColor.rgbtBlue  := GetBValue(c);
    bmp.Free;
    gShadowMaker.adjustColor;
    gAdjustedAdboardsShadowColor := gShadowMaker.shadowColor;
  end;

  // update lvwSpriteSheetSetup
  header := gCurrentPitchLayerSetup.subFolder;
  len := length(header);
  //itm := copy(filePLList.Items[idx], len + 2, length(filePLList.Items[idx]) - (len + 2) + 1 - 4);
  itm := filePLList.Items[idx];

  idx0 := lvwPitchLayerSetup.ItemIndex;

  if gCurrentPitchLayerSetup.subFolder = 'goal-net' then begin
    for i := 0 to 5 do begin
      gPitchLayerSetup[i, idx0].selectedFile := itm;
    end;
  end
  else begin
    gPitchLayerSetup[pitchNo, idx0].selectedFile := itm;
  end;
  gCurrentPitchLayerSetup := gPitchLayerSetup[pitchNo, idx0];

  //lvwPitchLayerSetup.items[idx0].Update;
  frmMain.updatePitchLayerSetupItem(idx0);
  lvwPitchLayerSetupExit(lvwPitchLayerSetup);
  lvwPitchLayerSetupVirtualExit(lvwPitchLayerSetupVirtual);

  // set pitch layer options
  setPitchLayerOptions;

  // adboard setup
  if pos('adboards-', gCurrentPitchLayerSetup.subFolder) > 0 then begin
    gAdboardEncoder.setup(gCurrentPitchLayerSetup);
    gAdboardEncoder.load;
    gAdboardEncoder.setToUI;
    gAdboardEncoder.draw;
  end;

  // shadow color: benches and others setup
  if gShadowMaker.layerCheck(gCurrentPitchLayerSetup) = True then begin
    gShadowMaker.setup(gCurrentPitchLayerSetup);
    gShadowMaker.load;
    gShadowMaker.setToUI;
  end;

  // preview layer
  (*
  pls := gPitchLayerSetup[pitchNo, idx0];
  fn := gCurDir + '\engine\component\' + gCurrentPitchLayerSetup.folder + '\' + gCurrentPitchLayerSetup.subFolder + '\' +
        gCurrentPitchLayerSetup.subFolder + '-' + filePLList.Items[idx] + '.bmp';
  bmp := TBitmap.Create;
  bmp.LoadFromFile(fn);
  if bmp.Width = 672 then begin
    imgLayerPreview.Bitmap.Assign(bmp);
  end
  else begin
    gPitchEncoder.clear;
    gPitchEncoder.render(idx0, pls);
    imgLayerPreview.Bitmap.Assign(gPitchEncoder.bmpRender);
  end;
  bmp.Free;
  imgLayerPreview.Scale := getScaleFactorFromCombobox(cmbPreviewLayerScaleFactor);
  *)
  pls := gPitchLayerSetup[pitchNo, idx0];
  if pos('adboards-', pls.subFolder) = 0 then begin
    fn := gCurDir + '\engine\component\' + gCurrentPitchLayerSetup.folder + '\' + gCurrentPitchLayerSetup.subFolder + '\' +
          gCurrentPitchLayerSetup.subFolder + '-' + filePLList.Items[idx] + '.bmp';
    bmp := TBitmap.Create;
    bmp.LoadFromFile(fn);
    if bmp.Width = 672 then begin
      imgLayerPreview.Bitmap.Assign(bmp);
    end
    else begin
      gPitchEncoder.clear;
      gPitchEncoder.render(idx0, pls);
      imgLayerPreview.Bitmap.Assign(gPitchEncoder.bmpRender);
    end;
    imgLayerPreview.Scale := getScaleFactorFromCombobox(cmbPreviewLayerScaleFactor);
    bmp.Free;
  end
  else begin
    bmp := TBitmap.Create;
    bmp2 := TBitmap.Create;
    for i := 6 to 13 do begin
      pls := gPitchLayerSetup[pitchNo, i];
      fn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' +
            pls.subFolder + '-' + pls.selectedFile + '.bmp';
      if i = 6 then begin
        bmp.LoadFromFile(fn);
      end
      else begin
        bmp2.LoadFromFile(fn);
        TransparentBlt(bmp.Canvas.Handle, 0, 0, 672, 880, bmp2.Canvas.Handle, 0, 0, 672, 880, RGB(112, 144, 0)); 
      end; 
    end;
    imgLayerPreview.Bitmap.Assign(bmp);
    imgLayerPreview.Scale := getScaleFactorFromCombobox(cmbPreviewLayerScaleFactor);
    bmp.Free;
    bmp2.Free; 
  end;

  // preview pitch
  gPitchEncoder.reset;
  gPitchEncoder.clear;
  for i := 0 to lvwPitchLayerSetup.Items.count - 1 do begin
    pls := gPitchLayerSetup[pitchNo, i];

    if pls.subFolder = 'shadow' then begin
      gShadowEncoder.drawQuick(gPitchEncoder.bmpRender, pls);
      imgPitchPreview.Bitmap.Assign(gPitchEncoder.bmpRender);
    end
    else begin
      gPitchEncoder.render(i, pls);
    end;

    if i = 3 then begin
      if chkEnableCornerFlags.Checked then begin
        //gPitchEncoder.putFlags;
      end;
    end;  
  end;

  gPaletteChanger.setPalette(gPitchEncoder.bmpRender, cmbPreviewPitchType.ItemIndex);
  imgPitchPreview.Bitmap.Assign(gPitchEncoder.bmpRender);

  imgPitchPreview.Scale := getScaleFactorFromCombobox(cmbPreviewPitchScaleFactor);
  gAdboardsSelectorOnPitch.setup(0, cmbPreviewPitchScaleFactor, imgPitchPreview, shpPitchPreview, timPitchPreview, cmbPitchNo.ItemIndex);

  // Pitch Preview Amiga
  //bmp := TBitmap.Create;
  //bmp2 := TBitmap.Create;
  //bmp.Assign(imgPitchPreview.Bitmap);

  // for Amiga mode
  if gGlobalOptions.editMode = 1 then begin
    gAmigaPaletteConverter.convertOld2(imgPitchPreviewAmiga.Bitmap);
  end;

  if gBmpCreation = true then begin
    if gGlobalOptions.editMode = 0 then begin
      gPitchEncoder.bmpRender.SaveToFile(gCurDir + '\output\pitch' + inttostr(cmbPitchNo.itemIndex + 1) + '.bmp');
    end
    else begin
      gPitchEncoder.bmpRender.SaveToFile(gCurDir + '\output\pitch' + inttostr(cmbPitchNo.itemIndex + 1) + '.bmp');
    end;
  end;

  // Draw Grid and Pattern Numbers
  drawGrid;

  //imgPitchPreview.Bitmap.Assign(bmp2);
  //bmp2.free;
  //bmp.free;
end;

procedure TfrmMain.lvwPitchLayerSetupExit(Sender: TObject);
var
  litm : TListItem;
  r : TRect;
begin
  if TListView(Sender).itemindex < 0 then exit;
  litm := TListView(Sender).Items[ TListView(Sender).itemindex ];
  r := litm.DisplayRect(drBounds);

  TListView(Sender).Canvas.Brush.Color := clRed;
  TListView(Sender).Canvas.FrameRect(r);
end;

procedure TfrmMain.lvwPitchLayerSetupCustomDrawItem(
  Sender: TCustomListView; Item: TListItem; State: TCustomDrawState;
  var DefaultDraw: Boolean);
var
  pls : TPitchLayerSetup;
  cnt : integer;
begin
  pls := gPitchLayerSetup[cmbPitchNo.itemIndex, Item.Index];

  With lvwPitchLayerSetup.Canvas.Brush do begin
    if pls.selectedFile <> 'default' then begin
      Color := RGB(208, 232, 255);
    end
    else begin
      Color := clWhite;
    end;
  end;
end;

procedure TfrmMain.lvwPitchLayerSetupKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  lvwPitchLayerSetupClick(nil);
end;

procedure TfrmMain.horiScrollBar(ListBox: TListBox; MaxWidth: Integer);
var
  i, w: Integer;
begin
  if MaxWidth = 0 then
    SendMessage(ListBox.Handle, LB_SETHORIZONTALEXTENT, MaxWidth, 0)
  else
  begin
    { get largest item }
    for i := 0 to ListBox.Items.Count - 1 do
      with ListBox do
      begin
        w := Canvas.TextWidth(Items[i]);
        if w > MaxWidth then
          MaxWidth := w;
      end;
    //SendMessage(ListBox.Handle, LB_SETHORIZONTALEXTENT, MaxWidth + GetSystemMetrics(SM_CXFRAME), 0);
    SendMessage(ListBox.Handle, LB_SETHORIZONTALEXTENT, MaxWidth, 0);
  end;
end;

procedure TfrmMain.btnNewPLClick(Sender: TObject);
var
  frm : TfrmNewPitchLayer;
begin
  if filePLList.ItemIndex < 0 then exit;

  frm := TfrmNewPitchLayer.Create(frmMain);
  frm.ShowModal;
  frm.free;

  if gCurrentPitchLayerSetup.subFolder = 'crowd' then begin
    if gDlgRetStatus = 'OK' then
      frmCrowdCreator.ShowModal;
  end;

  //(*
  if (pos('adboards-', gCurrentPitchLayerSetup.subFolder) > 0) or
     (pos('crowd', gCurrentPitchLayerSetup.subFolder) > 0) then begin
    lvwPitchLayerSetupClick(nil);
  end;
  //*)
end;

procedure TfrmMain.btnRenamePLClick(Sender: TObject);
var
  frm : TfrmRenamePitchLayer;
begin
  if filePLList.ItemIndex < 0 then exit;
  if (pos('-default.bmp', gCurrentPitchLayerSetup.subFolder + '-' + filePLList.Items[filePLList.ItemIndex] + '.bmp') > 0) or
     (pos('-blank.bmp', gCurrentPitchLayerSetup.subFolder + '-' + filePLList.Items[filePLList.ItemIndex] + '.bmp') > 0)
     then begin
    ShowMessage('Warning! Default pitch component cannot be renamed.');
    exit;
  end;

  frm := TfrmRenamePitchLayer.Create(frmMain);
  frm.ShowModal;
  frm.Free;

  //if pos('adboards-', gCurrentPitchLayerSetup.subFolder) > 0 then begin
    lvwPitchLayerSetupClick(nil);
  //end;  
end;

procedure TfrmMain.btnSaveAsPLClick(Sender: TObject);
var
  frm : TfrmSaveAsPitchLayer;
begin
  if filePLList.ItemIndex < 0 then exit;

  frm := TfrmSaveAsPitchLayer.Create(frmMain);
  frm.ShowModal;
  frm.Free;

  //if pos('adboards-', gCurrentPitchLayerSetup.subFolder) > 0 then begin
    lvwPitchLayerSetupClick(nil);
  //end;
end;

procedure TfrmMain.btnDeletePLClick(Sender: TObject);
var
  fn : string;
  idx : integer;
  itm : string;
begin
  idx := filePLList.ItemIndex;
  if idx < 0 then exit;
  itm := gCurrentPitchLayerSetup.subFolder + '-' + filePLList.Items[idx] + '.bmp';

  if (pos('-default.bmp', gCurrentPitchLayerSetup.subFolder + '-' + filePLList.Items[filePLList.ItemIndex] + '.bmp') > 0) or
     (pos('-blank.bmp', gCurrentPitchLayerSetup.subFolder + '-' + filePLList.Items[filePLList.ItemIndex] + '.bmp') > 0)
     then begin
    ShowMessage('Warning! Default pitch component cannot be deleted.');
    exit;
  end;

  if MessageDlg('Are you sure to delete ' + itm + '?', mtConfirmation, mbOkCancel, 0) = mrOk then begin
    fn := gCurDir + '\engine\component\' + gCurrentPitchLayerSetup.folder + '\' + gCurrentPitchLayerSetup.subFolder + '\' + itm;
    DeleteFile(pchar(fn));

    // update file list
    frmMain.filePLList.DoubleBuffered := true;
    frmMain.filePLList.Items.BeginUpdate;

    frmMain.setPitchLayerFileList(gCurrentPitchLayerSetup);
    frmMain.searchAndSelectFileList(frmMain.filePLList, 'default');
    frmMain.filePLListClick(nil);

    frmMain.filePLList.Items.EndUpdate;
    frmMain.filePLList.DoubleBuffered := false;
  end;

  //if pos('adboards-', gCurrentPitchLayerSetup.subFolder) > 0 then begin
    lvwPitchLayerSetupClick(nil);
  //end;

end;

procedure TfrmMain.btnEditPLClick(Sender: TObject);
var
  pls : TPitchLayerSetup;
  sss : TSpriteSheetSetup;
  exe, param : string;
  idx : integer;
  itm : string;
  defaultFile : boolean;
  src, tar : string;
  v : integer;
begin
  // open revolving adboard selector
  pls := gCurrentPitchLayerSetup;

  // error check
  if (pos('-default.bmp', gCurrentPitchLayerSetup.subFolder + '-' + getUncoloredName( filePLList.Items[filePLList.ItemIndex] ) + '.bmp') > 0) or
     (pos('-blank.bmp', gCurrentPitchLayerSetup.subFolder + '-' + getUncoloredName( filePLList.Items[filePLList.ItemIndex] ) + '.bmp') > 0)
     then begin
    ShowMessage('Warning! Default pitch component cannot be modified.');
    defaultFile := true;
  end
  else begin
    defaultFile := false;
  end;

  if MessageDlg('Are you sure to run the pixel editor?', mtConfirmation, mbOkCancel, 0) <> mrOk then exit;

  // open usenti
  //  set parameters
  idx := frmMain.filePLList.ItemIndex;
  if idx < 0 then exit;

  if gGlobalOptions.programName = 'usenti' then begin
    exe := gCurDir + '\' + '\tools\pixel-editor\' + 'usenti\usenti.exe';
    gGlobalOptions.setUsentiOptions('pitch', sss);
  end
  else if gGlobalOptions.programName = 'gimp' then begin
    exe := getGIMPDir + '\' + getGIMPExe;
    gGlobalOptions.setGIMPOptions('pitch', sss);
  end
  else if gGlobalOptions.programName = 'photoshop' then begin
    exe := getPhotoshopDir + '\' + 'Photoshop.exe';
  end;

  if FileExists(exe) = false then begin
    showmessage(uppercase0(gGlobalOptions.programName) + ' not found. Please check the installation of the pixel editor');
    exit;
  end;

  itm := gCurrentPitchLayerSetup.subFolder + '-' + getUncoloredName( frmMain.filePLList.Items[idx] ) + '.bmp';
  if defaultFile = false then begin
    param := gCurDir + '\engine\component\' + gCurrentPitchLayerSetup.folder + '\' + gCurrentPitchLayerSetup.subFolder + '\' + itm;
  end
  else begin
    src   := gCurDir + '\engine\component\\' + gCurrentPitchLayerSetup.folder + '\' + gCurrentPitchLayerSetup.subFolder + '\' + itm;
    tar   := gCurDir + '\temp\temp-view.bmp';
    CopyFile(pchar(src), pchar(tar), false);
    param := tar;
  end;
  param := '"' + param + '"';

  //  run pixel editor
  if gGlobalOptions.programName = 'gimp' then SetCurrentDir(getGIMPDir);
  ShellExecute(Application.Handle,
    nil,
    pChar(exe),
    PChar(param),
    nil,
    SW_NORMAL
  );
  SetCurrentDir(gCurDir);
end;

procedure TfrmMain.btnRefreshPLClick(Sender: TObject);
begin
  // update file list
  (*
  frmMain.setPitchLayerFileList(gCurrentPitchLayerSetup);
  frmMain.searchAndSelectFileList(frmMain.filePLList, gCurrentPitchLayerSetup.subFolder + '-' + 'default' + '.bmp');
  frmMain.filePLListClick(nil);
  *)
  lvwPitchLayerSetupClick(nil);
end;

procedure TfrmMain.btnOpenFolderPLClick(Sender: TObject);
var
  exe, param : string;
  fn : string;
  idx : integer;
  itm : string;
begin
  idx := frmMain.filePLList.ItemIndex;
  if idx < 0 then exit;

  exe := gCurDir + '\engine\component\' + gCurrentPitchLayerSetup.folder + '\' + gCurrentPitchLayerSetup.subFolder;
  param := '';
  ShellExecute(Application.Handle,
    nil,
    pChar(exe),
    PChar(param),
    nil,
    SW_NORMAL
  );
end;

procedure TfrmMain.tabPitchesEnter(Sender: TObject);
begin
  //lvwPitchLayerSetupClick(nil);
  //gVirtualTabControl.setVisible(True);
end;

procedure TfrmMain.tabSpritesEnter(Sender: TObject);
begin
  //lvwSpriteSheetSetupClick(nil);
end;

procedure TfrmMain.cmbSpriteSheetPreviewScaleFactorClick(Sender: TObject);
begin
  lvwSpriteSheetSetupClick(nil);
  imgSpriteSheetPreviewCopy.Scale := getScaleFactorFromCombobox(cmbSpriteSheetPreviewScaleFactor);
  fileSSListClick(nil);
end;

procedure TfrmMain.cmbPreviewLayerScaleFactorClick(Sender: TObject);
begin
  imgLayerPreview.Scale := getScaleFactorFromCombobox(cmbPreviewLayerScaleFactor);
  imgLayerPreview.ScrollToCenter(336, 0);
end;

procedure TPitchEncoder.reset;
begin
  bmpRender.Assign(nil);
end;

procedure TfrmMain.tabLayerPreviewShow(Sender: TObject);
begin
  //cmbPreviewLayerScaleFactor.Visible := True;
  //cmbPreviewPitchScaleFactorAmiga.Visible := False;
  //panPitchType.Visible := False;
  //cmbPreviewPitchType.Visible := False;

  //panPitchType.Visible := False;
end;

procedure TfrmMain.tabPitchPreviewShow(Sender: TObject);
begin
  //cmbPreviewLayerScaleFactor.Visible := False;
  //cmbPreviewPitchScaleFactorAmiga.Visible := True;
  //panPitchType.Visible := True;
  //cmbPreviewPitchType.Visible := True;

  //panPitchType.Visible := True;
end;

procedure TfrmMain.cmbPreviewPitchScaleFactorClick(Sender: TObject);
begin
  imgPitchPreview.Scale := getScaleFactorFromCombobox(cmbPreviewPitchScaleFactor);
  gAdboardsSelectorOnPitch.setup(0, cmbPreviewPitchScaleFactor, imgPitchPreview, shpPitchPreview, timPitchPreview, cmbPitchNo.ItemIndex);

  imgPitchPreview.ScrollToCenter(336, 0);
end;

procedure TPitchEncoder.putFlags;
var
  bmp : TBitmap;
begin
  bmp := TBitmap.Create;

  // Flag 2
  bmp.LoadFromFile(gCurDir + '\engine\component\flag-1.bmp');
  TransparentBlt(bmpRender.Canvas.Handle, 78, 122, 7, 11, bmp.Canvas.Handle, 0, 0, 7, 11, RGB(112, 144, 0));

  // Flag 2
  bmp.LoadFromFile(gCurDir + '\engine\component\flag-2.bmp');
  TransparentBlt(bmpRender.Canvas.Handle, 587, 122, 7, 11, bmp.Canvas.Handle, 0, 0, 7, 11, RGB(112, 144, 0));

  // Flag 3
  bmp.LoadFromFile(gCurDir + '\engine\component\flag-3.bmp');
  TransparentBlt(bmpRender.Canvas.Handle, 587, 763, 7, 11, bmp.Canvas.Handle, 0, 0, 7, 11, RGB(112, 144, 0));

  // Flag 4
  bmp.LoadFromFile(gCurDir + '\engine\component\flag-4.bmp');
  TransparentBlt(bmpRender.Canvas.Handle, 78, 763, 7, 11, bmp.Canvas.Handle, 0, 0, 7, 11, RGB(112, 144, 0));

  bmp.Free;
end;

procedure TfrmMain.setPitchLayerOptions;
var
  pls : TPitchLayerSetup;
  idx : integer;
  itm : string;
  f : boolean;
begin
  idx := filePLList.ItemIndex;
  if idx < 0 then exit;
  itm := gCurrentPitchLayerSetup.subFolder + '-' + filePLList.Items[idx] + '.bmp';

  pls := gCurrentPitchLayerSetup;

  if (pos('-default.bmp', itm) > 0) or (pos('-blank.bmp', itm) > 0) then begin
    tabNoOptions.TabVisible := True;
    tabAdboardsSetup.TabVisible := False;
    tabShadowColorOption.TabVisible := False;
    //exit;
  end;

  if pls.subFolder = 'adboards-normal' then begin
    tabNoOptions.TabVisible := False;
    tabAdboardsSetup.TabVisible := True;
    tabShadowColorOption.TabVisible := False;

    btnAdboardSetupSet2.Enabled := True;
    btnAdboardSetupSet0.Caption := 'Set Left';
    btnAdboardSetupSet1.Caption := 'Set Right';
    btnAdboardSetupSet2.Caption := 'Set Center';
    btnAdboardSetupSet2.Visible := True;
    btnAdboardSetupOption1.Visible := True;

    if chkEnableRevolvingAdboards.Checked = True then begin
      btnAdboardSetupSet0.Enabled := False;
      btnAdboardSetupSet1.Enabled := False;
      btnAdboardSetupSet2.Enabled := False;
      btnRandomizeCurrentAdboard.Enabled := False;
      btnRandomizeAdboards.Enabled := False;
    end
    else begin
      btnAdboardSetupSet0.Enabled := True;
      btnAdboardSetupSet1.Enabled := True;
      btnAdboardSetupSet2.Enabled := True;
      btnRandomizeCurrentAdboard.Enabled := True;
      btnRandomizeAdboards.Enabled := True;
    end;
  end
  else if (pls.subFolder = 'adboards-top') then begin
    tabNoOptions.TabVisible := False;
    tabAdboardsSetup.TabVisible := True;
    tabShadowColorOption.TabVisible := False;

    btnAdboardSetupSet2.Enabled := False;
    btnAdboardSetupSet0.Caption := 'Set First';
    btnAdboardSetupSet1.Caption := 'Set Second';
    btnAdboardSetupSet2.Caption := '';
    btnAdboardSetupSet2.Visible := False;
    btnAdboardSetupOption1.Visible := False;

    btnAdboardSetupSet0.Enabled := True;
    btnAdboardSetupSet1.Enabled := True;
    btnAdboardSetupSet2.Enabled := True;
    btnRandomizeCurrentAdboard.Enabled := True;
    btnRandomizeAdboards.Enabled := True;
  end
  else if (pls.subFolder = 'adboards-bottom') then begin
    tabNoOptions.TabVisible := False;
    tabAdboardsSetup.TabVisible := True;
    tabShadowColorOption.TabVisible := False;

    btnAdboardSetupSet2.Enabled := False;
    btnAdboardSetupSet0.Caption := 'Set First';
    btnAdboardSetupSet1.Caption := 'Set Second';
    btnAdboardSetupSet2.Caption := '';
    btnAdboardSetupSet2.Visible := False;
    btnAdboardSetupOption1.Visible := False;

    btnAdboardSetupSet0.Enabled := True;
    btnAdboardSetupSet1.Enabled := True;
    btnAdboardSetupSet2.Enabled := True;
    btnRandomizeCurrentAdboard.Enabled := True;
    btnRandomizeAdboards.Enabled := True;
  end
  else if (pls.subFolder = 'adboards-bottom-2') then begin
    tabNoOptions.TabVisible := False;
    tabAdboardsSetup.TabVisible := True;
    tabShadowColorOption.TabVisible := False;

    btnAdboardSetupSet2.Enabled := True;
    btnAdboardSetupSet0.Caption := 'Set Left';
    btnAdboardSetupSet1.Caption := 'Set Right';
    btnAdboardSetupSet2.Caption := 'Set Center';
    btnAdboardSetupSet2.Visible := True;
    btnAdboardSetupOption1.Visible := True;

    btnAdboardSetupSet0.Enabled := True;
    btnAdboardSetupSet1.Enabled := True;
    btnAdboardSetupSet2.Enabled := True;
    btnRandomizeCurrentAdboard.Enabled := True;
    btnRandomizeAdboards.Enabled := True;
  end
  else if (pls.subFolder = 'adboards-left-top') then begin
    tabNoOptions.TabVisible := False;
    tabAdboardsSetup.TabVisible := True;
    tabShadowColorOption.TabVisible := False;

    btnAdboardSetupSet2.Enabled := False;
    btnAdboardSetupSet0.Caption := 'Set First';
    btnAdboardSetupSet1.Caption := 'Set Second';
    btnAdboardSetupSet2.Caption := '';
    btnAdboardSetupSet2.Visible := False;
    btnAdboardSetupOption1.Visible := False;

    btnAdboardSetupSet0.Enabled := True;
    btnAdboardSetupSet1.Enabled := True;
    btnAdboardSetupSet2.Enabled := True;
    btnRandomizeCurrentAdboard.Enabled := True;
    btnRandomizeAdboards.Enabled := True;
  end
  else if (pls.subFolder = 'adboards-left-bottom') then begin
    tabNoOptions.TabVisible := False;
    tabAdboardsSetup.TabVisible := True;
    tabShadowColorOption.TabVisible := False;

    btnAdboardSetupSet2.Enabled := False;
    btnAdboardSetupSet0.Caption := 'Set First';
    btnAdboardSetupSet1.Caption := 'Set Second';
    btnAdboardSetupSet2.Caption := '';
    btnAdboardSetupSet2.Visible := False;
    btnAdboardSetupOption1.Visible := False;

    btnAdboardSetupSet0.Enabled := True;
    btnAdboardSetupSet1.Enabled := True;
    btnAdboardSetupSet2.Enabled := True;
    btnRandomizeCurrentAdboard.Enabled := True;
    btnRandomizeAdboards.Enabled := True;
  end
  else if (pls.subFolder = 'adboards-right-top') then begin
    tabNoOptions.TabVisible := False;
    tabAdboardsSetup.TabVisible := True;
    tabShadowColorOption.TabVisible := False;

    btnAdboardSetupSet2.Enabled := False;
    btnAdboardSetupSet0.Caption := 'Set First';
    btnAdboardSetupSet1.Caption := 'Set Second';
    btnAdboardSetupSet2.Caption := '';
    btnAdboardSetupSet2.Visible := False;
    btnAdboardSetupOption1.Visible := False;

    btnAdboardSetupSet0.Enabled := True;
    btnAdboardSetupSet1.Enabled := True;
    btnAdboardSetupSet2.Enabled := True;
    btnRandomizeCurrentAdboard.Enabled := True;
    btnRandomizeAdboards.Enabled := True;
  end
  else if (pls.subFolder = 'adboards-right-bottom') then begin
    tabNoOptions.TabVisible := False;
    tabAdboardsSetup.TabVisible := True;
    tabShadowColorOption.TabVisible := False;

    btnAdboardSetupSet2.Enabled := False;
    btnAdboardSetupSet0.Caption := 'Set First';
    btnAdboardSetupSet1.Caption := 'Set Second';
    btnAdboardSetupSet2.Caption := '';
    btnAdboardSetupSet2.Visible := False;
    btnAdboardSetupOption1.Visible := False;

    btnAdboardSetupSet0.Enabled := True;
    btnAdboardSetupSet1.Enabled := True;
    btnAdboardSetupSet2.Enabled := True;
    btnRandomizeCurrentAdboard.Enabled := True;
    btnRandomizeAdboards.Enabled := True;
  end
  else begin
    if gShadowMaker.layerCheck(pls) = true then begin
      tabNoOptions.TabVisible := False;
      tabAdboardsSetup.TabVisible := False;
      tabShadowColorOption.TabVisible := true;

      mnuAdjustColor.Enabled := True;
      //mnuAdjustColorAll.Enabled := True;
    end
    else begin
      tabNoOptions.TabVisible := True;
      tabAdboardsSetup.TabVisible := False;
      tabShadowColorOption.TabVisible := False;

      mnuAdjustColor.Enabled := False;
      //mnuAdjustColorAll.Enabled := False;
    end;
  end;

  if pos('adboards-', pls.subFolder) > 0 then begin
    f := false;
  end
  else begin
    f := true;
  end;

  btnNewPL.Enabled := f;
  btnRenamePL.Enabled := f;
  btnSaveAsPL.Enabled := f;
  btnDeletePL.Enabled := f;
  btnEditPL.Enabled := f;
  btnRefreshPL.Enabled := f;
  btnOpenFolderPL.Enabled := f;
  btnRedrawPL.Enabled := f;

  //tabLayerPreview.TabVisible := f;

  if lowercase(gProject.projectName) = 'default' then begin
    if DEFAULT_PROJECT_PROTECTED = true then begin
      f := false;
    end
    else begin
      f := true;
    end;
  end
  else begin
    f := true;
  end;
  f := true;

  chkAdboardsNormal.Enabled := f;
  chkAdboardsTop.Enabled := f;
  chkAdboardsLeftTop.Enabled := f;
  chkAdboardsRightTop.Enabled := f;
  chkAdboardsLeftBottom.Enabled := f;
  chkAdboardsRightBottom.Enabled := f;
  chkAdboardsBottom.Enabled := f;
  chkAdboardsBottom2.Enabled := f;

  btnSetDefault.Enabled := f;
  btnSetTopBottom1.Enabled := f;
  btnSet4Way1.Enabled := f;
  btnSetTopBottom2.Enabled := f;
  btnSet4Way2.Enabled := f;
  btnSetLayout.Enabled := f;

end;

function TfrmMain.getScrollPos(imgView: TImgView32): TPoint;
var
  si: TScrollInfo;
begin
  si.cbSize := sizeof(si);
  si.fMask := SIF_POS;

  GetScrollInfo(imgView.Handle, SB_VERT, si);
  result.Y := si.nPos;

  GetScrollInfo(imgView.Handle, SB_HORZ, si);
  result.X := si.nPos;
end;

procedure TfrmMain.imgPitchPreviewMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  with panningPitchPreview do begin
    oldMousePos.X := X;
    oldMousePos.Y := Y;
    mouseDragging := True;
  end;

  if Button = mbRight then begin
    if (gAdboardsSelectorOnPitch.selectedLayerIndex = -1) and (gAdboardsSelectorOnPitch.selectedOtherLayerIndex = -1) then begin
      lvwPitchLayerSetup.ItemIndex := 0;
      lvwPitchLayerSetupClick(nil);

      lvwPitchLayerSetupVirtual.ItemIndex := 0;
      lvwPitchLayerSetupVirtual.SetFocus;
      lvwPitchLayerSetupVirtualExit(lvwPitchLayerSetupVirtual);
    end;
  end;
end;

procedure TfrmMain.imgPitchPreviewMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
var
  sx, sy : integer;
  x2, y2 : integer;
begin
  imgPitchPreview.SetFocus;
  with panningPitchPreview do begin
    if mouseDragging = true then begin
      imgPitchPreview.Scroll(oldMousePos.X - X, oldMousePos.Y - Y);
      oldMousePos.X := X;
      oldMousePos.Y := Y;
    end;

    sx := trunc( imgPitchPreview.HScroll.Position );
    sy := trunc( imgPitchPreview.VScroll.Position );
    x2 := x + trunc(sx);
    y2 := y + trunc(sy);

    //panMaxTiles.Caption := inttostr(X2) + ', ' + inttostr(Y2);
    gAdboardsSelectorOnPitch.getAdboard(x2, y2);
  end;
end;

procedure TfrmMain.imgPitchPreviewMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  panningPitchPreview.mouseDragging := False;
  //Screen.Cursor := crDefault;
end;

procedure TfrmMain.imgLayerPreviewMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  with panningLayerPreview do begin
    oldMousePos.X := X;
    oldMousePos.Y := Y;
    mouseDragging := True;
    //Screen.Cursor := crHandPoint;
  end;
end;

procedure TfrmMain.imgLayerPreviewMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  imgLayerPreview.SetFocus;
  with panningLayerPreview do begin
    if mouseDragging = true then begin
      imgLayerPreview.Scroll(oldMousePos.X - X, oldMousePos.Y - Y);
      oldMousePos.X := X;
      oldMousePos.Y := Y;
      imgLayerPreview.Update;
    end;
  end;
end;

procedure TfrmMain.imgLayerPreviewMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  panningLayerPreview.mouseDragging := False;
  //Screen.Cursor := crDefault;  
end;

procedure TfrmMain.chkEnableCornerFlagsClick(Sender: TObject);
begin
  //lvwPitchLayerSetupClick(nil);
  filePLListClick(nil);
end;

procedure TfrmMain.imgSpriteSheetPreviewCopyMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  with panningSpriteSheetPreview do begin
    oldMousePos.X := X;
    oldMousePos.Y := Y;
    mouseDragging := True;
    //Screen.Cursor := crHandPoint;
  end;
end;

procedure TfrmMain.imgSpriteSheetPreviewCopyMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  imgSpriteSheetPreviewCopy.SetFocus;
  with panningSpriteSheetPreview do begin
    if mouseDragging = true then begin
      //Screen.Cursor := crHandPoint;
      imgSpriteSheetPreviewCopy.Scroll(oldMousePos.X - X, oldMousePos.Y - Y);
      oldMousePos.X := X;
      oldMousePos.Y := Y;
      imgSpriteSheetPreviewCopy.Update;
      //Screen.Cursor := crHandPoint;
    end;
  end;
end;

procedure TfrmMain.imgSpriteSheetPreviewCopyMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  panningSpriteSheetPreview.mouseDragging := False;
end;

procedure TProject.loadLatestProjectName;
var
  fn : string;
  fp : textfile;
  dm : string;
begin
  fn := gCurDir + '\project\latest.ini';
  if FileExists(fn) = false then begin
    projectName := 'default';
    saveLatestProjectName;
    setCaption;
    exit;
  end;

  assignfile(fp, fn);
  reset(fp);
  readln(fp, dm);
  projectName := dm;
  closefile(fp);

  setCaption;
end;

procedure TProject.saveLatestProjectName;
var
  fn : string;
  fp : textfile;
  dm : string;
begin
  fn := gCurDir + '\project\latest.ini';

  assignfile(fp, fn);
  rewrite(fp);
  dm := projectName;
  writeln(fp, dm);
  closefile(fp);
end;

procedure TProject.setCaption;
var
  eMode : string;
begin
  if gGlobalOptions.editMode = 0 then begin
    eMode := 'SWOS 2020 Mode';
  end
  else begin
    eMode := 'Amiga Mode';
  end;

  //frmMain.Caption := 'Total Graphics Editor for SWOS (' + eMode + ') - [' + projectName + '.prj]';
  Application.Title := gGlobalOptions.appName;
  frmMain.Caption := gGlobalOptions.appName + ': ' + gGlobalOptions.appVer + ' (' + eMode + ') - [' + projectName + '.prj]';
end;

procedure TProject.exportProject;
var
  fn : string;
  fp : textfile;
  dm, dm0 : string;
  i, j, p : integer;
  folder : string;
  exe, param : string;
begin
  Screen.Cursor := crHourGlass;

  // tools\7z\7z a -spf test1.7z -ir@list.txt
  fn := gCurDir + '\temp\list.txt';
  assignfile(fp, fn);
  rewrite(fp);

  dm := 'project\' + gProject.compressName + '.prj';
  writeln(fp, dm);

  for i := 0 to spriteSheetFilesCnt - 1 do begin
    dm := 'engine\sprite-sheet\' +
          gSpriteSheetSetup[i].folderName + '\' +
          gSpriteSheetSetup[i].fileName + '\' +
          gSpriteSheetSetup[i].fileName + '-' + spriteSheetFiles[i] + '.bmp';
    writeln(fp, dm);

    dm := 'engine\sprite-sheet\' +
          gSpriteSheetSetup[i].folderName + '\' +
          gSpriteSheetSetup[i].fileName + '\' +
          gSpriteSheetSetup[i].fileName + '-' + spriteSheetFiles[i] + '.rev';
    writeln(fp, dm);
  end;

  for j := 0 to MAX_PITCH - 1 do begin
    for i := 0 to pitchLayerFilesCnt - 1 do begin
      dm := 'engine\component\' +
            gPitchLayerSetup[j, i].folder + '\' +
            gPitchLayerSetup[j, i].subFolder + '\' +
            gPitchLayerSetup[j, i].subFolder + '-' + pitchLayerFiles[j, i] + '.*';
      p := pos('[', dm);
      if p > 0 then begin
        dm0 := copy(dm, 1, p - 2) + '.bmp';
        writeln(fp, dm0);
      end;
      writeln(fp, dm);
    end;
  end;

  closefile(fp);

  DeleteFile('share\' + gProject.compressName + '.7z');
  exe := 'tools\7z\7z.exe';   param := ' a -spf share\' + gProject.compressName + '.7z -ir@temp\list.txt';
  RunExeAndWait(pchar(exe), pchar(param), 0);
  Screen.Cursor := crDefault;

  showmessage('Current pitches have been exported to ' + '"share\' + compressName + '.7z".');
end;

procedure TProject.close;
var
  j, i : integer;
begin
  (*
  for j := 0 to MAX_PITCH - 1 do begin
    for i := 0 to MAX_PITCH_LAYER - 1 do begin
      notes[j, i].Free;
    end;
  end;
  *)
end;

procedure TProject.alloc;
var
  i, j : integer;
begin
  (*
  for j := 0 to MAX_PITCH - 1 do begin
    for i := 0 to MAX_PITCH_LAYER - 1 do begin
      notes[j, i] := TStringList.create;
    end;
  end;
  *)
end;

{ TAdboardEncoder }

procedure TAdboardEncoder.close;
begin

end;

procedure TAdboardEncoder.draw;
var
  fnAdboard : string;
  fnLayer : string;
  bmpAdboard : TBitmap;
  bmpLayer : TBitmap;
  pls : TPitchLayerSetup;
  i, n : integer;
begin
  bmpAdboard := TBitmap.Create;
  bmpLayer   := TBitmap.Create;

  pls := pitchLayerSetup;

  if (pls.subFolder = 'adboards-normal') or (pls.subFolder = 'adboards-bottom-2') then begin
    n := 3;
  end
  else begin
    n := 2;
  end;

  // init bmpLayer
  bmpLayer.LoadFromFile(gCurDir + '\engine\component\blank.bmp');

  if      (pls.selectedFile = 'blank') then begin
  end
  else begin
    for i := 0 to n - 1 do begin
      fnAdboard := gCurDir + '\engine\adboards\' + adboardSetups[i].srcBmpFilename;
      bmpAdboard.LoadFromFile(fnAdboard);

      workAdboard := i;

      bitBltRotate(
        bmpLayer,
        adboardSetups[i].tarX + adboardSetups[i].offsetX,
        adboardSetups[i].tarY + adboardSetups[i].offsetY,
        128, 6,
        bmpAdboard,
        adboardSetups[i].srcX,
        adboardSetups[i].srcY,
        getAngle(pls)
      );

      drawText(bmpLayer, pls);
      drawBackground(bmpLayer, pls);

      drawUpperBorder(bmpLayer, pls);
      drawLowerBorder(bmpLayer, pls);
      drawShadow(bmpLayer, pls);
    end;
  end;

  // save bmpLayer
  fnLayer := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' +
             pls.subFolder + '-' + pls.selectedFile + '.bmp';
  bmpLayer.SaveToFile(fnLayer);

  bmpAdboard.Free;
  bmpLayer.Free;
end;

procedure TAdboardEncoder.drawBackground(bmp: TBitmap; pls : TPitchLayerSetup);
var
  bkBmp : TBitmap;
  idx : integer;
  ox, oy : integer;

  _bmp : TBitmap;
begin
  if pos('-chars-', adboardSetups[workAdboard].srcBmpFilename) = 0 then exit;
  if adboardSetups[workAdboard].backgroundColor = 0 then exit;

  _bmp := TBitmap.Create;
  bkBmp := TBitmap.Create;
  bkBmp.LoadFromFile(gCurDir + '\engine\adboards\adboards-chars-background-color.bmp');

  idx := adboardSetups[workAdboard].backgroundColor;
  ox := adboardSetups[workAdboard].tarX + adboardSetups[workAdboard].offsetX;
  oy := adboardSetups[workAdboard].tarY + adboardSetups[workAdboard].offsetY;

  if getAngle(pls) = 0 then begin
    _bmp.LoadFromFile(gCurDir + '\engine\adboards\blank-128x6.bmp');
    bitBltRotate(
      _bmp,  0, 0, 128, 6,
      bkBmp, 0, 12 * idx,
      0
    );
    transparentBlt(
      _bmp.Canvas.Handle, 0, 0, 128, 6,
      bmp.Canvas.Handle, ox, oy, 128, 6,
      RGB(0, 0, 0)
    );
    Windows.bitBlt(
      bmp.Canvas.Handle, ox, oy, 128, 6,
      _bmp.Canvas.Handle, 0, 0,
      SRCCOPY
    );
  end
  else if getAngle(pls) = 270 then begin
    _bmp.LoadFromFile(gCurDir + '\engine\adboards\blank-6x128.bmp');
    bitBltRotate(
      _bmp,  0, 0, 128, 6,
      bkBmp, 0, 12 * idx,
      270
    );
    transparentBlt(
      _bmp.Canvas.Handle, 0, 0, 6, 128,
      bmp.Canvas.Handle, ox, oy, 6, 128,
      RGB(0, 4, 0)
    );
    bitBlt(
      bmp.Canvas.Handle, ox, oy, 6, 128,
      _bmp.Canvas.Handle, 0, 0,
      SRCCOPY
    );
  end
  else if getAngle(pls) = 90 then begin
    _bmp.LoadFromFile(gCurDir + '\engine\adboards\blank-6x128.bmp');
    bitBltRotate(
      _bmp,  0, 0, 128, 6,
      bkBmp, 0, 12 * idx,
      90
    );
    transparentBlt(
      _bmp.Canvas.Handle, 0, 0, 6, 128,
      bmp.Canvas.Handle, ox, oy, 6, 128,
      RGB(0, 4, 0)
    );
    bitBlt(
      bmp.Canvas.Handle, ox, oy, 6, 128,
      _bmp.Canvas.Handle, 0, 0,
      SRCCOPY
    );
  end;

  _bmp.Free;
  bkBmp.Free;
end;

procedure TAdboardEncoder.drawFillRect(bmp: TBitmap; x1, y1, x2, y2 : integer; rgbc : TRGBTriple);
var
  c : integer;
begin
  c := RGB(rgbc.rgbtRed, rgbc.rgbtGreen, rgbc.rgbtBlue);

  bmp.Canvas.Pen.Color := c;
  bmp.Canvas.Brush.Color := c;
  bmp.Canvas.Rectangle(x1, y1, x2 + 1, y2 + 1);
end;

procedure TAdboardEncoder.drawLine(bmp: TBitmap; x1, y1, x2, y2 : integer; rgbc : TRGBTriple);
var
  c : integer;
begin
  c := RGB(rgbc.rgbtRed, rgbc.rgbtGreen, rgbc.rgbtBlue);

  bmp.Canvas.Pen.Color := c;
  bmp.Canvas.MoveTo(x1, y1);
  bmp.Canvas.LineTo(x2, y2);
end;

procedure TAdboardEncoder.drawLowerBorder(bmp: TBitmap; pls : TPitchLayerSetup);
var
  ox, oy, x1, y1, x2, y2 : integer;
begin
  if adboardSetups[workAdboard].lowerBorderColor = 0 then exit;

  if (pls.subFolder = 'adboards-normal') or (pls.subFolder = 'adboards-top') or (pls.subFolder = 'adboards-bottom') or (pls.subFolder = 'adboards-bottom-2') then begin
    ox := adboardSetups[workAdboard].tarX + adboardSetups[workAdboard].offsetX;
    oy := adboardSetups[workAdboard].tarY + 6 + adboardSetups[workAdboard].offsetY;

    x1 := ox;
    y1 := oy;
    x2 := ox + 128;
    y2 := oy;
    drawLine(bmp, x1, y1, x2, y2, getLowerBorderColor);
  end
  else if (pls.subFolder = 'adboards-left-top') or (pls.subFolder = 'adboards-left-bottom') then begin
    ox := adboardSetups[workAdboard].tarX + 6 + adboardSetups[workAdboard].offsetX;
    oy := adboardSetups[workAdboard].tarY + adboardSetups[workAdboard].offsetY;

    x1 := ox;
    y1 := oy;
    x2 := ox;
    y2 := oy + 128;
    drawLine(bmp, x1, y1, x2, y2, getLowerBorderColor);
  end
  else if (pls.subFolder = 'adboards-right-top') or (pls.subFolder = 'adboards-right-bottom') then begin
    ox := adboardSetups[workAdboard].tarX - 1 + adboardSetups[workAdboard].offsetX;
    oy := adboardSetups[workAdboard].tarY + adboardSetups[workAdboard].offsetY;

    x1 := ox;
    y1 := oy;
    x2 := ox;
    y2 := oy + 128;
    drawLine(bmp, x1, y1, x2, y2, getLowerBorderColor);
  end;

end;

procedure TAdboardEncoder.drawPixel(bmp: TBitmap; x, y : integer; rgbc : TRGBTriple);
var
  c : integer;
begin
  c := RGB(rgbc.rgbtRed, rgbc.rgbtGreen, rgbc.rgbtBlue);

  bmp.Canvas.Pixels[x, y] := c;
end;

procedure TAdboardEncoder.drawRect(bmp: TBitmap; x1, y1, x2, y2 : integer; rgbc : TRGBTriple);
begin
  drawLine(bmp, x1, y1, x2, y1, rgbc);
  drawLine(bmp, x2, y1, x2, y2, rgbc);
  drawLine(bmp, x2, y2, x1, y2, rgbc);
  drawLine(bmp, x1, y2, x1, y1, rgbc);
end;

procedure TAdboardEncoder.drawShadow(bmp: TBitmap; pls : TPitchLayerSetup);
var
  ox, oy, x1, y1, x2, y2 : integer;
begin
  if adboardSetups[workAdboard].shadowColor = 0 then exit;

  if (pls.subFolder = 'adboards-normal') or (pls.subFolder = 'adboards-top') or (pls.subFolder = 'adboards-bottom') or (pls.subFolder = 'adboards-bottom-2') then begin
    ox := adboardSetups[workAdboard].tarX + adboardSetups[workAdboard].offsetX;
    oy := adboardSetups[workAdboard].tarY + 7 + adboardSetups[workAdboard].offsetY;

    x1 := ox + 1;        y1 := oy;
    x2 := ox + 1 + 128;  y2 := oy;
    drawLine(bmp, x1, y1, x2, y2, getShadowColor1);

    x1 := ox + 2;        y1 := oy + 1;
    x2 := ox + 2 + 128;  y2 := oy + 1;
    drawLine(bmp, x1, y1, x2, y2, getShadowColor2);
  end
  else if (pls.subFolder = 'adboards-left-top') or (pls.subFolder = 'adboards-left-bottom') then begin
    ox := adboardSetups[workAdboard].tarX + 7 + adboardSetups[workAdboard].offsetX;
    oy := adboardSetups[workAdboard].tarY + adboardSetups[workAdboard].offsetY;

    x1 := ox;            y1 := oy + 1;
    x2 := ox;            y2 := oy + 1 + 128;
    drawLine(bmp, x1, y1, x2, y2, getShadowColor1);

    x1 := ox + 1;        y1 := oy + 2;
    x2 := ox + 1;        y2 := oy + 2 + 128;
    drawLine(bmp, x1, y1, x2, y2, getShadowColor2);
  end
  else if (pls.subFolder = 'adboards-right-top') or (pls.subFolder = 'adboards-right-bottom') then begin
    ox := adboardSetups[workAdboard].tarX + adboardSetups[workAdboard].offsetX;
    oy := adboardSetups[workAdboard].tarY + adboardSetups[workAdboard].offsetY;

    x1 := ox;            y1 := oy + 128;
    x2 := ox;            y2 := oy + 128 + 1;
    drawLine(bmp, x1, y1, x2, y2, getShadowColor1);

    x1 := ox + 1;        y1 := oy + 128;
    x2 := ox + 1;        y2 := oy + 128 + 2;
    drawLine(bmp, x1, y1, x2, y2, getShadowColor2);
  end;

end;

procedure TAdboardEncoder.drawText(bmp: TBitmap; pls : TPitchLayerSetup);
var
  bmp2 : TBitmap;
  idx : integer;
  ox, oy : integer;
  i, j : integer;
  c : integer;
  c1 : TRGBTriple;
  c2 : TRGBTriple;
begin
  if pos('-chars-', adboardSetups[workAdboard].srcBmpFilename) = 0 then exit;

  idx := adboardSetups[workAdboard].textColor;
  if idx <> 0 then begin
    ox := adboardSetups[workAdboard].tarX + adboardSetups[workAdboard].offsetX;
    oy := adboardSetups[workAdboard].tarY + adboardSetups[workAdboard].offsetY;

    for j := oy to oy + getHeight(pls) do begin
      for i := ox to ox + getWidth(pls) do begin
        c := bmp.Canvas.Pixels[i, j];
        c1.rgbtRed   := GetRValue(c);
        c1.rgbtGreen := GetGValue(c);
        c1.rgbtBlue  := GetBValue(c);

        if (c1.rgbtRed = 252) and (c1.rgbtGreen = 252) and (c1.rgbtBlue = 252) then begin // Find pixel of text font (White)
          c2 := getTextColor;
          bmp.Canvas.Pixels[i, j] := RGB(c2.rgbtRed, c2.rgbtGreen, c2.rgbtBlue);
        end;
      end;
    end;
    
  end;
end;

procedure TAdboardEncoder.drawUpperBorder(bmp: TBitmap; pls : TPitchLayerSetup);
var
  ox, oy, x1, y1, x2, y2 : integer;
begin
  if adboardSetups[workAdboard].upperBorderColor = 0 then exit;

  if (pls.subFolder = 'adboards-normal') or (pls.subFolder = 'adboards-top') or (pls.subFolder = 'adboards-bottom') or (pls.subFolder = 'adboards-bottom-2') then begin
    ox := adboardSetups[workAdboard].tarX + adboardSetups[workAdboard].offsetX;
    oy := adboardSetups[workAdboard].tarY - 1 + adboardSetups[workAdboard].offsetY;

    x1 := ox;
    y1 := oy;
    x2 := ox + 128;
    y2 := oy;
    drawLine(bmp, x1, y1, x2, y2, getUpperBorderColor);
  end
  else if (pls.subFolder = 'adboards-left-top') or (pls.subFolder = 'adboards-left-bottom') then begin
    ox := adboardSetups[workAdboard].tarX - 1 + adboardSetups[workAdboard].offsetX;
    oy := adboardSetups[workAdboard].tarY + adboardSetups[workAdboard].offsetY;

    x1 := ox;
    y1 := oy;
    x2 := ox;
    y2 := oy + 128;
    drawLine(bmp, x1, y1, x2, y2, getUpperBorderColor);
  end
  else if (pls.subFolder = 'adboards-right-top') or (pls.subFolder = 'adboards-right-bottom') then begin
    ox := adboardSetups[workAdboard].tarX + 6 + adboardSetups[workAdboard].offsetX;
    oy := adboardSetups[workAdboard].tarY + adboardSetups[workAdboard].offsetY;

    x1 := ox;
    y1 := oy;
    x2 := ox;
    y2 := oy + 128;
    drawLine(bmp, x1, y1, x2, y2, getUpperBorderColor);
  end;
end;

function TAdboardEncoder.getBackgroundColor: TRGBTriple;
begin

end;

function TAdboardEncoder.getBorderColor(idx: integer): TRGBTriple;
begin
  case idx of
    0: begin // None
      result.rgbtRed := 0; result.rgbtGreen := 0; result.rgbtBlue := 0;
    end;
    1: begin // White
      result.rgbtRed := 252; result.rgbtGreen := 252; result.rgbtBlue := 252;
    end;
    2: begin // Black
      result.rgbtRed := 0; result.rgbtGreen := 0; result.rgbtBlue := 0;
    end;
    3: begin // White 2
      result.rgbtRed := 232; result.rgbtGreen := 208; result.rgbtBlue := 176;
    end;
    4: begin // Gray
      result.rgbtRed := 152; result.rgbtGreen := 152; result.rgbtBlue := 152;
    end;
    5: begin // Blue
      result.rgbtRed := 0; result.rgbtGreen := 0; result.rgbtBlue := 252;
    end;
    6: begin // Red
      result.rgbtRed := 60; result.rgbtGreen := 0; result.rgbtBlue := 20;
    end; 
  end;
end;

procedure TAdboardEncoder.getFromUI;
begin
  adboardSetups[currentAdboard].textColor := frmAdboardSetup.cmbAdboardSetupTextColor.ItemIndex;
  adboardSetups[currentAdboard].backgroundColor := frmAdboardSetup.cmbAdboardSetupBackgroundColor.ItemIndex;
  adboardSetups[currentAdboard].upperBorderColor := frmAdboardSetup.cmbAdboardSetupUpperBorderColor.ItemIndex;
  adboardSetups[currentAdboard].lowerBorderColor := frmAdboardSetup.cmbAdboardSetupLowerBorderColor.ItemIndex;
  adboardSetups[currentAdboard].shadowColor := frmAdboardSetup.cmbAdboardSetupShadowColor.ItemIndex;
end;

function TAdboardEncoder.getLowerBorderColor: TRGBTriple;
var
  idx : integer;
begin
  idx := adboardSetups[workAdboard].lowerBorderColor;

  result := getBorderColor(idx);
end;

function TAdboardEncoder.getShadowColor1Func(idx : integer): TRGBTriple;
begin
  case idx of
    0: begin // None
    end;
    1: begin // Green 1
      result.rgbtRed := 60; result.rgbtGreen := 88; result.rgbtBlue := 0;
    end;
    2: begin // Gray 1
      result.rgbtRed := 44; result.rgbtGreen := 44; result.rgbtBlue := 44;
    end;
    3: begin // Blue 1
      result.rgbtRed := 0; result.rgbtGreen := 0; result.rgbtBlue := 52;
    end;
    4: begin // Red 1
      result.rgbtRed := 40; result.rgbtGreen := 12; result.rgbtBlue := 0;
    end;
  end;
end;

function TAdboardEncoder.getShadowColor1: TRGBTriple;
var
  idx : integer;
begin
  //adboardSetups[workAdboard].shadowColor := gShadowMaker.shadowColor;
  idx := adboardSetups[workAdboard].shadowColor;
  result := getShadowColor1Func(idx);
end;

function TAdboardEncoder.getShadowColor2Func(idx : integer): TRGBTriple;
begin
  case idx of
    0: begin // None
    end;
    1: begin // Green 2
      result.rgbtRed := 72; result.rgbtGreen := 108; result.rgbtBlue := 0;
    end;
    2: begin // Gray 2
      result.rgbtRed := 56; result.rgbtGreen := 56; result.rgbtBlue := 56;
    end;
    3: begin // Blue 2
      result.rgbtRed := 0; result.rgbtGreen := 0; result.rgbtBlue := 108;
    end;
    4: begin // Red 2
      result.rgbtRed := 60; result.rgbtGreen := 0; result.rgbtBlue := 20;
    end;
  end;
end;

function TAdboardEncoder.getShadowColor2: TRGBTriple;
var
  idx : integer;
begin
  //adboardSetups[workAdboard].shadowColor := gShadowMaker.shadowColor;
  idx := adboardSetups[workAdboard].shadowColor;
  result := getShadowColor2Func(idx);
end;

function TAdboardEncoder.getTextColor: TRGBTriple;
var
  idx : integer;
begin
  idx := adboardSetups[workAdboard].textColor;

  case idx of
    0: begin  // White
      result.rgbtRed   := 252;
      result.rgbtGreen := 252;
      result.rgbtBlue  := 252;
    end;

    1: begin  // White 2
      result.rgbtRed   := 232;
      result.rgbtGreen := 208;
      result.rgbtBlue  := 176;
    end;

    2: begin  // Gray
      result.rgbtRed   := 152;
      result.rgbtGreen := 152;
      result.rgbtBlue  := 152;
    end;

    3: begin  // Black
      result.rgbtRed   := 11;
      result.rgbtGreen := 11;
      result.rgbtBlue  := 11;
    end;
  end;
end;

function TAdboardEncoder.getUpperBorderColor: TRGBTriple;
var
  idx : integer;
begin
  idx := adboardSetups[workAdboard].upperBorderColor;

  result := getBorderColor(idx);
end;

procedure TAdboardEncoder.init;
begin

end;

(*
procedure TfrmMain.setAdboardSetupMovementButtons(m0, m1: boolean);
begin
  btnAdboardSetup0MoveUp.Enabled := m0;
  btnAdboardSetup0MoveDown.Enabled := m0;
  btnAdboardSetup0MoveLeft.Enabled := m0;
  btnAdboardSetup0MoveRight.Enabled := m0;
  btnAdboardSetup0MoveReset.Enabled := m0;

  btnAdboardSetup1MoveUp.Enabled := m1;
  btnAdboardSetup1MoveDown.Enabled := m1;
  btnAdboardSetup1MoveLeft.Enabled := m1;
  btnAdboardSetup1MoveRight.Enabled := m1;
  btnAdboardSetup1MoveReset.Enabled := m1;
end;
*)

procedure TfrmMain.setAdboardSetupColorCombobox;
var
  idx : integer;
begin
  (*
  idx := cmbAdboardSetupColorsGroup.ItemIndex;
  if idx < 0 then exit;

  if idx = 0 then begin
    cmbAdboardSetupColorUpperBorder.Visible := True;
    cmbAdboardSetupColorLowerBorder.Visible := False;
    cmbAdboardSetupColorShadow.Visible := False;
  end
  else if idx = 1 then begin
    cmbAdboardSetupColorUpperBorder.Visible := False;
    cmbAdboardSetupColorLowerBorder.Visible := True;
    cmbAdboardSetupColorShadow.Visible := False;
  end
  else begin
    cmbAdboardSetupColorUpperBorder.Visible := False;
    cmbAdboardSetupColorLowerBorder.Visible := False;
    cmbAdboardSetupColorShadow.Visible := True;
  end;
  *)
end;


procedure TfrmMain.cmbAdboardSetupColorsGroupClick(Sender: TObject);
begin
  setAdboardSetupColorCombobox;
end;

procedure TAdboardEncoder.initData;
var
  pls : TPitchLayerSetup;
  i : integer;
begin
  pls := pitchLayerSetup;
  if pls.subFolder = 'adboards-normal' then begin
    adboardSetups[0].srcBmpFilename := 'swos.bmp';
    adboardSetups[0].srcX           := 0;
    adboardSetups[0].srcY           := 0;
    adboardSetups[0].tarX           := 112;
    adboardSetups[0].tarY           := 90;
    adboardSetups[0].offsetX        := 0;
    adboardSetups[0].offsetY        := 0;
    adboardSetups[0].textColor        := 0;
    adboardSetups[0].backgroundColor  := 0;
    adboardSetups[0].upperBorderColor := 5;
    adboardSetups[0].lowerBorderColor := 2;
    adboardSetups[0].shadowColor      := 1;

    adboardSetups[1].srcBmpFilename := 'swos.bmp';
    adboardSetups[1].srcX           := 0;
    adboardSetups[1].srcY           := 0;
    adboardSetups[1].tarX           := 432;
    adboardSetups[1].tarY           := 90;
    adboardSetups[1].offsetX        := 0;
    adboardSetups[1].offsetY        := 0;
    adboardSetups[1].textColor        := 0;
    adboardSetups[1].backgroundColor  := 0;
    adboardSetups[1].upperBorderColor := 5;
    adboardSetups[1].lowerBorderColor := 2;
    adboardSetups[1].shadowColor      := 1;

    adboardSetups[2].srcBmpFilename := 'swos.bmp';
    adboardSetups[2].srcX           := 0;
    adboardSetups[2].srcY           := 18;
    adboardSetups[2].tarX           := 272;
    adboardSetups[2].tarY           := 90;
    adboardSetups[2].offsetX        := 0;
    adboardSetups[2].offsetY        := 0;
    adboardSetups[2].textColor        := 0;
    adboardSetups[2].backgroundColor  := 0;
    adboardSetups[2].upperBorderColor := 5;
    adboardSetups[2].lowerBorderColor := 2;
    adboardSetups[2].shadowColor      := 1;
  end
  else if pls.subFolder = 'adboards-top' then begin
    adboardSetups[0].srcBmpFilename := 'swos.bmp';
    adboardSetups[0].srcX           := 0;
    adboardSetups[0].srcY           := 0;
    adboardSetups[0].tarX           := 104;
    adboardSetups[0].tarY           := 116-4;
    adboardSetups[0].offsetX        := 0;
    adboardSetups[0].offsetY        := 0;
    adboardSetups[0].textColor        := 0;
    adboardSetups[0].backgroundColor  := 0;
    adboardSetups[0].upperBorderColor := 5;
    adboardSetups[0].lowerBorderColor := 2;
    adboardSetups[0].shadowColor      := 1;

    adboardSetups[1].srcBmpFilename := 'swos.bmp';
    adboardSetups[1].srcX           := 0;
    adboardSetups[1].srcY           := 0;
    adboardSetups[1].tarX           := 440 - 3;
    adboardSetups[1].tarY           := 116-4;
    adboardSetups[1].offsetX        := 0;
    adboardSetups[1].offsetY        := 0;
    adboardSetups[1].textColor        := 0;
    adboardSetups[1].backgroundColor  := 0;
    adboardSetups[1].upperBorderColor := 5;
    adboardSetups[1].lowerBorderColor := 2;
    adboardSetups[1].shadowColor      := 1;

    adboardSetups[2].srcBmpFilename := '';
    adboardSetups[2].srcX           := 0;
    adboardSetups[2].srcY           := 0;
    adboardSetups[2].tarX           := 0;
    adboardSetups[2].tarY           := 0;
    adboardSetups[2].offsetX        := 0;
    adboardSetups[2].offsetY        := 0;
    adboardSetups[2].textColor        := 0;
    adboardSetups[2].backgroundColor  := 0;
    adboardSetups[2].upperBorderColor := 0;
    adboardSetups[2].lowerBorderColor := 0;
    adboardSetups[2].shadowColor      := 0;
  end
  else if pls.subFolder = 'adboards-bottom' then begin
    adboardSetups[0].srcBmpFilename := 'swos.bmp';
    adboardSetups[0].srcX           := 0;
    adboardSetups[0].srcY           := 0;
    adboardSetups[0].tarX           := 104;
    adboardSetups[0].tarY           := 780+3;
    adboardSetups[0].offsetX        := 0;
    adboardSetups[0].offsetY        := 0;
    adboardSetups[0].textColor        := 0;
    adboardSetups[0].backgroundColor  := 0;
    adboardSetups[0].upperBorderColor := 5;
    adboardSetups[0].lowerBorderColor := 2;
    adboardSetups[0].shadowColor      := 1;

    adboardSetups[1].srcBmpFilename := 'swos.bmp';
    adboardSetups[1].srcX           := 0;
    adboardSetups[1].srcY           := 0;
    adboardSetups[1].tarX           := 440 - 3;
    adboardSetups[1].tarY           := 780+3;
    adboardSetups[1].offsetX        := 0;
    adboardSetups[1].offsetY        := 0;
    adboardSetups[1].textColor        := 0;
    adboardSetups[1].backgroundColor  := 0;
    adboardSetups[1].upperBorderColor := 5;
    adboardSetups[1].lowerBorderColor := 2;
    adboardSetups[1].shadowColor      := 1;

    adboardSetups[2].srcBmpFilename := '';
    adboardSetups[2].srcX           := 0;
    adboardSetups[2].srcY           := 0;
    adboardSetups[2].tarX           := 0;
    adboardSetups[2].tarY           := 0;
    adboardSetups[2].offsetX        := 0;
    adboardSetups[2].offsetY        := 0;
    adboardSetups[2].textColor        := 0;
    adboardSetups[2].backgroundColor  := 0;
    adboardSetups[2].upperBorderColor := 0;
    adboardSetups[2].lowerBorderColor := 0;
    adboardSetups[2].shadowColor      := 0;
  end
  else if pls.subFolder = 'adboards-bottom-2' then begin
    adboardSetups[0].srcBmpFilename := 'swos.bmp';
    adboardSetups[0].srcX           := 0;
    adboardSetups[0].srcY           := 0;
    adboardSetups[0].tarX           := 112;
    adboardSetups[0].tarY           := 801;
    adboardSetups[0].offsetX        := 0;
    adboardSetups[0].offsetY        := 0;
    adboardSetups[0].textColor        := 0;
    adboardSetups[0].backgroundColor  := 0;
    adboardSetups[0].upperBorderColor := 5;
    adboardSetups[0].lowerBorderColor := 2;
    adboardSetups[0].shadowColor      := 1;

    adboardSetups[1].srcBmpFilename := 'swos.bmp';
    adboardSetups[1].srcX           := 0;
    adboardSetups[1].srcY           := 0;
    adboardSetups[1].tarX           := 432;
    adboardSetups[1].tarY           := 801;
    adboardSetups[1].offsetX        := 0;
    adboardSetups[1].offsetY        := 0;
    adboardSetups[1].textColor        := 0;
    adboardSetups[1].backgroundColor  := 0;
    adboardSetups[1].upperBorderColor := 5;
    adboardSetups[1].lowerBorderColor := 2;
    adboardSetups[1].shadowColor      := 1;

    adboardSetups[2].srcBmpFilename := 'swos.bmp';
    adboardSetups[2].srcX           := 0;
    adboardSetups[2].srcY           := 18;
    adboardSetups[2].tarX           := 272;
    adboardSetups[2].tarY           := 801;
    adboardSetups[2].offsetX        := 0;
    adboardSetups[2].offsetY        := 0;
    adboardSetups[2].textColor        := 0;
    adboardSetups[2].backgroundColor  := 0;
    adboardSetups[2].upperBorderColor := 1;
    adboardSetups[2].lowerBorderColor := 2;
    adboardSetups[2].shadowColor      := 1;
  end
  else if pls.subFolder = 'adboards-left-top' then begin
    adboardSetups[0].srcBmpFilename := 'swos.bmp';
    adboardSetups[0].srcX           := 0;
    adboardSetups[0].srcY           := 0;
    adboardSetups[0].tarX           := 69;
    adboardSetups[0].tarY           := 112;
    adboardSetups[0].offsetX        := 0;
    adboardSetups[0].offsetY        := 0;
    adboardSetups[0].textColor        := 0;
    adboardSetups[0].backgroundColor  := 0;
    adboardSetups[0].upperBorderColor := 5;
    adboardSetups[0].lowerBorderColor := 2;
    adboardSetups[0].shadowColor      := 1;

    adboardSetups[1].srcBmpFilename := 'swos.bmp';
    adboardSetups[1].srcX           := 0;
    adboardSetups[1].srcY           := 0;
    adboardSetups[1].tarX           := 69;
    adboardSetups[1].tarY           := 246;
    adboardSetups[1].offsetX        := 0;
    adboardSetups[1].offsetY        := 0;
    adboardSetups[1].textColor        := 0;
    adboardSetups[1].backgroundColor  := 0;
    adboardSetups[1].upperBorderColor := 5;
    adboardSetups[1].lowerBorderColor := 2;
    adboardSetups[1].shadowColor      := 1;

    adboardSetups[2].srcBmpFilename := '';
    adboardSetups[2].srcX           := 0;
    adboardSetups[2].srcY           := 0;
    adboardSetups[2].tarX           := 0;
    adboardSetups[2].tarY           := 0;
    adboardSetups[2].offsetX        := 0;
    adboardSetups[2].offsetY        := 0;
    adboardSetups[2].textColor        := 0;
    adboardSetups[2].backgroundColor  := 0;
    adboardSetups[2].upperBorderColor := 0;
    adboardSetups[2].lowerBorderColor := 0;
    adboardSetups[2].shadowColor      := 0;
  end
  else if pls.subFolder = 'adboards-left-bottom' then begin
    adboardSetups[0].srcBmpFilename := 'swos.bmp';
    adboardSetups[0].srcX           := 0;
    adboardSetups[0].srcY           := 0;
    adboardSetups[0].tarX           := 69;
    adboardSetups[0].tarY           := 528;
    adboardSetups[0].offsetX        := 0;
    adboardSetups[0].offsetY        := 0;
    adboardSetups[0].textColor        := 0;
    adboardSetups[0].backgroundColor  := 0;
    adboardSetups[0].upperBorderColor := 5;
    adboardSetups[0].lowerBorderColor := 2;
    adboardSetups[0].shadowColor      := 1;

    adboardSetups[1].srcBmpFilename := 'swos.bmp';
    adboardSetups[1].srcX           := 0;
    adboardSetups[1].srcY           := 0;
    adboardSetups[1].tarX           := 69;
    adboardSetups[1].tarY           := 662;
    adboardSetups[1].offsetX        := 0;
    adboardSetups[1].offsetY        := 0;
    adboardSetups[1].textColor        := 0;
    adboardSetups[1].backgroundColor  := 0;
    adboardSetups[1].upperBorderColor := 5;
    adboardSetups[1].lowerBorderColor := 2;
    adboardSetups[1].shadowColor      := 1;

    adboardSetups[2].srcBmpFilename := '';
    adboardSetups[2].srcX           := 0;
    adboardSetups[2].srcY           := 0;
    adboardSetups[2].tarX           := 0;
    adboardSetups[2].tarY           := 0;
    adboardSetups[2].offsetX        := 0;
    adboardSetups[2].offsetY        := 0;
    adboardSetups[2].textColor        := 0;
    adboardSetups[2].backgroundColor  := 0;
    adboardSetups[2].upperBorderColor := 0;
    adboardSetups[2].lowerBorderColor := 0;
    adboardSetups[2].shadowColor      := 0;
  end
  else if pls.subFolder = 'adboards-right-top' then begin
    adboardSetups[0].srcBmpFilename := 'swos.bmp';
    adboardSetups[0].srcX           := 0;
    adboardSetups[0].srcY           := 0;
    adboardSetups[0].tarX           := 597;
    adboardSetups[0].tarY           := 112;
    adboardSetups[0].offsetX        := 0;
    adboardSetups[0].offsetY        := 0;
    adboardSetups[0].textColor        := 0;
    adboardSetups[0].backgroundColor  := 0;
    adboardSetups[0].upperBorderColor := 5;
    adboardSetups[0].lowerBorderColor := 2;
    adboardSetups[0].shadowColor      := 1;

    adboardSetups[1].srcBmpFilename := 'swos.bmp';
    adboardSetups[1].srcX           := 0;
    adboardSetups[1].srcY           := 0;
    adboardSetups[1].tarX           := 597;
    adboardSetups[1].tarY           := 246;
    adboardSetups[1].offsetX        := 0;
    adboardSetups[1].offsetY        := 0;
    adboardSetups[1].textColor        := 0;
    adboardSetups[1].backgroundColor  := 0;
    adboardSetups[1].upperBorderColor := 5;
    adboardSetups[1].lowerBorderColor := 2;
    adboardSetups[1].shadowColor      := 1;

    adboardSetups[2].srcBmpFilename := '';
    adboardSetups[2].srcX           := 0;
    adboardSetups[2].srcY           := 0;
    adboardSetups[2].tarX           := 0;
    adboardSetups[2].tarY           := 0;
    adboardSetups[2].offsetX        := 0;
    adboardSetups[2].offsetY        := 0;
    adboardSetups[2].textColor        := 0;
    adboardSetups[2].backgroundColor  := 0;
    adboardSetups[2].upperBorderColor := 0;
    adboardSetups[2].lowerBorderColor := 0;
    adboardSetups[2].shadowColor      := 0;
  end
  else if pls.subFolder = 'adboards-right-bottom' then begin
    adboardSetups[0].srcBmpFilename := 'swos.bmp';
    adboardSetups[0].srcX           := 0;
    adboardSetups[0].srcY           := 0;
    adboardSetups[0].tarX           := 597;
    adboardSetups[0].tarY           := 528;
    adboardSetups[0].offsetX        := 0;
    adboardSetups[0].offsetY        := 0;
    adboardSetups[0].textColor        := 0;
    adboardSetups[0].backgroundColor  := 0;
    adboardSetups[0].upperBorderColor := 5;
    adboardSetups[0].lowerBorderColor := 2;
    adboardSetups[0].shadowColor      := 1;

    adboardSetups[1].srcBmpFilename := 'swos.bmp';
    adboardSetups[1].srcX           := 0;
    adboardSetups[1].srcY           := 0;
    adboardSetups[1].tarX           := 597;
    adboardSetups[1].tarY           := 662;
    adboardSetups[1].offsetX        := 0;
    adboardSetups[1].offsetY        := 0;
    adboardSetups[1].textColor        := 0;
    adboardSetups[1].backgroundColor  := 0;
    adboardSetups[1].upperBorderColor := 5;
    adboardSetups[1].lowerBorderColor := 2;
    adboardSetups[1].shadowColor      := 1;

    adboardSetups[2].srcBmpFilename := '';
    adboardSetups[2].srcX           := 0;
    adboardSetups[2].srcY           := 0;
    adboardSetups[2].tarX           := 0;
    adboardSetups[2].tarY           := 0;
    adboardSetups[2].offsetX        := 0;
    adboardSetups[2].offsetY        := 0;
    adboardSetups[2].textColor        := 0;
    adboardSetups[2].backgroundColor  := 0;
    adboardSetups[2].upperBorderColor := 0;
    adboardSetups[2].lowerBorderColor := 0;
    adboardSetups[2].shadowColor      := 0;
  end
end;

procedure TAdboardEncoder.load;
var
  fn : string;
  pls : TPitchLayerSetup;
  fp : textfile;
  dm : string;
  i : integer;
begin
  pls := pitchLayerSetup;

  // file load
  fn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' +
        pls.subFolder + '-' + pls.selectedFile + '.ads';
  if FileExists(fn) = false then begin
    initData;
    save;
  end
  else begin
    assignfile(fp, fn);
    reset(fp);

    for i := 0 to 2 do begin
      readln(fp, dm); adboardSetups[i].srcBmpFilename := dm;
      readln(fp, dm); adboardSetups[i].srcX := strtoint(dm);
      readln(fp, dm); adboardSetups[i].srcY := strtoint(dm);
      readln(fp, dm); adboardSetups[i].tarX := strtoint(dm);
      readln(fp, dm); adboardSetups[i].tarY := strtoint(dm);
      readln(fp, dm); adboardSetups[i].offsetX := strtoint(dm);
      readln(fp, dm); adboardSetups[i].offsetY := strtoint(dm);

      readln(fp, dm); adboardSetups[i].textColor := strtoint(dm);
      readln(fp, dm); adboardSetups[i].backgroundColor := strtoint(dm);
      readln(fp, dm); adboardSetups[i].upperBorderColor := strtoint(dm);
      readln(fp, dm); adboardSetups[i].lowerBorderColor := strtoint(dm);
      readln(fp, dm);
      if gAdjustObjectShadowColor = false then begin
        adboardSetups[i].shadowColor := strtoint(dm)
      end
      else begin
        if (pls.subFolder = 'adboards-normal') or (pls.subFolder = 'adboards-bottom-2') then begin
          adboardSetups[i].shadowColor := gAdjustedAdboardsShadowColor;
        end
        else begin
          adboardSetups[i].shadowColor := strtoint(dm)
        end;
      end;
    end;

    closefile(fp);
  end;
end;

procedure TAdboardEncoder.move(dx, dy: integer);
var
  sx, sy : integer;
begin
  sx := adboardSetups[currentAdboard].offsetX;
  sy := adboardSetups[currentAdboard].offsetY;

  sx := sx + dx;
  sy := sy + dy;

  adboardSetups[currentAdboard].offsetX := sx;
  adboardSetups[currentAdboard].offsetY := sy;

  outX := adboardSetups[currentAdboard].tarX + adboardSetups[currentAdboard].offsetX;
  outY := adboardSetups[currentAdboard].tarY + adboardSetups[currentAdboard].offsetY;
end;

procedure TAdboardEncoder.moveReset;
begin
  adboardSetups[currentAdboard].offsetX := 0;
  adboardSetups[currentAdboard].offsetY := 0;

  outX := adboardSetups[currentAdboard].tarX + adboardSetups[currentAdboard].offsetX;
  outY := adboardSetups[currentAdboard].tarY + adboardSetups[currentAdboard].offsetY;
end;

procedure TAdboardEncoder.save;
var
  fn : string;
  pls : TPitchLayerSetup;
  fp : textfile;
  i : integer;
  dm : string;
begin
  // save
  pls := pitchLayerSetup;

  fn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' +
        pls.subFolder + '-' + pls.selectedFile + '.ads';
  assignfile(fp, fn);
  rewrite(fp);

  for i := 0 to 2 do begin
    dm := adboardSetups[i].srcBmpFilename;     writeln(fp, dm);
    dm := inttostr(adboardSetups[i].srcX);     writeln(fp, dm);
    dm := inttostr(adboardSetups[i].srcY);     writeln(fp, dm);
    dm := inttostr(adboardSetups[i].tarX);     writeln(fp, dm);
    dm := inttostr(adboardSetups[i].tarY);     writeln(fp, dm);
    dm := inttostr(adboardSetups[i].offsetX);  writeln(fp, dm);
    dm := inttostr(adboardSetups[i].offsetY);  writeln(fp, dm);

    dm := inttostr(adboardSetups[i].textColor);         writeln(fp, dm);
    dm := inttostr(adboardSetups[i].backgroundColor);   writeln(fp, dm);
    dm := inttostr(adboardSetups[i].upperBorderColor);  writeln(fp, dm);
    dm := inttostr(adboardSetups[i].lowerBorderColor);  writeln(fp, dm);
    dm := inttostr(adboardSetups[i].shadowColor);       writeln(fp, dm);
  end;

  closefile(fp);
end;

procedure TAdboardEncoder.setToUI;
begin
  if pos('-chars-', adboardSetups[currentAdboard].srcBmpFilename) > 0 then begin
    frmAdboardSetup.cmbAdboardSetupTextColor.Enabled := True;
    frmAdboardSetup.cmbAdboardSetupBackgroundColor.Enabled := True;
  end
  else begin
    frmAdboardSetup.cmbAdboardSetupTextColor.Enabled := False;
    frmAdboardSetup.cmbAdboardSetupBackgroundColor.Enabled := False;
  end;

  frmAdboardSetup.cmbAdboardSetupTextColor.ItemIndex := adboardSetups[currentAdboard].textColor;
  frmAdboardSetup.cmbAdboardSetupBackgroundColor.ItemIndex := adboardSetups[currentAdboard].backgroundColor;
  frmAdboardSetup.cmbAdboardSetupUpperBorderColor.ItemIndex := adboardSetups[currentAdboard].upperBorderColor;
  frmAdboardSetup.cmbAdboardSetupLowerBorderColor.ItemIndex := adboardSetups[currentAdboard].lowerBorderColor;
  frmAdboardSetup.cmbAdboardSetupShadowColor.ItemIndex := adboardSetups[currentAdboard].shadowColor;
end;

procedure TAdboardEncoder.setup(pls: TPitchLayerSetup);
begin
  pitchLayerSetup := pls;
end;

procedure TfrmMain.cmbAdboardSetupColorShadowChange(Sender: TObject);
begin
  gAdboardEncoder.getFromUI;
  gAdboardEncoder.draw;
end;

procedure TfrmMain.cmbAdboardSetupColorUpperBorderChange(Sender: TObject);
begin
  gAdboardEncoder.getFromUI;
  gAdboardEncoder.draw;
end;

procedure TfrmMain.cmbAdboardSetupColorLowerBorderChange(Sender: TObject);
begin
  gAdboardEncoder.getFromUI;
  gAdboardEncoder.draw;
end;

procedure TfrmMain.btnAdboardSetupSet0Click(Sender: TObject);
//var
//  frm : TfrmAdboardSelector;
begin
  (*
  frm := TfrmAdboardSelector.Create(frmMain);
  frm.ShowModal;
  frm.Free;
  *)
  frmAdboardSelector.ShowModal;

  if gSelectedAdboard.srcBmpFilename <> '' then begin
    gAdboardEncoder.adboardSetups[0].srcBmpFilename := gSelectedAdboard.srcBmpFilename;
    gAdboardEncoder.adboardSetups[0].srcX := gSelectedAdboard.srcX;
    gAdboardEncoder.adboardSetups[0].srcY := gSelectedAdboard.srcY;
    gAdboardEncoder.adboardSetups[0].upperBorderColor := 2;
    gAdboardEncoder.adboardSetups[0].lowerBorderColor := 2;

    gAdboardEncoder.draw;
    gAdboardEncoder.save;

    lvwPitchLayerSetupClick(nil);
  end;
end;

procedure TfrmMain.btnAdboardSetupSet2Click(Sender: TObject);
//var
//  frm : TfrmAdboardSelector;
begin
  (*
  frm := TfrmAdboardSelector.Create(frmMain);
  frm.ShowModal;
  frm.Free;
  *)
  frmAdboardSelector.ShowModal;

  if gSelectedAdboard.srcBmpFilename <> '' then begin
    gAdboardEncoder.adboardSetups[2].srcBmpFilename := gSelectedAdboard.srcBmpFilename;
    gAdboardEncoder.adboardSetups[2].srcX := gSelectedAdboard.srcX;
    gAdboardEncoder.adboardSetups[2].srcY := gSelectedAdboard.srcY;
    gAdboardEncoder.adboardSetups[2].upperBorderColor := 2;
    gAdboardEncoder.adboardSetups[2].lowerBorderColor := 2;

    gAdboardEncoder.draw;
    gAdboardEncoder.save;

    lvwPitchLayerSetupClick(nil);
  end;
end;

procedure TfrmMain.btnAdboardSetupSet1Click(Sender: TObject);
//var
//  frm : TfrmAdboardSelector;
begin
  (*
  frm := TfrmAdboardSelector.Create(frmMain);
  frm.ShowModal;
  frm.Free;
  *)
  frmAdboardSelector.ShowModal;

  if gSelectedAdboard.srcBmpFilename <> '' then begin
    gAdboardEncoder.adboardSetups[1].srcBmpFilename := gSelectedAdboard.srcBmpFilename;
    gAdboardEncoder.adboardSetups[1].srcX := gSelectedAdboard.srcX;
    gAdboardEncoder.adboardSetups[1].srcY := gSelectedAdboard.srcY;
    gAdboardEncoder.adboardSetups[1].upperBorderColor := 2;
    gAdboardEncoder.adboardSetups[1].lowerBorderColor := 2;

    gAdboardEncoder.draw;
    gAdboardEncoder.save;

    lvwPitchLayerSetupClick(nil);
  end;
end;

function TAdboardEncoder.getAngle(pls: TPitchLayerSetup): integer;
begin
  if      pls.subFolder = 'adboards-normal'       then result := 0
  else if pls.subFolder = 'adboards-top'          then result := 0
  else if pls.subFolder = 'adboards-bottom'       then result := 0
  else if pls.subFolder = 'adboards-bottom-2'     then result := 0
  else if pls.subFolder = 'adboards-left-top'     then result := 270
  else if pls.subFolder = 'adboards-left-bottom'  then result := 270
  else if pls.subFolder = 'adboards-right-top'    then result := 90
  else if pls.subFolder = 'adboards-right-bottom' then result := 90;
end;

function TAdboardEncoder.getHeight(pls: TPitchLayerSetup): integer;
begin
  if      pls.subFolder = 'adboards-normal'       then result := 6
  else if pls.subFolder = 'adboards-top'          then result := 6
  else if pls.subFolder = 'adboards-bottom'       then result := 6
  else if pls.subFolder = 'adboards-bottom-2'     then result := 6
  else if pls.subFolder = 'adboards-left-top'     then result := 128
  else if pls.subFolder = 'adboards-left-bottom'  then result := 128
  else if pls.subFolder = 'adboards-right-top'    then result := 128
  else if pls.subFolder = 'adboards-right-bottom' then result := 128;
end;

function TAdboardEncoder.getWidth(pls: TPitchLayerSetup): integer;
begin
  if      pls.subFolder = 'adboards-normal'       then result := 128
  else if pls.subFolder = 'adboards-top'          then result := 128
  else if pls.subFolder = 'adboards-bottom'       then result := 128
  else if pls.subFolder = 'adboards-bottom-2'     then result := 128
  else if pls.subFolder = 'adboards-left-top'     then result := 6
  else if pls.subFolder = 'adboards-left-bottom'  then result := 6
  else if pls.subFolder = 'adboards-right-top'    then result := 6
  else if pls.subFolder = 'adboards-right-bottom' then result := 6;
end;

procedure TAdboardEncoder.makeRandomOld;
var
  fnAdboards : array[0..8] of string;
  pls : TPitchLayerSetup;
  i, n : integer;
  fnIdx : integer;
  xIdx, yIdx : integer;
begin
  fnAdboards[0] := 'games.bmp';
  fnAdboards[1] := 'games-and-movies-and-etc.bmp';
  fnAdboards[2] := 'games-and-movies-and-etc_II.bmp';
  fnAdboards[3] := 'companies.bmp';
  fnAdboards[4] := 'adboards-chars-nx5-0.bmp';
  fnAdboards[5] := 'adboards-chars-nx5-1.bmp';
  fnAdboards[6] := 'adboards-chars-nx5-2.bmp';
  fnAdboards[7] := 'adboards-chars-nx5-3.bmp';
  fnAdboards[8] := 'adboards-chars-nx5-4.bmp';

  pls := pitchLayerSetup;

  if (pls.subFolder = 'adboards-normal') or (pls.subFolder = 'adboards-bottom-2') then begin
    n := 3;
  end
  else begin
    n := 2;
  end;

  if (pls.selectedFile = 'default') or (pls.selectedFile = 'blank') then begin
  end
  else begin
    for i := 0 to n - 1 do begin
      while (True) do begin
        fnIdx := RandomRange(0, 9);
        xIdx  := RandomRange(0, 2);
        yIdx  := RandomRange(0, 24);

        if fnIdx <> 1 then break;
        if (fnIdx = 1) and (xIdx = 1) and (yIdx > 10) then begin
          continue;
        end
        else begin
          break;
        end;
      end;

      adboardSetups[i].srcBmpFilename := fnAdboards[ fnIdx ];
      adboardSetups[i].srcX := 144 * xIdx;
      adboardSetups[i].srcY :=  12 * yIdx;

      if fnIdx >= 2 then begin // adboard-chars
        adboardSetups[i].backgroundColor := RandomRange(0, 6);
      end
      else begin
        adboardSetups[i].backgroundColor := 0;
      end;

      adboardSetups[i].upperBorderColor := RandomRange(1, 6);
      adboardSetups[i].lowerBorderColor := RandomRange(1, 6);
      adboardSetups[i].shadowColor := 1;
    end;
  end;

end;

procedure TAdboardEncoder.makeRandom;
var
  i, n : integer;
  r : integer;
  pls : TPitchLayerSetup;
begin
  pls := pitchLayerSetup;
  if (pls.subFolder = 'adboards-normal') or (pls.subFolder = 'adboards-bottom-2') then begin
    n := 3;
  end
  else begin
    n := 2;
  end;

  Randomize;
  for i := 0 to n - 1 do begin
    r := RandomRange(0, gRandomAdboardPool.adboardPoolSetupCnt);

    adboardSetups[i].srcBmpFilename := gRandomAdboardPool.adboardPoolSetup[r].srcBmpFilename;
    adboardSetups[i].srcX := gRandomAdboardPool.adboardPoolSetup[r].srcX;
    adboardSetups[i].srcY := gRandomAdboardPool.adboardPoolSetup[r].srcY;

    adboardSetups[i].backgroundColor := 0;
    adboardSetups[i].upperBorderColor := 2; // RandomRange(1, 6);
    adboardSetups[i].lowerBorderColor := 2; // RandomRange(1, 6);
    adboardSetups[i].shadowColor := 1;
  end;
end;

procedure TAdboardEncoder.randomizeRevolvingAdboardsSub(pIdx, lIdx: integer; chk: boolean);
var
  src, tar : string;
  selFile : string;
  pls : TPitchLayerSetup;
begin
  pls := gPitchLayerSetup[pIdx, lIdx];

  if chk = False then begin
    // make selectFile
    pls.selectedFile := 'blank';

    // update listview
    gPitchLayerSetup[pIdx, lIdx].selectedFile := pls.selectedFile;
    //frmMain.lvwPitchLayerSetup.items[lIdx].Update;
    frmMain.updatePitchLayerSetupItem(lIdx);
  end
  else begin
    // make selectFile
    selFile := gProject.projectName + '-' + 'pitch' + inttostr(pIdx + 1) + '-auto';
    if pls.selectedFile <> selFile then begin
      pls.selectedFile := selFile;

      // copy file
      src := gCurDir + '\engine\component\field\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + 'default.bmp';
      tar := gCurDir + '\engine\component\field\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + pls.selectedFile + '.bmp';
      CopyFile(pchar(src), pchar(tar), false);

      setup(pls);
      load;
      makeRandom;
      draw;
      save;

      // update listview
      gPitchLayerSetup[pIdx, lIdx].selectedFile := pls.selectedFile;
      //frmMain.lvwPitchLayerSetup.items[lIdx].Update;
      frmMain.updatePitchLayerSetupItem(lIdx);
    end;
  end;
end;

{ TAdboardGenerator }

procedure TAdboardGenerator.generate(fnHeader : string);
var
  i, i2, j : integer;
  txt, ch : string;
  len : integer;

  inBmp : TBitmap;
  outBmp : array of TBitmap;
  outFn  : string;
  acs : array of TAdboardCharSetup;

  totWidth: integer;
  leftX, x : integer;
  bx, by : integer;

  rows, cols, pages : integer;
  page, row, col : integer;
begin
  rows := 24;
  cols := 2;
  pages := (adboardTextCnt div (rows * cols)) + 1;

  outFnHeader := fnHeader;

  inBmp := TBitmap.create;
  SetLength(outBmp, pages);
  for i := 0 to pages - 1 do begin
    outBmp[i] := TBitmap.create;
  end;

  inBmp.LoadFromFile(gCurDir + '\engine\adboards\' + charSetupHeader + '.bmp');
  for i := 0 to pages - 1 do begin
    outBmp[i].LoadFromFile(gCurDir + '\engine\adboards\adboards-chars-template.bmp');
  end;

  for i := 0 to adboardTextCnt - 1 do begin
    page := i div (rows * cols);
    i2  := i mod (rows * cols);
    row := i2 mod rows;
    col := i2 div rows;

    txt := adboardText[i];
    len := length(txt);
    setlength(acs, len);
    totWidth := 0;
    for j := 0 to len - 1 do begin
      ch := copy(txt, j + 1, 1);
      acs[j] := getAdboardCharSetup(ch);
      totWidth := totWidth + acs[j].width + 1;
    end;
    leftX := Trunc((128 - totWidth) / 2);

    x := 0;
    for j := 0 to len - 1 do begin
      bx := leftX + x + col * 143;
      by := row * 12;
      BitBlt(
        outBmp[page].Canvas.Handle, bx, by, acs[j].width, acs[j].height,
        inBmp.Canvas.Handle, acs[j].xPos, acs[j].yPos, SRCCOPY
      );
      x := x + acs[j].width + 1;
    end;
  end;

  for i := 0 to pages - 1 do begin
    outBmp[i].SaveToFile(gCurDir + '\engine\adboards\' + outFnHeader + '-' + inttostr(i) + '.bmp');
  end;

  inBmp.Free;
  for i := 0 to pages - 1 do begin
    outBmp[i].Free;
  end;
end;

function TAdboardGenerator.getAdboardCharSetup(ch: string): TAdboardCharSetup;
var
  i : integer;
begin
  for i := 0 to adboardCharSetupCnt - 1 do begin
      if adboardCharSetup[i].ch = ch then begin
        result := adboardCharSetup[i];
        exit;
      end;
  end;
  result := adboardCharSetup[adboardCharSetupCnt - 1];
end;

procedure TAdboardGenerator.loadAdboardCharSetup(fn : string);
var
  fp : TextFile;
  dm : string;
  ts : tstringlist;
  i, cnt : integer;
begin
  charSetupHeader := fn;
  ts := tstringlist.Create;;

  fn := gCurDir + '\engine\' + charSetupHeader + '.csv';
  assignfile(fp, fn);
  reset(fp);

  readln(fp, dm);
  cnt := 0;
  while not eof(fp) do begin
    readln(fp, dm);
    ts.CommaText := dm;
    inc(cnt);

    adboardCharSetup[cnt - 1].no := strtoint(ts[0]);
    adboardCharSetup[cnt - 1].ch := ts[1];
    adboardCharSetup[cnt - 1].width := strtoint(ts[2]);
    adboardCharSetup[cnt - 1].height := strtoint(ts[3]);
    adboardCharSetup[cnt - 1].xPos := strtoint(ts[4]);
    adboardCharSetup[cnt - 1].yPos := strtoint(ts[5]);
  end;

  adboardCharSetupCnt := cnt;
  closefile(fp);
  ts.Free;
end;

procedure TAdboardGenerator.loadAdboardText(fn : string);
var
  fp : textfile;
  dm : string;
  cnt : integer;
begin
  fn := gCurDir + '\engine\' + fn;
  assignfile(fp, fn);
  reset(fp);

  cnt := 0;
  while not eof(fp) do begin
    readln(fp, dm);
    if (pos('//', dm) > 0) or (pos(';', dm) > 0) then begin
      continue;
    end;
    inc(cnt);
    setlength(adboardText, cnt);

    adboardText[cnt - 1] := dm;
  end;
  adboardTextCnt := cnt;

  closefile(fp);
end;

procedure TfrmMain.SpeedButton1Click(Sender: TObject);
var
  gAdboardGenerator : TAdboardGenerator;
begin
  gAdboardGenerator := TAdboardGenerator.Create;

  gAdboardGenerator.loadAdboardText('adboards-text.txt');
  gAdboardGenerator.loadAdboardCharSetup('adboards-chars-nx5-font');
  gAdboardGenerator.generate('adboards-chars-nx5');

  gAdboardGenerator.Free;
end;

procedure TfrmMain.btnAdboardSetupOption0Click(Sender: TObject);
//var
//  frm : TfrmAdboardSetup;
begin
  gAdboardEncoder.currentAdboard := 0;

  (*
  frm := TfrmAdboardSetup.Create(frmMain);
  frm.ShowModal;
  frm.free;
  *)
  frmAdboardSetup.ShowModal;
end;

procedure TfrmMain.btnAdboardSetupOption1Click(Sender: TObject);
//var
//  frm : TfrmAdboardSetup;
begin
  gAdboardEncoder.currentAdboard := 2;

  (*
  frm := TfrmAdboardSetup.Create(frmMain);
  frm.ShowModal;
  frm.free;
  *)
  frmAdboardSetup.ShowModal;
end;

procedure TfrmMain.btnAdboardSetupOption2Click(Sender: TObject);
//var
//  frm : TfrmAdboardSetup;
begin
  gAdboardEncoder.currentAdboard := 1;

  (*
  frm := TfrmAdboardSetup.Create(frmMain);
  frm.ShowModal;
  frm.free;
  *)
  frmAdboardSetup.ShowModal;
end;

(*
procedure TfrmMain.SpeedButton2Click(Sender: TObject);
var
  bmp : TBitmap;
  bmp32_1 : TBitmap32;
  bmp32_2 : TBitmap32;
  bmp32_3 : TBitmap32;
begin
  bmp := TBitmap.Create;
  bmp32_1 := TBitmap32.Create;
  bmp32_2 := TBitmap32.Create;
  bmp32_3 := TBitmap32.Create;

  bmp32_1.LoadFromFile(gCurDir + '\engine\adboards\games.bmp');
  bmp32_2.LoadFromFile(gCurDir + '\engine\adboards\blank-128x6.bmp');
  bmp32_3.LoadFromFile(gCurDir + '\engine\adboards\blank-6x128.bmp');

  BitBlt(bmp32_2.Canvas.Handle, 0, 0, 128, 6, bmp32_1.Canvas.Handle, 0, 0, SRCCOPY);
  bmp32_2.Rotate270(bmp32_3);

  bmp32_3.SaveToFile(gCurDir + '\engine\adboards\_rotate_test000.bmp');

  bmp32_3.Free;
  bmp32_2.Free;
  bmp32_1.Free;
  bmp.Free;
end;
*)

procedure TAdboardEncoder.bitBltRotate(dBmp : TBitmap; dx, dy, w, h : integer; sBmp : TBitmap; sx, sy : integer; angle : integer);
var
  bmp32_1 : TBitmap32;
  bmp32_2 : TBitmap32;
begin
  bmp32_1 := TBitmap32.Create;
  bmp32_2 := TBitmap32.Create;

  if angle <> 0 then begin
    if w = 128 then begin
      bmp32_1.LoadFromFile(gCurDir + '\engine\adboards\blank-128x6.bmp');
      bmp32_2.LoadFromFile(gCurDir + '\engine\adboards\blank-6x128.bmp');
    end
    else begin
      bmp32_2.LoadFromFile(gCurDir + '\engine\adboards\blank-128x6.bmp');
      bmp32_1.LoadFromFile(gCurDir + '\engine\adboards\blank-6x128.bmp');
    end;
  end;

  case angle of
    0: begin
      BitBlt(dBmp.Canvas.Handle, dx, dy, w, h, sBmp.Canvas.Handle, sx, sy, SRCCOPY);
    end;

    270: begin
      BitBlt(bmp32_1.Canvas.Handle, 0, 0, w, h, sBmp.Canvas.Handle, sx, sy, SRCCOPY);
      bmp32_1.Rotate270(bmp32_2);
      BitBlt(dBmp.Canvas.Handle, dx, dy, h, w, bmp32_2.Canvas.Handle, 0, 0, SRCCOPY);
    end;

    90: begin
      BitBlt(bmp32_1.Canvas.Handle, 0, 0, w, h, sBmp.Canvas.Handle, sx, sy, SRCCOPY);
      bmp32_1.Rotate90(bmp32_2);
      BitBlt(dBmp.Canvas.Handle, dx, dy, h, w, bmp32_2.Canvas.Handle, 0, 0, SRCCOPY);
    end;
  end;

  bmp32_2.Free;
  bmp32_1.Free;
end;

procedure TAdboardEncoder.transparentBltRotate(dBmp : TBitmap; dx, dy, w, h : integer; sBmp : TBitmap; sx, sy : integer; r, g, b : integer; angle : integer);
var
  bmp32_1 : TBitmap32;
  bmp32_2 : TBitmap32;
begin
  bmp32_1 := TBitmap32.Create;
  bmp32_2 := TBitmap32.Create;

  if angle <> 0 then begin
    if w = 128 then begin
      bmp32_1.LoadFromFile(gCurDir + '\engine\adboards\blank-128x6.bmp');
      bmp32_2.LoadFromFile(gCurDir + '\engine\adboards\blank-6x128.bmp');
    end
    else begin
      bmp32_2.LoadFromFile(gCurDir + '\engine\adboards\blank-128x6.bmp');
      bmp32_1.LoadFromFile(gCurDir + '\engine\adboards\blank-6x128.bmp');
    end;
  end;

  case angle of
    0: begin
      TransparentBlt(dBmp.Canvas.Handle, dx, dy, w, h, sBmp.Canvas.Handle, sx, sy, w, h, RGB(r, g, b));
    end;

    270: begin
      BitBlt(bmp32_1.Canvas.Handle, 0, 0, w, h, sBmp.Canvas.Handle, sx, sy, SRCCOPY);
      bmp32_1.Rotate270(bmp32_2);
      TransparentBlt(dBmp.Canvas.Handle, dx, dy, h, w, bmp32_2.Canvas.Handle, 0, 0, h, w, RGB(r, g, b));
    end;

    90: begin
      BitBlt(bmp32_1.Canvas.Handle, 0, 0, w, h, sBmp.Canvas.Handle, sx, sy, SRCCOPY);
      bmp32_1.Rotate90(bmp32_2);
      TransparentBlt(dBmp.Canvas.Handle, dx, dy, h, w, bmp32_2.Canvas.Handle, 0, 0, h, w, RGB(r, g, b));
    end;
  end;

  bmp32_2.Free;
  bmp32_1.Free;
end;

procedure TfrmMain.SpeedButton2Click(Sender: TObject);
var
  bmp  : TBitmap;
  bmp2 : TBitmap;

  logicalPalette : TMaxLogPalette;
  NewCol: TRGBQuad;
  i : integer;
begin


  bmp  := TBitmap.Create;
  bmp2 := TBitmap.Create;

  bmp.LoadFromFile(gCurDir + '\engine\adboards\games.bmp');
  bmp2.LoadFromFile(gCurDir + '\engine\component\blank.bmp');

  (*
  gAdboardEncoder.bitBltRotate(bmp2, 0, 0, 128, 6, bmp, 0, 0, 270);
  bmp2.SaveToFile(gCurDir + '\engine\adboards\_rotate_test_270.bmp');

  gAdboardEncoder.bitBltRotate(bmp2, 0, 0, 128, 6, bmp, 0, 0, 90);
  bmp2.SaveToFile(gCurDir + '\engine\adboards\_rotate_test_90.bmp');

  gAdboardEncoder.bitBltRotate(bmp2, 0, 0, 128, 6, bmp, 0, 0, 0);
  bmp2.SaveToFile(gCurDir + '\engine\adboards\_rotate_test_0.bmp');
  *)

  gAdboardEncoder.transparentBltRotate(bmp2, 0, 0, 128, 6, bmp, 0, 0, 112, 144, 0, 270);

  (*
  GetPaletteEntries(bmp2.Palette, 0, 256, logicalPalette.palPalEntry);
  logicalPalette.palVersion := $0300;
  logicalPalette.palNumEntries := 256;
  logicalPalette.palPalEntry[0].peRed := 0;
  logicalPalette.palPalEntry[0].peGreen := 0;
  logicalPalette.palPalEntry[0].peBlue := 0;
  SetPaletteEntries(bmp2.Palette, 0, 256, logicalPalette.palPalEntry);
  *)

  (*
  NewCol.rgbBlue := 0;
  NewCol.rgbGreen := 0;
  NewCol.rgbRed := 0;
  NewCol.rgbReserved := 0;
  for i := 0 to 255 do begin
    SetDIBColorTable(bmp2.Canvas.Handle, i, 1, NewCol);
  end;
  *)
  gPaletteChanger.setPalette(bmp2, 6);

  bmp2.SaveToFile(gCurDir + '\engine\adboards\_rotate_test_270.bmp');


  bmp2.Free;
  bmp.Free;
end;

{ TPaletteChanger }

procedure TPaletteChanger.load;
var
  bmp : TBitmap;
begin
  bmp := TBitmap.Create;

  bmp.LoadFromFile(gCurDir + '\engine\palettes\normal.bmp');
  GetPaletteEntries(bmp.Palette, 0, 256, pitchPalettes[0].palPalEntry);

  if gProject.improvedPitchPalette = 0 then
    bmp.LoadFromFile(gCurDir + '\engine\palettes\soft.bmp')
  else
    bmp.LoadFromFile(gCurDir + '\engine\palettes\soft-improved.bmp');

  GetPaletteEntries(bmp.Palette, 0, 256, pitchPalettes[1].palPalEntry);

  bmp.LoadFromFile(gCurDir + '\engine\palettes\hard.bmp');
  GetPaletteEntries(bmp.Palette, 0, 256, pitchPalettes[2].palPalEntry);

  bmp.LoadFromFile(gCurDir + '\engine\palettes\dry.bmp');
  GetPaletteEntries(bmp.Palette, 0, 256, pitchPalettes[3].palPalEntry);

  if gProject.improvedPitchPalette = 0 then
    bmp.LoadFromFile(gCurDir + '\engine\palettes\wet.bmp')
  else
    bmp.LoadFromFile(gCurDir + '\engine\palettes\wet-improved.bmp');

  GetPaletteEntries(bmp.Palette, 0, 256, pitchPalettes[4].palPalEntry);

  bmp.LoadFromFile(gCurDir + '\engine\palettes\frozen.bmp');
  GetPaletteEntries(bmp.Palette, 0, 256, pitchPalettes[5].palPalEntry);

  bmp.LoadFromFile(gCurDir + '\engine\palettes\muddy.bmp');
  GetPaletteEntries(bmp.Palette, 0, 256, pitchPalettes[6].palPalEntry);

  bmp.Free;
end;

procedure TPaletteChanger.setPalette(bmp: TBitmap; idx: integer);
var
  newCol: TRGBQuad;
  i : integer;
begin
  for i := 0 to 255 do begin
    newCol.rgbRed   := pitchPalettes[idx].palPalEntry[i].peRed;
    newCol.rgbGreen := pitchPalettes[idx].palPalEntry[i].peGreen;
    newCol.rgbBlue  := pitchPalettes[idx].palPalEntry[i].peBlue;
    newCol.rgbReserved := 0;

    SetDIBColorTable(bmp.Canvas.Handle, i, 1, newCol);
  end;
end;

procedure TfrmMain.cmbPreviewPitchTypeClick(Sender: TObject);
begin
  lvwPitchLayerSetupClick(nil);
end;

procedure TfrmMain.btnRedrawPLClick(Sender: TObject);
begin
  lvwPitchLayerSetupClick(nil);
end;

procedure TfrmMain.randomizeAdboards_Old;
var
  pls : TPitchLayerSetup;
  pitchNo : integer;
  plsIdx  : integer;
  i : integer;
begin
  Randomize;

  plsIdx := lvwPitchLayerSetup.ItemIndex;
  if plsIdx < 0 then exit;
  pitchNo := cmbPitchNo.ItemIndex;

  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    pls := gPitchLayerSetup[pitchNo, i];

    if pos('adboards-', pls.subFolder) > 0 then begin
      gAdboardEncoder.setup(pls);
      gAdboardEncoder.load;
      gAdboardEncoder.makeRandom;
      gAdboardEncoder.draw;
      gAdboardEncoder.save;
    end;
  end;
end;

procedure TfrmMain.randomizeAdboards;
var
  pls : TPitchLayerSetup;
  pitchNo : integer;
  plsIdx  : integer;
  i : integer;
begin
  Randomize;

  plsIdx := lvwPitchLayerSetup.ItemIndex;
  if plsIdx < 0 then exit;
  pitchNo := cmbPitchNo.ItemIndex;

  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    pls := gPitchLayerSetup[pitchNo, i];

    if pos('adboards-', pls.subFolder) > 0 then begin
      if (chkEnableRevolvingAdboards.Checked = True) and (pls.subFolder = 'adboards-normal') then begin
        continue;
      end;

      gAdboardEncoder.setup(pls);
      gAdboardEncoder.load;
      gAdboardEncoder.makeRandom;
      gAdboardEncoder.draw;
      gAdboardEncoder.save;
    end;
  end;
end;

procedure TfrmMain.randomizeCurrentAdboards;
var
  pls : TPitchLayerSetup;
  pitchNo : integer;
  plsIdx  : integer;
  i : integer;
begin
  Randomize;

  plsIdx := lvwPitchLayerSetup.ItemIndex;
  if plsIdx < 0 then exit;
  pitchNo := cmbPitchNo.ItemIndex;

  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    if i = lvwPitchLayerSetup.ItemIndex then begin
      pls := gPitchLayerSetup[pitchNo, i];

      if pos('adboards-', pls.subFolder) > 0 then begin
        gAdboardEncoder.setup(pls);
        gAdboardEncoder.load;
        gAdboardEncoder.makeRandom;
        gAdboardEncoder.draw;
        gAdboardEncoder.save;
      end;
    end;
  end;
end;

procedure TfrmMain.btnRandomizeAdboardsClick(Sender: TObject);
begin
  if MessageDlg('Are you sure to randomize all adboards?', mtConfirmation, mbOkCancel, 0) = mrOk then begin
    randomizeAdboards;
    //lvwPitchLayerSetupClick(nil);

    //btnAdjustColorClick(nil);
  end;
end;

{ TShadowEncoder }

procedure TShadowEncoder.draw(bmp : TBitmap; pls : TPitchLayerSetup);
var
  shadow_pixel_array : array[0..15, 0..15] of integer;
  fn, in_fn, out_fn : string;
  i, j, k : integer;
  xc, yc : integer;
  m, n : integer;
  c, p : integer;
  _c, _p : integer;
  x, y : integer;
  s : string;
  bmpShadow : TBitmap;
  sp : integer;
  cnt : integer;
  c_t, a_t : integer;
  folder : string;
  rnd : integer;
begin
  if pls.selectedFile = 'blank' then exit;

  bmpShadow := TBitmap.Create;

  // Load Palette
  loadPalette;

  // Load Shadow Pixel Array (16 x 16)
  fn := gCurDir + '\engine\component\misc\shadow\' + pls.subFolder + '-' + pls.selectedFile + '.bmp';
  if FileExists(fn) = false then begin
    ShowMessage(fn + ' not found');
    exit;
  end;
  bmpShadow.LoadFromFile(fn);

  // Set progress bar
  (*
  frmMain.prgStatus.Visible := True;
  frmMain.prgStatus.Realign;
  frmMain.imgPitchPreview.Repaint;
  frmMain.prgStatus.Min := 4;
  frmMain.prgStatus.Max := 51;
  *)
  //gProgessStatus.open('Pitch files are being created...');

  // Make Shadow Effect
  //// WARNING
  // Top and Bottom crowd pattern should be removed for shadow masking
  for j := 4 to 51 do begin
    (*
    frmMain.prgStatus.Position := j;
    frmMain.prgStatus.Update;
    *)
    //gProgessStatus.setPosition(j - 4, 51 - 4);
    for i := 0 to 41 do begin

      for n := 0 to 15 do begin
        for m := 0 to 15 do begin

		      x := i * 16 + m;
          y := j * 16 + n;

          c := bmp.Canvas.Pixels[x, y];
          p := searchPalNo(c);
          _c := bmpShadow.Canvas.Pixels[x, y];
          _p := searchPalNo(_c);
          if _p = 0 then continue;

		      //// SHADOW COLOR CONVERSION
		      // 0, 7, 9 -> Shadow Pattern Color (Pitch Grass Color -> Shadow Pattern Color)
          if      (p = 0) or  (p = 7) or (p = 9) or (p = 79) then begin
            bmp.Canvas.Pixels[x, y] := _c;
          end;

          if j = 51 then continue;

		      // 193 -> 36 (Light Wood -> Dark Wood)
          if (p = 193) then begin
            bmp.Canvas.Pixels[x, y] := getColor(36);
          end;
          // 36 -> 132 (Dark Wood -> Darkest Wood)
          if (p = 36) then begin
            bmp.Canvas.Pixels[x, y] := getColor(132);
          end;

          // 2 -> 118 (White -> Gray)
          if (p = 2) then begin
            bmp.Canvas.Pixels[x, y] := getColor(118);;
          end;
          // 54, 55 -> 118 (Gray-like -> Gray)
          if (p = 54) or (p = 55) then begin
            bmp.Canvas.Pixels[x, y] := getColor(118);;
          end;
          // 56, 34, 58 -> 55 (Gray-like -> Gray-like)
          if (p = 56) or (p = 34) or (p = 58) then begin
            bmp.Canvas.Pixels[x, y] := getColor(55);;
          end;

          // 113 -> 51 (Gray-like -> Dark Gray-like)
          if (p = 113) then begin
            bmp.Canvas.Pixels[x, y] := getColor(51);;
          end;
          // 183 -> 182 (Gray-like -> Dark Gray-like)
          if (p = 183) then begin
            bmp.Canvas.Pixels[x, y] := getColor(182);;
          end;

          // 10 -> 170 (Red -> Dark Red)
          if (p = 10) then begin
            bmp.Canvas.Pixels[x, y] := getColor(170);;
          end;
          // 15 -> 41 (Yellow -> Dark Yellow)
          if (p = 15) then begin
            bmp.Canvas.Pixels[x, y] := getColor(41);;
          end;
          // 14 -> 174 (Green -> Dark Green)
          if (p = 14) then begin
            bmp.Canvas.Pixels[x, y] := getColor(174);;
          end;
          // 11 -> 72 (Light Blue -> Dark Blue)
          if (p = 11) then begin
            bmp.Canvas.Pixels[x, y] := getColor(72);;
          end;

          // 81 -> 128 or 135 or 105 (Goal Net Green-like -> Goal Net Dark Green-like: Random Selection)
          if (p = 81) then begin
            c := 80;
            bmp.Canvas.Pixels[x, y] := getColor(c);
          end;
	        // 80 -> 135 or 128 or 105 (Goal Net Green-like -> Goal Net Dark Green-like: Random Selection)
          if (p = 80) then begin
            c := 135;
            bmp.Canvas.Pixels[x, y] := getColor(c);
          end;

        end;
      end;

    end;
  end;
  //frmMain.prgStatus.Visible := False;

  bmpShadow.Free;
end;

procedure TShadowEncoder.drawQuick(bmp : TBitmap; pls : TPitchLayerSetup);
var
  shadow_pixel_array : array[0..15, 0..15] of integer;
  fn, in_fn, out_fn : string;
  i, j, k : integer;
  xc, yc : integer;
  m, n : integer;
  c, p : integer;
  _c, _p : integer;
  x, y : integer;
  s : string;
  bmpShadow : TBitmap;
  sp : integer;
  cnt : integer;
  c_t, a_t : integer;
  folder : string;
  rnd : integer;

  row, rowShadow : array[0..880 - 1] of pByteArray;
begin
  if pls.selectedFile = 'blank' then exit;

  bmpShadow := TBitmap.Create;

  // Load Palette
  loadPalette;

  // Load Shadow Pixel Array (16 x 16)
  fn := gCurDir + '\engine\component\misc\shadow\' + pls.subFolder + '-' + pls.selectedFile + '.bmp';
  if FileExists(fn) = false then begin
    ShowMessage(fn + ' not found');
    exit;
  end;
  bmpShadow.LoadFromFile(fn);

  // Set progress bar
  (*
  frmMain.prgStatus.Visible := True;
  frmMain.prgStatus.Realign;
  frmMain.imgPitchPreview.Repaint;
  frmMain.prgStatus.Min := 4;
  frmMain.prgStatus.Max := 51;
  *)

  for j := 0 to 880 - 1 do begin
    row[j]       := bmp.ScanLine[j];
    rowShadow[j] := bmpShadow.ScanLine[j];
  end;

  // Make Shadow Effect
  //// WARNING
  // Top and Bottom crowd pattern should be removed for shadow masking
  for j := 4 to 51 do begin
    (*
    frmMain.prgStatus.Position := j;
    frmMain.prgStatus.Update;
    *)
    for i := 0 to 41 do begin

      for n := 0 to 15 do begin
        for m := 0 to 15 do begin

		      x := i * 16 + m;
          y := j * 16 + n;

          (*
          c := bmp.Canvas.Pixels[x, y];
          p := searchPalNo(c);
          _c := bmpShadow.Canvas.Pixels[x, y];
          _p := searchPalNo(_c);
          *)
          p  := row[y, x];
          _p := rowShadow[y, x];

          if _p = 0 then continue;

		      //// SHADOW COLOR CONVERSION
		      // 0, 7, 9 -> Shadow Pattern Color (Pitch Grass Color -> Shadow Pattern Color)
          if      (p = 0) or  (p = 7) or (p = 9) or (p = 79) then begin
            //bmp.Canvas.Pixels[x, y] := _c;
            row[y, x] := _p;
          end;

          if j = 51 then continue;

		      // 193 -> 36 (Light Wood -> Dark Wood)
          if (p = 193) then begin
            //bmp.Canvas.Pixels[x, y] := getColor(36);
            row[y, x] := 36;
          end;
          // 36 -> 132 (Dark Wood -> Darkest Wood)
          if (p = 36) then begin
            //bmp.Canvas.Pixels[x, y] := getColor(132);
            row[y, x] := 132;
          end;

          // 2 -> 118 (White -> Gray)
          if (p = 2) then begin
            //bmp.Canvas.Pixels[x, y] := getColor(118);
            row[y, x] := 118;
          end;
          // 54, 55 -> 118 (Gray-like -> Gray)
          if (p = 54) or (p = 55) then begin
            //bmp.Canvas.Pixels[x, y] := getColor(118);
            row[y, x] := 118;
          end;
          // 56, 34, 58 -> 55 (Gray-like -> Gray-like)
          if (p = 56) or (p = 34) or (p = 58) then begin
            //bmp.Canvas.Pixels[x, y] := getColor(55);;
            row[y, x] := 55;
          end;

          // 113 -> 51 (Gray-like -> Dark Gray-like)
          if (p = 113) then begin
            //bmp.Canvas.Pixels[x, y] := getColor(51);;
            row[y, x] := 51;
          end;
          // 183 -> 182 (Gray-like -> Dark Gray-like)
          if (p = 183) then begin
            //bmp.Canvas.Pixels[x, y] := getColor(182);;
            row[y, x] := 182;
          end;

          // 10 -> 170 (Red -> Dark Red)
          if (p = 10) then begin
            //bmp.Canvas.Pixels[x, y] := getColor(170);;
            row[y, x] := 170;
          end;
          // 15 -> 41 (Yellow -> Dark Yellow)
          if (p = 15) then begin
            //bmp.Canvas.Pixels[x, y] := getColor(41);;
            row[y, x] := 41;
          end;
          // 14 -> 174 (Green -> Dark Green)
          if (p = 14) then begin
            //bmp.Canvas.Pixels[x, y] := getColor(174);;
            row[y, x] := 174;
          end;
          // 11 -> 72 (Light Blue -> Dark Blue)
          if (p = 11) then begin
            //bmp.Canvas.Pixels[x, y] := getColor(72);;
            row[y, x] := 72;
          end;

          // 81 -> 128 or 135 or 105 (Goal Net Green-like -> Goal Net Dark Green-like: Random Selection)
          if (p = 81) then begin
            c := 80;
            //bmp.Canvas.Pixels[x, y] := getColor(c);
            row[y, x] := c;
          end;
	        // 80 -> 135 or 128 or 105 (Goal Net Green-like -> Goal Net Dark Green-like: Random Selection)
          if (p = 80) then begin
            c := 135;
            //bmp.Canvas.Pixels[x, y] := getColor(c);
            row[y, x] := c;
          end;

        end;
      end;

    end;
  end;
  //frmMain.prgStatus.Visible := False;

  bmpShadow.Free;
end;

function TShadowEncoder.getColor(p: integer): integer;
var
  r, g, b : integer;
begin
  r := pitchPalette.palPalEntry[p].peRed;
  g := pitchPalette.palPalEntry[p].peGreen;
  b := pitchPalette.palPalEntry[p].peBlue;
  result := RGB(r, g, b);
end;

procedure TShadowEncoder.loadPalette;
var
  bmp : TBitmap;
begin
  bmp := TBitmap.Create;

  bmp.LoadFromFile(gCurDir + '\engine\palettes\normal.bmp');
  GetPaletteEntries(bmp.Palette, 0, 256, pitchPalette.palPalEntry);

  bmp.Free;
end;

function TShadowEncoder.searchPalNo(c: integer): integer;
var
  r ,  g,  b : integer;
  _r, _g, _b : integer;
  k : integer;
  res : integer;
begin
  r := GetRValue(c);
  g := GetGValue(c);
  b := GetBValue(c);

  res := -1;
  for k := 0 to 255 do begin
    _r := pitchPalette.palPalEntry[k].peRed;
    _g := pitchPalette.palPalEntry[k].peGreen;
    _b := pitchPalette.palPalEntry[k].peBlue;

    if (r = _r) and (g = _g) and (b = _b) then begin
       res := k;
       break;
    end;
  end;

  result := res;
end;

procedure TfrmMain.btnDrawShadowEffectClick(Sender: TObject);
begin
  if cmbPreviewPitchType.ItemIndex <> 0 then begin
    cmbPreviewPitchType.ItemIndex := 0;
    cmbPreviewPitchTypeClick(nil);
  end;
  
  //Screen.Cursor := crHourGlass;
  drawShadowEffect;
  //Screen.Cursor := crDefault;
end;

{ TPitchDatBlkEncoder }

function TPitchDatBlkEncoder.isSameBlk(za, zb: TBlk): boolean;
var
  i, j, cnt : integer;
  ret : boolean;
begin
  ret := false;
  cnt := 0;
  for j := 0 to 15 do begin
    for i := 0 to 15 do begin
      if za.cell_16x16[j, i] = zb.cell_16x16[j, i] then begin
        inc(cnt);
      end;
    end;
  end;

  if cnt = 256 then begin
    ret := true;
  end
  else begin
    ret := false;
  end;

  result := ret;
end;

procedure TPitchDatBlkEncoder.loadPalette;
var
  bmp : TBitmap;
begin
  bmp := TBitmap.Create;

  bmp.LoadFromFile(gCurDir + '\engine\palettes\normal.bmp');
  GetPaletteEntries(bmp.Palette, 0, 256, pitchPalette.palPalEntry);

  bmp.Free;
end;

procedure TPitchDatBlkEncoder.makePitch(bmp : TBitmap; pIdx : integer; testMode : boolean);
var
  bmp_fn, dat_fn, blk_fn, pal_bmp_fn : string;
  pal_bmp : TBitmap;

  mis_match_cnt : integer;
  i, j, c, r, g, b, _r, _g, _b, match_cnt, cidx : integer;
  k, l, m, n : integer;
  j_st, j_en, i_st, i_en, kj, ki, aj, ai : integer;

  StdPaletteA : TPaletteEntry;
  StdPaletteB : HPALETTE;
  mat, pd : integer;

  ms : TMemoryStream;

  src, tar : string;
  st, en : integer;

  row : PByteArray;

  swos2020Dir : string;
begin
  // Set filenames
  dat_fn := gCurDir + '\output\swos-2020\' + 'PITCH' + IntToStr(pIdx + 1) + '.DAT';
  blk_fn := gCurDir + '\output\swos-2020\' + 'PITCH' + IntToStr(pIdx + 1) + '.BLK';

  // Load base palette
  loadPalette;

  // Set pixels_buffer from Loaded .bmp file
  frmMain.imgPitchPreview.Repaint;

  if testMode = true then begin
    gProgessStatus.init;
  end;
  //else begin
  //  gProgessStatus.show('Pitch ' + inttostr(pIdx + 1) + ' files are being created...');
  //end;

  (*
  match_cnt := 0;
  mis_match_cnt := 0;
  for j := 0 to 879 do begin
    gProgessStatus.setPosition(j, 879);
    Application.ProcessMessages;

    for i := 0 to 671 do begin
      c := bmp.Canvas.Pixels[i, j];
      r := GetRValue(c);
      g := GetGValue(c);
      b := GetBValue(c);

      cidx := -1;
      for k := 0 to 255 do begin
        _r := pitchPalette.palPalEntry[k].peRed;
        _g := pitchPalette.palPalEntry[k].peGreen;
        _b := pitchPalette.palPalEntry[k].peBlue;

        if (r = _r) and (g = _g) and (b = _b) then begin
          inc(match_cnt);
          cidx := k;
          break;
        end;
      end;
      if cidx = -1 then begin
        inc(mis_match_cnt);
      end;
      pixels_buffer[j, i] := cidx;
    end;
  end;
  *)

  match_cnt := 0;
  mis_match_cnt := 0;
  for j := 0 to 879 do begin
    if testMode = true then begin
      gProgessStatus.setPosition('Pitch files are being created...', j, 879);
      Application.ProcessMessages;
    end;

    row := bmp.ScanLine[j];
    for i := 0 to 671 do begin
      pixels_buffer[j, i] := row[i];
    end;
  end;

  // Make pitch_dat_blk (bitmap data)
  //frmMain.prgStatus.Min := 0;
  //frmMain.prgStatus.Max := 54;
  for j := 0 to 54 do begin
    //frmMain.prgStatus.Position := j;
    //frmMain.prgStatus.Update;

    j_st := j * 16;
    j_en := 15 + j * 16;
    for i := 0 to 41 do begin
      i_st := i * 16;
      i_en := 15 + i * 16;

      aj := -1;
      for kj := j_st to j_en do begin
        inc(aj);
        ai := -1;
        for ki := i_st to i_en do begin
          inc(ai);
          pitch_dat_blk.cell_55x42[j, i].cell_16x16[aj, ai] := pixels_buffer[kj, ki];
        end;
      end;
    end;
  end;

  // Init pitch_dat
  for j := 0 to 54 do begin
    for i := 0 to 41 do begin
      pitch_dat[j, i].b1 := 0;
      pitch_dat[j, i].b2 := 0;
      pitch_dat[j, i].b3 := 0;
      pitch_dat[j, i].b4 := 0;
      pitch_dat_integer[j, i] := 0;
    end;
  end;
  pitch_blk_num := 0;
  setlength(pitch_blk, 0);
  pitch_blk := nil;

  // Make pitch_blk
  //frmMain.prgStatus.Min := 0;
  //frmMain.prgStatus.Max := 54;
  for j := 0 to 54 do begin
    //frmMain.prgStatus.Position := j;
    //frmMain.prgStatus.Update;

    for i := 0 to 41 do begin
      mat := pitchMatrixProcessing(j, i);
      pitch_dat_integer[j, i] := mat;
    end;
  end;

  // make pitch_dat
  for j := 0 to 54 do begin
    for i := 0 to 41 do begin
      pd := pitch_dat_integer[j, i];
      pitch_dat[j, i].b3  := pd div 256;
      pitch_dat[j, i].b2  := pd mod 256;
    end;
  end;

  // Write pitch.dat
  ms := TMemoryStream.Create;
  ms.Clear;
  ms.Write(pitch_dat[0], sizeof(pitch_dat));
  ms.SaveToFile(dat_fn);
  ms.Free;

  // Write pitch.blk
  ms := TMemoryStream.Create;
  ms.Clear;
  ms.Write(pitch_blk[0], pitch_blk_num * 256);
  ms.SaveToFile(blk_fn);
  ms.Free;

  // Copy files to Win32 Port folder (Temporary)
  if testMode = true then begin
    st := 0;
    en := 5;
  end
  else begin
    st := pIdx;
    en := pIdx;
  end;

  if testMode = true then gProgessStatus.close;

  frmMain.panMaxTiles.Caption := 'Max Tiles : ' + inttostr(pitch_blk_num);
  gPitchBlkNum := pitch_blk_num;

  // copy files
  swos2020Dir := getSWOSDir;
  //swos2020Dir := 'c:\games\swos 2020';
  if swos2020Dir = '' then begin
    showmessage('SWOS 2020 not found.');
    exit;
  end;

  for i := st to en do begin
    src := dat_fn;
    //tar := gCurDir + '\test\swos-2020\pitch' + IntToStr(i + 1) +'.dat';
    tar := swos2020Dir + '\pitch' + IntToStr(i + 1) +'.dat';
    DeleteFile(tar);
    CopyFile(pchar(src), pchar(tar), false);

    src := blk_fn;
    //tar := gCurDir + '\test\swos-2020\pitch' + IntToStr(i + 1) + '.blk';
    tar := swos2020Dir + '\pitch' + IntToStr(i + 1) + '.blk';
    DeleteFile(tar);
    CopyFile(pchar(src), pchar(tar), false);
  end;

end;

procedure TPitchDatBlkEncoder.make(bmp: TBitmap; pIdx: integer; testMode : boolean);
begin
  makePitch(bmp, pIdx, testMode);
  makeGoalNet(bmp);

  enableRevolvingAdboards;
  disableCornerFlags;

  copySpriteFiles;
end;

function TPitchDatBlkEncoder.pitchMatrixProcessing(zj, zi: integer): integer;
var
  i, j : integer;
  find : boolean;
  a, b : TBlk;
  cnt, find_number : integer;
begin
  a := pitch_dat_blk.cell_55x42[zj, zi];
  find := false;

  for i := 0 to pitch_blk_num - 1 do begin
    b := pitch_blk[i];
    if isSameBlk(a, b) = True then begin
      find := true;
      find_number := i;
      break;
    end;
  end;

  if find = True then begin
    result := find_number;
  end
  else begin // New
    inc(pitch_blk_num);
    setlength(pitch_blk, pitch_blk_num);
    pitch_blk[pitch_blk_num - 1] := a;
    find_number := pitch_blk_num - 1;
    result := find_number;
  end;
end;

procedure TfrmMain.btnCreateAndTestClick(Sender: TObject);
var
  param : string;
  swos2020Dir : string;
  src, tar : string;
  i : integer;

  srcBmp, tarBmp : TBitmap32;
  _bmp : TBitmap;
  _srcDir, _tarDir : string;
begin
  gDrawGrid := False;
  filePLListClick(nil);
  
  if cmbPreviewPitchType.ItemIndex <> 0 then begin
    cmbPreviewPitchType.ItemIndex := 0;
    cmbPreviewPitchTypeClick(nil);
  end;

  if gGlobalOptions.editMode = 0 then begin
    Screen.Cursor := crHourGlass;
    if chkRecreateSpriteFiles.Checked then
      convertAllSpriteSheets;
    gPitchDatBlkEncoder.make(gPitchEncoder.bmpRender, cmbPitchNo.ItemIndex, true);
    Screen.Cursor := crDefault;

    if chkRunSWOS.Checked then begin
      (*
      param := ' ';
      param := param + '--no-intro --no-image-reels --new-scoreboard=1 --career-crash-fix=1111 --game-style=1 --screen-mode=2 ';
      param := param + '--flashing-menu-cursor=2 --window-mode=1 --window-width=960 --window-height=540 --season-year=2019 --mouse-cursor=1 --new-show-result=1 --menu-background-image=4 --shader=0 --monitor-id=1 --screen-enhancement=0 --filter=0 --shader-program=2';
      *)

      param := ' --no-intro --no-image-reels --new-scoreboard=1 --game-style=1 --screen-mode=2 --career-crash-fix=1111111 --new-show-result=1 --window-mode=1 --window-width=960 --window-height=540 --flashing-menu-cursor=2 --mouse-cursor=1';
      param := param + ' --improved-pitch-palette=' + inttostr(gProject.improvedPitchPalette);
      param := param + ' --monitor-id=' + inttostr(gGlobalOptions.monitorID);

      swos2020Dir := getSWOSDir;
      //swos2020Dir := 'c:\games\swos 2020';
      if swos2020Dir = '' then begin
        showmessage('SWOS 2020 not found.');
        exit;
      end;
      makePitchBmpFilesMute(False, cmbPitchNo.ItemIndex);

      // create preview pitch .bmp files
      // -- begin
      srcBmp := TBitmap32.Create;
      tarBmp := TBitmap32.Create;
      _bmp := TBitmap.Create;
      CreateDir(getSwosDir + '\preview');

      for i := 0 to 5 do begin
        srcBmp.LoadFromFile(gCurDir + '\output\pitch' + inttostr(i + 1) + '.bmp');
        srcBmp.Resampler := TLinearResampler.Create(srcBmp);
        tarBmp.SetSize(268, 352);

        srcBmp.DrawTo(tarBmp, tarBmp.BoundsRect);
        tarBmp.SaveToFile(getSWOSDir + '\preview\pitch' + inttostr(i + 1) + '.bmp');
      end;
      _bmp.Free;
      srcBmp.Free;
      tarBmp.Free;
      // -- end

      SetCurrentDir(swos2020Dir + '\');
      //ShellExecute(Handle, 'open', PChar('"' + gCurDir + '\test\swos-2020\swos-port-Release.exe' + '"'), PChar(param), PChar(''), SW_NORMAL);
      ShellExecute(Handle, 'open', PChar('"' + swos2020Dir + '\swos-port-Release.exe' + '"'), PChar(param), PChar(''), SW_NORMAL);
      SetCurrentDir(gCurDir);
    end;
  end
  else begin
    Screen.Cursor := crHourGlass;
    if chkRecreateSpriteFiles.Checked then
      convertAllSpriteSheetsAmiga;
    gSpriteEncoderAmiga.makeMap(gPitchEncoder.bmpRender, cmbPitchNo.ItemIndex, True);
    Screen.Cursor := crDefault;

    if gSpriteEncoderAmiga.pitch_sprite_cnt > 284 then begin
      showmessage('Pitch creation fail!' + char(13) + 'Number of the maximum unique tiles exceeds 284: ' + inttostr(gSpriteEncoderAmiga.pitch_sprite_cnt));
      //exit;
    end
    else begin
      showmessage('Pitch creation successful!' + char(13) + 'Number of the maximum unique tiles is less than 284: ' + inttostr(gSpriteEncoderAmiga.pitch_sprite_cnt));
    end;

    if chkRunSWOS.Checked then begin
      Screen.Cursor := crHourGlass;
      addFilesToHDF;
      Screen.Cursor := crDefault;

      SetCurrentDir(gCurDir + '\test\amiga-swos\');
      ShellExecute(Handle, 'open', PChar('LControlRControl.exe'), PChar(param), PChar(''), SW_NORMAL);
      ShellExecute(Handle, 'open', PChar('swosUAE.exe'), PChar(param), PChar(''), SW_NORMAL);
      SetCurrentDir(gCurDir);
    end;
  end;
end;

(*
procedure TPitchDatBlkEncoder.makeGoalNet(bmp: TBitmap);
var
  i, sIdx : integer;
  src, tar : string;
  bmpWork : TBitmap;
  r, c, cc : integer;
  _r, _g, _b : integer;

  goalnetDisabled : boolean;
label
  skipper1;
begin
  // Check goal-net-blank
  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    if gPitchLayerSetup[0, i].subFolder = 'goal-net' then begin
      sIdx := i;
      break;
    end;
  end;

  if gPitchLayerSetup[0, sIdx].selectedFile = 'blank' then begin
    goalnetDisabled := true;
  end
  else begin
    goalnetDisabled := false;
  end;

  // Search 'goal-net'
  for i := 0 to gSpriteSheetSetupCnt - 1 do begin
    if gSpriteSheetSetup[i].fileName = 'goal-net' then begin
      sIdx := i;
      break;
    end;
  end;

  // set file
  gSpriteSheetSetup[sIdx].selectedFile := gProject.projectName + '-auto';
  frmMain.lvwSpriteSheetSetup.items[sIdx].Update;
  frmMain.lvwSpriteSheetSetupExit(frmMain.lvwSpriteSheetSetup);

  src := gCurDir + '\engine\sprite-sheet\bench\goal-net\goal-net-blank.bmp';
  tar := gCurDir + '\engine\sprite-sheet\bench\goal-net\goal-net-' + gProject.projectName + '-auto' + '.bmp';
  CopyFile(pchar(src), pchar(tar), false);

  if goalnetDisabled = true then goto skipper1;

  // make sprite .bmp
  bmpWork := TBitmap.Create;
  bmpWork.LoadFromFile(tar);

  // Net속의 그림자를 투명색으로 변경
  for r := 0 to 6 do begin
    for c := 0 to 72 do begin
      cc := bmp.Canvas.Pixels[300 + c, 106 + r];
      _r := GetRValue(cc);
      _g := GetGValue(cc);
      _b := GetBValue(cc);

      if (_r = 72) and (_g = 108) and (_b = 0) then begin
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 112) and (_g = 144) and (_b = 0) then begin
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 60) and (_g = 88) and (_b = 0) then begin
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 36) and (_g = 28) and (_b = 0) then begin
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 60) and (_g = 76) and (_b = 0) then begin
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end

      else if (_r = 112) and (_g = 112) and (_b = 112) then begin   // for SrS's Starwars goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 32)  and (_g = 32)  and (_b =  32) then begin   // for SrS's Starwars goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 56)  and (_g = 56)  and (_b =  56) then begin   // for SrS's Starwars goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 68)  and (_g = 68)  and (_b =  68) then begin   // for SrS's Starwars goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end

      else if (_r = 136)  and (_g = 136)  and (_b = 136) then begin   // for SrS's Batman goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 184)  and (_g = 184)  and (_b = 184) then begin   // for SrS's Batman goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 116)  and (_g = 116)  and (_b = 116) then begin   // for SrS's Batman goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      
      else if (_r = 0)  and (_g = 112)  and (_b = 0) then begin   // for SrS's Central park goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 100)  and (_g = 100)  and (_b = 100) then begin   // for SrS's Central park goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 56)  and (_g = 56)  and (_b = 56) then begin   // for SrS's Central park goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end

      else if (_r = 152)  and (_g = 132)  and (_b = 108) then begin   // for SrS's madmax goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 140)  and (_g = 128)  and (_b = 112) then begin   // for SrS's madmax goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end

      else if (_r = 80)  and (_g = 72)  and (_b = 52) then begin   // for SrS's blade runner goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 60)  and (_g = 16)  and (_b = 0) then begin   // for SrS's blade runner goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 192)  and (_g = 96)  and (_b = 40) then begin   // for SrS's blade runner goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 124)  and (_g = 100)  and (_b = 76) then begin   // for SrS's blade runner goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end

      else if (_r = 128) and (_g = 128) and (_b = 128) then begin
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(180, 180, 180);
      end
      else begin
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(_r, _g, _b);
      end;
    end;
  end;

  for r := 0 to 27 do begin
    for c := 0 to 72 do begin
      cc := bmp.Canvas.Pixels[300 + c, 751 + r];
      _r := GetRValue(cc);
      _g := GetGValue(cc);
      _b := GetBValue(cc);

      if (_r = 72) and (_g = 108) and (_b = 0) then begin
        bmpWork.Canvas.Pixels[0 + c, 30 + r] := RGB(112, 144, 0);
      end
      else if (_r = 112) and (_g = 144) and (_b = 0) then begin
        bmpWork.Canvas.Pixels[0 + c, 30 + r] := RGB(112, 144, 0);
      end
      else if (_r = 60) and (_g = 88) and (_b = 0) then begin
        bmpWork.Canvas.Pixels[0 + c, 30 + r] := RGB(112, 144, 0);
      end
      else if (_r = 36) and (_g = 28) and (_b = 0) then begin
        bmpWork.Canvas.Pixels[0 + c, 30 + r] := RGB(112, 144, 0);
      end
      else if (_r = 60) and (_g = 76) and (_b = 0) then begin
        bmpWork.Canvas.Pixels[0 + c, 30 + r] := RGB(112, 144, 0);
      end

      else if (_r = 112) and (_g = 112) and (_b = 112) then begin   // for SrS's Starwars goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 32)  and (_g = 32)  and (_b =  32) then begin   // for SrS's Starwars goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 56)  and (_g = 56)  and (_b =  56) then begin   // for SrS's Starwars goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 68)  and (_g = 68)  and (_b =  68) then begin   // for SrS's Starwars goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end

      else if (_r = 136)  and (_g = 136)  and (_b = 136) then begin   // for SrS's Batman goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 184)  and (_g = 184)  and (_b = 184) then begin   // for SrS's Batman goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 116)  and (_g = 116)  and (_b = 116) then begin   // for SrS's Batman goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end

      else if (_r = 0)  and (_g = 112)  and (_b = 0) then begin   // for SrS's Central park goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 100)  and (_g = 100)  and (_b = 100) then begin   // for SrS's Central park goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 56)  and (_g = 56)  and (_b = 56) then begin   // for SrS's Central park goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end

      else if (_r = 152)  and (_g = 132)  and (_b = 108) then begin   // for SrS's madmax goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 140)  and (_g = 128)  and (_b = 112) then begin   // for SrS's madmax goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end

      else if (_r = 80)  and (_g = 72)  and (_b = 52) then begin   // for SrS's blade runner goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 60)  and (_g = 16)  and (_b = 0) then begin   // for SrS's blade runner goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 192)  and (_g = 96)  and (_b = 40) then begin   // for SrS's blade runner goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end
      else if (_r = 124)  and (_g = 100)  and (_b = 76) then begin   // for SrS's blade runner goalnet
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end

      else if (_r = 128) and (_g = 128) and (_b = 0) then begin
        bmpWork.Canvas.Pixels[0 + c, 30 + r] := RGB(180, 180, 0);
      end
      else begin
        bmpWork.Canvas.Pixels[0 + c, 30 + r] := RGB(_r, _g, _b);
      end;
    end;
  end;
  bmpWork.SaveToFile(gCurDir + '\engine\sprite-sheet\bench\goal-net\' + 'goal-net-' + gProject.projectName + '-auto' + '.bmp');

skipper1:
  // sprite convert
  frmMain.convertSpriteSheet(gSpriteSheetSetup[sIdx], 'goal-net-' + gProject.projectName + '-auto' + '.bmp');
  bmpWork.Free;
end;
*)

function isGoalnetColor(_r, _g, _b : integer) : boolean;
var
  col : array[0..99] of TRGB;
  i : integer;
  c : integer;
  n : integer;
  flag : boolean;
begin
  i := -1;

  inc(i); col[i].r := 180; col[i].g := 180; col[i].b := 180;   // gray
  inc(i); col[i].r := 252; col[i].g := 252; col[i].b := 252;   // white
  inc(i); col[i].r :=   0; col[i].g :=   0; col[i].b :=   0;   // black
  inc(i); col[i].r := 152; col[i].g := 152; col[i].b := 152;   // gray 2
  inc(i); col[i].r := 160; col[i].g := 160; col[i].b := 160;   // gray 3
  inc(i); col[i].r := 184; col[i].g := 184; col[i].b := 184;   // gray 4
  inc(i); col[i].r := 192; col[i].g := 192; col[i].b := 192;   // gray 5

  inc(i); col[i].r := 252; col[i].g := 252; col[i].b :=   0;   // yellow
  inc(i); col[i].r :=   0; col[i].g :=   0; col[i].b := 252;   // blue
  inc(i); col[i].r :=   0; col[i].g :=   0; col[i].b :=  88;   // dark blue

  inc(i); col[i].r := 252; col[i].g := 252; col[i].b :=   0;   // deep-yellow
  inc(i); col[i].r := 184; col[i].g := 184; col[i].b :=   0;   // dark deep-yellow
  inc(i); col[i].r := 252; col[i].g := 252; col[i].b :=   0;   // red
  inc(i); col[i].r := 100; col[i].g := 100; col[i].b :=  32;   // dark red

  n := i + 1;

  flag := false;
  for c := 0 to n - 1 do begin
    if ((col[c].r = _r) and (col[c].g = _g) and (col[c].b = _b)) then begin
      flag := true;
      break;
    end;
  end;

  result := flag;
end;

procedure TPitchDatBlkEncoder.makeGoalNet(bmp: TBitmap);
var
  i, sIdx : integer;
  src, tar : string;
  bmpWork : TBitmap;
  r, c, cc : integer;
  _r, _g, _b : integer;

  goalnetDisabled : boolean;
label
  skipper1;
begin
  // Check goal-net-blank
  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    if gPitchLayerSetup[0, i].subFolder = 'goal-net' then begin
      sIdx := i;
      break;
    end;
  end;

  if gPitchLayerSetup[0, sIdx].selectedFile = 'blank' then begin
    goalnetDisabled := true;
  end
  else begin
    goalnetDisabled := false;
  end;

  // Search 'goal-net'
  for i := 0 to gSpriteSheetSetupCnt - 1 do begin
    if gSpriteSheetSetup[i].fileName = 'goal-net' then begin
      sIdx := i;
      break;
    end;
  end;

  // set file
  gSpriteSheetSetup[sIdx].selectedFile := gProject.projectName + '-auto';
  frmMain.lvwSpriteSheetSetup.items[sIdx].Update;
  frmMain.lvwSpriteSheetSetupExit(frmMain.lvwSpriteSheetSetup);

  src := gCurDir + '\engine\sprite-sheet\bench\goal-net\goal-net-blank.bmp';
  tar := gCurDir + '\engine\sprite-sheet\bench\goal-net\goal-net-' + gProject.projectName + '-auto' + '.bmp';
  CopyFile(pchar(src), pchar(tar), false);

  //if goalnetDisabled = true then goto skipper1;

  // make sprite .bmp
  bmpWork := TBitmap.Create;
  bmpWork.LoadFromFile(tar);

  // Net속의 그림자를 투명색으로 변경
  for r := 0 to 6 do begin
    for c := 0 to 72 do begin
      cc := bmp.Canvas.Pixels[300 + c, 106 + r];
      _r := GetRValue(cc);
      _g := GetGValue(cc);
      _b := GetBValue(cc);

      if isGoalnetColor(_r, _g, _b) = True then begin
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(_r, _g, _b);
      end
      else begin
        bmpWork.Canvas.Pixels[0 + c, 0 + r] := RGB(112, 144, 0);
      end;
    end;
  end;

  for r := 0 to 27 do begin
    for c := 0 to 72 do begin
      cc := bmp.Canvas.Pixels[300 + c, 751 + r];
      _r := GetRValue(cc);
      _g := GetGValue(cc);
      _b := GetBValue(cc);

      if isGoalnetColor(_r, _g, _b) = True then begin
        bmpWork.Canvas.Pixels[0 + c, 30 + r] := RGB(_r, _g, _b);
      end
      else begin
        bmpWork.Canvas.Pixels[0 + c, 30 + r] := RGB(112, 144, 0);
      end;
    end;
  end;
  bmpWork.SaveToFile(gCurDir + '\engine\sprite-sheet\bench\goal-net\' + 'goal-net-' + gProject.projectName + '-auto' + '.bmp');

skipper1:
  // sprite convert
  frmMain.convertSpriteSheet(gSpriteSheetSetup[sIdx], 'goal-net-' + gProject.projectName + '-auto' + '.bmp');
  bmpWork.Free;
end;

procedure TPitchDatBlkEncoder.copySpriteFiles;
var
  files : array[0..7] of string;
  i : integer;
  src, tar : string;
  swos2020Dir : string;
begin
  files[0] := 'sprite.dat';
  files[1] := 'bench.dat';
  files[2] := 'charset.dat';
  files[3] := 'goal1.dat';
  files[4] := 'score.dat';
  files[5] := 'team1.dat';
  files[6] := 'team2.dat';
  files[7] := 'team3.dat';

  swos2020Dir := getSWOSDir;
  //swos2020Dir := 'c:\games\swos 2020';
  if swos2020Dir = '' then begin
    showmessage('SWOS 2020 not found.');
    exit;
  end;

  for i := 0 to 7 do begin
    src := gCurDir + '\output\swos-2020\' + files[i];
    // tar := gCurDir + '\test\swos-2020\' + files[i];
    tar := swos2020Dir + '\' + files[i];
    CopyFile(pchar(src), pchar(tar), false);
  end;
end;

procedure TPitchDatBlkEncoder.enableRevolvingAdboards;
var
  i, sIdx : integer;
  src, tar : string;
begin
  gProject.getFromUI;

  // Search 'revolving-adboards'
  // sIdx = 13
  for i := 0 to gSpriteSheetSetupCnt - 1 do begin
    if gSpriteSheetSetup[i].fileName = 'revolving-adboards' then begin
      sIdx := i;
      break;
    end;
  end;

  // revolving adboards - enabled
  if gProject.enableRevolvingAdboards = 1 then begin
    // set file
    gSpriteSheetSetup[sIdx].selectedFile := gProject.projectName + '-auto';
    frmMain.lvwSpriteSheetSetup.items[sIdx].Update;
    frmMain.lvwSpriteSheetSetupExit(frmMain.lvwSpriteSheetSetup);

    src := gCurDir + '\engine\sprite-sheet\score\revolving-adboards\revolving-adboards-blank.bmp';
    tar := gCurDir + '\engine\sprite-sheet\score\revolving-adboards\revolving-adboards-' + gProject.projectName + '-auto' + '.bmp';
    if FileExists(tar) = false then begin
      CopyFile(pchar(src), pchar(tar), false);
    end;

    // sprite convert
    frmMain.convertSpriteSheet(gSpriteSheetSetup[sIdx], 'revolving-adboards-' + gProject.projectName + '-auto' + '.bmp');
  end
  // revolving adboards - disabled
  else begin
    // set file
    gSpriteSheetSetup[sIdx].selectedFile := 'blank';
    frmMain.lvwSpriteSheetSetup.items[sIdx].Update;
    frmMain.lvwSpriteSheetSetupExit(frmMain.lvwSpriteSheetSetup);

    // sprite convert
    frmMain.convertSpriteSheet(gSpriteSheetSetup[sIdx], 'revolving-adboards-blank.bmp');
  end;
end;

procedure TPitchDatBlkEncoder.disableCornerFlags;
var
  i, sIdx : integer;
  src, tar : string;
begin
  gProject.getFromUI;
  if gProject.enableCornerFlags = 1 then begin
    exit;
  end;

  // Search 'corner-flag'
  for i := 0 to gSpriteSheetSetupCnt - 1 do begin
    if gSpriteSheetSetup[i].fileName = 'corner-flags' then begin
      sIdx := i;
      break;
    end;
  end;

  // set file
  gSpriteSheetSetup[sIdx].selectedFile := gProject.projectName + '-auto';
  frmMain.lvwSpriteSheetSetup.items[sIdx].Update;
  frmMain.lvwSpriteSheetSetupExit(frmMain.lvwSpriteSheetSetup);

  src := gCurDir + '\engine\sprite-sheet\bench\corner-flags\corner-flags-blank.bmp';
  tar := gCurDir + '\engine\sprite-sheet\bench\corner-flags\corner-flags-' + gProject.projectName + '-auto' + '.bmp';
  CopyFile(pchar(src), pchar(tar), false);

  // sprite convert
  frmMain.convertSpriteSheet(gSpriteSheetSetup[sIdx], 'corner-flags-' + gProject.projectName + '-auto' + '.bmp');
end;

procedure TfrmMain.btnCreateSpriteDatFilesClick(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  convertAllSpriteSheets;
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.mnuCreateSpritesDatFilesClick(Sender: TObject);
begin
  btnCreateSpriteDatFilesClick(nil);
end;

procedure TfrmMain.mnuCreateCurrentPitchDatBlkFilesClick(Sender: TObject);
begin
  pageMain.ActivePage := tabPitches;
  
  btnCreateAndTestClick(nil);
end;

procedure TfrmMain.mnuPhotoshopClick(Sender: TObject);
begin
  mnuGIMP.Checked := False;
  mnuUsenti.Checked := False;
  mnuPhotoshop.Checked := True;
  gGlobalOptions.programName := 'photoshop';
end;

procedure TfrmMain.mnuProjectManagementClick(Sender: TObject);
//var
//  frm : TfrmProjectFileManagement;
begin
  (*
  frm := TfrmProjectFileManagement.Create(frmMain);
  frm.ShowModal;
  frm.free;
  *)
  frmProjectFileManagement.ShowModal;
end;

procedure TfrmMain.mnuSaveProjectFileClick(Sender: TObject);
begin
  gProject.getFromUI;
  gProject.save;

  cProject.projectName := gProject.projectName;
  cProject.load;
end;

procedure TfrmMain.mnuCreateAndPublishClick(Sender: TObject);
begin
  gGlobalOptions.getFromUI;
  pageMain.ActivePage := tabPitches;
  if gGlobalOptions.editMode = 0 then pagePitchesPreview.ActivePage := tabPitchPreview
  else pagePitchesPreview.ActivePage := tabPitchPreviewAmiga;

  if gGlobalOptions.editMode = 0 then begin
    createAllAndPublish('project');
    if gGlobalOptions.openFolderAfter = 1 then openOutputFolder;
  end
  else begin
    createAllAndPublishAmiga;
    if gGlobalOptions.openFolderAfter = 1 then openOutputFolderAmiga;
  end;

  timAutoPitch1Button.Enabled := true;
end;

procedure TfrmMain.createAllAndPublishAmiga;
var
  i : integer;
  folder : string;
  files : array of string;
  src, tar : string;
begin
  if MessageDlg('Are you sure to create all and publish them?', mtConfirmation, mbOkCancel, 0) <> mrOk then begin
    exit;
  end;

  Screen.Cursor := crHourGlass;

  // Create sprite .dat files
  convertAllSpriteSheetsAmiga;

  // Create pitch .dat & .blk files
  gProgessStatus.init;
  for i := 0 to 5 do begin
    cmbPitchNo.ItemIndex := i;
    cmbPitchNo.Update;
    if i <> 5 then begin
      gProgessStatus.setPosition('Pitch ' + inttostr(i + 1) + ' files are being created...', i, 5);
    end
    else begin
      gProgessStatus.setPosition('Training pitch files are being created...', i, 5);
    end;

    gDrawGrid := False;
    lvwPitchLayerSetupClick(nil);
    gSpriteEncoderAmiga.makeMap(gPitchEncoder.bmpRender, cmbPitchNo.ItemIndex, False);
  end;
  gProgessStatus.close;

  // reset ui
  cmbPitchNo.ItemIndex := 0;
  gAdboardsSelectorOnPitch.setup(0, cmbPreviewPitchScaleFactor, imgPitchPreview, shpPitchPreview, timPitchPreview, cmbPitchNo.ItemIndex);
  cmbPitchNo.Update;
  lvwPitchLayerSetupClick(nil);

  // Create output dir
  SetCurrentDir(gCurDir + '\project');
  CreateDir(gProject.projectName);
  CreateDir(gProject.projectName + '\amiga-swos');
  CreateDir(gProject.projectName + '\amiga-swos\grafs');
  SetCurrentDir(gCurDir);

  // publish files
  setlength(files, 34);
  files[0]  := 'CHARSET.RAW';
  files[1]  := 'CJCBENCH.RAW';
  files[2]  := 'CJCBITS.RAW';
  files[3]  := 'CJCGRAFS.RAW';
  files[4]  := 'CJCTEAM1.RAW';
  files[5]  := 'CJCTEAM2.RAW';
  files[6]  := 'CJCTEAM3.RAW';
  files[7]  := 'CJCTEAMG.RAW';
  files[8]  := 'DISK22.RAW';
  files[9]  := 'LOADER00.RAW';
  files[10] := 'LOADER01.RAW';
  files[11] := 'LOADER1.RAW';
  files[12] := 'LOADER10.RAW';
  files[13] := 'LOADER2.RAW';
  files[14] := 'LOADER3.RAW';
  files[15] := 'LOADER4.RAW';
  files[16] := 'LOADER5.RAW';
  files[17] := 'LOADER6.RAW';
  files[18] := 'LOADER7.RAW';
  files[19] := 'LOADER8A.RAW';
  files[20] := 'LOADER8B.RAW';
  files[21] := 'LOADER9.RAW';
  files[22] := 'MENUBG.RAW';
  files[23] := 'MENUBG2.RAW';
  files[24] := 'MENUS.RAW';
  files[25] := 'MENUS2.RAW';
  files[26] := 'OLDDISK1.RAW';
  files[27] := 'SOCCER_S.RAW';
  files[28] := 'SWCPICH1.MAP';
  files[29] := 'SWCPICH2.MAP';
  files[30] := 'SWCPICH3.MAP';
  files[31] := 'SWCPICH4.MAP';
  files[32] := 'SWCPICH5.MAP';
  files[33] := 'SWCPICH6.MAP';

  for i := 0 to 33 do begin
    src := gCurDir + '\output\amiga-swos\grafs\' + files[i];
    tar := gCurDir + '\project\' + gProject.projectName + '\amiga-swos\grafs\' + files[i];
    CopyFile(pchar(src), pchar(tar), false);
  end;

  Screen.Cursor := crDefault;
end;

procedure TfrmMain.createAllAndPublish(mode : string);
var
  i : integer;
  folder : string;
  files : array of string;
  src, tar : string;
  swos2020dir : string;
  _srcDir, _tarDir : string;
begin
  //if MessageDlg('Are you sure to create and transfer to DLC?', mtConfirmation, mbOkCancel, 0) <> mrOk then begin
  if TUtil.yesnoMsgBox(frmMain.Handle, 'Are you sure to create and transfer to DLC?', 'Graphics Composer') <> IDYES then begin
    exit;
  end;

  if mode = 'game-launcher' then begin
    swos2020Dir := getSWOSDir;
    //swos2020Dir := 'c:\games\swos 2020';
    if swos2020Dir = '' then begin
      showmessage('SWOS 2020 not found.');
      exit;
    end;
  end;

  Screen.Cursor := crHourGlass;

  // Create sprite .dat files
  convertAllSpriteSheets;

  if cmbPreviewPitchType.ItemIndex <> 0 then begin
    cmbPreviewPitchType.ItemIndex := 0;
    cmbPreviewPitchTypeClick(nil);
    imgPitchPreview.Repaint;
  end;

  // Create pitch .dat & .blk files
  gProgessStatus.init;
  for i := 0 to 5 do begin
    cmbPitchNo.ItemIndex := i;
    cmbPitchNo.Update;
    gVirtualTabControl.selectTab(i);

    if i <> 5 then begin
      gProgessStatus.setPosition('Pitch ' + inttostr(i + 1) + ' files are being created...', i, 5);
    end
    else begin
      gProgessStatus.setPosition('Training pitch files are being created...', i, 5);
    end;

    gDrawGrid := False;
    lvwPitchLayerSetupClick(nil);
    gPitchDatBlkEncoder.make(gPitchEncoder.bmpRender, i, false);

    Application.ProcessMessages;
  end;
  gProgessStatus.close;

  // reset ui
  cmbPitchNo.ItemIndex := 0;
  cmbPitchNo.Update;
  gVirtualTabControl.selectTab(0);
  lvwPitchLayerSetupClick(nil);
  filePLListClick(nil);
  gAdboardsSelectorOnPitch.setup(0, cmbPreviewPitchScaleFactor, imgPitchPreview, shpPitchPreview, timPitchPreview, cmbPitchNo.ItemIndex);

  // Create output dir
  SetCurrentDir(gCurDir + '\project');
  CreateDir(gProject.projectName);
  CreateDir(gProject.projectName + '\swos-2020');
  SetCurrentDir(gCurDir);

  // publish files
  setlength(files, 20);
  files[0]  := 'sprite.dat';
  files[1]  := 'bench.dat';
  files[2]  := 'charset.dat';
  files[3]  := 'goal1.dat';
  files[4]  := 'score.dat';
  files[5]  := 'team1.dat';
  files[6]  := 'team2.dat';
  files[7]  := 'team3.dat';
  files[8]  := 'pitch1.dat';
  files[9]  := 'pitch1.blk';
  files[10] := 'pitch2.dat';
  files[11] := 'pitch2.blk';
  files[12] := 'pitch3.dat';
  files[13] := 'pitch3.blk';
  files[14] := 'pitch4.dat';
  files[15] := 'pitch4.blk';
  files[16] := 'pitch5.dat';
  files[17] := 'pitch5.blk';
  files[18] := 'pitch6.dat';
  files[19] := 'pitch6.blk';

  // copy output files to DLC folder
  for i := 0 to 19 do begin
    src := gCurDir + '\output\swos-2020\' + files[i];
    tar := gCurDir + '\project\' + gProject.projectName + '\swos-2020\' + files[i];
    CopyFile(pchar(src), pchar(tar), false);

    tar := ExpandFileName('..') + '\' + files[i];
    CopyFile(pchar(src), pchar(tar), false);
    (*
    if mode = 'project' then begin
      tar := gCurDir + '\project\' + gProject.projectName + '\swos-2020\' + files[i];
    end;
    *)
  end;

  // copy output .bmp to DLC\preview folder
  CreateDir('..\preview');
  makePitchBmpFilesMute(False, -1);
  _srcDir := gCurDir + '\output';
  _tarDir := ExpandFileName('..\preview');
  for i := 0 to 5 do begin
    src := _srcDir + '\' + 'pitch' + inttostr(i + 1) + '.bmp';
    tar := _tarDir + '\' + 'pitch' + inttostr(i + 1) + '.bmp';
    copyfile(pchar(src), pchar(tar), false);
  end;

  Screen.Cursor := crDefault;
end;

procedure TfrmMain.openOutputFolder;
var
  exe, param : string;
  fn : string;
  idx : integer;
  itm : string;
begin
  if DirectoryExists(gCurDir + '\project\' + gProject.projectName + '\swos-2020') = False then begin
    ShowMessage('Output folder not created yet: ' + gCurDir + '\project\' + gProject.projectName + '\swos-2020');
    exit;
  end;

  exe := gCurDir + '\project\' + gProject.projectName + '\swos-2020';
  param := '';
  ShellExecute(Application.Handle,
    nil,
    pChar(exe),
    PChar(param),
    nil,
    SW_NORMAL
  );
end;

procedure TfrmMain.mnuOpenOutputFolderClick(Sender: TObject);
begin
  if gGlobalOptions.editMode = 0 then begin
    openOutputFolder;
  end
  else begin
    openOutputFolderAmiga;
  end;
end;

procedure TfrmMain.chkImprovedPitchPaletteClick(Sender: TObject);
begin
  if chkImprovedPitchPalette.Checked then
    gProject.improvedPitchPalette := 1
  else
    gProject.improvedPitchPalette := 0;

  gPaletteChanger.load;
  lvwPitchLayerSetupClick(nil);  
end;

procedure TfrmMain.Button1Click(Sender: TObject);
begin
  //showmessage(getGIMPPrefDirectory);
  showmessage(getGIMPDir);
end;

procedure TfrmMain.mnuUsentiClick(Sender: TObject);
begin
  mnuGIMP.Checked := False;
  mnuUsenti.Checked := True;
  mnuPhotoshop.Checked := False;
  gGlobalOptions.programName := 'usenti';
end;

procedure TfrmMain.mnuGIMPClick(Sender: TObject);
begin
  mnuGIMP.Checked := True;
  mnuUsenti.Checked := False;
  mnuPhotoshop.Checked := False;
  gGlobalOptions.programName := 'gimp';
end;

procedure TfrmMain.drawShadowEffect;
var
  pls : TPitchLayerSetup;
  pitchNo : integer;
  plsIdx  : integer;
  i : integer;
begin
  //btnDrawShadowEffect.Update;
  lvwPitchLayerSetupClick(nil);
  imgPitchPreview.Repaint;

  plsIdx := lvwPitchLayerSetup.ItemIndex;
  if plsIdx < 0 then exit;
  pitchNo := cmbPitchNo.ItemIndex;

  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    pls := gPitchLayerSetup[pitchNo, i];
    if pls.subFolder = 'shadow' then begin
      break;
    end;
  end;

  gShadowEncoder.drawQuick(gPitchEncoder.bmpRender, pls);
  imgPitchPreview.Bitmap.Assign(gPitchEncoder.bmpRender);
end;

procedure TPitchDatBlkEncoder.createRevolvingAdboardsLayerFile;
var
  i, j : integer;
  pls : TPitchLayerSetup;

  srcFn0,  srcFn,  tarFn  : string;
  srcBmp0, srcBmp, tarBmp : TBitmap;

  ox, oy : integer;
begin
  (*
  srcBmp0 := TBitmap.Create;
  srcBmp  := TBitmap.Create;
  tarBmp  := TBitmap.Create;

  // set pixels
  srcFn0 := gCurDir + '\engine\sprite-sheet\' + gCurrentSpriteSheetSetup.folderName + '\' + gCurrentSpriteSheetSetup.fileName + '\' +
    gCurrentSpriteSheetSetup.fileName + '-'  + gCurrentSpriteSheetSetup.selectedFile + '.bmp';
  srcBmp0.LoadFromFile(srcFn0);

  srcFn  := gCurDir + '\engine\palettes\rev-adboards-template.bmp';
  srcBmp.LoadFromFile(srcFn);

  for j := 0 to 90 - 1 do begin
    for i := 0 to 128 - 1 do begin
      srcBmp.Canvas.Pixels[i, j] := srcBmp0.Canvas.Pixels[i, j];
    end;
  end;

  for j := 0 to 4 do begin
    pls := gPitchLayerSetup[j, 6];
    gAdboardEncoder.randomizeRevolvingAdboardsSub(j,  6, True);
  end;

  // copy pixels
  for j := 0 to 4 do begin
    pls := gPitchLayerSetup[j, 6];

    tarFn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' +
      pls.subFolder + '-' + pls.selectedFile + '.bmp';
    tarBmp.LoadFromFile(tarFn);

    ox := 112; oy := 90;
    BitBlt(
      tarBmp.Canvas.Handle,
      ox, oy, 128, 6,
      srcBmp.Canvas.Handle,
      0, 6 * 0,
      SRCCOPY
    );

    ox := 272; oy := 90;
    BitBlt(
      tarBmp.Canvas.Handle,
      ox, oy, 128, 6,
      srcBmp.Canvas.Handle,
      0, 6 * 5,
      SRCCOPY
    );

    ox := 432; oy := 90;
    BitBlt(
      tarBmp.Canvas.Handle,
      ox, oy, 128, 6,
      srcBmp.Canvas.Handle,
      0, 6 * 10,
      SRCCOPY
    );

    tarBmp.Canvas.Refresh;
    tarBmp.SaveToFile(tarFn);
  end;

  srcBmp0.Free;
  srcBmp.Free;
  tarBmp.Free;
  *)

  // load gSelectedAdboards[i] from .rev

  for j := 0 to 4 do begin
    pls := gPitchLayerSetup[j, 6];
    gAdboardEncoder.randomizeRevolvingAdboardsSub(j,  6, True);
  end;

  for j := 0 to 4 do begin
    pls := gPitchLayerSetup[j, 6];

    gAdboardEncoder.setup(pls);
    gAdboardEncoder.load;

    (*
    for i := 0 to 2 do begin
      gAdboardEncoder.adboardSetups[i].srcBmpFilename := gSelectedAdboards[i].srcBmpFilename;
      gAdboardEncoder.adboardSetups[i].srcX := gSelectedAdboards[i].srcX;
      gAdboardEncoder.adboardSetups[i].srcY := gSelectedAdboards[i].srcY;
    end;
    *)

    gAdboardEncoder.draw;
    gAdboardEncoder.save;
  end;
end;

{ TGlobalOptions }

procedure TGlobalOptions.getFromUI;
begin
  if frmMain.mnuEditModeSWOS2020.Checked then begin
    gGlobalOptions.editMode := 0;
  end
  else begin
    gGlobalOptions.editMode := 1;
  end;

  if frmMain.mnuOpenOutputFolderAfter.Checked then begin
    gGlobalOptions.openFolderAfter := 1;
  end
  else begin
    gGlobalOptions.openFolderAfter := 0;
  end;

  if frmMain.mnuGIMP.Checked then begin
    gGlobalOptions.programName := 'gimp';
  end;
  if frmMain.mnuUsenti.Checked then begin
    gGlobalOptions.programName := 'usenti';
  end;
  if frmMain.mnuPhotoshop.Checked then begin
    gGlobalOptions.programName := 'photoshop';
  end;

  if frmMain.mnuGridSpacingOn.Checked then begin
    gGlobalOptions.gridSpacing := 1;
  end
  else begin
    gGlobalOptions.gridSpacing := 0;
  end;

  if frmMain.mnuGridSnapOn.Checked then begin
    gGlobalOptions.gridSnap := 1;
  end
  else begin
    gGlobalOptions.gridSnap := 0;
  end;

  if frmMain.mnu1st.Checked = True then begin
    gGlobalOptions.monitorID := 0;
  end
  else begin
    gGlobalOptions.monitorID := 1;
  end;

  if frmMain.mnuMaximizeWindow.Checked = true then begin
    gGlobalOptions.maximizeWindow := 1;
  end
  else begin
    gGlobalOptions.maximizeWindow := 0;
  end;
end;

procedure TGlobalOptions.putToUI;
begin
  if gGlobalOptions.editMode = 0  then begin
    frmMain.mnuEditModeSWOS2020.Checked := true;
    frmMain.mnuEditModeAmigaSWOS.Checked := false;
  end
  else begin
    frmMain.mnuEditModeSWOS2020.Checked := false;
    frmMain.mnuEditModeAmigaSWOS.Checked := true;
  end;

  if gGlobalOptions.openFolderAfter = 1  then begin
    frmMain.mnuOpenOutputFolderAfter.Checked := true;
  end
  else begin
    frmMain.mnuOpenOutputFolderAfter.Checked := false;
  end;

  if gGlobalOptions.programName = 'gimp' then begin
    frmMain.mnuGIMP.Checked := true;
    frmMain.mnuUsenti.Checked := false;
    frmMain.mnuPhotoshop.Checked := false;
  end
  else if gGlobalOptions.programName = 'usenti' then begin
    frmMain.mnuGIMP.Checked := false;
    frmMain.mnuUsenti.Checked := true;
    frmMain.mnuPhotoshop.Checked := false;
  end
  else begin
    frmMain.mnuGIMP.Checked := false;
    frmMain.mnuUsenti.Checked := false;
    frmMain.mnuPhotoshop.Checked := true;
  end;

  if gGlobalOptions.gridSpacing = 1  then begin
    frmMain.mnuGridSpacingOn.Checked := true;
    frmMain.mnuGridSpacingOff.Checked := false;
  end
  else begin
    frmMain.mnuGridSpacingOn.Checked := false;
    frmMain.mnuGridSpacingOff.Checked := true;
  end;

  if gGlobalOptions.gridSnap = 1 then begin
    frmMain.mnuGridSnapOn.Checked := true;
    frmMain.mnuGridSnapOff.Checked := false;
  end
  else begin
    frmMain.mnuGridSnapOn.Checked := false;
    frmMain.mnuGridSnapOff.Checked := true;
  end;

  if gGlobalOptions.monitorID = 0  then begin
    frmMain.mnu1st.Checked := true;
    frmMain.mnu2nd.Checked := false;
  end
  else begin
    frmMain.mnu1st.Checked := false;
    frmMain.mnu2nd.Checked := true;
  end;

  if gGlobalOptions.maximizeWindow = 1 then begin
    frmMain.mnuMaximizeWindow.Checked := true;
  end
  else begin
    frmMain.mnuMaximizeWindow.Checked := false;
  end;
end;

procedure TGlobalOptions.load;
var
  fp : textfile;
  fn : string;
  dm : string;
begin
  fn := gCurDir + '\project\global-options.ini';
  if FileExists(fn) = false then begin
    gGlobalOptions.appName := 'SWOS Graphics Composer';
    gGlobalOptions.appVer  := '';

    gGlobalOptions.editMode := 0;
    gGlobalOptions.programName := 'gimp';
    gGlobalOptions.gridSpacing := 0;
    gGlobalOptions.gridSnap := 0;
    save;
    exit;
  end;

  assignfile(fp, fn);
  reset(fp);

  readln(fp, dm); gGlobalOptions.appName := dm;
  readln(fp, dm); gGlobalOptions.appVer  := dm;

  readln(fp, dm); gGlobalOptions.editMode := strtoint(dm);
  readln(fp, dm); gGlobalOptions.openFolderAfter := strtoint(dm);
  readln(fp, dm); gGlobalOptions.programName := dm;
  readln(fp, dm); gGlobalOptions.gridSpacing := strtoint(dm);
  readln(fp, dm); gGlobalOptions.gridSnap := strtoint(dm);

  readln(fp, dm); gGlobalOptions.monitorID := strtoint(dm);
  readln(fp, dm); gGlobalOptions.maximizeWindow := strtoint(dm);

  closefile(fp);
end;

procedure TGlobalOptions.save;
var
  fp : textfile;
  fn : string;
  dm : string;
begin
  fn := gCurDir + '\project\global-options.ini';
  assignfile(fp, fn);
  rewrite(fp);

  dm := gGlobalOptions.appName; writeln(fp, dm);
  dm := gGlobalOptions.appVer; writeln(fp, dm);

  dm := inttostr(gGlobalOptions.editMode); writeln(fp, dm);
  dm := inttostr(gGlobalOptions.openFolderAfter); writeln(fp, dm);
  dm := gGlobalOptions.programName; writeln(fp, dm);
  dm := inttostr(gGlobalOptions.gridSpacing); writeln(fp, dm);
  dm := inttostr(gGlobalOptions.gridSnap);    writeln(fp, dm);

  dm := inttostr(gGlobalOptions.monitorID);    writeln(fp, dm);
  dm := inttostr(gGlobalOptions.maximizeWindow);    writeln(fp, dm);

  closefile(fp);
end;

procedure TfrmMain.mnuGridSpacingOnClick(Sender: TObject);
begin
  mnuGridSpacingOn.Checked := true;
  mnuGridSpacingOff.Checked := false;
  gGlobalOptions.getFromUI;
end;

procedure TfrmMain.mnuGridSpacingOffClick(Sender: TObject);
begin
  mnuGridSpacingOn.Checked := false;
  mnuGridSpacingOff.Checked := true;
  gGlobalOptions.getFromUI;
end;

procedure TfrmMain.mnuGridSnapOnClick(Sender: TObject);
begin
  mnuGridSnapOn.Checked := true;
  mnuGridSnapOff.Checked := false;
  gGlobalOptions.getFromUI;
end;

procedure TfrmMain.mnuGridSnapOffClick(Sender: TObject);
begin
  mnuGridSnapOn.Checked := false;
  mnuGridSnapOff.Checked := true;
  gGlobalOptions.getFromUI;
end;

procedure TGlobalOptions.setGIMPOptions(mode : string; sss : TSpriteSheetSetup);
var
  srcFp, tarFp : textfile;
  srcFn, tarFn : string;
  dm : string;
  xspacing, yspacing : single;
begin
  if mode = 'sprite' then begin
    xspacing := sss.width;
    yspacing := sss.height;
  end
  else begin
    xspacing := 16;
    yspacing := 16;
  end;

  srcFn := getGIMPPrefDirectory + '\' + 'gimprc';
  tarFn := getGIMPPrefDirectory + '\' + 'gimprc.tmp';
  copyfile(pchar(srcFn), pchar(tarFn),false);

  assignfile(tarFp, tarFn);
  reset(tarFp);
 
  assignfile(srcFp, srcFn);
  rewrite(srcFp);

  while not eof(tarFp) do begin
    readln(tarFp, dm);
   
    if pos('show-grid', dm) > 0 then begin
      if gGlobalOptions.gridSpacing = 1 then begin
        writeln(srcFp, '    (show-grid yes)');
      end
      else begin
        writeln(srcFp, '    (show-grid no)');
      end;
    end
    else if pos('snap-to-grid', dm) > 0 then begin
      if gGlobalOptions.gridSnap = 1 then begin
        writeln(srcFp, '    (snap-to-grid yes)');
      end
      else begin
        writeln(srcFp, '    (snap-to-grid no)');
      end;
    end
    else if pos('xspacing', dm) > 0 then begin 
      writeln(srcFp, '    (xspacing ' + format('%.6f', [xspacing]) + ')');
    end
    else if pos('yspacing', dm) > 0 then begin
      writeln(srcFp, '    (yspacing ' + format('%.6f', [yspacing]) + ')');
    end
    else begin
      writeln(srcFp, dm);
    end;
  end; 
 
  closefile(srcFp); 
  closefile(tarFp);
end;

procedure TGlobalOptions.setUsentiOptions(mode : string; sss: TSpriteSheetSetup);
var
  v : integer;
begin
  if mode = 'sprite' then begin
    //  set registry for usenti
    saveToReg(HKEY_CURRENT_USER, '\Software\Coranac\usenti\mainview', 'tilewidth', sss.width);
    saveToReg(HKEY_CURRENT_USER, '\Software\Coranac\usenti\mainview', 'tileheight', sss.height);
    saveToReg(HKEY_CURRENT_USER, '\Software\Coranac\usenti\mainview', 'tile', gGlobalOptions.gridSpacing);
    if gGlobalOptions.gridSnap = 1 then v := 5
    else v := 1;
    saveToReg(HKEY_CURRENT_USER, '\Software\Coranac\usenti\mainview', 'viewmode', v);
    saveToReg(HKEY_CURRENT_USER, '\Software\Coranac\usenti\main', 'PalBPC', 8);
  end
  else begin
    //  set registry for usenti
    saveToReg(HKEY_CURRENT_USER, '\Software\Coranac\usenti\mainview', 'tilewidth', 16);
    saveToReg(HKEY_CURRENT_USER, '\Software\Coranac\usenti\mainview', 'tileheight', 16);
    saveToReg(HKEY_CURRENT_USER, '\Software\Coranac\usenti\mainview', 'tile', gGlobalOptions.gridSpacing);
    if gGlobalOptions.gridSnap = 1 then v := 5
    else v := 1;
    saveToReg(HKEY_CURRENT_USER, '\Software\Coranac\usenti\mainview', 'viewmode', v);
    saveToReg(HKEY_CURRENT_USER, '\Software\Coranac\usenti\main', 'PalBPC', 8);
  end;
end;

procedure TfrmMain.btnResetAdboardsClick(Sender: TObject);
begin
  if MessageDlg('Are you sure to reset adboards?', mtConfirmation, mbOkCancel, 0) = mrOk then begin
    resetAdboards;
    lvwPitchLayerSetupClick(nil);
  end;
end;

procedure TfrmMain.btnAddAllAdboardsClick(Sender: TObject);
begin
  if MessageDlg('Are you sure to add all adboards?', mtConfirmation, mbOkCancel, 0) = mrOk then begin
    addAllAdboards;
    lvwPitchLayerSetupClick(nil);
  end;
end;

procedure TfrmMain.addAllAdboards;
var
  pls : TPitchLayerSetup;
  pitchNo : integer;
  plsIdx  : integer;
  i : integer;
  src, tar : string;
begin
  plsIdx := lvwPitchLayerSetup.ItemIndex;
  if plsIdx < 0 then exit;
  pitchNo := cmbPitchNo.ItemIndex;

  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    pls := gPitchLayerSetup[pitchNo, i];

    if pos('adboards-', pls.subFolder) > 0 then begin
      // make selectFile
      pls.selectedFile := gProject.projectName + '-' + 'pitch' + inttostr(cmbPitchNo.itemIndex + 1) + '-auto';

      // update listview
      gPitchLayerSetup[pitchNo, i].selectedFile := pls.selectedFile;
      //lvwPitchLayerSetup.items[i].Update;
      frmMain.updatePitchLayerSetupItem(i);

      // copy file
      src := gCurDir + '\engine\component\field\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + 'default.bmp';
      tar := gCurDir + '\engine\component\field\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + pls.selectedFile + '.bmp';
      CopyFile(pchar(src), pchar(tar), false);

      gAdboardEncoder.setup(pls);
      gAdboardEncoder.load;
      gAdboardEncoder.makeRandom;
      gAdboardEncoder.draw;
      gAdboardEncoder.save;
    end;
  end;
end;

procedure TfrmMain.resetAdboards;
var
  pls : TPitchLayerSetup;
  pitchNo : integer;
  plsIdx  : integer;
  i : integer;
  src, tar : string;
begin
  plsIdx := lvwPitchLayerSetup.ItemIndex;
  if plsIdx < 0 then exit;
  pitchNo := cmbPitchNo.ItemIndex;

  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    pls := gPitchLayerSetup[pitchNo, i];

    if pos('adboards-', pls.subFolder) > 0 then begin
      if pos('adboards-normal', pls.subFolder) > 0 then continue;
      
      // set selectFile to blank
      pls.selectedFile := 'blank';

      // update listview
      gPitchLayerSetup[pitchNo, i].selectedFile := pls.selectedFile;
      //lvwPitchLayerSetup.items[i].Update;
      frmMain.updatePitchLayerSetupItem(i);

      gAdboardEncoder.setup(pls);
      gAdboardEncoder.load;
      gAdboardEncoder.draw;
      gAdboardEncoder.save;
    end;
  end;
end;

procedure TfrmMain.btnCheckTilesClick(Sender: TObject);
begin
  gDrawGrid := False;
  filePLListClick(nil);

  if chkShowTileInfo.Checked then gDrawGrid := True
  else gDrawGrid := False;

  Screen.Cursor := crHourGlass;

  if cmbPreviewPitchType.ItemIndex <> 0 then begin
    cmbPreviewPitchType.ItemIndex := 0;
    cmbPreviewPitchTypeClick(nil);
    imgPitchPreview.Repaint;
  end;

  convertAllSpriteSheets;
  gPitchDatBlkEncoder.make(gPitchEncoder.bmpRender, cmbPitchNo.ItemIndex, true);
  drawGrid;

  Screen.Cursor := crDefault;
end;

{ TShadowMaker }

procedure TShadowMaker.shadowBlt(pls : TPitchLayerSetup; tarBmp, srcBmp : TBitmap);
var
  i, j : integer;
  c, p : integer;
  cc : TRGBTriple;
begin
  setup(pls);
  load;

  if shadowColor = 1 then begin // Green
    TransparentBlt(tarBmp.Canvas.Handle, 0, 0, 672, 880, srcBmp.Canvas.Handle, 0, 0, 672, 880, RGB(112, 144, 0));
  end
  else begin
    exit;
    for j := 0 to 880 - 1 do begin
      for i := 0 to 672 - 1 do begin
        c := srcBmp.Canvas.Pixels[i, j];
        p := gShadowEncoder.searchPalNo(c);

        if p = 80 then begin
          cc := gAdboardEncoder.getShadowColor1Func(p);
        end
        else if p = 81 then begin
          cc := gAdboardEncoder.getShadowColor2Func(p);
        end
        else begin
          cc.rgbtRed   := GetRValue(c);
          cc.rgbtGreen := GetGValue(c);
          cc.rgbtBlue  := GetBValue(c);
        end;
        tarBmp.Canvas.Pixels[i, j] := RGB(cc.rgbtRed, cc.rgbtGreen, cc.rgbtBlue);
      end;
    end;
  end;
end;

procedure TShadowMaker.getFromUI;
begin
  shadowColor := frmMain.cmbShadowColor.ItemIndex;
end;

procedure TShadowMaker.initData;
begin
  shadowColor := 1;
end;

procedure TShadowMaker.load;
var
  fn : string;
  pls : TPitchLayerSetup;
  fp : textfile;
  dm : string;
  i : integer;
  p1, p2 : integer;
  col : string;
begin
  pls := pitchLayerSetup;

  // file load
  (*
  fn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' +
        pls.subFolder + '-' + pls.selectedFile + '.sdc';
  if FileExists(fn) = false then begin
    initData;
    save;
  end
  else begin
    assignfile(fp, fn);
    reset(fp);
    Readln(fp, dm);
    shadowColor := strtoint(dm);
    closefile(fp);
  end;
  *)

  p1 := pos('[', pls.selectedFile);
  p2 := pos(']', pls.selectedFile);
  if p1 = 0 then begin
    shadowColor := 1;
  end
  else begin
    col := copy(pls.selectedFile, p1 + 1, p2 - p1 - 1);
    if col = 'none' then
      shadowColor := 0
    else if col = 'green' then
      shadowColor := 1
    else if col = 'gray' then
      shadowColor := 2
    else if col = 'blue' then
      shadowColor := 3
    else if col = 'red' then
      shadowColor := 4
    else
      shadowColor := 0;
  end;

end;

procedure TShadowMaker.save(lIdx : integer; uiUpdate : boolean);
var
  fn : string;
  pls : TPitchLayerSetup;
  fp : textfile;
  i : integer;
  dm : string;

  col : string;
  p1, p2 : integer;
  srcSelected, tarSelected : string;
  srcFn, tarFn : string;
begin
  //if shadowColor = 1 then exit;

  // save
  if shadowColor = 0 then
    col := 'none'
  else if shadowColor = 1 then
    col := 'green'
  else if shadowColor = 2 then
    col := 'gray'
  else if shadowColor = 3 then
    col := 'blue'
  else if shadowColor = 4 then
    col := 'red'
  else
    col := 'none';

  pls := pitchLayerSetup;
  p1 := pos('[', pls.selectedFile);
  p2 := pos(']', pls.selectedFile);

  srcSelected := pls.selectedFile;
  if p1 = 0 then begin
    tarSelected := srcSelected + '-' + '[' + col + ']';
  end
  else begin
    tarSelected := copy(srcSelected, 1, p1 - 2) + '-' + '[' + col + ']';
  end;

  if srcSelected = tarSelected then exit;
  if (pos('[', srcSelected) = 0) and (pos('[green]', tarSelected) > 0) then exit;

  srcFn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' +
           pls.subFolder + '-' + srcSelected + '.bmp';
  tarFn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' +
           pls.subFolder + '-' + tarSelected + '.bmp';
  CopyFile(pchar(srcFn), pchar(tarFn), False);

  // for UI
  gPitchLayerSetup[frmMain.cmbPitchNo.ItemIndex, lIdx].selectedFile := tarSelected;
  gCurrentPitchLayerSetup.selectedFile := tarSelected;

  // for internal
  pitchLayerSetup.selectedFile := tarSelected;

  if uiUpdate = True then begin
    //frmMain.lvwPitchLayerSetup.items[frmMain.lvwPitchLayerSetup.ItemIndex].Update;
    frmMain.updatePitchLayerSetupItem(frmMain.lvwPitchLayerSetup.ItemIndex);
    frmMain.lvwPitchLayerSetupExit(frmMain.lvwPitchLayerSetup);
    frmMain.lvwPitchLayerSetupVirtualExit(frmMain.lvwPitchLayerSetupVirtual);
    frmMain.lvwPitchLayerSetupClick(nil);
  end;
end;

procedure TShadowMaker.setToUI;
begin
  frmMain.cmbShadowColor.ItemIndex := shadowColor;
end;

procedure TShadowMaker.setup(pls: TPitchLayerSetup);
begin
  pitchLayerSetup := pls;
end;

procedure TfrmMain.cmbShadowColorClick(Sender: TObject);
begin
  // update .bmp and .sdc
  gShadowMaker.setup(gCurrentPitchLayerSetup);
  gShadowMaker.getFromUI;
  gShadowMaker.save(lvwPitchLayerSetup.ItemIndex, true);   // save to .sdc

  frmMain.lvwPitchLayerSetupClick(nil);
end;

function TShadowMaker.layerCheck(pls: TPitchLayerSetup): boolean;
begin
  //if (pos('outer-1',        pls.subFolder) > 0) or
  //if (pos('outer-2',        pls.subFolder) > 0) or
  if (pos('benches',        pls.subFolder) > 0) or
     (pos('coaching-lines', pls.subFolder) > 0) or
     (pos('bench-staffs',   pls.subFolder) > 0) or
     (pos('goal-net',       pls.subFolder) > 0) or
     (pos('crowd',          pls.subFolder) > 0) or
     (pos('staffs-top',     pls.subFolder) > 0) or
     (pos('staffs-bottom',  pls.subFolder) > 0) then begin
    result := true;
  end
  else begin
    result := false;
  end;
end;

function TShadowMaker.layerCheckForAdjustColor(pls: TPitchLayerSetup): boolean;
begin
  //if (pos('outer-1',        pls.subFolder) > 0) or
  if (pos('benches',        pls.subFolder) > 0) or
     (pos('coaching-lines', pls.subFolder) > 0) or
     (pos('bench-staffs',   pls.subFolder) > 0) or
     (pos('crowd',          pls.subFolder) > 0) or
     (pos('staffs-top',     pls.subFolder) > 0) or
     (pos('staffs-bottom',  pls.subFolder) > 0) then begin
    result := true;
  end
  else begin
    result := false;
  end;
end;

procedure TShadowMaker.replaceShadowColorInBitmap(var Bitmap : TBitmap; pIdx : integer);
var
  row : pByteArray;
  y : Integer;
  x : Integer;
begin
  for y := 0 to Bitmap.Height - 1 do begin
    row := Bitmap.ScanLine[y];
    for x := 0 to Bitmap.Width - 1 do begin
      if      pIdx = 0 then begin  // None
        if row[x] = 80 then begin
          row[x] := 0;
        end;
        if row[x] = 81 then begin
          row[x] := 0;
        end;
      end
      else if pIdx = 1 then begin  // Green
      end
      else if pIdx = 2 then begin  // Gray
        if row[x] = 80 then begin
          row[x] := 50;
        end;
        if row[x] = 81 then begin
          row[x] := 181;
        end;
      end
      else if pIdx = 3 then begin  // Blue
        if row[x] = 80 then begin
          row[x] := 199;
        end;
        if row[x] = 81 then begin
          row[x] := 202;
        end;
      end
      else if pIdx = 4 then begin  // Red
        if row[x] = 80 then begin
          row[x] := 132;
        end;
        if row[x] = 81 then begin
          row[x] := 44;
        end;
      end;
    end;
  end;
end;

procedure TfrmMain.SpeedButton3Click(Sender: TObject);
var
  fn : string;
  bmp : TBitmap;
begin
  bmp := TBitmap.Create;

  fn := gCurDir + '\engine\component\field\benches\benches-default.bmp';
  bmp.LoadFromFile(fn);

  gShadowMaker.replaceShadowColorInBitmap(bmp, 4);
  imgDebugNew.Bitmap.Assign(bmp);

  bmp.Free;
end;

procedure TfrmMain.loadSpriteSheetSetupAmiga;
var
  fp : TextFile;
  fn : string;
  dm : string;
  ts : tstringlist;
  cnt : integer;
begin
  ts := tstringlist.Create;;

  fn := gCurDir + '\engine\' + 'sprite-sheet-setup-amiga.csv';
  assignfile(fp, fn);
  reset(fp);

  readln(fp, dm);
  cnt := 0;
  while not eof(fp) do begin
    readln(fp, dm);
    ts.CommaText := dm;

    // default
    inc(cnt);
    SetLength(gSpriteSheetSetupAmiga, cnt);
    with gSpriteSheetSetupAmiga[cnt - 1] do  begin
      folder    := ts[0];
      subFolder := ts[1];
    end;
  end;

  gSpriteSheetSetupCntAmiga := cnt;

  closefile(fp);
  ts.Free;
end;

procedure TfrmMain.lvwSpriteSheetSetupAmigaData(Sender: TObject;
  Item: TListItem);
var
  idx : integer;
  ts : string;
begin
  idx := Item.Index;
  if idx < 0 then exit;

  Item.Caption := gSpriteSheetSetupAmiga[idx].folder;
  Item.SubItems.Add(gSpriteSheetSetupAmiga[idx].subfolder);
  Item.SubItems.Add(gSpriteSheetSetupAmiga[idx].selectedFile);
end;

procedure TfrmMain.lvwSpriteSheetSetupAmigaClick(Sender: TObject);
var
   sss : TSpriteSheetSetupAmiga;
   idx : integer;
begin
   idx := lvwSpriteSheetSetupAmiga.ItemIndex;
   if idx < 0 then exit;

   fileSSListAmiga.DoubleBuffered := true;
   sss := getSpriteSheetSetupAmiga(lvwSpriteSheetSetupAmiga, lvwSpriteSheetSetupAmiga.ItemIndex);
   setSpriteSheetFileListAmiga(sss);
   fileSSListAmiga.DoubleBuffered := false;

   if gProgramStarted = true then begin
     fileSSListAmiga.SetFocus;
   end;

   gCurrentSpriteSheetSetupAmiga := sss;
   fileSSListAmiga.ItemIndex := searchItemIndexInListBox(fileSSListAmiga, sss.subFolder + '-' + sss.selectedFile + '.bmp');
   fileSSListAmigaClick(nil);
end;

procedure TfrmMain.Button2Click(Sender: TObject);
begin
  showmessage( lvwSpriteSheetSetupAmiga.Items[0].Caption );
end;

procedure TfrmMain.lvwSpriteSheetSetupAmigaExit(Sender: TObject);
var
  litm : TListItem;
  r : TRect;
begin
  if TListView(Sender).itemindex < 0 then exit;
  litm := TListView(Sender).Items[ TListView(Sender).itemindex ];
  r := litm.DisplayRect(drBounds);

  TListView(Sender).Canvas.Brush.Color := clRed;
  TListView(Sender).Canvas.FrameRect(r);
end;

function TfrmMain.getSpriteSheetSetupAmiga(lvw: TListView; idx: integer): TSpriteSheetSetupAmiga;
var
  sss : TSpriteSheetSetupAmiga;
begin
  sss.folder    := lvw.Items[idx].Caption;
  sss.subFolder := lvw.Items[idx].SubItems[0];
  sss.selectedFile := lvw.Items[idx].SubItems[1];

  result := sss;
end;

procedure TfrmMain.setSpriteSheetFileListAmiga(sss: TSpriteSheetSetupAmiga);
var
  i : integer;
begin
  fileSSList0Amiga.Mask := gCurDir + '\engine\sprite-sheet-amiga\' + sss.folder + '\' + sss.subFolder + '\*.bmp';
  fileSSList0Amiga.Update;

  fileSSListAmiga.Clear;

  for i := 0 to fileSSList0Amiga.Count - 1 do begin
    if pos('-default.bmp', fileSSList0Amiga.Items[i]) > 0 then begin
      fileSSListAmiga.Items.Add(fileSSList0Amiga.Items[i]);
      break;
    end;
  end;

  for i := 0 to fileSSList0Amiga.Count - 1 do begin
    if pos('-blank.bmp', fileSSList0Amiga.Items[i]) > 0 then begin
      fileSSListAmiga.Items.Add(fileSSList0Amiga.Items[i]);
      break;
    end;
  end;

  for i := 0 to fileSSList0Amiga.Count - 1 do begin
    if (pos('-default.bmp', fileSSList0Amiga.Items[i]) = 0) and (pos('-blank.bmp', fileSSList0Amiga.Items[i]) = 0) then begin
      fileSSListAmiga.Items.Add(fileSSList0Amiga.Items[i]);
    end;
  end;

  panSpriteSheetFilesAmiga.Caption := 'Sprite Sheet Files (' + inttostr(fileSSListAmiga.Count) + ')';
  fileSSListAmiga.Refresh;
end;

procedure TfrmMain.fileSSListAmigaClick(Sender: TObject);
var
  idx : integer;
  fn : string;
  w, h : integer;
  itm : string;

  header : string;
  len : integer;

  idx0 : integer;
begin
  idx := fileSSListAmiga.ItemIndex;
  if idx < 0 then exit;

  // update lvwSpriteSheetSetup
  header := gCurrentSpriteSheetSetupAmiga.subFolder;
  len := length(header);
  itm := copy(fileSSListAmiga.Items[idx], len + 2, length(fileSSListAmiga.Items[idx]) - (len + 2) + 1 - 4);

  idx0 := lvwSpriteSheetSetupAmiga.ItemIndex;
  gSpriteSheetSetupAmiga[idx0].selectedFile := itm;
  lvwSpriteSheetSetupAmiga.items[idx0].Update;
  lvwSpriteSheetSetupAmigaExit(lvwSpriteSheetSetupAmiga);

  gCurrentSpriteSheetSetupAmiga := gSpriteSheetSetupAmiga[idx0];

  // show preview image
  fn := gCurDir + '\engine\sprite-sheet-amiga\' + gCurrentSpriteSheetSetupAmiga.folder + '\' + gCurrentSpriteSheetSetupAmiga.subFolder + '\' +
        fileSSListAmiga.Items[idx];

  // convert .bmp from 4bit to 8bit and change palette
  //gSpriteEncoderAmiga.getPixelsFromBmp(fn);

  imgSpriteSheetPreviewAmiga.Bitmap.LoadFromFile(fn);
  //imgSpriteSheetPreviewAmiga.Scale := getPreviewImageScaleAmiga;
  imgSpriteSheetPreviewAmiga.Scale := getScaleFactorFromCombobox(cmbSpriteSheetPreviewScaleFactorAmiga);  
end;

procedure TfrmMain.imgSpriteSheetPreviewAmigaMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  with panningSpriteSheetPreviewAmiga do begin
    oldMousePos.X := X;
    oldMousePos.Y := Y;
    mouseDragging := True;
    //Screen.Cursor := crHandPoint;
  end;
end;

procedure TfrmMain.imgSpriteSheetPreviewAmigaMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  imgSpriteSheetPreviewAmiga.SetFocus;
  with panningSpriteSheetPreviewAmiga do begin
    if mouseDragging = true then begin
      //Screen.Cursor := crHandPoint;
      imgSpriteSheetPreviewAmiga.Scroll(oldMousePos.X - X, oldMousePos.Y - Y);
      oldMousePos.X := X;
      oldMousePos.Y := Y;
      imgSpriteSheetPreviewAmiga.Update;
      //Screen.Cursor := crHandPoint;
    end;
  end;
end;

procedure TfrmMain.imgSpriteSheetPreviewAmigaMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  panningSpriteSheetPreviewAmiga.mouseDragging := False;
end;

procedure TfrmMain.cmbSpriteSheetPreviewScaleFactorAmigaClick(
  Sender: TObject);
begin
  lvwSpriteSheetSetupAmigaClick(nil);
  imgSpriteSheetPreviewAmiga.Scale := getScaleFactorFromCombobox(cmbSpriteSheetPreviewScaleFactorAmiga);
  fileSSListAmigaClick(nil);
end;

procedure TfrmMain.btnNewAmigaClick(Sender: TObject);
var
  frm : TfrmNewSpriteSheetAmiga;
begin
  if fileSSListAmiga.ItemIndex < 0 then exit;
  frm := TfrmNewSpriteSheetAmiga.Create(frmMain);
  frm.ShowModal;
  frm.Free;
end;

procedure TfrmMain.btnRenameAmigaClick(Sender: TObject);
var
  frm : TfrmRenameSpriteSheetAmiga;
begin
  if fileSSListAmiga.ItemIndex < 0 then exit;
  if (pos('-default.bmp', fileSSListAmiga.Items[fileSSListAmiga.ItemIndex]) > 0) or
     (pos('-blank.bmp', fileSSListAmiga.Items[fileSSListAmiga.ItemIndex]) > 0)
     then begin
    ShowMessage('Warning! Default sprite sheet cannot be modified.');
    exit;
  end;

  frm := TfrmRenameSpriteSheetAmiga.Create(frmMain);
  frm.ShowModal;
  frm.Free;
end;

procedure TfrmMain.btnSaveAsAmigaClick(Sender: TObject);
var
  frm : TfrmSaveAsSpriteSheetAmiga;
begin
  if fileSSListAmiga.ItemIndex < 0 then exit;

  frm := TfrmSaveAsSpriteSheetAmiga.Create(frmMain);
  frm.ShowModal;
  frm.Free;
end;

procedure TfrmMain.btnDeleteAmigaClick(Sender: TObject);
var
  fn : string;
  idx : integer;
  itm : string;
begin
  idx := frmMain.fileSSListAmiga.ItemIndex;
  if idx < 0 then exit;
  itm := frmMain.fileSSListAmiga.Items[idx];

  if (pos('-default.bmp', fileSSListAmiga.Items[fileSSListAmiga.ItemIndex]) > 0) or
     (pos('-blank.bmp', fileSSListAmiga.Items[fileSSListAmiga.ItemIndex]) > 0)
     then begin
    ShowMessage('Warning! Default sprite sheet cannot be deleted.');
    exit;
  end;

  if MessageDlg('Are you sure to delete ' + itm + '?', mtConfirmation, mbOkCancel, 0) = mrOk then begin
    fn := gCurDir + '\engine\sprite-sheet-amiga\' + gCurrentSpriteSheetSetupAmiga.folder + '\' + gCurrentSpriteSheetSetupAmiga.subFolder + '\' + itm;
    DeleteFile(pchar(fn));

    // update file list
    frmMain.setSpriteSheetFileListAmiga(gCurrentSpriteSheetSetupAmiga);
    frmMain.searchAndSelectFileList(frmMain.fileSSListAmiga, gCurrentSpriteSheetSetupAmiga.subFolder + '-' + 'default' + '.bmp');
    frmMain.fileSSListAmigaClick(nil);
  end;
end;

procedure TfrmMain.btnEditAmigaClick(Sender: TObject);
var
  sss : TSpriteSheetSetup;
  exe, param : string;
  idx : integer;
  itm : string;
  defaultFile : boolean;
  src, tar : string;
  v : integer;
begin
  // open revolving adboard selector
  sss := gCurrentSpriteSheetSetup;
  sss.width := 16;
  sss.height := 16;

  // error check
  if (pos('-default.bmp', fileSSListAmiga.Items[fileSSListAmiga.ItemIndex]) > 0) or
     (pos('-blank.bmp', fileSSListAmiga.Items[fileSSListAmiga.ItemIndex]) > 0)
     then begin
    ShowMessage('Warning! Default sprite sheet cannot be modified.');
    defaultFile := true;
  end
  else begin
    defaultFile := false;
  end;

  if MessageDlg('Are you sure to run the pixel editor?', mtConfirmation, mbOkCancel, 0) <> mrOk then exit;

  // open usenti
  //  set parameters
  idx := frmMain.fileSSListAmiga.ItemIndex;
  if idx < 0 then exit;
  
  if gGlobalOptions.programName = 'usenti' then begin
    exe := gCurDir + '\' + '\tools\pixel-editor\' + 'usenti\usenti.exe';
    gGlobalOptions.setUsentiOptions('sprite', sss);
  end
  else if gGlobalOptions.programName = 'gimp' then begin
    exe := getGIMPDir + '\' + getGIMPExe;
    gGlobalOptions.setGIMPOptions('sprite', sss);    
  end
  else if gGlobalOptions.programName = 'photoshop' then begin
    exe := getPhotoshopDir + '\' + 'Photoshop.exe';
  end;

  if FileExists(exe) = false then begin
    showmessage(uppercase0(gGlobalOptions.programName) + ' not found. Please check the installation of the pixel editor');
    exit;
  end;

  itm := frmMain.fileSSListAmiga.Items[idx];
  if defaultFile = false then begin
    param := gCurDir + '\engine\sprite-sheet-amiga\' + gCurrentSpriteSheetSetupAmiga.folder + '\' + gCurrentSpriteSheetSetupAmiga.subFolder + '\' + itm;
  end
  else begin
    src   := gCurDir + '\engine\sprite-sheet-amiga\' + gCurrentSpriteSheetSetupAmiga.folder + '\' + gCurrentSpriteSheetSetupAmiga.subFolder + '\' + itm;
    tar   := gCurDir + '\temp\temp-view.bmp';
    CopyFile(pchar(src), pchar(tar), false);
    param := tar;
  end;

  //  run pixel editor
  if gGlobalOptions.programName = 'gimp' then SetCurrentDir(getGIMPDir);
  ShellExecute(Application.Handle,
    nil,
    pChar(exe),
    PChar(param),
    nil,
    SW_NORMAL
  );
  SetCurrentDir(gCurDir);
end;

procedure TfrmMain.btnRefreshAmigaClick(Sender: TObject);
begin
  lvwSpriteSheetSetupAmigaClick(nil);
end;

procedure TfrmMain.btnOpenFolderAmigaClick(Sender: TObject);
var
  exe, param : string;
  fn : string;
  idx : integer;
  itm : string;
begin
  idx := frmMain.fileSSListAmiga.ItemIndex;
  if idx < 0 then exit;

  exe := gCurDir + '\engine\sprite-sheet-amiga\' + gCurrentSpriteSheetSetupAmiga.folder + '\' + gCurrentSpriteSheetSetupAmiga.subFolder;
  param := '';
  ShellExecute(Application.Handle,
    nil,
    pChar(exe),
    PChar(param),
    nil,
    SW_NORMAL
  );
end;

procedure TfrmMain.btnConvertAmigaClick(Sender: TObject);
begin
  convertCurrentSpriteSheetAmiga;
end;

procedure TfrmMain.convertCurrentSpriteSheetAmiga;
var
  i : integer;
  idx : integer;
begin
  idx := fileSSListAmiga.ItemIndex;
  if idx < 0 then exit;

  convertSpriteSheetAmiga(gCurrentSpriteSheetSetupAmiga);
end;

procedure TfrmMain.mnuEditModeSWOS2020Click(Sender: TObject);
begin
  mnuEditModeSWOS2020.Checked := true;
  mnuEditModeAmigaSWOS.Checked := false;
  gGlobalOptions.editMode := 0;
  setUserInterface;
  gProject.setCaption;

  filePLListClick(nil);
  pagePitchesPreview.ActivePage := tabPitchPreview;  
end;

procedure TfrmMain.mnuEditModeAmigaSWOSClick(Sender: TObject);
begin
  mnuEditModeSWOS2020.Checked := false;
  mnuEditModeAmigaSWOS.Checked := true;
  gGlobalOptions.editMode := 1;
  setUserInterface;
  gProject.setCaption;

  filePLListClick(nil);
  pagePitchesPreview.ActivePage := tabPitchPreviewAmiga;
end;

procedure TfrmMain.setUserInterface;
begin
  if gGlobalOptions.editMode = 0 then begin // SWOS 2020
    tabSpritesAmiga.TabVisible := False;
    tabSprites.TabVisible := True;
    tabPitchPreview.TabVisible := True;
    tabPitchPreviewAmiga.TabVisible := False;

    chkEnableRevolvingAdboards.Enabled := True;
    chkEnableCornerFlags.Enabled := True;
    chkImprovedPitchPalette.Enabled := True;
  end
  else begin  // Amiga
    tabSpritesAmiga.TabVisible := True;
    tabSprites.TabVisible := False;
    tabPitchPreview.TabVisible := False;
    tabPitchPreviewAmiga.TabVisible := True;

    chkEnableRevolvingAdboards.Enabled := False;
    chkEnableCornerFlags.Enabled := False;
    chkImprovedPitchPalette.Enabled := False;
  end;
end;

procedure TfrmMain.imgPitchPreviewAmigaMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  with panningPitchPreviewAmiga do begin
    oldMousePos.X := X;
    oldMousePos.Y := Y;
    mouseDragging := True;
    //Screen.Cursor := crHandPoint;
  end;
end;

procedure TfrmMain.imgPitchPreviewAmigaMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer; Layer: TCustomLayer);
begin
  with panningPitchPreviewAmiga do begin
    if mouseDragging = true then begin
      //Screen.Cursor := crHandPoint;
      imgPitchPreviewAmiga.Scroll(oldMousePos.X - X, oldMousePos.Y - Y);
      oldMousePos.X := X;
      oldMousePos.Y := Y;
      imgPitchPreview.Update;
      //Screen.Cursor := crHandPoint;
    end;
  end;
end;

procedure TfrmMain.imgPitchPreviewAmigaMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer;
  Layer: TCustomLayer);
begin
  panningPitchPreviewAmiga.mouseDragging := False;
end;

procedure TfrmMain.convertSpriteSheetAmiga(sss: TSpriteSheetSetupAmiga);
begin
  gSpriteEncoderAmiga.makeRaw(sss);
end;

procedure TSpriteEncoderAmiga.getPixelsFromBmp(fn: string);
var
  ms : TMemoryStream;
  header1 : array of byte;
  header2 : array of byte;
  _buffer : array of byte;
  i, j : integer;
  bmpWidth : integer;

  _bitmapFileHeader : TBitmapFileHeader;
  _bitmapInfoHeader : TBitmapInfoHeader;
  _colorIndex : array of TRGBQUAD;
  _colorSpace : array of byte;
  _colorSpaceSize : integer;

  arrangeBmp : boolean;
begin
  ms := TMemoryStream.Create;
  ms.LoadFromFile(fn);

  ms.Read(_bitmapFileHeader, sizeof(_bitmapFileHeader));
  ms.Read(_bitmapInfoHeader, sizeof(_bitmapInfoHeader));

  w  := _bitmapInfoHeader.biWidth;
  wb := ceil(w / 4.0) * 4;
  w2 := ceil(w / 8.0) * 8;
  w8 := ceil(w / 8.0);
  h  := _bitmapInfoHeader.biHeight;

  setlength(_buffer, wb * h);
  setlength(buffer, h, w2);

  for i := 0 to wb * h - 1 do begin
    _buffer[i] := 0;
  end;
  for j := 0 to h - 1 do begin
    for i := 0 to w2 - 1 do begin
      buffer[j, i] := 0;
    end;
  end;

  _colorSpaceSize := _bitmapInfoHeader.biSize - 40;
  if _colorSpaceSize <> 0 then begin
    SetLength(_colorSpace, _colorSpaceSize);
    ms.Read(_colorSpace[0], _colorSpaceSize);
  end;

  setlength(_colorIndex, _bitmapInfoHeader.biClrUsed);
  ms.Read(_colorIndex[0], _bitmapInfoHeader.biClrUsed * 4);
  ms.Read(_buffer[0], wb * h);
  ms.free;

  for j := 0 to h - 1 do begin
    for i := 0 to w - 1 do begin
      buffer[j, i] := _buffer[i + wb * (h - 1 - j)];
    end;
  end;

  //arrangeBmp := True;
  //arrangeBmp := False;
  exit;
  if arrangeBmp = False then exit;
  if _bitmapInfoHeader.biClrUsed = 256 then begin
    _bitmapInfoHeader.biClrUsed := 16;
    setlength(_colorIndex, _bitmapInfoHeader.biClrUsed);

    _bitmapFileHeader.bfSize := _bitmapFileHeader.bfSize - (256 * 4 - 16 * 4);
    _bitmapFileHeader.bfOffBits := _bitmapFileHeader.bfOffBits - (256 * 4 - 16 * 4);

    ms := TMemoryStream.Create;

    ms.Write(_bitmapFileHeader, sizeof(_bitmapFileHeader));
    ms.Write(_bitmapInfoHeader, sizeof(_bitmapInfoHeader));

    if _colorSpaceSize <> 0 then begin
      ms.Write(_colorSpace[0], _colorSpaceSize);
    end;

    //(*
    _colorIndex[0].rgbRed  := 112; _colorIndex[0].rgbGreen  := 144; _colorIndex[0].rgbBlue  := 0;
    _colorIndex[1].rgbRed  := 144; _colorIndex[1].rgbGreen  := 144; _colorIndex[1].rgbBlue  := 144;
    _colorIndex[2].rgbRed  := 240; _colorIndex[2].rgbGreen  := 240; _colorIndex[2].rgbBlue  := 240;
    _colorIndex[3].rgbRed  :=   0; _colorIndex[3].rgbGreen  :=   0; _colorIndex[3].rgbBlue  := 0;
    _colorIndex[4].rgbRed  := 112; _colorIndex[4].rgbGreen  :=  32; _colorIndex[4].rgbBlue  := 16;
    _colorIndex[5].rgbRed  := 160; _colorIndex[5].rgbGreen  :=  64; _colorIndex[5].rgbBlue  := 0;
    _colorIndex[6].rgbRed  := 240; _colorIndex[6].rgbGreen  := 112; _colorIndex[6].rgbBlue  := 16;
    _colorIndex[7].rgbRed  :=  96; _colorIndex[7].rgbGreen  := 144; _colorIndex[7].rgbBlue  := 0;
    _colorIndex[8].rgbRed  :=   0; _colorIndex[8].rgbGreen  :=  48; _colorIndex[8].rgbBlue  := 0;
    _colorIndex[9].rgbRed  := 144; _colorIndex[9].rgbGreen  := 144; _colorIndex[9].rgbBlue  := 0;
    _colorIndex[10].rgbRed := 240; _colorIndex[10].rgbGreen :=   0; _colorIndex[10].rgbBlue := 0;
    _colorIndex[11].rgbRed :=   0; _colorIndex[11].rgbGreen :=   0; _colorIndex[11].rgbBlue := 240;
    _colorIndex[12].rgbRed := 112; _colorIndex[12].rgbGreen :=   0; _colorIndex[12].rgbBlue := 32;
    _colorIndex[13].rgbRed := 128; _colorIndex[13].rgbGreen := 128; _colorIndex[13].rgbBlue := 240;
    _colorIndex[14].rgbRed :=  48; _colorIndex[14].rgbGreen := 128; _colorIndex[14].rgbBlue := 0;
    _colorIndex[15].rgbRed := 240; _colorIndex[15].rgbGreen := 240; _colorIndex[15].rgbBlue := 0;
    //*)

    ms.Write(_colorIndex[0], _bitmapInfoHeader.biClrUsed * 4);
    ms.Write(_buffer[0], w2 * h);

    ms.SaveToFile(fn);
    //ms.SaveToFile(gCurDir + '\engine\sprite-sheet-amiga\test2-check.bmp');

    ms.free;
  end;
end;

procedure TfrmMain.SpeedButton5Click(Sender: TObject);
begin
  gSpriteEncoderAmiga.getPixelsFromBmp(gCurDir + '\engine\sprite-sheet-amiga\test2.bmp');
end;

procedure TfrmMain.cmbPreviewPitchScaleFactorAmigaClick(Sender: TObject);
begin
  imgPitchPreviewAmiga.Scale := getScaleFactorFromCombobox(cmbPreviewPitchScaleFactorAmiga);
  imgPitchPreviewAmiga.ScrollToCenter(336, 0);
end;

procedure TfrmMain.btnCheckTilesAmigaClick(Sender: TObject);
begin
  gDrawGrid := False;
  filePLListClick(nil);

  if chkShowTileInfoAmiga.Checked then gDrawGrid := True
  else gDrawGrid := False;

  Screen.Cursor := crHourGlass;
  gSpriteEncoderAmiga.makeMap(gPitchEncoder.bmpRender, cmbPitchNo.ItemIndex, True);
  Screen.Cursor := crDefault;
  drawGrid;  

  if gSpriteEncoderAmiga.pitch_sprite_cnt > 284 then begin
    showmessage('Pitch creation fail!' + char(13) + 'Number of the maximum unique tiles exceeds 284: ' + inttostr(gSpriteEncoderAmiga.pitch_sprite_cnt));
  end
  else begin
    showmessage('Pitch creation successful!' + char(13) + 'Number of the maximum unique tiles is less than 284: ' + inttostr(gSpriteEncoderAmiga.pitch_sprite_cnt));
  end;
end;

procedure TfrmMain.btnCreateSpriteDatFilesAmigaClick(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  convertAllSpriteSheetsAmiga;
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.convertAllSpriteSheetsAmiga;
var
  i : integer;
begin
  gProgessStatus.init;
  for i := 0 to gSpriteSheetSetupCntAmiga - 1 do begin
    gProgessStatus.setPosition('Sprite files are being created...', i, gSpriteSheetSetupCntAmiga - 1);
    convertSpriteSheetAmiga(gSpriteSheetSetupAmiga[i]);
    Application.ProcessMessages;
  end;
  gProgessStatus.close;
end;

procedure TfrmMain.SpeedButton6Click(Sender: TObject);
begin
  //frmWait.ShowModal;
end;

procedure TShadowMaker.adjustColor;
var
  c : TRGBTriple;
begin
  //shadowColor := 2;

  c := gOuterColor;
  if      (c.rgbtRed > c.rgbtGreen) and (c.rgbtRed  > c.rgbtBlue)  then begin // Red
    shadowColor := 4;
  end
  else if (c.rgbtBlue > c.rgbtRed)  and (c.rgbtBlue > c.rgbtGreen) then begin // Blue
    shadowColor := 3;
  end
  else if (c.rgbtRed = c.rgbtGreen) and (c.rgbtRed  = c.rgbtGreen) then begin // Green
    shadowColor := 2;
  end
  else begin
    shadowColor := 1;
  end;
end;

procedure TShadowMaker.saveMute(pIdx, lIdx: integer; uiUpdate: boolean);
var
  fn : string;
  pls : TPitchLayerSetup;
  fp : textfile;
  i : integer;
  dm : string;

  col : string;
  p1, p2 : integer;
  srcSelected, tarSelected : string;
  srcFn, tarFn : string;
begin
  // save
  if shadowColor = 0 then
    col := 'none'
  else if shadowColor = 1 then
    col := 'green'
  else if shadowColor = 2 then
    col := 'gray'
  else if shadowColor = 3 then
    col := 'blue'
  else if shadowColor = 4 then
    col := 'red'
  else
    col := 'none';

  pls := pitchLayerSetup;
  p1 := pos('[', pls.selectedFile);
  p2 := pos(']', pls.selectedFile);

  srcSelected := pls.selectedFile;
  if p1 = 0 then begin
    tarSelected := srcSelected + '-' + '[' + col + ']';
  end
  else begin
    tarSelected := copy(srcSelected, 1, p1 - 2) + '-' + '[' + col + ']';
  end;

  if srcSelected = tarSelected then exit;

  srcFn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' +
           pls.subFolder + '-' + srcSelected + '.bmp';
  tarFn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' +
           pls.subFolder + '-' + tarSelected + '.bmp';
  CopyFile(pchar(srcFn), pchar(tarFn), False);

  // for UI
  gPitchLayerSetup[pIdx, lIdx].selectedFile := tarSelected;
  gCurrentPitchLayerSetup.selectedFile := tarSelected;

  // for internal
  pitchLayerSetup.selectedFile := tarSelected;

  if uiUpdate = True then begin
    //frmMain.lvwPitchLayerSetup.items[frmMain.lvwPitchLayerSetup.ItemIndex].Update;
    frmMain.updatePitchLayerSetupItem(frmMain.lvwPitchLayerSetup.ItemIndex);
    frmMain.lvwPitchLayerSetupExit(frmMain.lvwPitchLayerSetup);
    frmMain.lvwPitchLayerSetupVirtualExit(frmMain.lvwPitchLayerSetupVirtual);    
    frmMain.lvwPitchLayerSetupClick(nil);
  end;
end;

{ TProgressStatus }

procedure TProgressStatus.close;
begin
  frm.Close;
  frm.free;
end;

procedure TProgressStatus.init;
begin
  frm := TfrmWait.Create(frmMain);

  frm.Show;
  frm.Update;

  frm.prgStatus.Min := 0;
  frm.prgStatus.Max := 100;
  frm.prgStatus.Position := 0;
  frm.prgStatus.Update;

  SetWindowPos(frm.Handle, HWND_TOPMOST, 0, 0, 0, 0, SWP_NoMove or SWP_NoSize);
end;

procedure TProgressStatus.setPosition(lbl: string; c: integer; tot : integer);
var
  p : integer;
begin
  frm.lblStatus.Caption := lbl;
  frm.lblStatus.Update;

  p := trunc(c / tot * 100);
  (*
  frm.prgStatus.Position := p;
  frm.prgStatus.update;
  *)
  Tutil.setProgressBar(frm.prgStatus, p);

  //frm.Show;
  //frm.Update;
  //frm.SetFocus;
end;

procedure TfrmMain.Manual1Click(Sender: TObject);
begin
  exit;
  //Showmessage('This feature is currently not available.');
  SetCurrentDir(gCurDir + '\manual');

  ShellExecute(
    0, 'open',
    PChar('SumatraPDF.exe'),
    pChar('manual.pdf'), nil,
    SW_SHOWNORMAL
  );

  SetCurrentDir(gCurDir);  
end;

procedure TfrmMain.mnuAboutClick(Sender: TObject);
begin
  Showmessage(
    gGlobalOptions.appName + ': ' + gGlobalOptions.appVer + char(13) +
    '' + char(13) +
    '  Programmed by starwindz (starwindz777@hotmail.com)' + char(13) +
    '  Graphic components created by Carling and Francescomanetti82' + char(13) +
    '  New adboards created by SrS, Francescomanetti82 and Insane' + char(13) +
    '  Speedball graphics created by DancingWolf' + char(13) +
    '  Production management by Playaveli'
  );
end;

procedure TfrmMain.drawGrid;
var
  x1, y1, x2, y2 : integer;
  c : TColor;
  i, j : integer;
  pi : integer;
  sum : integer;
begin
  if gDrawGrid = false then exit;
  //if chkGridView.Checked = false then exit;

  c := clBlack;
  With gPitchEncoder.bmpRender.Canvas do begin
    for i := 0 to 42 do begin
      x1 := i * 16; y1 := 0;
      x2 := i * 16; y2 := 55 * 16;
      Pen.Color := c;
      MoveTo(x1, y1);
      LineTo(x2, y2);
    end;

    for i := 0 to 55 do begin
      x1 := 0;       y1 := i * 16;
      x2 := 42 * 16; y2 := i * 16;
      Pen.Color := c;
      MoveTo(x1, y1);
      LineTo(x2, y2);
    end;

    sum := 0;
    for j := 0 to 55 do begin
      for i := 0 to 41 do begin
        x1 := i * 16 + 2; y1 := j * 16;

        if gGlobalOptions.editMode = 0 then begin
          sum := sum + gPitchDatBlkEncoder.pitch_dat_integer[j, i];
        end
        else begin
          sum := sum + gSpriteEncoderAmiga.pitch_matrix_byte[j, i];
        end;
      end;
    end;

    if sum <> 0 then begin
      gPitchEncoder.bmpRender.Canvas.Brush.Style := bsClear;
      gPitchEncoder.bmpRender.Canvas.Font.Name := 'Segoe UI'; // Consolas';
      gPitchEncoder.bmpRender.Canvas.Font.Color := RGB(200, 200, 200);
      gPitchEncoder.bmpRender.Canvas.Font.Height := 12;
      for j := 0 to 55 do begin
        for i := 0 to 41 do begin
          x1 := i * 16 + 2; y1 := j * 16;

          if gGlobalOptions.editMode = 0 then begin
            pi := gPitchDatBlkEncoder.pitch_dat_integer[j, i];
          end
          else begin
            pi := gSpriteEncoderAmiga.pitch_matrix_byte[j, i];
          end;

          if pi < 100 then begin
            gPitchEncoder.bmpRender.Canvas.Font.Height := 12;
          end
          else begin
            gPitchEncoder.bmpRender.Canvas.Font.Height := 10;
          end;
          TextOut(x1, y1, inttostr(pi));

        end;
      end;
    end;
  end;

  if gGlobalOptions.editMode = 0 then begin
    imgPitchPreview.Bitmap.Assign(gPitchEncoder.bmpRender);
  end
  else begin
    imgPitchPreviewAmiga.Bitmap.Assign(gPitchEncoder.bmpRender);
  end;
end;

procedure TfrmMain.openOutputFolderAmiga;
var
  exe, param : string;
  fn : string;
  idx : integer;
  itm : string;
begin
  if DirectoryExists(gCurDir + '\project\' + gProject.projectName + '\amiga-swos\grafs') = False then begin
    ShowMessage('Output folder not created yet: ' + gCurDir + '\project\' + gProject.projectName + '\amiga-swos\grafs');
    exit;
  end;

  exe := gCurDir + '\project\' + gProject.projectName + '\amiga-swos\grafs';
  param := '';
  ShellExecute(Application.Handle,
    nil,
    pChar(exe),
    PChar(param),
    nil,
    SW_NORMAL
  );
end;

procedure TfrmMain.mnuOpenOutputFolderAfterClick(Sender: TObject);
begin
  if mnuOpenOutputFolderAfter.Checked = true then mnuOpenOutputFolderAfter.Checked := false
  else mnuOpenOutputFolderAfter.Checked := true;

  gGlobalOptions.getFromUI;
end;

procedure TfrmMain.mnuMaximizeWindowClick(Sender: TObject);
begin
  if mnuMaximizeWindow.Checked = True then begin
    mnuMaximizeWindow.Checked := False;
    gGlobalOptions.maximizeWindow := 0;
  end
  else begin
    mnuMaximizeWindow.Checked := True;
    gGlobalOptions.maximizeWindow := 1;
  end;
  (*
  if gGlobalOptions.maximizeWindow = 1 then begin
    frmMain.WindowState := wsMaximized;
    frmMain.Update;
  end;
  *)
end;

procedure TfrmMain.mnu1stClick(Sender: TObject);
begin
  mnu1st.Checked := True;
  mnu2nd.Checked := False;
  frmMain.WindowState := wsNormal;

  gGlobalOptions.monitorID := 0;
  centerForm(TForm(frmMain));
  (*
  if gGlobalOptions.maximizeWindow = 1 then begin
    frmMain.WindowState := wsMaximized;
    frmMain.Update;
  end;
  *)
end;

procedure TfrmMain.mnu2ndClick(Sender: TObject);
begin
  mnu1st.Checked := False;
  mnu2nd.Checked := True;
  frmMain.WindowState := wsNormal;

  gGlobalOptions.monitorID := 1;
  centerForm(TForm(frmMain));
  (*
  if gGlobalOptions.maximizeWindow = 1 then begin
    frmMain.WindowState := wsMaximized;
    frmMain.Update;
  end;
  *)
end;

procedure TfrmMain.mnuRandomPitchGeneratorClick(Sender: TObject);
var
  frm : TfrmRandomPitchGenerator;
begin
  //m := TfrmRandomPitchGenerator.Create(frmMain);
  //m.ShowModal;
  //m.Free;
  frmRandomPitchGenerator.ShowModal;

  lvwPitchLayerSetupClick(nil);
end;


procedure TfrmMain.makePitchBmpFiles;
var
  i : integer;
begin
  if gProgramStarted = false then exit;

  Screen.Cursor := crHourGlass;
  gBmpCreation := true;

  gProgessStatus.init;
  for i := 0 to 4 do begin
    gProgessStatus.setPosition('Creating preview images of each pitches...', i+1, 5);
    frmMain.cmbPitchNo.ItemIndex := i;
    frmMain.cmbPitchNoClick(nil);
    //frmMain.btnAdjustColorClick(nil);
  end;
  gBmpCreation := false;
  gProgessStatus.close;

  frmMain.cmbPitchNo.ItemIndex := 0;
  gAdboardsSelectorOnPitch.setup(0, cmbPreviewPitchScaleFactor, imgPitchPreview, shpPitchPreview, timPitchPreview, cmbPitchNo.ItemIndex);
  frmMain.cmbPitchNoClick(nil);
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.btnBrowsePitchesClick(Sender: TObject);
var
  frm : TfrmBrowsePitches;
begin
  frm := TfrmBrowsePitches.Create(frmMain);
  frm.ShowModal;
  frm.free;
  //frmBrowsePitches.ShowModal;

  lvwPitchLayerSetupClick(nil);
end;

procedure TfrmMain.btnAdjustColorClick(Sender: TObject);
begin
  gAdjustObjectShadowColor := True;
  filePLListClick(nil);
  gAdjustObjectShadowColor := False;

  lvwPitchLayerSetupClick(nil);
end;

procedure TfrmMain.Creditsofadboardscreators1Click(Sender: TObject);
begin
  frmCredits.ShowModal;
end;

{ TRandomAdboardPool }

procedure TRandomAdboardPool.close;
begin
  setlength(adboardBmpFiles, 0);
  setlength(adboardPoolSetup, 0);
end;

procedure TRandomAdboardPool.init;
begin
  adboardBmpFilesCnt := 6;
  setlength(adboardBmpFiles, adboardBmpFilesCnt);
  adboardBmpFiles[0] := 'games.bmp';
  adboardBmpFiles[1] := 'games-and-movies-and-etc.bmp';
  adboardBmpFiles[2] := 'games-and-movies-and-etc_II.bmp';
  adboardBmpFiles[3] := 'companies.bmp';
  adboardBmpFiles[4] := 'non-commercial.bmp';
  adboardBmpFiles[5] := 'commercial.bmp';

  makeAdboardPoolSetup;
end;

procedure TRandomAdboardPool.makeAdboardPoolSetup;
var
  k, i, j, m : integer;
  pixels : array[0..288-1, 0..288-1] of integer;
  fn : string;
  bmp : TBitmap;
  row : PByteArray;
  h, w : integer;
  x, y : integer;
  mCnt : integer;
begin
  h := 288;
  w := 288;
  bmp := TBitmap.Create;

  gProgessStatus.init;
  adboardPoolSetupCnt := 0;
  for k := 0 to adboardBmpFilesCnt - 1 do begin
    gProgessStatus.setPosition('Creating pool of random adboards...', k + 1, adboardBmpFilesCnt);

    // get pixels for each .bmp files
    fn := gCurDir + '\engine\adboards\' + adboardBmpFiles[k];
    bmp.LoadFromFile(fn);
    for j := 0 to h - 1 do begin
      for i := 0 to w - 1 do begin
        row := bmp.ScanLine[j];
        pixels[j, i] := row[i];
      end;
    end;

    // make pool
    for j := 0 to 23 do begin
      for i := 0 to 1 do begin
        x := i * 144;
        y := j * 12;

        mCnt := 0;
        for m := 1 to 127 do begin
          if (pixels[y + 1, x] = pixels[y + 1, x + m]) then begin
            inc(mCnt);
          end
          else begin
            mCnt := 0;
            break;
          end;
        end;

        if mCnt <> 127 then begin
          inc(adboardPoolSetupCnt);
          setlength(adboardPoolSetup, adboardPoolSetupCnt);
          adboardPoolSetup[adboardPoolSetupCnt - 1].srcBmpFilename := adboardBmpFiles[k];
          adboardPoolSetup[adboardPoolSetupCnt - 1].srcX := x;
          adboardPoolSetup[adboardPoolSetupCnt - 1].srcY := y;
        end
        else begin
          //showmessage('blank adboard detected: ' + adboardBmpFiles[k] + ' - ' + 'x = ' + inttostr(x) + ', ' + 'y = ' + inttostr(y));
        end;
      end;
    end;

  end;
  gProgessStatus.close;

  bmp.Free;
end;

procedure TfrmMain.timMainTimer(Sender: TObject);
begin
  gRandomAdboardPool := TRandomAdboardPool.Create;
  gRandomAdboardPool.init;
  timMain.enabled := False;

  frmMain.lvwPitchLayerSetupVirtualExit(frmMain.lvwPitchLayerSetupVirtual);

  frmSelectYourProject.ShowModal;
end;

procedure TfrmMain.btnSetAdboardsLayoutClick(Sender: TObject);
begin
  frmAdboardsLayout.ShowModal;
end;

procedure TfrmMain.btnRandomizeCurrentAdboardClick(Sender: TObject);
begin
  if MessageDlg('Are you sure to randomize current adboards?', mtConfirmation, mbOkCancel, 0) = mrOk then begin
    randomizeCurrentAdboards;

    lvwPitchLayerSetupVirtual.ItemIndex := 6;
    lvwPitchLayerSetupVirtual.SetFocus;
    lvwPitchLayerSetupVirtualExit(lvwPitchLayerSetupVirtual);
    lvwPitchLayerSetupVirtualClick(nil);

    //btnAdjustColorClick(nil);
  end;
end;

procedure TfrmMain.makePitchBmpFilesMute(adjustObjectShadowColorFlag: boolean; testPitch : integer);
var
  i, idx, j : integer;
  fn : string;
  bmp : TBitmap;
  c : integer;
  pls : TPitchLayerSetup; 
begin
  if gProgramStarted = false then exit;

  Screen.Cursor := crHourGlass;
  gProject.getFromUI;
  gAdjustObjectShadowColor := adjustObjectShadowColorFlag;
  gProgessStatus.init;

  for i := 0 to 5 do begin
    if testPitch = -1 then begin
      idx := i;
    end
    else begin
      idx := testPitch;
    end;

    gProgessStatus.setPosition('Creating preview images of each pitches...', i+1, 5);

    // get adjust color
    if gAdjustObjectShadowColor = True then begin
      bmp := TBitmap.Create;
      fn := gCurDir + '\engine\component\' + gPitchLayerSetup[idx, 4].folder + '\' + gPitchLayerSetup[idx, 4].subFolder + '\' +
            gPitchLayerSetup[idx, 4].subFolder + '-' + gPitchLayerSetup[idx, 4].selectedFile + '.bmp';

      bmp.LoadFromFile(fn);
      c := bmp.Canvas.Pixels[0, 0];
      gOuterColor.rgbtRed := GetRValue(c);
      gOuterColor.rgbtGreen := GetGValue(c);
      gOuterColor.rgbtBlue := GetBValue(c);
      bmp.Free;

      // gShadowMaker.adjustColor;
      gAdjustedAdboardsShadowColor := gShadowMaker.shadowColor;
    end;

    // create preview pitch .bmp
    gPitchEncoder.reset;
    gPitchEncoder.clear;
    for j := 0 to lvwPitchLayerSetup.Items.count - 1 do begin
      pls := gPitchLayerSetup[idx, j];

      if pls.subFolder = 'shadow' then begin
        gShadowEncoder.drawQuick(gPitchEncoder.bmpRender, pls);
      end
      else begin
        gPitchEncoder.renderMute(idx, j, pls);
      end;

      if j = 3 then begin
        if gProject.enableCornerFlags = 1 then begin
          //gPitchEncoder.putFlags;
        end;
      end;
    end;

    fn := gCurDir + '\output\pitch' + inttostr(i + 1) + '.bmp';
    gPitchEncoder.bmpRender.SaveToFile(fn);
  end;

  gAdjustObjectShadowColor := False;
  gProgessStatus.close; 
  Screen.Cursor := crDefault; 
end;

procedure TPitchEncoder.renderMute(pIdx, lIdx: integer;
  pls: TPitchLayerSetup);
var
  i, j : integer;
  bmp : TBitmap;
  fn : string;
  c : TRGBTriple;
begin
  // load layer .bmp file
  fn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + pls.selectedFile + '.bmp';
  if FileExists(fn) = False then begin
    ShowMessage('File not found: ' + fn); 
    gAdjustObjectShadowColor := False;
    exit;
  end;
  bmp := TBitmap.Create;
  bmp.LoadFromFile(fn);

  if bmp.Width = 672 then begin
    // Adjust object shadow color (outer-1, adboards*, benches, bench-staffs, crowd, staffs-top, staffs-bottom)
    // - Change color to (0, 0) pixel color of outer-1 layer
    if gAdjustObjectShadowColor = True then begin
      if gShadowMaker.layerCheckForAdjustColor(pls) = True then begin
        gShadowMaker.setup(pls);
        gShadowMaker.load;

        gShadowMaker.adjustColor;
        gShadowMaker.setup(pls);
        gShadowMaker.saveMute(pIdx, lIdx, false);
        pls := gShadowMaker.pitchLayerSetup;
        fn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + pls.selectedFile + '.bmp';
        bmp.LoadFromFile(fn);
      end;
     
      // change shadow color of adboards
      if pos('adboards-', pls.subFolder) > 0 then begin
        gAdboardEncoder.setup(pls);
        gAdboardEncoder.load;
        gAdboardEncoder.draw;
        gAdboardEncoder.save;
      end;
    end;

    if gShadowMaker.layerCheck(pls) = True then begin
      gShadowMaker.setup(pls);
      gShadowMaker.load;
      gShadowMaker.replaceShadowColorInBitmap(bmp, gShadowMaker.shadowColor);
    end; 

    // for `field\crowd`
    if pls.subFolder = 'crowd' then begin
      BitBlt(bmpRender.Canvas.Handle, 0, 0, 672, 16, bmp.Canvas.Handle, 0, 0, SRCCOPY);
      TransparentBlt(bmpRender.Canvas.Handle, 0, 16, 672, 880-16, bmp.Canvas.Handle, 0, 16, 672, 880-16, RGB(112, 144, 0));
    end
    else begin
      // fill rect for full scale style layers
      if (pls.subFolder = 'pattern-1') or (pls.subFolder = 'pattern-2') or (pls.subFolder = 'pattern-3') or
         (pls.subFolder = 'outer-1') or (pls.subFolder = 'outer-2') then begin
         //c.rgbtRed := 112; c.rgbtGreen := 144; c.rgbtBlue := 0;
         //gAdboardEncoder.drawFillRect(bmp, 0, 16*1, 672, 16*4, c);
      end;
      TransparentBlt(bmpRender.Canvas.Handle, 0, 0, 672, 880, bmp.Canvas.Handle, 0, 0, 672, 880, RGB(112, 144, 0));
    end;
  end
  // for `background\pattern-1`
  else if bmp.Width = 96 then begin
    for j := 0 to 8 do begin
      for i := 0 to 6 do begin
        TransparentBlt(bmpRender.Canvas.Handle, 0 + i * 96, 16*4 + j * 96, 96, 96, bmp.Canvas.Handle, 0, 0, 96, 96, RGB(112, 144, 0));
      end;
    end;
  end
  else begin
    for j := 0 to 13 do begin
      for i := 0 to 10 do begin
        TransparentBlt(bmpRender.Canvas.Handle, 0 + i * 64, 16*4 + j * 64, 64, 64, bmp.Canvas.Handle, 0, 0, 64, 64, RGB(112, 144, 0));
      end;
    end;
  end;

  bmp.Free;
end;

procedure TfrmMain.filePLListDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
begin
  (*
  filePLList.Canvas.Brush.Color := clAqua;
  filePLList.Canvas.FillRect(Rect);

  filePLList.Canvas.Font.Color := clRed;
  filePLList.Canvas.TextOut(Rect.Left, Rect.Top, filePLList.Items[Index]);
  *)
end;

procedure TfrmMain.deleteAdboardLayerFiles(pjtName : string);
var
  i, j : integer;
  dm, dm0 : string;
  p : integer;
  fnHeader : string;
  selected, selectedTail : string;
  pName : string;
  src, tar : string;
begin
  sProject.setProjectName(pjtName);
  sProject.load;

  for j := 0 to MAX_PITCH - 1 do begin
    for i := 0 to sProject.pitchLayerFilesCnt - 1 do begin
      selected := sProject.pitchLayerFiles[j, i];
      p := pos('-auto', selected);
      if (p > 0) then begin
        fnHeader :=
          'engine\component\' +
          gPitchLayerSetup[j, i].folder + '\' +
          gPitchLayerSetup[j, i].subFolder + '\' +
          gPitchLayerSetup[j, i].subFolder;

        src := gCurDir + '\' + fnHeader + '-' + selected + '.bmp';
        DeleteFile(pchar(src));
        src := gCurDir + '\' + fnHeader + '-' + selected + '.ads';
        DeleteFile(pchar(src));
      end;
    end;
  end;
end;

procedure TfrmMain.syncAdboardLayerFiles(pjtName : string);
var
  i, j : integer;
  dm, dm0 : string;
  p : integer;
  fnHeader : string;
  selected, selectedTail : string;
  pName : string;
  src, tar : string;
begin
  sProject.setProjectName(pjtName);
  sProject.load;

  for j := 0 to MAX_PITCH - 1 do begin
    for i := 0 to sProject.pitchLayerFilesCnt - 1 do begin
      selected := sProject.pitchLayerFiles[j, i];

      p := pos('-auto', selected);
      if (p > 0) then begin
        pName := copy(selected, 1, length(selected) - (7 + 5));
        selectedTail := copy(selected, p - 6, length(selected) - (p - 6) + 1);
        if (pjtName <> pName) then begin
          fnHeader :=
            'engine\component\' +
            gPitchLayerSetup[j, i].folder + '\' +
            gPitchLayerSetup[j, i].subFolder + '\' +
            gPitchLayerSetup[j, i].subFolder;

          src := gCurDir + '\' + fnHeader + '-' + selected + '.bmp';
          tar := gCurDir + '\' + fnHeader + '-' + pjtName + '-' + selectedTail + '.bmp';
          CopyFile(pchar(src), pchar(tar), false);

          src := gCurDir + '\' + fnHeader + '-' + selected + '.ads';
          tar := gCurDir + '\' + fnHeader + '-' + pjtName + '-' + selectedTail + '.ads';
          CopyFile(pchar(src), pchar(tar), false);

          sProject.pitchLayerFiles[j, i] := pjtName + '-' + selectedTail;
        end;
      end;
    end;
  end;

  // added part
  for i := 0 to sProject.spriteSheetFilesCnt - 1 do begin
    selected := sProject.spriteSheetFiles[i];
    p := pos('-auto', selected);

    if (p > 0) then begin
      pName := copy(selected, 1, p - 1);
      if (pjtName <> pName) then begin
        fnHeader :=
          gCurDir + '\' +
          'engine\sprite-sheet\' +
          gSpriteSheetSetup[i].folderName + '\' +
          gSpriteSheetSetup[i].fileName + '\' +
          gSpriteSheetSetup[i].fileName;

          src := fnHeader + '-' + selected + '.bmp';
          tar := fnHeader + '-' + pjtName + '-auto.bmp';
          CopyFile(pchar(src), pchar(tar), false);

          sProject.spriteSheetFiles[i] := pjtName + '-auto';
      end;
    end;
  end;

  sProject.save;
end;

{ TCrowdMaker }

procedure TCrowdMaker.make;
var
  pls : TPitchLayerSetup;
  fn : string;
  bmpSrc, bmpSrc2, bmpTar : TBitmap;

  i, j, k : integer;
  arrIdx : integer;
  row, col : integer;
  stairPos : array[0..5] of integer;
  st : integer;
  colSt, colEn, colGap : integer;
  vipGap : integer;
begin
  // create bitmap
  bmpSrc  := TBitmap.Create;
  bmpSrc2 := TBitmap.Create;
  bmpTar  := TBitmap.Create;

  // load base .bmp
  fn := gCurDir + '\engine\crowd\base.bmp';
  bmpTar.LoadFromFile(fn);

  // load spritesheet .bmp
  fn := gCurDir + '\engine\crowd\spritesheet.bmp';
  bmpSrc.LoadFromFile(fn);

  // bitblt functions : begin
  // -- sprite array
  BitBlt(bmpTar.Canvas.Handle, 0, 0, 672 - 16, 16, bmpSrc.Canvas.Handle, 0, 16 * commonSetup.crowdSprite, SRCCOPY);

  // -- set width of crowd span
  if frmCrowdCreator.cmbCrowdSideStandType.Text <> 'blank' then begin
    colSt := 0;   colEn := 31;   colGap := 5;
  end
  else begin
    colSt := 0;   colEn := 41;   colGap := 0;
    for i := 0 to frmCrowdCreator.cmbCommonFense.Items.Count - 1 do begin
      if frmCrowdCreator.cmbCommonFense.Items[i] = 'blank' then begin
        frmCrowdCreator.cmbCommonFense.ItemIndex := i;
        break;
      end;
    end;
  end;

  // -- top crowd
  // ---- 1st ~ 3rd row crowd
  for j := 1 to commonSetup.stageNum + 3 do begin
    for i := colSt to colEn do begin
      if j mod 2 = 1 then begin
        if i mod 2 = 1 then arrIdx := 4 else arrIdx := 2;
      end
      else begin
        if i mod 2 = 1 then arrIdx := 8 else arrIdx := 6;
      end;
      row := j;  col := colGap + i;
      blt(bmpTar, bmpSrc, row, col, arrIdx);
    end;
  end;

  // ---- stairs
  //topSetup.stairNum := strtoint(frmCrowdCreator.cmbCrowdTopStairNum.Text) - 2;
  if topSetup.stairNum + 2 = 2 then begin
    stairPos[0] := 12; stairPos[1] := 29;
  end
  else if topSetup.stairNum + 2 = 3 then begin
    stairPos[0] := 12; stairPos[1] := 29;  stairPos[2] := 20;
  end
  else if topSetup.stairNum + 2 = 4 then begin
    stairPos[0] := 10; stairPos[1] := 17;  stairPos[2] := 24;  stairPos[3] := 31;
  end;
  (*
  else if topSetup.stairNum + 2 = 6 then begin
    stairPos[0] := 10; stairPos[1] := 17;  stairPos[2] := 24;  stairPos[3] := 31;
    stairPos[4] := 31; stairPos[5] := 31;
  end;
  *)
  for k := 0 to topSetup.stairNum + 2 - 1 do begin
    for j := 1 to commonSetup.stageNum + 3 do begin
      if j mod 2 = 1 then
        arrIdx := 10
      else
        arrIdx := 12;
      row := j;  col := stairPos[k];
      blt(bmpTar, bmpSrc, row, col, arrIdx);
    end;
  end;

  // ---- vip stage
  row := 0;
  if topSetup.vipStage = 1 then begin
    row := 1;
  end
  else if topSetup.vipStage = 2 then begin
    row := 3;
  end;
  if frmCrowdCreator.cmbCrowdSideStandType.Text <> 'blank' then begin
    vipGap := 0;
  end
  else begin
    vipGap := 4;
  end;

  if row <> 0 then
    TransparentBlt(bmpTar.Canvas.Handle, 0, 16 * row, 672, 16, bmpSrc.Canvas.Handle, 0, 16 * (12 + vipGap + topSetup.stairNum), 672, 16, RGB(112, 144, 0));

  // ---- lower panel
  for i := colSt to colEn do begin
    row := commonSetup.stageNum + 3 + 1;
    col := colGap + i;
    BitBlt(bmpTar.Canvas.Handle, 16 * col, 16 * row, 16, 16, bmpSrc.Canvas.Handle, 0, 16 * (topSetup.lowerPanel + 20), SRCCOPY);
  end;

  // ---- crowd stand shadow (top)
  if frmCrowdCreator.cmbCrowdSideStandType.Text <> 'blank' then begin
    fn := gCurDir + '\engine\crowd\stand-shadow\' + inttostr(commonSetup.stageNum) + '.bmp';
    bmpSrc2.LoadFromFile(fn);
    TransparentBlt(bmpTar.Canvas.Handle, 0, 0, 672, 16 * 7, bmpSrc2.Canvas.Handle, 0, 0, 672, 16 * 7, RGB(112, 144, 0));
  end;

  // ---- fense (top)
  if frmCrowdCreator.cmbCrowdSideStandType.Text <> 'blank' then begin
    fn := gCurDir + '\engine\crowd\fense\' +   frmCrowdCreator.cmbCommonFense.Items[commonSetup.fense] + '.bmp';
    bmpSrc2.LoadFromFile(fn);
    TransparentBlt(bmpTar.Canvas.Handle, 0, 0, 672, 16 * 7, bmpSrc2.Canvas.Handle, 0, 0, 672, 16 * 7, RGB(112, 144, 0));
  end;

  // -- side crowd
  // ---- stand
  // ---- fense (top)
  //fn := gCurDir + '\engine\crowd\side\' + inttostr(sideSetup.standType) + '.bmp';
  fn := gCurDir + '\engine\crowd\side\' +  frmCrowdCreator.cmbCrowdSideStandType.Items[sideSetup.standType] + '.bmp';
  bmpSrc2.LoadFromFile(fn);
  TransparentBlt(bmpTar.Canvas.Handle, 0, 0, 672, 880, bmpSrc2.Canvas.Handle, 0, 0, 672, 880, RGB(112, 144, 0));


  // -- bottom crowd
  // ---- 1st ~ 4th row crowd
  if commonSetup.stageNum + 3 = 3 then
    st := 51
  else
    st := 50;

  for j := 1 to commonSetup.stageNum + 3 + 1 do begin
    for i := colSt to colEn do begin
      if commonSetup.stageNum + 3 = 3 then begin
        if      j = 1 then begin
          if i mod 2 = 1 then arrIdx := 25 else arrIdx := 23;
        end
        else if j = 2 then begin
          if i mod 2 = 1 then arrIdx := 29 else arrIdx := 27;
        end
        else if j = 3 then begin
          if i mod 2 = 1 then arrIdx := 33 else arrIdx := 31;
        end
        else if j = 4 then begin
          if i mod 2 = 1 then arrIdx := 29 else arrIdx := 27;
        end;
      end
      else begin
        if      j = 1 then begin
          if i mod 2 = 1 then arrIdx := 25 else arrIdx := 23;
        end
        else if j = 2 then begin
          if i mod 2 = 1 then arrIdx := 29 else arrIdx := 27;
        end
        else if j = 3 then begin
          if i mod 2 = 1 then arrIdx := 29 else arrIdx := 27;
        end
        else if j = 4 then begin
          if i mod 2 = 1 then arrIdx := 33 else arrIdx := 31;
        end
        else if j = 5 then begin
          if i mod 2 = 1 then arrIdx := 29 else arrIdx := 27;
        end;
      end;
      row := st + j - 1;  col := colGap + i;
      blt(bmpTar, bmpSrc, row, col, arrIdx);
    end;
  end;

  // ---- stairs
  if bottomSetup.stairNum + 2 = 2 then begin
    stairPos[0] := 12; stairPos[1] := 29;
  end
  else if bottomSetup.stairNum + 2 = 3 then begin
    stairPos[0] := 12; stairPos[1] := 29;  stairPos[2] := 20;
  end
  else if bottomSetup.stairNum + 2 = 4 then begin
    stairPos[0] := 10; stairPos[1] := 17;  stairPos[2] := 24;  stairPos[3] := 31;
  end;
  for k := 0 to bottomSetup.stairNum + 2 - 1 do begin
    for j := 1 to commonSetup.stageNum + 4 do begin
      if commonSetup.stageNum + 3 = 3 then begin
        if      j = 1 then
          arrIdx := 41
        else if j = 2 then
          arrIdx := 35
        else if j = 3 then
          arrIdx := 37
        else
          arrIdx := 37
      end
      else begin
        if      j = 1 then
          arrIdx := 41
        else if j = 2 then
          arrIdx := 35
        else if j = 3 then
          arrIdx := 35
        else if j = 4 then
          arrIdx := 37
        else
          arrIdx := 37
      end;
      row := st + j - 1;  col := stairPos[k];
      blt(bmpTar, bmpSrc, row, col, arrIdx);
    end;
  end;

  // ---- crowd stand shadow (bottom)
  if frmCrowdCreator.cmbCrowdSideStandType.Text <> 'blank' then begin
    fn := gCurDir + '\engine\crowd\stand-shadow\' + inttostr(commonSetup.stageNum) + '.bmp';
    bmpSrc2.LoadFromFile(fn);
    TransparentBlt(bmpTar.Canvas.Handle, 0, 16 * 48, 672, 16 * 7, bmpSrc2.Canvas.Handle, 0, 16 * 48, 672, 16 * 7, RGB(112, 144, 0));
  end;

  // ---- fense (bottom)
  if frmCrowdCreator.cmbCrowdSideStandType.Text <> 'blank' then begin
    fn := gCurDir + '\engine\crowd\fense\' +   frmCrowdCreator.cmbCommonFense.Items[commonSetup.fense] + '.bmp';
    bmpSrc2.LoadFromFile(fn);
    TransparentBlt(bmpTar.Canvas.Handle, 0, 16 * 48, 672, 16 * 7, bmpSrc2.Canvas.Handle, 0, 16 * 48, 672, 16 * 7, RGB(112, 144, 0));
  end;

  // bitblt functions : end


  // save to final layer .bmp
  pls := pitchLayerSetup;
  fn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' +
        pls.subFolder + '-' + pls.selectedFile + '.bmp';
  bmpTar.SaveToFile(fn);

  // free bitmap
  bmpSrc.free;
  bmpSrc2.free;
  bmpTar.free;
end;

procedure TCrowdMaker.initData;
var
  i : integer;
begin
  // common
  commonSetup.stageNum := 0;
  commonSetup.crowdSprite := 0;
  commonSetup.fense := 0;

  // top
  topSetup.stairNum := 2;
  topSetup.vipStage := -1;
  topSetup.lowerPanel := 0;
  topSetup.adboardsEnabled := 0;

  topSetup.adboardSetups[0].srcBmpFilename := 'swos.bmp';
  topSetup.adboardSetups[0].srcX           := 0;
  topSetup.adboardSetups[0].srcY           := 0;
  topSetup.adboardSetups[0].tarX           := 104;
  topSetup.adboardSetups[0].tarY           := 65;
  topSetup.adboardSetups[0].offsetX        := 0;
  topSetup.adboardSetups[0].offsetY        := 0;
  topSetup.adboardSetups[0].textColor        := 0;
  topSetup.adboardSetups[0].backgroundColor  := 0;
  topSetup.adboardSetups[0].upperBorderColor := 5;
  topSetup.adboardSetups[0].lowerBorderColor := 2;
  topSetup.adboardSetups[0].shadowColor      := 1;

  topSetup.adboardSetups[1].srcBmpFilename := 'swos.bmp';
  topSetup.adboardSetups[1].srcX           := 0;
  topSetup.adboardSetups[1].srcY           := 0;
  topSetup.adboardSetups[1].tarX           := 440 - 3;
  topSetup.adboardSetups[1].tarY           := 65;
  topSetup.adboardSetups[1].offsetX        := 0;
  topSetup.adboardSetups[1].offsetY        := 0;
  topSetup.adboardSetups[1].textColor        := 0;
  topSetup.adboardSetups[1].backgroundColor  := 0;
  topSetup.adboardSetups[1].upperBorderColor := 5;
  topSetup.adboardSetups[1].lowerBorderColor := 2;
  topSetup.adboardSetups[1].shadowColor      := 1;

  topSetup.adboardSetups[2].srcBmpFilename := 'swos.bmp';
  topSetup.adboardSetups[2].srcX           := 0;
  topSetup.adboardSetups[2].srcY           := 18;
  topSetup.adboardSetups[2].tarX           := 272;
  topSetup.adboardSetups[2].tarY           := 65;
  topSetup.adboardSetups[2].offsetX        := 0;
  topSetup.adboardSetups[2].offsetY        := 0;
  topSetup.adboardSetups[2].textColor        := 0;
  topSetup.adboardSetups[2].backgroundColor  := 0;
  topSetup.adboardSetups[2].upperBorderColor := 5;
  topSetup.adboardSetups[2].lowerBorderColor := 2;
  topSetup.adboardSetups[2].shadowColor      := 1;

  // bottom
  bottomSetup.stairNum := 2;

  // side
  sideSetup.standType := 0;
end;

procedure TCrowdMaker.load;
var
  fn : string;
  pls : TPitchLayerSetup;
  fp : textfile;
  dm : string;
  i : integer;
begin
  pls := pitchLayerSetup;

  // file load
  fn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' +
        pls.subFolder + '-' + pls.selectedFile + '.crs';
  if FileExists(fn) = false then begin
    initData;
    save;
  end
  else begin
    assignfile(fp, fn);
    reset(fp);

    // common
    readln(fp, dm);  commonSetup.stageNum := strtoint(dm);
    readln(fp, dm);  commonSetup.crowdSprite := strtoint(dm);
    readln(fp, dm);  commonSetup.fense := strtoint(dm);

    // top
    readln(fp, dm);  topSetup.stairNum := strtoint(dm);
    readln(fp, dm);  topSetup.vipStage := strtoint(dm);
    readln(fp, dm);  topSetup.lowerPanel := strtoint(dm);
    readln(fp, dm);  topSetup.adboardsEnabled := strtoint(dm);
    for i := 0 to 2 do begin
      readln(fp, dm); topSetup.adboardSetups[i].srcBmpFilename := dm;
      readln(fp, dm); topSetup.adboardSetups[i].srcX := strtoint(dm);
      readln(fp, dm); topSetup.adboardSetups[i].srcY := strtoint(dm);
      readln(fp, dm); topSetup.adboardSetups[i].tarX := strtoint(dm);
      readln(fp, dm); topSetup.adboardSetups[i].tarY := strtoint(dm);
      readln(fp, dm); topSetup.adboardSetups[i].offsetX := strtoint(dm);
      readln(fp, dm); topSetup.adboardSetups[i].offsetY := strtoint(dm);

      readln(fp, dm); topSetup.adboardSetups[i].textColor := strtoint(dm);
      readln(fp, dm); topSetup.adboardSetups[i].backgroundColor := strtoint(dm);
      readln(fp, dm); topSetup.adboardSetups[i].upperBorderColor := strtoint(dm);
      readln(fp, dm); topSetup.adboardSetups[i].lowerBorderColor := strtoint(dm);
      readln(fp, dm); topSetup.adboardSetups[i].shadowColor := strtoint(dm)
    end;

    // bottom
    readln(fp, dm);   bottomSetup.stairNum := strtoint(dm);

    // side
    readln(fp, dm);   sideSetup.standType := strtoint(dm);

    closefile(fp);
  end;
end;

procedure TCrowdMaker.save;
var
  fn : string;
  pls : TPitchLayerSetup;
  fp : textfile;
  i : integer;
  dm : string;
begin
  // save
  pls := pitchLayerSetup;

  fn := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder + '\' +
        pls.subFolder + '-' + pls.selectedFile + '.crs';
  assignfile(fp, fn);
  rewrite(fp);

  // common
  dm := inttostr(commonSetup.stageNum);     writeln(fp, dm);
  dm := inttostr(commonSetup.crowdSprite);  writeln(fp, dm);
  dm := inttostr(commonSetup.fense);        writeln(fp, dm);

  // top
  dm := inttostr(topSetup.stairNum);        writeln(fp, dm);
  dm := inttostr(topSetup.vipStage);        writeln(fp, dm);
  dm := inttostr(topSetup.lowerPanel);      writeln(fp, dm);
  dm := inttostr(topSetup.adboardsEnabled); writeln(fp, dm);
  for i := 0 to 2 do begin
    topSetup.adboardSetups[i].textColor       := 0;
    topSetup.adboardSetups[i].backgroundColor := 0;
    topSetup.adboardSetups[i].shadowColor     := 0;

    if i = 0 then begin
      topSetup.adboardSetups[i].tarX := 104;
      topSetup.adboardSetups[i].tarY := 65;
    end
    else if i = 1 then begin
      topSetup.adboardSetups[i].tarX := 440 - 3;
      topSetup.adboardSetups[i].tarY := 65;
    end
    else begin
      topSetup.adboardSetups[i].tarX := 272;
      topSetup.adboardSetups[i].tarY := 65;
    end;

    topSetup.adboardSetups[i].offsetX         := 0;
    topSetup.adboardSetups[i].offsetY         := 0;

    dm := topSetup.adboardSetups[i].srcBmpFilename;     writeln(fp, dm);
    dm := inttostr(topSetup.adboardSetups[i].srcX);     writeln(fp, dm);
    dm := inttostr(topSetup.adboardSetups[i].srcY);     writeln(fp, dm);
    dm := inttostr(topSetup.adboardSetups[i].tarX);     writeln(fp, dm);
    dm := inttostr(topSetup.adboardSetups[i].tarY);     writeln(fp, dm);
    dm := inttostr(topSetup.adboardSetups[i].offsetX);  writeln(fp, dm);
    dm := inttostr(topSetup.adboardSetups[i].offsetY);  writeln(fp, dm);

    dm := inttostr(topSetup.adboardSetups[i].textColor);         writeln(fp, dm);
    dm := inttostr(topSetup.adboardSetups[i].backgroundColor);   writeln(fp, dm);
    dm := inttostr(topSetup.adboardSetups[i].upperBorderColor);  writeln(fp, dm);
    dm := inttostr(topSetup.adboardSetups[i].lowerBorderColor);  writeln(fp, dm);
    dm := inttostr(topSetup.adboardSetups[i].shadowColor);       writeln(fp, dm);
  end;

  // bottom
  dm := inttostr(bottomSetup.stairNum);        writeln(fp, dm);

  // side
  dm := inttostr(sideSetup.standType);         writeln(fp, dm);

  closefile(fp);
end;

procedure TCrowdMaker.getFromUI;
begin
  with frmCrowdCreator do begin
    // common
    commonSetup.stageNum    := cmbCommonStageNum.ItemIndex;
    commonSetup.crowdSprite := cmbCommonCrowdSprite.ItemIndex;
    commonSetup.fense       := cmbCommonFense.ItemIndex;

    // top
    topSetup.stairNum        := cmbCrowdTopStairNum.ItemIndex;
    topSetup.vipStage        := cmbCrowdTopVIPStage.ItemIndex;
    topSetup.lowerPanel      := cmbCrowdTopLowerPanel.ItemIndex;
    topSetup.adboardsEnabled := cmbCrowdTopAdboardsEnabled.ItemIndex;

    topSetup.adboardSetups[0].upperBorderColor := cmbAdboardSetupUpperBorderColorLeft.ItemIndex;
    topSetup.adboardSetups[0].lowerBorderColor := cmbAdboardSetupLowerBorderColorLeft.ItemIndex;

    topSetup.adboardSetups[1].upperBorderColor := cmbAdboardSetupUpperBorderColorRight.ItemIndex;
    topSetup.adboardSetups[1].lowerBorderColor := cmbAdboardSetupLowerBorderColorRight.ItemIndex;

    topSetup.adboardSetups[2].upperBorderColor := cmbAdboardSetupUpperBorderColorCenter.ItemIndex;
    topSetup.adboardSetups[2].lowerBorderColor := cmbAdboardSetupLowerBorderColorCenter.ItemIndex;

    // bottom
    bottomSetup.stairNum     := cmbCrowdBottomStairNum.ItemIndex;

    // side
    sideSetup.standType      := cmbCrowdSideStandType.ItemIndex; 
  end;
end;

procedure TCrowdMaker.blt(bmpTar, bmpSrc: TBitmap; row, col,
  arrIdx: integer);
begin
  BitBlt(
    bmpTar.Canvas.Handle,
    16 * col, 16 * row,     16, 16,
    bmpSrc.Canvas.Handle,
    16 * arrIdx,  16 * commonSetup.crowdSprite,
    SRCCOPY
  );
end;

{ TVirtualTabControl }

procedure TVirtualTabControl.close;
begin
  gVirtualTabControl.Free;
end;

procedure TVirtualTabControl.init(frm: TForm; p0, p1, p2, p3, p4,
  p5: TPanel);
var
  i : integer;
begin
  for i := 0 to 5 do begin
    tabs[i] := TPanel.Create(frm);
  end;

  tabs[0] := p0;
  tabs[1] := p1;
  tabs[2] := p2;
  tabs[3] := p3;
  tabs[4] := p4;
  tabs[5] := p5;
end;

procedure TVirtualTabControl.selectTab(p: integer);
var
  i, b, f : integer;
begin
  f := clLtGray;;
  b := clWhite;

  for i := 0 to 5 do begin
    tabs[i].Color := b;
    tabs[i].Font.Style := [];
    tabs[i].Font.Size := 9;
    tabs[i].Font.Color := clGray;
    tabs[i].BevelOuter := bvNone;
    tabs[i].Update;
  end;
  tabs[p].Color := f;
  tabs[p].Font.Style := [fsBold];
  tabs[p].Font.Size := 11;
  tabs[p].Font.Color := clBlack;
  tabs[p].BevelOuter := bvRaised;
  tabs[p].Update;

  if gProgramStarted then
    gNote.save;

  frmMain.cmbPitchNo.ItemIndex := p;
  frmMain.lvwPitchLayerSetup.Repaint;
  frmMain.lvwPitchLayerSetupClick(nil);

  frmMain.lvwPitchLayerSetupVirtual.Repaint;
  frmMain.lvwPitchLayerSetupVirtualExit(nil);
end;

procedure TfrmMain.panPitch1Click(Sender: TObject);
begin
  gVirtualTabControl.selectTab(0);
end;

procedure TfrmMain.panPitch2Click(Sender: TObject);
begin
  gVirtualTabControl.selectTab(1);
end;

procedure TfrmMain.panPitch3Click(Sender: TObject);
begin
  gVirtualTabControl.selectTab(2);
end;

procedure TfrmMain.panPitch4Click(Sender: TObject);
begin
  gVirtualTabControl.selectTab(3);
end;

procedure TfrmMain.panPitch5Click(Sender: TObject);
begin
  gVirtualTabControl.selectTab(4);
end;

procedure TfrmMain.panPitch6Click(Sender: TObject);
begin
  gVirtualTabControl.selectTab(5);
end;

procedure TVirtualTabControl.setVisible(f: boolean);
var
  i : integer;
begin
  for i := 0 to 5 do begin
    tabs[i].Visible := f;
  end;
  frmMain.btnBrowse2.Visible := f;
end;

procedure TfrmMain.tabSpritesShow(Sender: TObject);
begin
  gVirtualTabControl.setVisible(False);
end;

procedure TfrmMain.tabPitchesShow(Sender: TObject);
begin
  gVirtualTabControl.setVisible(True);
end;

procedure TfrmMain.chkEnableRevolvingAdboardsClick(Sender: TObject);
begin
  if chkEnableRevolvingAdboards.Checked then begin
    btnRevAdsSetup.Enabled := True;
    activateRevAdboardsAnimation(True);
  end
  else begin
    btnRevAdsSetup.Enabled := False;
    activateRevAdboardsAnimation(False);

    if gProgramStarted then begin
      lvwPitchLayerSetup.ItemIndex := 6;
      lvwPitchLayerSetupClick(nil);
    end;
  end;
end;

procedure TfrmMain.btnRevAdsSetupClick(Sender: TObject);
begin
  if MessageDlg('Are you sure to setup revolving adboards?', mtConfirmation, mbOkCancel, 0) = mrOk then begin
    lvwPitchLayerSetup.ItemIndex := 6;
    lvwPitchLayerSetupClick(nil);

    gProject.getFromUI;
    gPitchDatBlkEncoder.enableRevolvingAdboards;

    selectComponent(6);

    gCurrentSpriteSheetSetup := getSpriteSheetSetup(lvwSpriteSheetSetup, 13);
    frmSetAdboards.ShowModal;

    if gDlgRetStatus = 'OK' then begin
      gPitchDatBlkEncoder.createRevolvingAdboardsLayerFile;
      lvwPitchLayerSetupClick(nil);
    end;
    activateRevAdboardsAnimation(True);
  end;
end;

(*
procedure TfrmMain.timAnimationTimer(Sender: TObject);
begin
  inc(gPos);
  if gPos > 12*5 then gPos := 0;

  if (gPos >= 0)  and (gPos <= 6) then revolveAdboards(imgAdboard1, 112, gPos);
  if (gPos >= 0)  and (gPos <= 6) then revolveAdboards(imgAdboard2, 272, gPos);
  if (gPos >= 0)  and (gPos <= 6) then revolveAdboards(imgAdboard3, 432, gPos);

  if (gPos >= 24) and (gPos <= 30) then revolveAdboards(imgAdboard1, 112, gPos - 18);
  if (gPos >= 24) and (gPos <= 30) then revolveAdboards(imgAdboard2, 272, gPos - 18);
  if (gPos >= 24) and (gPos <= 30) then revolveAdboards(imgAdboard3, 432, gPos - 18);
end;

procedure TfrmMain.revolveAdboards(src_img: TImage; gap, step: integer);
begin
  if cmbPitchNo.ItemIndex = 5 then exit;
  BitBlt(
    imgPitchPreview.Bitmap.Canvas.Handle, gap, 90, 128, 6, src_img.Canvas.Handle, 0, 0 + step, SRCCOPY
  );
  imgPitchPreview.Refresh;
end;
*)

procedure TfrmMain.timAnimationTimer(Sender: TObject);
begin
  inc(gPos);
  if gPos > 12*5 then gPos := 0;

  if (gPos >= 0)  and (gPos <= 6) then revolveAdboards(imgAdboard1, 112, gPos);
  if (gPos >= 0)  and (gPos <= 6) then revolveAdboards(imgAdboard2, 272, gPos);
  if (gPos >= 0)  and (gPos <= 6) then revolveAdboards(imgAdboard3, 432, gPos);

  if (gPos >= 24) and (gPos <= 30) then revolveAdboards(imgAdboard1, 112, gPos - 18);
  if (gPos >= 24) and (gPos <= 30) then revolveAdboards(imgAdboard2, 272, gPos - 18);
  if (gPos >= 24) and (gPos <= 30) then revolveAdboards(imgAdboard3, 432, gPos - 18);

  imgPitchPreview.Bitmap.Assign(gPitchEncoder.bmpRender);
  imgPitchPreview.Refresh;
end;

procedure TfrmMain.timAutoPitch1ButtonTimer(Sender: TObject);
begin
  panPitch1Click(nil);
  timAutoPitch1Button.Enabled := False;
end;

procedure TfrmMain.revolveAdboards(src_img: TImage; gap, step: integer);
var
  c, r, g, b : integer;
begin
  if cmbPitchNo.ItemIndex = 5 then exit;

  c := src_img.Canvas.Pixels[0, 0 + step];
  r := GetRValue(c);
  g := GetGValue(c);
  b := GetBValue(c);
  if (r = 112) and (g = 144) and (b = 0) then begin
    exit;
  end;

  BitBlt(
    gPitchEncoder.bmpRender.Canvas.Handle, gap, 90, 128, 6, src_img.Canvas.Handle, 0, 0 + step, SRCCOPY
  );
end;

procedure TfrmMain.loadSelectedAdboardsInfo;
var
  fn : string;
  fp : textfile;
  i : integer;
  dm : string;
begin
  fn := gCurDir + '\engine\sprite-sheet\' + gCurrentSpriteSheetSetup.folderName + '\' + gCurrentSpriteSheetSetup.fileName + '\' +
    gCurrentSpriteSheetSetup.fileName + '-'  + gCurrentSpriteSheetSetup.selectedFile + '.rev';

  if FileExists(fn) = False then begin
    for i := 0 to 2 do begin
      gSelectedAdboards[i].srcBmpFilename := 'swos.bmp';
      gSelectedAdboards[i].srcX := 0;
      gSelectedAdboards[i].srcY := 0;
    end;
    saveSelectedAdboardsInfo;
    exit;
  end;

  assignfile(fp, fn);
  reset(fp);

  for i := 0 to 2 do begin
    readln(fp, dm);
    gSelectedAdboards[i].srcBmpFilename := dm;
    readln(fp, dm);
    gSelectedAdboards[i].srcX := strtoint(dm);
    readln(fp, dm);
    gSelectedAdboards[i].srcY := strtoint(dm);
  end;

  closefile(fp);
end;

procedure TfrmMain.saveSelectedAdboardsInfo;
var
  fn : string;
  fp : textfile;
  i : integer;
  dm : string;
begin
  fn := gCurDir + '\engine\sprite-sheet\' + gCurrentSpriteSheetSetup.folderName + '\' + gCurrentSpriteSheetSetup.fileName + '\' +
    gCurrentSpriteSheetSetup.fileName + '-'  + gCurrentSpriteSheetSetup.selectedFile + '.rev';
  assignfile(fp, fn);
  rewrite(fp);

  for i := 0 to 2 do begin
    dm := gSelectedAdboards[i].srcBmpFilename;
    writeln(fp, dm);
    dm := inttostr(gSelectedAdboards[i].srcX);
    writeln(fp, dm);
    dm := inttostr(gSelectedAdboards[i].srcY);
    writeln(fp, dm);
  end;

  closefile(fp);
end;

procedure TfrmMain.activateRevAdboardsAnimation(f: boolean);
var
  srcFn0,  srcFn  : string;
  srcBmp0, srcBmp : TBitmap;

  ox, oy : integer;
  i, j : integer;
begin
  if f = false then begin
    timAnimation.Enabled := False;
    gPos := 0;
    exit;
  end;

  srcBmp0 := TBitmap.Create;
  srcBmp  := TBitmap.Create;

  // set pixels
  gCurrentSpriteSheetSetup := getSpriteSheetSetup(lvwSpriteSheetSetup, 13);
  srcFn0 := gCurDir + '\engine\sprite-sheet\' + gCurrentSpriteSheetSetup.folderName + '\' + gCurrentSpriteSheetSetup.fileName + '\' +
    gCurrentSpriteSheetSetup.fileName + '-'  + gCurrentSpriteSheetSetup.selectedFile + '.bmp';
  srcBmp0.LoadFromFile(srcFn0);

  srcFn  := gCurDir + '\engine\palettes\rev-adboards-template.bmp';
  srcBmp.LoadFromFile(srcFn);

  for j := 0 to 90 - 1 do begin
    for i := 0 to 128 - 1 do begin
      srcBmp.Canvas.Pixels[i, j] := srcBmp0.Canvas.Pixels[i, j];
    end;
  end;

  // copy pixels
  ox := 0; oy := 0;
  for j := 0 to 4 do begin
    BitBlt(
      imgAdboard1.Canvas.Handle,
      ox, oy, 128, 6*3,
      srcBmp.Canvas.Handle,
      0, 6 * 0,
      SRCCOPY
    );

    BitBlt(
      imgAdboard2.Canvas.Handle,
      ox, oy, 128, 6*3,
      srcBmp.Canvas.Handle,
      0, 6 * 5,
      SRCCOPY
    );

    BitBlt(
      imgAdboard3.Canvas.Handle,
      ox, oy, 128, 6*3,
      srcBmp.Canvas.Handle,
      0, 6 * 10,
      SRCCOPY
    );
  end;

  srcBmp0.Free;
  srcBmp.Free;

  timAnimation.Enabled := True;  
end;

procedure TfrmMain.imgPitchPreviewMouseWheelUp(Sender: TObject;
  Shift: TShiftState; MousePos: TPoint; var Handled: Boolean);
var
  idx : integer;
begin
  exit;
  idx := cmbPreviewPitchScaleFactor.ItemIndex;
  inc(idx);
  if idx > cmbPreviewPitchScaleFactor.Items.Count - 1 then idx := cmbPreviewPitchScaleFactor.Items.Count - 1;
  cmbPreviewPitchScaleFactor.ItemIndex := idx;
  cmbPreviewPitchScaleFactorClick(nil);
end;

procedure TfrmMain.imgPitchPreviewMouseWheelDown(Sender: TObject;
  Shift: TShiftState; MousePos: TPoint; var Handled: Boolean);
var
  idx : integer;
begin
  exit;
  idx := cmbPreviewPitchScaleFactor.ItemIndex;
  dec(idx);
  if idx < 0 then idx := 0;
  cmbPreviewPitchScaleFactor.ItemIndex := idx;
  cmbPreviewPitchScaleFactorClick(nil);
end;


procedure TfrmMain.imgPitchPreviewMouseWheel(Sender: TObject;
  Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint;
  var Handled: Boolean);
var
  a : integer;
begin
  a := 0;
  //showmessage('a');
end;

procedure TfrmMain.ApplicationEvents1Message(var Msg: tagMSG;
  var Handled: Boolean);
var
  idx : integer;
begin
  if Msg.message = WM_MOUSEWHEEL then begin
    if pageMain.ActivePage = tabSprites then begin
      if imgSpriteSheetPreviewCopy.Focused = false then exit;
      idx := cmbSpriteSheetPreviewScaleFactor.ItemIndex;
      if Smallint(HiWord(Msg.wParam)) > 0 then begin
        inc(idx);
        if idx > cmbPreviewPitchScaleFactor.Items.Count - 1 then idx := cmbSpriteSheetPreviewScaleFactor.Items.Count - 1;
      end
      else begin
        dec(idx);
        if idx < 0 then idx := 0;
      end;
      cmbSpriteSheetPreviewScaleFactor.ItemIndex := idx;
      imgSpriteSheetPreviewCopy.Scale := getScaleFactorFromCombobox(cmbSpriteSheetPreviewScaleFactor);
    end
    else if pageMain.ActivePage = tabPitches then begin
      if pagePitchesPreview.ActivePage = tabLayerPreview then begin
        if imgLayerPreview.Focused = false then exit;
        idx := cmbPreviewLayerScaleFactor.ItemIndex;
        if Smallint(HiWord(Msg.wParam)) > 0 then begin
          inc(idx);
          if idx > cmbPreviewLayerScaleFactor.Items.Count - 1 then idx := cmbPreviewLayerScaleFactor.Items.Count - 1;
        end
        else begin
          dec(idx);
          if idx < 0 then idx := 0;
        end;
        cmbPreviewLayerScaleFactor.ItemIndex := idx;
        imgLayerPreview.Scale := getScaleFactorFromCombobox(cmbPreviewLayerScaleFactor);
      end
      else begin
        if imgPitchPreview.Focused = false then exit;
        idx := cmbPreviewPitchScaleFactor.ItemIndex;
        if Smallint(HiWord(Msg.wParam)) > 0 then begin
          inc(idx);
          if idx > cmbPreviewPitchScaleFactor.Items.Count - 1 then idx := cmbPreviewPitchScaleFactor.Items.Count - 1;
        end
        else begin
          dec(idx);
          if idx < 0 then idx := 0;
        end;
        cmbPreviewPitchScaleFactor.ItemIndex := idx;
        imgPitchPreview.Scale := getScaleFactorFromCombobox(cmbPreviewPitchScaleFactor);
        gAdboardsSelectorOnPitch.setup(0, cmbPreviewPitchScaleFactor, imgPitchPreview, shpPitchPreview, timPitchPreview, cmbPitchNo.ItemIndex);
        shpPitchPreview.Visible := False;
      end;
    end;
  end;
end;

procedure TfrmMain.initImageScaleFactorCombobox;
var
  i : integer;
  s : single;
begin
  cmbSpriteSheetPreviewScaleFactor.Clear;
  cmbSpriteSheetPreviewScaleFactorAmiga.Clear;
  cmbPreviewLayerScaleFactor.Clear;
  cmbPreviewPitchScaleFactor.Clear;
  cmbPreviewPitchScaleFactorAmiga.Clear;

  for i := 5 to 50 do begin
    if i mod 2 = 0 then begin
      s := i / 10;
      cmbSpriteSheetPreviewScaleFactor.Items.add( format('%3.1f', [s])  + 'X');
      cmbSpriteSheetPreviewScaleFactorAmiga.Items.add( format('%3.1f', [s])  + 'X');
      cmbPreviewLayerScaleFactor.Items.add( format('%3.1f', [s])  + 'X');
      cmbPreviewPitchScaleFactor.Items.add( format('%3.1f', [s])  + 'X');
      cmbPreviewPitchScaleFactorAmiga.Items.add( format('%3.1f', [s])  + 'X');
    end;
  end;

  cmbSpriteSheetPreviewScaleFactor.ItemIndex := 7;
  cmbSpriteSheetPreviewScaleFactorAmiga.ItemIndex := 7;
  cmbPreviewLayerScaleFactor.ItemIndex := 2;
  cmbPreviewPitchScaleFactor.ItemIndex := 2;
  cmbPreviewPitchScaleFactorAmiga.ItemIndex := 2;
end;

function TfrmMain.getScaleFactorFromCombobox(cmb: TCombobox): single;
var
  idx, p : integer;
  itm : string;
begin
  idx := cmb.ItemIndex;
  itm := cmb.Items[idx];
  p := pos('X', itm);
  result := strtofloat(copy(itm, 1, p - 1));
end;

procedure TAdboardsSelectorOnPitch.animateCursor;
var
  r, g, b : integer;
begin
  inc(cnt);
  if cnt > 11 then cnt := 0;

  r := colorArray[cnt].rgbtRed;
  g := colorArray[cnt].rgbtGreen;
  b := colorArray[cnt].rgbtBlue;
  shapeCursor.Pen.Color := RGB(r, g, b);
end;

procedure TfrmMain.timPitchPreviewTimer(Sender: TObject);
begin
  gAdboardsSelectorOnPitch.animateCursor;
end;

function TfrmMain.PLS_Restore(pls: TPitchLayerSetup; itm: string): string;
var
  ret : string;
begin
  ret := pls.subFolder + '-' + itm + '.bmp';
  result := ret;
end;

function TfrmMain.PLS_Strip(pls: TPitchLayerSetup; itm: string): string;
var
  ln : integer;
  ret : string;
begin
  ln := length(pls.subFolder);
  ret := copy(itm, ln + 2, length(itm) - (ln + 2 + 3));
  result := ret;
end;

function TfrmMain.SSS_Restore(sss: TSpriteSheetSetup; itm: string): string;
var
  ret : string;
begin
  ret := sss.filename + '-' + itm + '.bmp';
  result := ret;
end;

function TfrmMain.SSS_Strip(sss: TSpriteSheetSetup; itm: string): string;
var
  ln : integer;
  ret : string;
begin
  ln := length(sss.filename);
  ret := copy(itm, ln + 2, length(itm) - (ln + 2 + 3));
  result := ret;
end;

function TfrmMain.SSSA_Restore(pls: TPitchLayerSetup; itm: string): string;
begin

end;

function TfrmMain.SSSA_Strip(pls: TPitchLayerSetup; itm: string): string;
begin

end;

procedure TfrmMain.Button3Click(Sender: TObject);
begin
  //showmessage( PLS_Strip(gCurrentPitchLayerSetup, 'pattern-1-default-diagonal-mirrored.bmp') );
  //showmessage( PLS_Restore(gCurrentPitchLayerSetup, 'default-diagonal-mirrored') );
end;

procedure TfrmMain.setLayoutCheckboxes;
var
  pls : TPitchLayerSetup;
  pitchNo : integer;
  plsIdx  : integer;
  i : integer;
  src, tar : string;
begin
  plsIdx := frmMain.lvwPitchLayerSetup.ItemIndex;
  if plsIdx < 0 then exit;
  pitchNo := frmMain.cmbPitchNo.ItemIndex;

  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    pls := gPitchLayerSetup[pitchNo, i];

    if pos('adboards-', pls.subFolder) > 0 then begin
      if pls.subFolder = 'adboards-normal'       then setCheckbox(pls, chkAdboardsNormal);
      if pls.subFolder = 'adboards-top'          then setCheckbox(pls, chkAdboardsTop);
      if pls.subFolder = 'adboards-left-top'     then setCheckbox(pls, chkAdboardsLeftTop);
      if pls.subFolder = 'adboards-right-top'    then setCheckbox(pls, chkAdboardsRightTop);
      if pls.subFolder = 'adboards-left-bottom'  then setCheckbox(pls, chkAdboardsLeftBottom);
      if pls.subFolder = 'adboards-right-bottom' then setCheckbox(pls, chkAdboardsRightBottom);
      if pls.subFolder = 'adboards-bottom'       then setCheckbox(pls, chkAdboardsBottom);
      if pls.subFolder = 'adboards-bottom-2'     then setCheckbox(pls, chkAdboardsBottom2);
    end;
  end;
end;

procedure TfrmMain.showAdboardsLayout;
var
  baseBmp : TBitmap;
  baseDir : string;
begin
  if gEnableShowAdboardsLayout = false then exit;

  baseBmp := TBitmap.Create;
  baseDir := gCurDir + '\engine\adboards\layout';
  baseBmp.LoadFromFile(baseDir + '\' + 'base.bmp');

  showAdboardsLayoutSub(chkAdboardsNormal, baseBmp, 'normal');
  showAdboardsLayoutSub(chkAdboardsTop, baseBmp, 'top');
  showAdboardsLayoutSub(chkAdboardsLeftTop, baseBmp, 'left-top');
  showAdboardsLayoutSub(chkAdboardsRightTop, baseBmp, 'right-top');
  showAdboardsLayoutSub(chkAdboardsLeftBottom, baseBmp, 'left-bottom');
  showAdboardsLayoutSub(chkAdboardsRightBottom, baseBmp, 'right-bottom');
  showAdboardsLayoutSub(chkAdboardsBottom, baseBmp, 'bottom');
  showAdboardsLayoutSub(chkAdboardsBottom2, baseBmp, 'bottom-2');

  imgLayout.Bitmap.assign(baseBmp);
  baseBmp.Free;
end;

procedure TfrmMain.setCheckbox(pls: TPitchLayerSetup; chk: TCheckbox);
begin
  if (pls.selectedFile = 'blank') then begin
    chk.Checked := False;
  end
  else begin
    chk.Checked := True;
  end;
end;

procedure TfrmMain.showAdboardsLayoutSub(chk: TCheckBox; tarBmp: TBitmap;
  fnHeader: string);
var
  srcBmp : TBitmap;
  baseDir : string;
begin
  if chk.checked then begin
    baseDir := gCurDir + '\engine\adboards\layout';
    srcBmp := TBitmap.Create;
    srcBmp.LoadFromFile(baseDir + '\' + fnHeader + '.bmp');
    TransparentBlt(
      tarBmp.Canvas.Handle, 0, 0, 672, 880,
      srcBmp.Canvas.Handle, 0, 0, 672, 880, RGB(112, 144, 0)
    );
    srcBmp.Free;
  end;
end;

procedure TfrmMain.btnSetDefaultClick(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;

  gEnableAdboardCheckBoxClicked := False;
  chkAdboardsNormal.Checked      := True;
  chkAdboardsTop.Checked         := False;
  chkAdboardsLeftTop.Checked     := False;
  chkAdboardsRightTop.Checked    := False;
  chkAdboardsLeftBottom.Checked  := False;
  chkAdboardsRightBottom.Checked := False;
  chkAdboardsBottom.Checked      := False;
  chkAdboardsBottom2.Checked     := False;
  gEnableAdboardCheckBoxClicked := True;

  showAdboardsLayout;

  btnSetLayoutClick(nil);
  Screen.Cursor := crDefault;  
end;

procedure TfrmMain.btnSetTopBottom1Click(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;

  gEnableAdboardCheckBoxClicked := False;
  chkAdboardsNormal.Checked      := True;
  chkAdboardsTop.Checked         := False;
  chkAdboardsLeftTop.Checked     := False;
  chkAdboardsRightTop.Checked    := False;
  chkAdboardsLeftBottom.Checked  := False;
  chkAdboardsRightBottom.Checked := False;
  chkAdboardsBottom.Checked      := False;
  chkAdboardsBottom2.Checked     := True;
  gEnableAdboardCheckBoxClicked := True;

  showAdboardsLayout;

  btnSetLayoutClick(nil);
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.btnSet4Way1Click(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;

  gEnableAdboardCheckBoxClicked := False;
  chkAdboardsNormal.Checked      := True;
  chkAdboardsTop.Checked         := False;
  chkAdboardsLeftTop.Checked     := True;
  chkAdboardsRightTop.Checked    := True;
  chkAdboardsLeftBottom.Checked  := True;
  chkAdboardsRightBottom.Checked := True;
  chkAdboardsBottom.Checked      := False;
  chkAdboardsBottom2.Checked     := True;
  gEnableAdboardCheckBoxClicked := True;

  showAdboardsLayout;

  btnSetLayoutClick(nil);
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.btnSet4Way2Click(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;

  gEnableAdboardCheckBoxClicked := False;
  chkAdboardsNormal.Checked      := True;
  chkAdboardsTop.Checked         := True;
  chkAdboardsLeftTop.Checked     := True;
  chkAdboardsRightTop.Checked    := True;
  chkAdboardsLeftBottom.Checked  := True;
  chkAdboardsRightBottom.Checked := True;
  chkAdboardsBottom.Checked      := True;
  chkAdboardsBottom2.Checked     := True;
  gEnableAdboardCheckBoxClicked := True;

  showAdboardsLayout;

  btnSetLayoutClick(nil);
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.btnSetTopBottom2Click(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;

  gEnableAdboardCheckBoxClicked := False;
  chkAdboardsNormal.Checked      := True;
  chkAdboardsTop.Checked         := True;
  chkAdboardsLeftTop.Checked     := False;
  chkAdboardsRightTop.Checked    := False;
  chkAdboardsLeftBottom.Checked  := False;
  chkAdboardsRightBottom.Checked := False;
  chkAdboardsBottom.Checked      := True;
  chkAdboardsBottom2.Checked     := True;
  gEnableAdboardCheckBoxClicked := True;

  showAdboardsLayout;

  btnSetLayoutClick(nil);
  Screen.Cursor := crDefault;   
end;

procedure TfrmMain.btnSetLayoutClick(Sender: TObject);
begin
  btnSetLayout.Update;
  randomizeAdboardsLayout;
  frmMain.lvwPitchLayerSetupClick(nil);
end;

procedure TfrmMain.randomizeAdboardsLayout;
var
  pls : TPitchLayerSetup;
  pitchNo : integer;
  plsIdx  : integer;
  i : integer;
  src, tar : string;
begin
  plsIdx := frmMain.lvwPitchLayerSetup.ItemIndex;
  if plsIdx < 0 then exit;
  pitchNo := frmMain.cmbPitchNo.ItemIndex;

  for i := 0 to gPitchLayerSetupCnt - 1 do begin
    pls := gPitchLayerSetup[pitchNo, i];

    if pos('adboards-', pls.subFolder) > 0 then begin
      if pls.subFolder = 'adboards-normal'       then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsNormal.Checked);
      if pls.subFolder = 'adboards-top'          then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsTop.Checked);
      if pls.subFolder = 'adboards-left-top'     then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsLeftTop.Checked);
      if pls.subFolder = 'adboards-right-top'    then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsRightTop.Checked);
      if pls.subFolder = 'adboards-left-bottom'  then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsLeftBottom.Checked);
      if pls.subFolder = 'adboards-right-bottom' then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsRightBottom.Checked);
      if pls.subFolder = 'adboards-bottom'       then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsBottom.Checked);
      if pls.subFolder = 'adboards-bottom-2'     then gAdboardEncoder.randomizeAdboardsSub(pls, i, chkAdboardsBottom2.Checked);
    end;
  end;
end;      

procedure TAdboardEncoder.randomizeAdboardsSub(pls: TPitchLayerSetup;
  idx: integer; chk: boolean);
var
  pitchNo : integer;
  src, tar : string;
  selFile : string;
begin
  pitchNo := frmMain.cmbPitchNo.ItemIndex;

  if chk = False then begin
    // make selectFile
    pls.selectedFile := 'blank';

    // update listview
    gPitchLayerSetup[pitchNo, idx].selectedFile := pls.selectedFile;
    //frmMain.lvwPitchLayerSetup.items[idx].Update;
    frmMain.updatePitchLayerSetupItem(idx);
  end
  else begin
    // make selectFile
    selFile := gProject.projectName + '-' + 'pitch' + inttostr(frmMain.cmbPitchNo.itemIndex + 1) + '-auto';
    if pls.selectedFile <> selFile then begin
      pls.selectedFile := selFile;

      // update listview
      gPitchLayerSetup[pitchNo, idx].selectedFile := pls.selectedFile;
      //frmMain.lvwPitchLayerSetup.items[idx].Update;
      frmMain.updatePitchLayerSetupItem(idx);

      // copy file
      src := gCurDir + '\engine\component\field\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + 'default.bmp';
      tar := gCurDir + '\engine\component\field\' + pls.folder + '\' + pls.subFolder + '\' + pls.subFolder + '-' + pls.selectedFile + '.bmp';
      CopyFile(pchar(src), pchar(tar), false);

      setup(pls);

      //load;
      //makeRandom;
      frmMain.restoreAdboards(idx);

      draw;
      save;

    end;
  end;
end;

procedure TfrmMain.chkAdboardsNormalClick(Sender: TObject);
begin
  if gEnableAdboardCheckBoxClicked = False then exit;
  Screen.Cursor := crHourGlass;
  showAdboardsLayout;
  btnSetLayoutClick(nil);
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.chkAdboardsTopClick(Sender: TObject);
begin
  if gEnableAdboardCheckBoxClicked = False then exit;
  Screen.Cursor := crHourGlass;
  showAdboardsLayout;
  btnSetLayoutClick(nil);
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.chkAdboardsLeftTopClick(Sender: TObject);
begin
  if gEnableAdboardCheckBoxClicked = False then exit;
  Screen.Cursor := crHourGlass;
  showAdboardsLayout;
  btnSetLayoutClick(nil);
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.chkAdboardsRightTopClick(Sender: TObject);
begin
  if gEnableAdboardCheckBoxClicked = False then exit;
  Screen.Cursor := crHourGlass;
  showAdboardsLayout;
  btnSetLayoutClick(nil);
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.chkAdboardsLeftBottomClick(Sender: TObject);
begin
  if gEnableAdboardCheckBoxClicked = False then exit;
  Screen.Cursor := crHourGlass;
  showAdboardsLayout;
  btnSetLayoutClick(nil);
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.chkAdboardsRightBottomClick(Sender: TObject);
begin
  if gEnableAdboardCheckBoxClicked = False then exit;
  Screen.Cursor := crHourGlass;
  showAdboardsLayout;
  btnSetLayoutClick(nil);
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.chkAdboardsBottomClick(Sender: TObject);
begin
  if gEnableAdboardCheckBoxClicked = False then exit;
  Screen.Cursor := crHourGlass;
  showAdboardsLayout;
  btnSetLayoutClick(nil);
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.chkAdboardsBottom2Click(Sender: TObject);
begin
  if gEnableAdboardCheckBoxClicked = False then exit;
  Screen.Cursor := crHourGlass;
  showAdboardsLayout;
  btnSetLayoutClick(nil);
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.filePLListMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
begin
  shpPitchPreview.Visible := False;
  filePLList.SetFocus;
end;

procedure TfrmMain.fileSSListMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
begin
  fileSSList.SetFocus;
end;

procedure TfrmMain.fileSSListAmigaMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
  fileSSListAmiga.SetFocus;
end;

procedure TfrmMain.shpPitchPreviewMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  idx : integer;
begin
  if Button = mbRight then begin
    if btnSetLayout.Enabled = false then begin
      ShowMessage('default project protected.');
      exit;
    end;

    // adboards selection process
    if gAdboardsSelectorOnPitch.selectedLayerIndex <> -1 then begin
      if (gAdboardsSelectorOnPitch.selectedLayerIndex = 0) and (chkEnableRevolvingAdboards.Checked = True) then begin
        mnuSelectAnAdboard.Caption := 'Select revolving adboards';
        mnuRandomizeCurrentAdboardsGroup.Enabled := False;
      end
      else begin
        mnuSelectAnAdboard.Caption := 'Select an adboard';
        mnuRandomizeCurrentAdboardsGroup.Enabled := True;
      end;

      lvwPitchLayerSetup.ItemIndex := gAdboardsSelectorOnPitch.selectedLayerIndex + 6;
      lvwPitchLayerSetupClick(nil);

      lvwPitchLayerSetupVirtual.ItemIndex := 6;
      lvwPitchLayerSetupVirtual.SetFocus;
      lvwPitchLayerSetupVirtualExit(lvwPitchLayerSetupVirtual);

      popAdboardsOption.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
    end
    // other layer selection process
    else begin
      //panMaxTiles.Caption := inttostr( gAdboardsSelectorOnPitch.selectedOtherLayerIndex );

      if gAdboardsSelectorOnPitch.selectedOtherLayerIndex <> -1 then begin
        if gAdboardsSelectorOnPitch.selectedOtherLayerIndex <= 5 then begin
          idx := gAdboardsSelectorOnPitch.selectedOtherLayerIndex;
        end
        else if gAdboardsSelectorOnPitch.selectedOtherLayerIndex >= 14 then begin
          idx := gAdboardsSelectorOnPitch.selectedOtherLayerIndex - 7;
        end;
        lvwPitchLayerSetup.ItemIndex := gAdboardsSelectorOnPitch.selectedOtherLayerIndex;
        lvwPitchLayerSetupClick(nil);

        lvwPitchLayerSetupVirtual.ItemIndex := idx;
        lvwPitchLayerSetupVirtual.SetFocus;
        lvwPitchLayerSetupVirtualExit(lvwPitchLayerSetupVirtual);

        if (gAdboardsSelectorOnPitch.selectedOtherLayerSubFolder = 'benches') or
           (gAdboardsSelectorOnPitch.selectedOtherLayerSubFolder = 'coaching-lines') or
           (gAdboardsSelectorOnPitch.selectedOtherLayerSubFolder = 'bench-staffs') or
           (gAdboardsSelectorOnPitch.selectedOtherLayerSubFolder = 'goal-net') or
           (gAdboardsSelectorOnPitch.selectedOtherLayerSubFolder = 'crowd') or
           (gAdboardsSelectorOnPitch.selectedOtherLayerSubFolder = 'staffs-top') or
           (gAdboardsSelectorOnPitch.selectedOtherLayerSubFolder = 'staffs-bottom')
          then begin
          if gAdboardsSelectorOnPitch.selectedOtherLayerSubFolder <> 'crowd' then begin
            mnuRunCrowdCreator.Visible := False;
          end
          else begin
            mnuRunCrowdCreator.Visible := True;
          end;
          popOtherLayerOption.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
        end;
      end;
    end;
  end;
end;

procedure TfrmMain.mnuSelectAnAdboardClick(Sender: TObject);
begin
  if (gAdboardsSelectorOnPitch.selectedLayerIndex = 0) and (chkEnableRevolvingAdboards.Checked = True) then begin
    btnRevAdsSetupClick(nil);
  end
  else begin
    if gAdboardsSelectorOnPitch.selectedAdboardIndex = 0 then btnAdboardSetupSet0Click(nil);
    if gAdboardsSelectorOnPitch.selectedAdboardIndex = 1 then btnAdboardSetupSet1Click(nil);
    if gAdboardsSelectorOnPitch.selectedAdboardIndex = 2 then btnAdboardSetupSet2Click(nil);
  end;
  backupAdboards;
end;

procedure TfrmMain.mnuSetOptionsClick(Sender: TObject);
begin
  if gAdboardsSelectorOnPitch.selectedAdboardIndex = 0 then btnAdboardSetupOption0Click(nil);
  if gAdboardsSelectorOnPitch.selectedAdboardIndex = 1 then btnAdboardSetupOption2Click(nil);
  if gAdboardsSelectorOnPitch.selectedAdboardIndex = 2 then btnAdboardSetupOption1Click(nil);
end;

procedure TfrmMain.mnuRandomizeCurrentAdboardsGroupClick(Sender: TObject);
begin
  btnRandomizeCurrentAdboardClick(nil);
end;

procedure TfrmMain.updatePitchLayerSetupItem(idx: integer);
begin
  frmMain.lvwPitchLayerSetup.items[idx].Update;
 
  if (idx >= 0) and (idx <= 5) then begin
    frmMain.lvwPitchLayerSetupVirtual.items[idx].Update;
  end
  else if (idx >= 6) and (idx <= 13) then begin
    // skip for adboards-*
  end
  else if (idx >= 14) and (idx <= 23) then begin
    frmMain.lvwPitchLayerSetupVirtual.items[idx - 7].Update;
  end;
end;

procedure TfrmMain.lvwPitchLayerSetupVirtualData(Sender: TObject;
  Item: TListItem);
var
  idx, p : integer;
  ts : string;
begin
  idx := Item.Index;
  if idx < 0 then exit;

  p := cmbPitchNo.ItemIndex;
  if (idx >= 0) and (idx <= 5) then begin 
    Item.Caption := gPitchLayerSetup[p, idx].folder;
    Item.SubItems.Add(gPitchLayerSetup[p, idx].subFolder);
    Item.SubItems.Add(gPitchLayerSetup[p, idx].selectedFile);
  end
  else if (idx = 6) then begin
    Item.Caption := gPitchLayerSetup[p, idx].folder;
    Item.SubItems.Add('adboards');
    Item.SubItems.Add('-');
  end
  else if (idx >= 7) and (idx <= 16) then begin
    Item.Caption := gPitchLayerSetup[p, idx + 7].folder;
    Item.SubItems.Add(gPitchLayerSetup[p, idx + 7].subFolder);
    Item.SubItems.Add(gPitchLayerSetup[p, idx + 7].selectedFile);
  end;
end;

procedure TfrmMain.lvwPitchLayerSetupVirtualClick(Sender: TObject);
var
  idx : integer;
begin
  idx := lvwPitchLayerSetupVirtual.ItemIndex;
  if idx < 0 then exit;
 
  if (idx >= 0) and (idx <= 5) then begin 
    lvwPitchLayerSetup.ItemIndex := idx;
  end
  else if (idx = 6) then begin
    // show pitch panel
    lvwPitchLayerSetup.ItemIndex := idx;
  end
  else if (idx >= 7) and (idx <= 16) then begin
    lvwPitchLayerSetup.ItemIndex := idx + 7;
  end; 
  lvwPitchLayerSetupClick(nil);

  if lvwPitchLayerSetupVirtual.ItemIndex < 0 then begin
    gNote.curNote := 0;
  end
  else begin
    gNote.curNote := lvwPitchLayerSetupVirtual.ItemIndex;
  end;
  gNote.load;
end;

procedure TfrmMain.lvwPitchLayerSetupVirtualExit(Sender: TObject);
var
  litm : TListItem;
  r : TRect;
  idx : integer; 
begin
  idx := lvwPitchLayerSetupVirtual.itemindex;
  if (idx < 0) then exit;

  litm := lvwPitchLayerSetupVirtual.Items[ idx ];
  r := litm.DisplayRect(drBounds);

  lvwPitchLayerSetupVirtual.Canvas.Brush.Color := clRed;
  lvwPitchLayerSetupVirtual.Canvas.FrameRect(r);
end;

procedure TfrmMain.lvwPitchLayerSetupVirtualCustomDrawItem(
  Sender: TCustomListView; Item: TListItem; State: TCustomDrawState;
  var DefaultDraw: Boolean);
var
  pls : TPitchLayerSetup;
  cnt : integer;
  idx0, idx : integer;
begin
  idx0 := Item.Index;
  if (idx0 >= 0) and (idx0 <= 6) then idx := idx0 else idx := idx0 + 7;
  pls := gPitchLayerSetup[cmbPitchNo.itemIndex, idx];

  With lvwPitchLayerSetupVirtual.Canvas.Brush do begin
    if pos('adboard', Item.subitems[0]) > 0 then begin
      Color := clWhite;
      exit;
    end;
    if pos('default', pls.selectedFile) > 0 then begin
      Color := clWhite;
    end
    else if pos('blank', pls.selectedFile) > 0 then begin
      Color := clWhite;
    end
    else begin
      Color := RGB(208, 232, 255);
    end;
  end;
end;

procedure TfrmMain.mnuAdjustColorAllClick(Sender: TObject);
begin
  if MessageDlg('Are you sure to adjust shadow color of all components to background?', mtConfirmation, mbOkCancel, 0) = mrOk then begin
    btnAdjustColorClick(nil);
  end;
end;

procedure TfrmMain.mnuAdjustColorClick(Sender: TObject);
begin
  frmSetShadowColor.ShowModal;
end;

(*
procedure TfrmMain.setPitchLayerFileListEx(pls: TPitchLayerSetup;
  fileListbox: TFileListBox; listbox: TListbox; pan: TPanel);
var
  i, p : integer;
  dir, itm, tmp : string;
  striped, header : string;

  itmColored : boolean;
  selColored : boolean;
begin
  //listbox.Items.BeginUpdate;

  dir := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder;
  fileListbox.Directory := dir;
  fileListbox.Mask := '*.bmp';
  fileListbox.Update;
  listbox.Clear;

  if (pos('[', pls.selectedFile) > 0) and (pos(']', pls.selectedFile) > 0) then begin
    selColored := true;
    p := pos('[', pls.selectedFile);
    header := copy(pls.selectedFile, 1, p - 2);
  end
  else begin
    selColored := false;
    header := pls.selectedFile;
  end;

  // added striped
  for i := 0 to fileListbox.Count - 1 do begin
    itm := fileListbox.Items[i];
    striped := PLS_Strip(pls, itm);

    if (pos('[', itm) > 0) and (pos(']', itm) > 0) then
      itmColored := true
    else
      itmColored := false;

    if itmColored = false then begin
      listbox.items.add( striped );
    end;
  end;

  // updated selected
  if selColored = true then begin
     for i := 0 to listbox.Count - 1 do begin
       itm := listbox.Items[i];
       if header = itm then begin
         listbox.Items[i] := pls.selectedFile;
         //listbox.Items.Insert(i, pls.selectedFile);
         //break;
       end;
     end;
  end;

  // sort for default and blank
  for i := 0 to listbox.Count - 1 do begin
    itm := listbox.Items[i];
    if (i <> 0) and (itm = 'default') then begin
      listbox.Items.Delete(i);
      listbox.Items.Insert(0, itm);
      break;
    end;
  end;
  for i := 0 to listbox.Count - 1 do begin
    itm := listbox.Items[i];
    if (i <> 1) and (itm = 'blank') then begin
      listbox.Items.Delete(i);
      listbox.Items.Insert(1, itm);
      break;
    end;
  end;

  // show info
  if pos('adboards-', pls.subFolder) > 0 then begin
    pan.Caption := 'Adboards Layout'; //Pitch Component File';
  end
  else begin
    pan.Caption := 'Pitch Component Files' + ' (' + inttostr(listbox.Count) + ')';
  end;

  //listbox.Items.EndUpdate;
end;
*)

procedure TfrmMain.setPitchLayerFileListEx(pls: TPitchLayerSetup;
  fileListbox: TFileListBox; listbox: TListbox; pan: TPanel);
var
  i, p : integer;
  dir, itm, tmp : string;
  striped, header : string;

  itmColored : boolean;
  selColored : boolean;

  SR      : TSearchRec;
  //dirList : TStrings;
  dirList : TStringList;
begin
  dir := gCurDir + '\engine\component\' + pls.folder + '\' + pls.subFolder;

  dirList := TStringList.Create;
  listbox.Clear;

  //dirList.CustomSort(ListSortIntegerProcAsc);

  if FindFirst(dir + '\*.bmp', faArchive, SR) = 0 then begin
    repeat
      dirList.Add(SR.Name); //Fill the list
    until FindNext(SR) <> 0;
    FindClose(SR);
  end;
  dirList.Sort;

  if (pos('[', pls.selectedFile) > 0) and (pos(']', pls.selectedFile) > 0) then begin
    selColored := true;
    p := pos('[', pls.selectedFile);
    header := copy(pls.selectedFile, 1, p - 2);
  end
  else begin
    selColored := false;
    header := pls.selectedFile;
  end;

  // added striped
  for i := 0 to dirList.Count - 1 do begin
    itm := dirList[i]; //fileListbox.Items[i];
    striped := PLS_Strip(pls, itm);

    if (pos('[', itm) > 0) and (pos(']', itm) > 0) then
      itmColored := true
    else
      itmColored := false;

    if itmColored = false then begin
      listbox.items.add( striped );
    end;
  end;

  // updated selected
  if selColored = true then begin
     for i := 0 to listbox.Count - 1 do begin
       itm := listbox.Items[i];
       if header = itm then begin
         listbox.Items[i] := pls.selectedFile;
         //listbox.Items.Insert(i, pls.selectedFile);
         //break;
       end;
     end;
  end;

  // sort for default and blank
  for i := 0 to listbox.Count - 1 do begin
    itm := listbox.Items[i];
    if (i <> 0) and (itm = 'default') then begin
      listbox.Items.Delete(i);
      listbox.Items.Insert(0, itm);
      break;
    end;
  end;
  for i := 0 to listbox.Count - 1 do begin
    itm := listbox.Items[i];
    if (i <> 1) and (itm = 'blank') then begin
      listbox.Items.Delete(i);
      listbox.Items.Insert(1, itm);
      break;
    end;
  end;

  // show info
  if pos('adboards-', pls.subFolder) > 0 then begin
    pan.Caption := 'Adboards Layout'; //Pitch Component File';
  end
  else begin
    pan.Caption := 'Pitch Component Files' + ' (' + inttostr(listbox.Count) + ')';
  end;

  dirList.Free;
end;

function TfrmMain.getUncoloredName(a: string): string;
var
  p : integer;
begin
  p := pos('[', a);

  if p > 0 then begin
    result := copy(a, 1, p - 2);
  end
  else begin
    result := a;
  end;
end;

procedure TfrmMain.mnuAdjustShadowColorClick(Sender: TObject);
begin
  frmSetShadowColor.ShowModal;
end;

procedure TfrmMain.mnuCreateAndPublishToGamelauncherClick(Sender: TObject);
var
  swos2020dir : string;
begin
  gGlobalOptions.getFromUI;
  pageMain.ActivePage := tabPitches;
  if gGlobalOptions.editMode = 0 then pagePitchesPreview.ActivePage := tabPitchPreview
  else pagePitchesPreview.ActivePage := tabPitchPreviewAmiga;

  if gGlobalOptions.editMode = 0 then begin
    createAllAndPublish('game-launcher');
    frmMain.SetFocus;

    if MessageDlg('Are you sure to run SWOS 2020 Game Launcher?' + #13 + #10 + 'Please set to Custom Pitches in Advanced tab of launcher.', mtConfirmation, mbOkCancel, 0) = mrOk then begin
      swos2020dir := getSWOSDir;
      SetCurrentDir(swos2020Dir);
      ShellExecute(Handle, 'open', PChar('"' + swos2020Dir + '\gameLauncher.exe' + '"'), PChar(''), PChar(''), SW_NORMAL);
      SetCurrentDir(gCurDir);
    end;

  end;
end;

(*
procedure TfrmMain.registerMyHotkeys;
const
  MOD_CONTROL = 0;
  VK_1 = 49;
  VK_2 = 50;
var
  i : integer;
begin
  for i := 0 to 4 do begin
    myHotkey[i] := GlobalAddAtom(pchar('Hotkey' + inttostr(i)));
    RegisterHotKey(handle, myHotkey[i], MOD_CONTROL, 49 + i);
  end;
end;

procedure TfrmMain.unregisterMyHotkeys;
var
  i : integer;
begin
  for i := 0 to 4 do begin
    UnRegisterHotKey(handle, myHotkey[i]);
  end;
end;

procedure TfrmMain.WMHotKey(var Msg: TWMHotKey);
var
  i, idx : integer;
begin
  idx := -1;
  for i := 0 to 4 do begin
    //if msg.HotKey = myHotkey[i] then ShowMessage(inttostr(i + 1) + ' pressed');
    if msg.HotKey = myHotkey[i] then begin
      idx := i;
      break;
    end;
  end;

  idx := 2 + idx * 5;

  if pageMain.ActivePage = tabSprites then begin
    //if imgSpriteSheetPreviewCopy.Focused = false then exit;
    cmbSpriteSheetPreviewScaleFactor.itemindex := idx;
    imgSpriteSheetPreviewCopy.Scale := getScaleFactorFromCombobox(cmbSpriteSheetPreviewScaleFactor);
  end
  else if pageMain.ActivePage = tabPitches then begin
    if pagePitchesPreview.ActivePage = tabLayerPreview then begin
      cmbPreviewLayerScaleFactor.itemindex := idx;
      imgLayerPreview.Scale := getScaleFactorFromCombobox(cmbPreviewLayerScaleFactor);
    end
    else begin
      cmbPreviewPitchScaleFactor.itemindex := idx;
      imgPitchPreview.Scale := getScaleFactorFromCombobox(cmbPreviewPitchScaleFactor);
      gAdboardsSelectorOnPitch.setup(0, cmbPreviewPitchScaleFactor, imgPitchPreview, shpPitchPreview, timPitchPreview, cmbPitchNo.ItemIndex);
      shpPitchPreview.Visible := False;
    end;
  end;

end;
*)

procedure TfrmMain.zoomControl(idx: integer);
begin
  idx := 2 + idx * 5;

  if pageMain.ActivePage = tabSprites then begin
    //if imgSpriteSheetPreviewCopy.Focused = false then exit;
    cmbSpriteSheetPreviewScaleFactor.itemindex := idx;
    imgSpriteSheetPreviewCopy.Scale := getScaleFactorFromCombobox(cmbSpriteSheetPreviewScaleFactor);
  end
  else if pageMain.ActivePage = tabPitches then begin
    if pagePitchesPreview.ActivePage = tabLayerPreview then begin
      cmbPreviewLayerScaleFactor.itemindex := idx;
      imgLayerPreview.Scale := getScaleFactorFromCombobox(cmbPreviewLayerScaleFactor);
    end
    else begin
      cmbPreviewPitchScaleFactor.itemindex := idx;
      imgPitchPreview.Scale := getScaleFactorFromCombobox(cmbPreviewPitchScaleFactor);
      gAdboardsSelectorOnPitch.setup(0, cmbPreviewPitchScaleFactor, imgPitchPreview, shpPitchPreview, timPitchPreview, cmbPitchNo.ItemIndex);
      shpPitchPreview.Visible := False;
    end;
  end;
end;

procedure TfrmMain.N1X1Click(Sender: TObject);
begin
  zoomControl(0);
end;

procedure TfrmMain.Zoom2X1Click(Sender: TObject);
begin
  zoomControl(1);
end;

procedure TfrmMain.Zoom3X1Click(Sender: TObject);
begin
  zoomControl(2);
end;

procedure TfrmMain.Zoom4X1Click(Sender: TObject);
begin
  zoomControl(3);
end;

procedure TfrmMain.Zoom5X1Click(Sender: TObject);
begin
 zoomControl(4);
end;

procedure TfrmMain.backupAdboards;
begin
  gAdboardsSelectorOnPitch.setup(
    0, cmbPreviewPitchScaleFactor,
    imgPitchPreview, shpPitchPreview,
    timPitchPreview, cmbPitchNo.ItemIndex
  );
end;

procedure TfrmMain.chkAdboardsNormalMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if chkAdboardsNormal.Checked then backupAdboards;
  //else restoreAdboards(6);
end;

procedure TfrmMain.chkAdboardsTopMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if chkAdboardsTop.Checked then backupAdboards;
  //else restoreAdboards(7);
end;

procedure TfrmMain.chkAdboardsLeftTopMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if chkAdboardsLeftTop.Checked then backupAdboards;
  //else restoreAdboards(8);
end;

procedure TfrmMain.chkAdboardsRightTopMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if chkAdboardsRightTop.Checked then backupAdboards;
  //else restoreAdboards(9);
end;

procedure TfrmMain.chkAdboardsLeftBottomMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if chkAdboardsLeftBottom.Checked then backupAdboards;
  //else restoreAdboards(10);
end;

procedure TfrmMain.chkAdboardsBottomMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if chkAdboardsBottom.Checked then backupAdboards;
  //else restoreAdboards(11);
end;

procedure TfrmMain.chkAdboardsRightBottomMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if chkAdboardsRightBottom.Checked then backupAdboards;
  //else restoreAdboards(12);
end;

procedure TfrmMain.chkAdboardsBottom2MouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if chkAdboardsBottom2.Checked then backupAdboards;
  //else restoreAdboards(13);
end;

procedure TfrmMain.restoreAdboards(idx: integer);
var
  i : integer;
  pls : TPitchLayerSetup;
begin
  pls := gPitchLayerSetup[cmbPitchNo.itemindex, idx];
  gAdboardEncoder.setup(pls);
  gAdboardEncoder.load;
  for i := 0 to 2 do begin
    gAdboardEncoder.adboardSetups[i] := gAdboardsSelectorOnPitch.adboardsPosInfo[idx - 6].adboardSetups[i];
  end;
  //gAdboardEncoder.draw;
  //gAdboardEncoder.save;
end;

procedure TfrmMain.imgPitchPreviewMouseLeave(Sender: TObject);
begin
  //shpPitchPreview.Visible := False;
end;

procedure TfrmMain.lvwPitchLayerSetupVirtualMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
  shpPitchPreview.Visible := False;
end;

procedure TfrmMain.mnuRunCrowdCreatorClick(Sender: TObject);
begin
  lvwPitchLayerSetupVirtualExit(nil);
  btnNewPLClick(nil);
end;

{ TTutorial }


procedure TTutorial.setInit(_group, _name: string; _pages : integer);
begin
  inc(tutorialsCnt);

  tutorials[tutorialsCnt].group := _group;
  tutorials[tutorialsCnt].name  := _name;
  tutorials[tutorialsCnt].page1 := totPages + 1;
  totPages := totPages + _pages;
  tutorials[tutorialsCnt].page2 := tutorials[tutorialsCnt].page1 + _pages - 1;
  tutorials[tutorialsCnt].totPages := (tutorials[tutorialsCnt].page2 - tutorials[tutorialsCnt].page1 + 1);
  tutorials[tutorialsCnt].curPage := 1;
end;

procedure TTutorial.init;
begin
  tutorialsCnt := -1;
  totPages := 0;

  setInit('Introduction', 'General Program Information', 1);
  setInit('Introduction', 'Basic Concept', 1);

  setInit('User Interface', 'Program Screen Layout and Buttons', 1);
  setInit('User Interface', 'Pull-down menu', 1);

  setInit('Pitch Component Creation', 'pattern-1', 1);
  setInit('Pitch Component Creation', 'pattern-2', 1);
  setInit('Pitch Component Creation', 'pattern-3', 1);
  setInit('Pitch Component Creation', 'pitch-lines', 1);
  setInit('Pitch Component Creation', 'outer-1', 1);
  setInit('Pitch Component Creation', 'outer-2', 1);
  setInit('Pitch Component Creation', 'adboards', 1);
  setInit('Pitch Component Creation', 'benches', 1);
  setInit('Pitch Component Creation', 'coaching-lines', 1);
  setInit('Pitch Component Creation', 'bench-staffs', 1);
  setInit('Pitch Component Creation', 'goal-net', 1);
  setInit('Pitch Component Creation', 'crowd', 3);
  setInit('Pitch Component Creation', 'staffs-top', 1);
  setInit('Pitch Component Creation', 'staffs-bottom', 1);
  setInit('Pitch Component Creation', 'roof', 1);
  setInit('Pitch Component Creation', 'additional', 1);
  setInit('Pitch Component Creation', 'shadow', 1);

  setInit('Component Pixel Editing', 'Editing with Usenti', 1);
  setInit('Component Pixel Editing', 'Editing with GIMP', 1);
end;


procedure TTutorial.show(cur: integer);
var
  fn : string;
  f : boolean;
begin
  if tutorials[cur].totPages = 1 then begin
    f := false;
  end
  else begin
    f := true;
  end;
  frmMain.btnTutorialLeft.Enabled := f;
  frmMain.btnTutorialRight.Enabled := f;

  curTutorial := cur;
  frmMain.panTutorialPageMoveInfo.Caption := inttostr(tutorials[cur].curPage) + ' of ' + inttostr(tutorials[cur].totPages);

  fn := gCurDir + '\manual\tutorial\' +
       'slide' + inttostr(tutorials[cur].page1 + tutorials[cur].curPage - 1) + '.png';
  frmMain.imgTutorial.Bitmap.LoadFromFile(fn);
end;

procedure TTutorial.moveLeft(cur: integer);
begin
  dec(tutorials[cur].curPage);
  if tutorials[cur].curPage < 1 then tutorials[cur].curPage := tutorials[cur].totPages;
  show(cur);
end;

procedure TTutorial.moveRight(cur: integer);
begin
  inc(tutorials[cur].curPage);
  if tutorials[cur].curPage > tutorials[cur].totPages then tutorials[cur].curPage := 1;
  show(cur);
end;

procedure TfrmMain.btnTutorialLeftClick(Sender: TObject);
begin
  gTutorial.moveLeft(gTutorial.curTutorial);
end;

procedure TfrmMain.btnTutorialRightClick(Sender: TObject);
begin
  gTutorial.moveRight(gTutorial.curTutorial);
end;

procedure TfrmMain.imgTutorialClick(Sender: TObject);
begin
  btnTutorialRightClick(nil);
end;

procedure TfrmMain.GeneralProgramInformation1Click(Sender: TObject);
begin
  gTutorial.show(0);
  pagePitchesPreview.ActivePage := tabTutorial;
end;

procedure TfrmMain.BasicConcept1Click(Sender: TObject);
begin
  gTutorial.show(1);
  pagePitchesPreview.ActivePage := tabTutorial;
end;

procedure TfrmMain.ProgramScreenLayoutandButtons1Click(Sender: TObject);
begin
  gTutorial.show(2);
  pagePitchesPreview.ActivePage := tabTutorial;
end;

procedure TfrmMain.PulldownMenu1Click(Sender: TObject);
begin
  gTutorial.show(3);
  pagePitchesPreview.ActivePage := tabTutorial;
end;

procedure TfrmMain.pattern11Click(Sender: TObject);
begin
  gTutorial.show(4);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(0);
end;

procedure TfrmMain.pattern21Click(Sender: TObject);
begin
  gTutorial.show(5);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(1);
end;

procedure TfrmMain.pattern31Click(Sender: TObject);
begin
  gTutorial.show(6);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(2);
end;

procedure TfrmMain.pitchlines1Click(Sender: TObject);
begin
  gTutorial.show(7);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(3);
end;

procedure TfrmMain.outer11Click(Sender: TObject);
begin
  gTutorial.show(8);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(4);
end;

procedure TfrmMain.outer21Click(Sender: TObject);
begin
  gTutorial.show(9);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(5);
end;

procedure TfrmMain.adboards1Click(Sender: TObject);
begin
  gTutorial.show(10);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(6);
end;

procedure TfrmMain.benches1Click(Sender: TObject);
begin
  gTutorial.show(11);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(7);
end;

procedure TfrmMain.coachinglines1Click(Sender: TObject);
begin
  gTutorial.show(12);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(8);
end;

procedure TfrmMain.benchstaffs1Click(Sender: TObject);
begin
  gTutorial.show(13);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(9);
end;

procedure TfrmMain.goalnet1Click(Sender: TObject);
begin
  gTutorial.show(14);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(10);
end;

procedure TfrmMain.crowd1Click(Sender: TObject);
begin
  gTutorial.show(15);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(11);
end;

procedure TfrmMain.staffstop1Click(Sender: TObject);
begin
  gTutorial.show(16);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(12);
end;

procedure TfrmMain.staffsbottom1Click(Sender: TObject);
begin
  gTutorial.show(17);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(13);
end;

procedure TfrmMain.roof1Click(Sender: TObject);
begin
  gTutorial.show(18);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(14);
end;

procedure TfrmMain.additional1Click(Sender: TObject);
begin
  gTutorial.show(19);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(15);
end;

procedure TfrmMain.shadow1Click(Sender: TObject);
begin
  gTutorial.show(20);
  pagePitchesPreview.ActivePage := tabTutorial;
  selectComponent(16);
end;

procedure TfrmMain.EditingwithUsenti1Click(Sender: TObject);
begin
  gTutorial.show(21);
  pagePitchesPreview.ActivePage := tabTutorial;
end;

procedure TfrmMain.EditingwithGIMP1Click(Sender: TObject);
begin
  gTutorial.show(22);
  pagePitchesPreview.ActivePage := tabTutorial;
end;

{ TNote }

procedure TNote.load;
var
  fn : string;
begin
  fn := gCurDir + '\notes\' + IntToStr(curNote) + '.txt';

  if FileExists(fn) = false then begin
    frmMain.memNote.Clear;
  end
  else begin
    frmMain.memNote.Lines.LoadFromFile(fn);
  end;
end;

procedure TNote.save;
var
  fn : string;
begin
  fn := gCurDir + '\notes\' + IntToStr(curNote) + '.txt';

  frmMain.memNote.Lines.SaveToFile(fn);
end;

procedure TfrmMain.lvwPitchLayerSetupVirtualMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if gProgramStarted then
    gNote.save;
end;

procedure TfrmMain.synNoteMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  memNote.SetFocus;
end;

procedure TfrmMain.synNoteMouseMove(Sender: TObject; Shift: TShiftState; X,
  Y: Integer);
begin
  memNote.SetFocus;
end;

procedure TfrmMain.synNoteMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  memNote.SetFocus;
end;

procedure TfrmMain.selectComponent(idx: integer);
begin
  lvwPitchLayerSetupVirtual.ItemIndex := idx;
  lvwPitchLayerSetupVirtualClick(nil);
  lvwPitchLayerSetupVirtualExit(nil);
end;

procedure TfrmMain.btnSpriteCreationTestClick(Sender: TObject);
begin
  convertSpriteSheet(gSpriteSheetSetup[0], 'characters-default.bmp');
end;

end.
