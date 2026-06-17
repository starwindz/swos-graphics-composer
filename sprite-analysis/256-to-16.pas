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
    function getDistance(p1, p2 : TMaxLogPalette) : integer; 
    function getNearestPal(i : integer) : integer;
    function searchPal256Index(c: integer): integer; 
    procedure convert(bmp256, bmp16 : TBitmap);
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
begin
  bmp := TBitmap.Create;

  bmp.LoadFromFile(gCurDir + '\engine\palettes\normal.bmp');
  GetPaletteEntries(bmp.Palette, 0, 256, pal256.palPalEntry); 
 
  bmp.LoadFromFile(gCurDir + '\engine\palettes\normal-amiga.bmp');
  GetPaletteEntries(bmp.Palette, 0, 16, pal16.palPalEntry); 

  bmp.free;
end; 

function TAmigaPaletteConverter.getDistance(p1, p2 : TMaxLogPalette) : integer;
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
 
  result := power(abs(r1 - r2)) + power(abs(g1 - g2)) + power(abs(b1 - b2));
end;

function TAmigaPaletteConverter.getNearestPal(i : integer) : integer;
var
  distance, minDistance : integer;
  pIndex := 0;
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

function TAmigaPaletteConverter.searchPal256Index(c: integer): integer;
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

procedure TAmigaPaletteConverter.convert(bmp256, bmp16 : TBitmap);
var
  i, j : integer;
  x, y : integer;
  c, p256Index, p16Index : integer;
  r, g, b : integer;
begin
  bmp16.LoadFromFile(gCurDir + '\engine\palettes\normal-amiga.bmp');

  // Create palette conversion table
  if convTableCreated = False then begin
    for i := 0 to 255 do begin
      convTable[i] := getNearestPal(i); 
    end;
    convTableCreated := true;
  end;

  // Convert palette
  for y := 0 to 880 - 1 do begin
    for x := 0 to 672 - 1 do begin
      c := bmp256.Canvas.Pixels[x, y];
      p256Index := searchPal256Index(c);
      p16Index := convTable[p256Index];
     
      r := pal16.palPalEntry[p16Index].peRed;
      g := pal16.palPalEntry[p16Index].peGreen;
      b := pal16.palPalEntry[p16Index].peBlue;
     
      bmp16.Canvas.Pixels[x, y] := RGB(r, g, b); 
    end;
  end;
end;