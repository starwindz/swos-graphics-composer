unit sprite_encoder_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms, Types,
  Dialogs, ExtCtrls, StdCtrls, ComCtrls, GR32_Image, GR32, GR32_Layers, FileCtrl, Buttons,
  Menus, ShellAPI, Registry, ImgList, CheckLst,
  AppEvnts;

const
  MAX_SPRITES = 1334;
  MAX_DAT_FILES = 7;

type
  TSpriteBitmap = packed record
    bitmapFileHeader : TBitmapFileHeader;
    bitmapInfoHeader : TBitmapInfoHeader;
    colorIndex : array[0..16] of TRGBQUAD;
    buffer : array of byte;
    pixels : array of byte;
  end;

  TSprite = record
    // original data
    ptr          : longword;             // pointer to actual graphics
    unk1         : array[0..5] of byte;  // unknown

    width        : smallint;             // width
    height       : smallint;             // height
    wquads       : smallint;             // (number of bytes / 8) in one line
    center_x     : smallint;             // center x coordinate
    center_y     : smallint;             // center y coordinate

    field_20     : byte;
    nlines_div4  : byte;                 // height / 4
    ordinal      : word;                 // ordinal number in sprite.dat

    data         : array of byte;

    // additional data
    size         : smallint;
    dat_file     : smallint;
    dat_filename : string;
  end;

  TSpriteSheet = record
    width  : smallint;
    height : smallint;
    cols   : smallint;
    rows   : smallint;

    folderName : string;
    fileName   : string;
  end;

  TSpriteSheetSetup = record
    startIdx, endIdx : integer;
    count  : smallint;

    width  : smallint;
    height : smallint;
    cols   : smallint;
    rows   : smallint;

    folderName : string;
    fileName   : string;

    selectedFile : string;
  end;

  TSpriteEncoder = class
  public
    curDir : string;

    spriteIndex : array[0..MAX_SPRITES - 1] of Longword;
    spriteSheet : TSpriteSheet;
    sprites : array[0..MAX_SPRITES - 1] of TSprite;

    sprite : TSprite;
    pixels : array of byte;
    pixelsSpriteSheet : array of byte;

    srcLineBuffer : array of byte;
    tarLineBuffer : array of byte;

    workDir   : string;
    imageSpriteSheet : TImage;

    bitmapSprite      : TSpriteBitmap;
    bitmapSpriteSheet : TSpriteBitmap;

    debugMemo  : TMemo;
    debugMode  : boolean;

    previewImage : TImgView32;
    previewImageMode : boolean;

    cMS : TMemoryStream;
  public
    procedure setWorkDir(wd : string);
    procedure setDebugConsole(memo : TMemo; dMode : boolean);
    procedure setPreviewImage(img : TImgView32; dMode : boolean);

    procedure loadSpriteInfo;
    procedure loadSpriteIndex;

    procedure setSpriteSheet(fn : string; _w, _h, _cs, _rs : smallint);
    procedure init(ssIdx, sprIdx : integer);
    procedure getPixelsFromSpriteSheet(ssIdx : integer);

    procedure encode;
    procedure createLineBuffer(h : integer);
    procedure encodeLineBuffer;
    procedure copyLineBufferToSpriteData(h : integer);
    procedure getBitArray(b : byte; var ba : array of byte);

    procedure open(sss : TSpriteSheetSetup);
    procedure close(sss : TSpriteSheetSetup);
    procedure save;

    procedure setImageSpriteSheet(img : TImage);
    procedure createSpriteSheetFile(ss : TSpriteSheetSetup);
    procedure createBitmapSpriteSheetHeader(ss : TSpriteSheetSetup);
    procedure loadBitmapPixels(ss: TSpriteSheetSetup; idx : integer);

    procedure createCustomSpriteSheetFile(ss : TSpriteSheetSetup; img : TImage; fn : string);
  end;

implementation

procedure TSpriteEncoder.setWorkDir(wd: string);
begin
  workDir := wd;
end;

procedure TSpriteEncoder.setDebugConsole(memo: TMemo; dMode: boolean);
begin
  debugMemo := memo;
  debugMode := dMode;
end;

procedure TSpriteEncoder.setPreviewImage(img: TImgView32; dMode : boolean);
begin
  previewImage := img;
  previewImageMode := dMode;
end;

procedure TSpriteEncoder.loadSpriteInfo;
var
  fp : TextFile;
  fn : string;
  dm : string;
  ts : tstringlist;
  cnt : integer;
begin
  ts := tstringlist.Create;;

  fn := curDir + '\engine\' + 'sprite-info.csv';
  assignfile(fp, fn);
  reset(fp);

  readln(fp, dm);
  cnt := 0;
  while not eof(fp) do begin
    readln(fp, dm);
    inc(cnt);
    ts.CommaText := dm;

    sprites[cnt - 1].ptr          := strtoint(ts[6]);
    sprites[cnt - 1].width        := strtoint(ts[11]);
    sprites[cnt - 1].height       := strtoint(ts[12]);
    sprites[cnt - 1].wquads       := strtoint(ts[13]);
    sprites[cnt - 1].center_x     := strtoint(ts[14]);
    sprites[cnt - 1].center_y     := strtoint(ts[15]);
    sprites[cnt - 1].field_20     := strtoint(ts[16]);
    sprites[cnt - 1].nlines_div4  := strtoint(ts[17]);
    sprites[cnt - 1].ordinal      := strtoint(ts[18]);

    sprites[cnt - 1].size         := strtoint(ts[2]);
    sprites[cnt - 1].dat_file     := strtoint(ts[7]);
    sprites[cnt - 1].dat_filename := ts[8];
  end;

  closefile(fp);
  ts.Free;
end;

(*
procedure TSpriteEncoder.setSpriteSheet(fn: string; _w, _h, _cs, _rs: smallint);
var
  ms : TMemoryStream;
  header : array of byte;
  buffer : array of byte;
  w, w2, h, sizePixel, sizeBitmap : integer;
  i, j : integer;
  bmpWidth : integer;
  offset256 : integer;
begin
  if (pos('-auto.bmp', fn) > 0) and (pos('goal-net-', fn) > 0) then begin
    offset256 := 256*4 - 17*4;
  end
  else begin
    offset256 := 0;
  end;

  setlength(header, 122 + offset256);

  spriteSheet.filename := fn;
  spriteSheet.width    := _w;
  spriteSheet.height   := _h;
  spriteSheet.cols     := _cs;
  spriteSheet.rows     := _rs;

  w  := spriteSheet.width * spriteSheet.cols;
  w2 := getBitmapWidth(spriteSheet.width * spriteSheet.cols);
  h  := spriteSheet.height * spriteSheet.rows;

  sizePixel  := w * h;
  sizeBitmap := getBitmapWidth(w) * h;

  ms := TMemoryStream.Create;
  setlength(buffer, sizeBitmap);
  ms.LoadFromFile(fn);
  ms.Read(header[0], 122 + offset256);
  ms.Read(buffer[0], sizeBitmap);
  ms.free;
  setlength(pixelsSpriteSheet, sizePixel);

  for j := 0 to h - 1 do begin
    for i := 0 to w - 1 do begin
      pixelsSpriteSheet[ i + w * j] := buffer[i + w2 * (h - 1 - j)];
    end;
  end;
end;
*)

function getBitmapWidth(w : integer) : integer;
begin
  result := (((w - 1) div 4) + 1) * 4;
end;

procedure TSpriteEncoder.setSpriteSheet(fn: string; _w, _h, _cs, _rs: smallint);
var
  ms : TMemoryStream;
  header1 : array of byte;
  header2 : array of byte;
  buffer : array of byte;
  w, w2, h, sizePixel, sizeBitmap : integer;
  i, j : integer;
  bmpWidth : integer;

  _bitmapFileHeader : TBitmapFileHeader;
  _bitmapInfoHeader : TBitmapInfoHeader;
  _colorIndex : array of TRGBQUAD;
  _colorSpace : array of byte;
  _colorSpaceSize : integer;
begin
  spriteSheet.filename := fn;
  spriteSheet.width    := _w;
  spriteSheet.height   := _h;
  spriteSheet.cols     := _cs;
  spriteSheet.rows     := _rs;

  w  := spriteSheet.width * spriteSheet.cols;
  w2 := getBitmapWidth(spriteSheet.width * spriteSheet.cols);
  h  := spriteSheet.height * spriteSheet.rows;

  sizePixel  := w * h;
  sizeBitmap := getBitmapWidth(w) * h;

  ms := TMemoryStream.Create;
  setlength(buffer, sizeBitmap);
  ms.LoadFromFile(fn);

  ms.Read(_bitmapFileHeader, sizeof(_bitmapFileHeader));
  ms.Read(_bitmapInfoHeader, sizeof(_bitmapInfoHeader));

  _colorSpaceSize := _bitmapInfoHeader.biSize - 40;
  if _colorSpaceSize <> 0 then begin
    SetLength(_colorSpace, _colorSpaceSize);
    ms.Read(_colorSpace[0], _colorSpaceSize);
  end;

  setlength(_colorIndex, _bitmapInfoHeader.biClrUsed);
  ms.Read(_colorIndex[0], _bitmapInfoHeader.biClrUsed * 4);
  ms.Read(buffer[0], sizeBitmap);
  ms.free;

  setlength(pixelsSpriteSheet, sizePixel);
  for j := 0 to h - 1 do begin
    for i := 0 to w - 1 do begin
      pixelsSpriteSheet[ i + w * j] := buffer[i + w2 * (h - 1 - j)];
    end;
  end;
end;

procedure TSpriteEncoder.getPixelsFromSpriteSheet(ssIdx : integer);
var
  i, j : integer;
  rPos, cPos : integer;
  s : string;
begin
  s := '';
  rPos := (ssIdx div spriteSheet.cols) * spriteSheet.height;
  cPos := (ssIdx mod spriteSheet.cols) * spriteSheet.width;

  for j := 0 to sprite.height - 1 do begin
    if debugMode = true then s := '';
    for i := 0 to sprite.width - 1 do begin
      pixels[i + sprite.width * j] :=
        pixelsSpriteSheet[(cPos + i) + (spriteSheet.cols * spriteSheet.width) * (rPos + j)];
      if debugMode = true then s := s + inttohex(pixels[i + sprite.width * j], 2) + ' ';
    end;
    if debugMode = true then debugMemo.Lines.Add(s);
  end;
  if debugMode = true then debugMemo.Lines.Add('');
end;

// ssIdx  : Index of sprite sheet
// sprIdx : Index of sprite(info)
procedure TSpriteEncoder.init(ssIdx, sprIdx : integer);
begin
  sprite := sprites[sprIdx];

  setlength(sprite.data,   sprite.wquads * 8 * sprite.height);
  setlength(pixels,        sprite.width * 8 * sprite.height);
  setlength(srcLineBuffer, sprite.wquads * 8 * 8);
  setlength(tarLineBuffer, sprite.wquads * 8 * 8);

  ZeroMemory(@sprite.data[0],   sprite.wquads * 8 * sprite.height);
  ZeroMemory(@pixels[0],        sprite.width * 8 * sprite.height);
  ZeroMemory(@srcLineBuffer[0], sprite.wquads * 8 * 8);
  ZeroMemory(@tarLineBuffer[0], sprite.wquads * 8 * 8);

  getPixelsFromSpriteSheet(ssIdx);
end;

function getBit(x, n : integer) : integer;
begin
  Result := (x and (1 shl n)) shr n;
end;

function setBit(x, n : integer) : integer;
begin
  Result := (x or (1 shl n));
end;

procedure TSpriteEncoder.getBitArray(b: byte; var ba: array of byte);
var
   i : integer;
begin
   for i := 0 to 3 do begin
     ba[3 - i] := getBit(b, i);
   end;
end;

procedure TSpriteEncoder.save;
var
   offset : integer;
begin
   // Save
   if sprite.dat_filename = 'BENCH.DAT' then begin
     offset := sprites[1179].ptr - 24;
   end
   else begin
     offset := 0;
   end;

   cMS.Seek(sprite.ptr - 24 - offset, soFromBeginning);

   cMS.Write(sprite.ptr, sizeof(sprite.ptr));
   cMS.Write(sprite.unk1[0], 6);

   cMS.Write(sprite.width, sizeof(sprite.width));
   cMS.Write(sprite.height, sizeof(sprite.height));
   cMS.Write(sprite.wquads, sizeof(sprite.wquads));
   cMS.Write(sprite.center_x, sizeof(sprite.center_x));
   cMS.Write(sprite.center_y, sizeof(sprite.center_y));

   cMS.Write(sprite.field_20, sizeof(sprite.field_20));
   cMS.Write(sprite.nlines_div4, sizeof(sprite.nlines_div4));
   cMS.Write(sprite.ordinal, sizeof(sprite.ordinal));

   cMS.Write(sprite.data[0], sprite.wquads * 8 * sprite.height);
end;

procedure TSpriteEncoder.setImageSpriteSheet(img: TImage);
begin
  imageSpriteSheet := img;
end;

procedure TSpriteEncoder.createSpriteSheetFile(ss: TSpriteSheetSetup);
var
   i, j, k : integer;
   x, y : integer;
   ms : TMemoryStream;
   size : integer;
   w, w2, h : integer;
   s : string;
   p : integer;
   fn : string;
   _cnt : integer;
begin
   s := '';
   ms := TMemoryStream.Create;

   spriteSheet.width  := ss.width;
   spriteSheet.height := ss.height;
   spriteSheet.cols   := ss.cols;
   spriteSheet.rows   := ss.rows;
   spriteSheet.folderName := ss.folderName;
   spriteSheet.fileName := ss.fileName;

   createBitmapSpriteSheetHeader(ss);

   _cnt := 0;
   for k := ss.startIdx to ss.endIdx do begin
   //for k := 0 to 0 do begin
     loadBitmapPixels(ss, k);

     x := ((k - ss.startIdx) mod spriteSheet.cols) * spriteSheet.width;
     y := ((k - ss.startIdx) div spriteSheet.cols) * spriteSheet.height;

     //debugMemo.Lines.Add('i=' + inttostr(k - ss.startIdx) + ', ' + 'x=' + inttostr(x) + ', ' + 'y=' + inttostr(y));

     for j := 0 to sprites[k].height - 1 do begin
       if debugMode = true then s := '';
       for i := 0 to sprites[k].width - 1 do begin
         bitmapSpriteSheet.pixels[(x + i) + (spriteSheet.width * spriteSheet.cols) * (y + j)] :=
              bitmapSprite.pixels[i + sprites[k].width * j];
         if debugMode = true then
           s := s +
             inttohex( bitmapSpriteSheet.pixels[(x + i) + (spriteSheet.width * spriteSheet.cols) * (y + j)], 2) + ' ';
         inc(_cnt);
       end;
       if debugMode = true then debugMemo.Lines.Add(s);
     end;
     if debugMode = true then debugMemo.Lines.Add('');
   end;
   //debugMemo.Lines.Add('_cnt=' + inttostr(_cnt));
   //debugMemo.Lines.Add('');

   w  := spriteSheet.width * spriteSheet.cols;
   w2 := getBitmapWidth(spriteSheet.width * spriteSheet.cols);
   h  := spriteSheet.height * spriteSheet.rows;
   for j := 0 to h - 1 do begin
     //s := '';
     for i := 0 to w - 1 do begin
       bitmapSpriteSheet.buffer[i + w2 * (h - 1 - j)] := bitmapSpriteSheet.pixels[ i + w * j];
       //bitmapSpriteSheet.buffer[i + w2 * j] := bitmapSpriteSheet.pixels[ i + w * j];
       //s := s + inttohex( bitmapSpriteSheet.pixels[ i + (spriteSheet.width * spriteSheet.cols) * j], 2 ) + ' ';
     end;
     //debugMemo.Lines.Add(s);
   end;
   //debugMemo.Lines.Add('');

   ms.Clear;
   ms.Write(bitmapSpriteSheet.bitmapFileHeader, sizeof(bitmapSpriteSheet.bitmapFileHeader));
   ms.Write(bitmapSpriteSheet.bitmapInfoHeader, sizeof(bitmapSpriteSheet.bitmapInfoHeader));
   ms.Write(bitmapSpriteSheet.colorIndex[0], 17 * 4);
   size := getBitmapWidth(spriteSheet.width * spriteSheet.cols) * spriteSheet.height * spriteSheet.rows;

   ms.Write(bitmapSpriteSheet.buffer[0], size);
   CreateDir(curDir + '\engine\sprite-sheet');
   CreateDir(curDir + '\engine\sprite-sheet\' + spriteSheet.folderName);
   CreateDir(curDir + '\engine\sprite-sheet\' + spriteSheet.folderName + '\' + spriteSheet.fileName);
   fn := curDir + '\engine\sprite-sheet\' + spriteSheet.folderName + '\' + spriteSheet.fileName + '\' + spriteSheet.fileName + '-default.bmp';
   ms.SaveToFile(fn);
   ms.Free;

   if previewImageMode = true then begin
     previewImage.Bitmap.LoadFromFile(fn);
     //previewImage.Scale := frmMain.getPreviewImageScale;
   end;
end;

procedure TSpriteEncoder.loadBitmapPixels(ss: TSpriteSheetSetup; idx : integer);
var
  ms : TMemoryStream;
  w, h, size, size2, w2, r, c : integer;
  fn : string;
  s : string;
begin
  if ss.folderName = 'team2' then begin
    fn := curDir + '\engine\bmp\work\team2\' + format('spr%.4d', [idx]) + '.bmp';
  end
  else begin
    fn := curDir + '\engine\bmp\work\' + format('spr%.4d', [idx]) + '.bmp';
  end;

  w := sprites[idx].width;
  h := sprites[idx].height;
  size  := w * h;
  w2 := (((w - 1) div 4) + 1) * 4;
  size2 := w2 * h;
  setlength(bitmapSprite.buffer, size2);
  setlength(bitmapSprite.pixels, size);
  ZeroMemory(@bitmapSprite.buffer[0], size2);
  ZeroMemory(@bitmapSprite.pixels[0], size);

  ms := TMemoryStream.Create;
  ms.LoadFromFile(fn);
  ms.Read(bitmapSprite.bitmapFileHeader, sizeof(bitmapSprite.bitmapFileHeader));
  ms.Read(bitmapSprite.bitmapInfoHeader, sizeof(bitmapSprite.bitmapInfoHeader));
  ms.Read(bitmapSprite.colorIndex[0], 17 * 4);
  ms.Read(bitmapSprite.buffer[0], size2);
  ms.free;

  s := '';
  for r := 0 to h - 1 do begin
    if debugMode = true then s := '';
    for c := 0 to w - 1 do begin
      bitmapSprite.pixels[c + w * r] := bitmapSprite.buffer[c + w2 * (h - 1 - r)];
      if debugMode = true then s := s + inttohex( bitmapSprite.pixels[c + w * r], 2) + ' ';
    end;
    if debugMode = true then debugMemo.Lines.Add(s);
  end;
end;

procedure TSpriteEncoder.createBitmapSpriteSheetHeader(ss : TSpriteSheetSetup);
var
  w, w2, h, size, size2, i : integer;
begin
  with bitmapSpriteSheet.bitmapFileHeader do begin
    bfType := 19778;
    w  := spriteSheet.width  * spriteSheet.cols;
    h  := spriteSheet.height * spriteSheet.rows;
    w2 := (((w - 1) div 4) + 1) * 4;
    bfSize := w2 * h + 122;
    bfReserved1 := 0;
    bfReserved2 := 0;
    bfOffBits := 122;
  end;

  with bitmapSpriteSheet.bitmapInfoHeader do begin
    biSize := 40;
    biWidth := w;
    biHeight := h;
    biPlanes := 1;
    biBitCount := 8;
    biCompression := 0;
    biSizeImage := w * h;
    biXPelsPerMeter := 0;
    biYPelsPerMeter := 0;
    biClrUsed := 17;
    biClrImportant := 17;
  end;

  if (ss.startIdx = 1209) or (ss.startIdx = 1241) then begin

  with bitmapSpriteSheet.colorIndex[0] do begin
    //rgbRed :=   0; rgbGreen := 152;  rgbBlue := 252;   rgbReserved := 0;
    rgbRed := 112; rgbGreen := 144;  rgbBlue :=   0;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[1] do begin
    rgbRed :=  80; rgbGreen :=  80;  rgbBlue :=  80;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[2] do begin
    rgbRed := 112; rgbGreen := 112;  rgbBlue := 112;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[3] do begin
    rgbRed :=  32; rgbGreen :=  32;  rgbBlue :=  32;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[4] do begin
    rgbRed := 240; rgbGreen :=   0;  rgbBlue :=   0;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[5] do begin
    rgbRed := 240; rgbGreen :=  112; rgbBlue := 112;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[6] do begin
    rgbRed := 128; rgbGreen := 128;  rgbBlue := 128;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[7] do begin
    rgbRed := 144; rgbGreen := 144;  rgbBlue := 144;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[8] do begin
    rgbRed := 160; rgbGreen := 160;  rgbBlue := 160;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[9] do begin
    rgbRed := 176; rgbGreen := 176;  rgbBlue := 176;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[10] do begin
    rgbRed := 240; rgbGreen := 176;  rgbBlue := 176;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[11] do begin
    rgbRed := 192; rgbGreen := 192;  rgbBlue := 192;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[12] do begin
    rgbRed := 208; rgbGreen := 208;  rgbBlue := 208;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[13] do begin
    rgbRed := 224; rgbGreen := 224;  rgbBlue := 224;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[14] do begin
    rgbRed := 240; rgbGreen := 240;  rgbBlue := 240;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[15] do begin
    rgbRed := 252; rgbGreen :=  76;  rgbBlue :=  76;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[16] do begin
    rgbRed := 112; rgbGreen := 144;  rgbBlue :=   0;   rgbReserved := 0;
  end;

  end
  else begin

  with bitmapSpriteSheet.colorIndex[0] do begin
    rgbRed := 112; rgbGreen := 144;  rgbBlue :=   0;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[1] do begin
    rgbRed := 180; rgbGreen := 180;  rgbBlue := 180;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[2] do begin
    rgbRed := 252; rgbGreen := 252;  rgbBlue := 252;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[3] do begin
    rgbRed := 0;   rgbGreen := 0;    rgbBlue :=   0;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[4] do begin
    rgbRed := 108; rgbGreen := 36;   rgbBlue :=   0;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[5] do begin
    rgbRed := 180; rgbGreen := 72;   rgbBlue :=   0;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[6] do begin
    rgbRed := 252; rgbGreen := 108;  rgbBlue :=   0;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[7] do begin
    rgbRed := 108; rgbGreen := 108;  rgbBlue := 108;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[8] do begin
    rgbRed := 36;  rgbGreen := 36;   rgbBlue :=  36;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[9] do begin
    rgbRed := 72;  rgbGreen := 72;   rgbBlue :=  72;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[10] do begin
    rgbRed := 252; rgbGreen := 0;    rgbBlue :=   0;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[11] do begin
    rgbRed := 0;   rgbGreen := 0;    rgbBlue := 252;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[12] do begin
    rgbRed := 108; rgbGreen := 0;    rgbBlue :=  36;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[13] do begin
    rgbRed := 144; rgbGreen := 144;  rgbBlue := 252;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[14] do begin
    rgbRed := 36;  rgbGreen := 144;  rgbBlue :=   0;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[15] do begin
    rgbRed := 252; rgbGreen := 252;  rgbBlue :=   0;   rgbReserved := 0;
  end;
  with bitmapSpriteSheet.colorIndex[16] do begin
    rgbRed := 112; rgbGreen := 144;  rgbBlue :=   0;   rgbReserved := 0;
  end;

  end;

  size  := (w + 1) * (h + 1);
  size2 := w2 * h;
  setlength(bitmapSpriteSheet.buffer, size2);
  setlength(bitmapSpriteSheet.pixels, size);
  //debugMemo.Lines.add('size of bitmapSpriteSheet.pixels=(' + inttostr(w) + ', ' + inttostr(h) + ')');
  //debugMemo.Lines.add('size of bitmapSpriteSheet.pixels=' + inttostr(size));

  ZeroMemory(@bitmapSpriteSheet.buffer[0], size2);
  ZeroMemory(@bitmapSpriteSheet.pixels[0], size);
end;

procedure TSpriteEncoder.loadSpriteIndex;
var
   fn : string;
   ms : TMemoryStream;
begin
   fn := 'sprite.dat';
   ms := TMemoryStream.Create;
   ms.LoadFromFile(workDir + '\' + fn);
   ms.Read(spriteIndex[0], MAX_SPRITES * sizeof(Longword));
   ms.Free;
end;

procedure TSpriteEncoder.createLineBuffer(h : integer);
var
   i, j, cnt : integer;
   b : byte;
   ba : array of byte;
   s : string;
begin
   setlength(ba, 4);

   cnt := 0;
   for i := 0 to sprite.width - 1 do begin
     b := pixels[i + sprite.width * h];
     getBitArray(b, ba);

     for j := 0 to 3 do begin
       srcLineBuffer[cnt] := ba[j];
       inc(cnt);
     end;
   end;

   if debugMode = true then begin
      s := '';
      for i := 0 to sprite.wquads * 8 * 8 - 1 do begin
           s := s + inttostr(srcLineBuffer[i]);
           if (i + 1) mod 4 = 0 then s := s + ' ';
           if (i + 1) mod 8 = 0 then s := s + ' ';
      end;
      debugMemo.Lines.add(s);
   end;
end;

procedure TSpriteEncoder.encodeLineBuffer;
var
   bpp, px, idx : integer;
   cnt : integer;
   s : string;
   i : integer;
   bitPerPlane : integer;
begin
   cnt := 0;
   bitPerPlane := sprite.wquads * 8 * trunc(8 / 4);
   for bpp := 3 downto 0 do begin
     for px := 0 to bitPerPlane - 1 do begin
        idx := bpp + px * 4;
        tarLineBuffer[cnt] := srcLineBuffer[idx];
        inc(cnt);
     end;
   end;

   if debugMode = true then begin
      s := '';
      for i := 0 to sprite.wquads * 8 * 8 - 1 do begin
          s := s + inttostr(tarLineBuffer[i]);
          if (i + 1) mod 4 = 0 then s := s + ' ';
          if (i + 1) mod 8 = 0 then s := s + ' ';
      end;
      debugMemo.Lines.add(s);
   end;
end;

procedure TSpriteEncoder.copyLineBufferToSpriteData(h: integer);
var
   i, k : integer;
   bb, b, cnt : integer;
   s : string;
begin
  cnt := 0;
  for i := 0 to sprite.wquads * 8 - 1 do begin
      bb := 0;
      for k := 0 to 7 do begin
          b := tarLineBuffer[cnt];
          if b = 1 then bb := setBit(bb, 7 - k);
          inc(cnt);
      end;
      sprite.data[i + sprite.wquads * 8 * h] := bb;
  end;

   if debugMode = true then begin
      s := '';
      for i := 0 to sprite.wquads * 8 - 1 do begin
          s := s + inttohex(sprite.data[i + sprite.wquads * 8 * h], 2) + StringOfChar(' ', 9);
      end;
      debugMemo.Lines.add(s);
   end;
end;

procedure TSpriteEncoder.encode;
var
   h : integer;
begin
   for h := 0 to sprite.height - 1 do begin
       createLineBuffer(h);
       encodeLineBuffer;
       copyLineBufferToSpriteData(h);
       if debugMode = true then begin
          debugMemo.Lines.add('');
       end;
   end;
end;

procedure TSpriteEncoder.close(sss: TSpriteSheetSetup);
var
  fn : string;
begin
  if sss.folderName = 'team2' then begin
    fn := 'TEAM2.DAT';
  end
  else begin
    fn := sprites[sss.startIdx].dat_filename;
  end;

  cMS.SaveToFile(workDir + '\' + fn);
  cMS.Free;
end;

procedure TSpriteEncoder.open(sss: TSpriteSheetSetup);
var
  fn : string;
begin
  if sss.folderName = 'team2' then begin
    fn := 'TEAM2.DAT';
  end
  else begin
    fn := sprites[sss.startIdx].dat_filename;
  end;

  cMS := TMemoryStream.Create;
  cMS.LoadFromFile(workDir + '\' + fn);
end;

procedure TSpriteEncoder.createCustomSpriteSheetFile(ss: TSpriteSheetSetup;
  img: TImage; fn : string);
var
   i, j, k : integer;
   ms : TMemoryStream;
   size : integer;
   w, w2, h : integer;
   fullFn : string;
   p : TColor32;
   r, g, b, ci : integer;
begin
   ms := TMemoryStream.Create;

   spriteSheet.width  := ss.width;
   spriteSheet.height := ss.height;
   spriteSheet.cols   := ss.cols;
   spriteSheet.rows   := ss.rows;
   spriteSheet.folderName := ss.folderName;
   spriteSheet.fileName := ss.fileName;

   createBitmapSpriteSheetHeader(ss);

   w  := spriteSheet.width * spriteSheet.cols;
   w2 := getBitmapWidth(spriteSheet.width * spriteSheet.cols);
   h  := spriteSheet.height * spriteSheet.rows;

   // fill pixels
   for j := 0 to h - 1 do begin
     for i := 0 to w - 1 do begin
       p := img.Canvas.Pixels[i, j];
       r := GetRValue(p);
       g := GetGValue(p);
       b := GetBValue(p);

       ci := 0;
       for k := 0 to 16 do begin
         if (r = bitmapSpriteSheet.colorIndex[k].rgbRed)   and
            (g = bitmapSpriteSheet.colorIndex[k].rgbGreen) and
            (b = bitmapSpriteSheet.colorIndex[k].rgbBlue)  then begin
            ci := k;
            break;
         end;
       end;
       bitmapSpriteSheet.pixels[ i + w * j] := ci;
     end;
   end;

   // fill buffer
   for j := 0 to h - 1 do begin
     for i := 0 to w - 1 do begin
       bitmapSpriteSheet.buffer[i + w2 * (h - 1 - j)] := bitmapSpriteSheet.pixels[ i + w * j];
     end;
   end;

   ms.Clear;
   ms.Write(bitmapSpriteSheet.bitmapFileHeader, sizeof(bitmapSpriteSheet.bitmapFileHeader));
   ms.Write(bitmapSpriteSheet.bitmapInfoHeader, sizeof(bitmapSpriteSheet.bitmapInfoHeader));
   ms.Write(bitmapSpriteSheet.colorIndex[0], 17 * 4);
   size := getBitmapWidth(spriteSheet.width * spriteSheet.cols) * spriteSheet.height * spriteSheet.rows;

   ms.Write(bitmapSpriteSheet.buffer[0], size);
   fullFn := curDir + '\engine\sprite-sheet\' + spriteSheet.folderName + '\' + spriteSheet.fileName + '\' + fn;
   ms.SaveToFile(fullFn);
   ms.Free;

   if previewImageMode = true then begin
     previewImage.Bitmap.LoadFromFile(fullFn);
     //previewImage.Scale := frmMain.getPreviewImageScale;
   end;
end;

end.
