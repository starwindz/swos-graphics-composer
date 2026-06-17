unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Windows, Classes, SysUtils, Forms, Controls, Graphics, Dialogs, fileutil;

type
  TSpriteSheetSetupAmiga = record
    folder : string;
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

  { TForm1 }
  TAmigaEncoder = class
  public
    pitch_matrix_byte : array[0..54, 0..41] of integer;
    pitch_matrix : array[0..54, 0..41] of TMapping;
    pitch_bitmap : TPitchBitmapsItem;
    pitch_sprite : array of TPitchBitmapItem;
    pitch_sprite_cnt : integer;

    input_pixel : array[0..15] of byte;
    output_byte : array[0..7] of byte;
    proc_bin : string;

  public
    procedure makeRaw(sss : TSpriteSheetSetupAmiga; bmp : TBitmap);
    procedure makeMap(bmp : TBitmap; pIdx : integer);

    function dec2bin(DEC : LONGINT; len : integer): string;
    function bin2dec(BIN : string): LONGINT;

    function pitchMatrixProcessing(zj, zi: integer): integer;
    function isSameMatrix(za : TPitchBitmapItem; zb : TPitchBitmapItem) : boolean;
    procedure makeWord;

    procedure rncPack(fn : string);
    procedure runExeAndWait(exe, param : string);
  end;

  TForm1 = class(TForm)
    procedure FormCreate(Sender: TObject);
  private

  public

  end;

var
  Form1: TForm1;
  gCurDir : string;

implementation

{$R *.lfm}

{ TForm1 }

function TAmigaEncoder.dec2bin(DEC: LONGINT; len : integer): string;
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

function TAmigaEncoder.bin2dec(BIN: string): LONGINT;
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

procedure TAmigaEncoder.runExeAndWait(exe, param : string);
begin

end;

procedure TAmigaEncoder.rncPack(fn : string);
var
  exe, param : string;
begin
  exe := gCurDir + '\amiga\rnc\rnc-tool.exe';
  param := ' p ' + '"' + fn + '"' + ' ' + '"' + gCurDir + '\amiga\rnc\temp.dat' + '"';

  runExeAndWait(exe, param);
  CopyFile(pchar(gCurDir + '\amiga\rnc\temp.dat'), pchar(fn), false);
end;

procedure TAmigaEncoder.makeRaw(sss : TSpriteSheetSetupAmiga; bmp : TBitmap);
var
  w, w8, h : integer;
  row : pByteArray;
  i, j, x, y, b : integer;

  buffer : array of array of byte;
  bin : string;
  bpp : array[0..3] of string;
  bin8 : array of string;
  array8 : array of byte;

  ms : TMemoryStream;
  fn : string;
begin
  // set dimension
  w := bmp.Width;
  w8 := trunc(w / 8);
  h := bmp.Height;
  setlength(buffer, w, h);
  setlength(bin8, w8);
  setlength(array8, w8);

  // init buffer
  for j := 0 to h - 1 do begin
    row := bmp.ScanLine[j];
    for i := 0 to w - 1 do begin
      buffer[i, j] := row[i];
    end;
  end;

  // Create memory stream
  ms := TMemoryStream.Create;
  ms.Clear;

  // make .raw
  for j := 0 to h - 1 do begin
    bin := '';
    for i := 0 to w - 1 do begin
      bin := bin + dec2bin(buffer[j, i], 4);
    end;

    for b := 0 to 3 do begin
      bpp[b] := '';
      for i := 0 to w - 1 do begin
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
      ms.write(array8, sizeof(array8));
    end;
  end;

  // save to .raw
  fn := gCurDir + '\amiga\amiga-swos\HDF_Files\grafs\' + sss.folder + '.raw';
  ms.SaveToFile(fn);
  ms.Free;

  // run rnc pack
  rncPack(fn);
end;

function TAmigaEncoder.isSameMatrix(za, zb: TPitchBitmapItem): boolean;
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

function TAmigaEncoder.pitchMatrixProcessing(zj, zi: integer): integer;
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

procedure TAmigaEncoder.makeWord;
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

procedure TAmigaEncoder.makeMap(bmp : TBitmap; pIdx : integer);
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

  // set dimension
  w := bmp.Width;
  h := bmp.Height;
  setlength(buffer, w, h);

  // init buffer
  for j := 0 to h - 1 do begin
    row := bmp.ScanLine[j];
    for i := 0 to w - 1 do begin
      buffer[i, j] := row[i];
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

  // save to .map
  fn := gCurDir + '\amiga\amiga-swos\HDF_Files\grafs\pitch' + inttostr(pIdx + 1) + '.map';
  ms.SaveToFile(fn);
  ms.Free;

  // run rnc pack
  rncPack(fn);
end;

procedure TForm1.FormCreate(Sender: TObject);
begin

end;

end.