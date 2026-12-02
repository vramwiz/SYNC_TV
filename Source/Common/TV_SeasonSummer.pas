unit TV_SeasonSummer;

// Copyright (c) 2026 VRAMの魔術師
// SPDX-License-Identifier: GPL-3.0-only
// こいのぼりからひまわり畑まで、5～8月の季節番組を描く。

interface

uses TV_Canvas;

// Phase は周期内の位置（0以上1未満）。背景からテロップまでを Canvas の番組面に描く。
// 描画フレームと資源の所有権は呼び出し元にある。
procedure DrawKoinobori(Canvas: TTVCanvas; Phase: Double);
procedure DrawRainySeason(Canvas: TTVCanvas; Phase: Double);
procedure DrawTanabata(Canvas: TTVCanvas; Phase: Double);
procedure DrawBeach(Canvas: TTVCanvas; Phase: Double);
procedure DrawFireworks(Canvas: TTVCanvas; Phase: Double);
procedure DrawSunflowerField(Canvas: TTVCanvas; Phase: Double);

implementation

uses System.Math, TV_Timeline, TV_Artwork, TV_SeasonArt;

procedure DrawCarpStreamer(Canvas: TTVCanvas; X,Y,Scale: Single; Phase: Double;
  Paint,Light: TTVColor);
var
  Tail,Middle,RowY: Single;
  Column,Row: Integer;
begin
  Tail := 22*SeasonWave(Phase,2)+9*SeasonWave(Phase,3);
  Middle := 11*SeasonWave(Phase-0.11,2);
  Canvas.Transform(X,Y,Scale);
  Canvas.Path([M,0,-28,C,63,-37,119,-30+Middle,191,-20+Tail*0.48,
    C,224,-25+Tail*0.75,255,-35+Tail,284,-43+Tail,
    L,265,Tail,L,284,41+Tail,
    C,246,30+Tail,225,25+Tail*0.65,191,19+Tail*0.48,
    C,115,33+Middle,50,35,0,27,Z],Paint);
  Canvas.Path([M,1,-26,C,69,-35,145,-23+Middle,202,-16+Tail*0.5,
    C,147,-6+Middle,68,7,1,8,Z],Light,'',0.65);
  for Column := 0 to 4 do
    for Row := -1 to 1 do
    begin
      RowY := Row*(15-Column)+Middle*Column/4;
      Canvas.Stroke([M,76+Column*27,RowY-6,C,99+Column*27,RowY-10,
        102+Column*27,RowY+6,76+Column*27,RowY+6],Light,2.2);
    end;
  Canvas.Ellipse(38,-6,17,17,$ECDDC0);
  Canvas.Ellipse(39,-6,10,10,$2E3037);
  Canvas.Ellipse(36,-10,3,3,$FFF2D6);
  Canvas.Ellipse(1,0,7,26,Light);
  Canvas.Ellipse(0,0,4,19,$4B4650);
  Canvas.Transform(0,0);
end;

procedure DrawKoinobori(Canvas: TTVCanvas; Phase: Double);
begin
  Canvas.Shade(0,0,960,540,$6991A8,$DBDFCC);
  DrawCloud(Canvas,183+35*SeasonWave(Phase),115,1.75,$E6E3D3);
  DrawCloud(Canvas,727+33*SeasonWave(Phase+0.22),92,1.39,$F4E9D4);
  DrawCloud(Canvas,873+19*SeasonWave(Phase+0.35),248,1.17,$E5E3D0);
  Canvas.Path([M,0,427,L,121,339,L,273,395,L,415,324,L,540,382,L,704,316,L,866,352,
    L,960,322,L,960,540,L,0,540,Z],$889D86,'carp distant hills');
  Canvas.Path([M,0,432,C,174,390,330,443,470,430,C,667,405,826,390,960,430,
    L,960,540,L,0,540,Z],$657B69,'carp near hills');
  Canvas.Line(266,527,275,75,10,$68696B);
  Canvas.Line(269,526,278,77,2,$C3B6A3);
  Canvas.Ellipse(275,67,14,14,$CBA26D);
  Canvas.Line(279,91,362,121,2.4,$665F5D);
  Canvas.Stroke([M,360,116,L,349,241,L,331,359],$5D6166,2.3,'carp rope');
  DrawCarpStreamer(Canvas,359,126,1.37,Phase,$424D5F,$87949A);
  DrawCarpStreamer(Canvas,346,239,1.14,Phase-0.13,$A55754,$D28E77);
  DrawCarpStreamer(Canvas,331,342,0.86,Phase-0.27,$497986,$90B0AE);
  DrawSeasonCaption(Canvas,'5月','空を泳ぐこいのぼり',$CADCB2);
end;

procedure DrawHydrangea(Canvas: TTVCanvas; X,Y,Scale: Single; Paint: TTVColor; Seed: Cardinal);
var
  Index: Integer;
  Angle,Distance,CX,CY,Size: Single;
  Color: TTVColor;
begin
  Canvas.Transform(X,Y,Scale);
  Canvas.Ellipse(0,0,56,43,TVColorMix(Paint,$373B58,0.38));
  for Index := 0 to 24 do
  begin
    Angle := Index*2.39996;
    Distance := 10+43*Sqrt(Index/24);
    CX := Cos(Angle)*Distance;
    CY := Sin(Angle)*Distance*0.72;
    Size := 5+4*SeasonVariation(Seed+Cardinal(Index));
    Color := TVColorMix(Paint,$ECE4ED,SeasonVariation(Seed+Cardinal(Index+25))*0.65);
    Canvas.Ellipse(CX-Size*0.55,CY,Size,Size*0.56,Color);
    Canvas.Ellipse(CX+Size*0.55,CY,Size,Size*0.56,Color);
    Canvas.Ellipse(CX,CY-Size*0.48,Size*0.62,Size,Color);
    Canvas.Ellipse(CX,CY+Size*0.48,Size*0.62,Size,Color);
    Canvas.Ellipse(CX,CY,1.7,1.55,$E5DDD1);
  end;
  Canvas.Transform(0,0);
end;

procedure DrawRainRipple(Canvas: TTVCanvas; X,Y,Scale: Single; Position: Double);
var
  Radius, Height, Opacity: Single;
begin
  Radius := Scale*(3+34*Position);
  Height := Radius*0.19;
  Opacity := Scale*Min(Sin(Pi*Position)*1.7,1)*(1-Position);
  Canvas.Stroke([M,X-Radius,Y,C,X-Radius,Y-Height,X+Radius,Y-Height,X+Radius,Y,
    C,X+Radius,Y+Height,X-Radius,Y+Height,X-Radius,Y],$C5D6D4,1.6, '',Opacity);
end;

procedure DrawHydrangeaPlant(Canvas: TTVCanvas; X,RootY,Height,Scale: Single;
  Phase: Double; Paint: TTVColor; Seed: Cardinal);
var
  Sway, Lean, LeafY: Single;
begin
  // 根元を固定し、茎の先端と花房に同じ変位を与える。
  Sway := Scale*(6.4*SeasonWave(Phase)+1.8*SeasonWave(Phase+0.16,2));
  Lean := Sway*0.57;
  LeafY := RootY-Height*0.42;
  Canvas.Stroke([M,X,RootY,C,X-5,LeafY+24,X+Lean,LeafY,X+Sway,RootY-Height],$435B52,5*Scale);
  Canvas.Path([M,X+Lean,LeafY+10,C,X-20,LeafY+12,X-39+Lean,LeafY-6,X-47+Lean,LeafY-22,
    C,X-24+Lean,LeafY-22,X-5+Lean,LeafY-10,X+Lean,LeafY+10,Z],$526E61);
  Canvas.Path([M,X+Lean,LeafY+9,C,X+15+Lean,LeafY-10,X+35+Lean,LeafY-29,X+50+Lean,LeafY-20,
    C,X+42+Lean,LeafY-2,X+19+Lean,LeafY+8,X+Lean,LeafY+9,Z],$617C67);
  Canvas.Line(X+Lean,LeafY+9,X+34+Lean,LeafY-11,1.7,$87A089,0.74);
  Canvas.Line(X+Lean,LeafY+10,X-34+Lean,LeafY-14,1.5,$7D9986,0.69);
  DrawHydrangea(Canvas,X+Sway,RootY-Height,Scale,Paint,Seed);
end;

procedure DrawSnail(Canvas: TTVCanvas; X,Y,Scale: Single; Phase: Double);
var
  Feel: Single;
begin
  Feel := 2.7*SeasonWave(Phase,2);
  Canvas.Transform(X,Y,Scale);
  Canvas.Ellipse(0,3,48,7,$35494B,0.72);
  Canvas.Path([M,-44,0,C,-26,-10,-20,-13,-1,-11,L,21,-9,C,28,-15,30,-25,36,-25,
    C,49,-23,44,-3,29,0,C,7,5,-25,5,-44,0,Z],$A7A078,'snail body');
  Canvas.Ellipse(-5,-21,25,23,$785948);
  Canvas.Ellipse(-7,-24,23,21,$AB7F5A);
  Canvas.Stroke([M,-28,-23,C,-24,-41,10,-45,14,-23,C,16,-9,-5,-7,-12,-20,
    C,-17,-31,4,-35,5,-23,C,6,-17,-4,-16,-5,-22],$634B43,3.1,'snail shell spiral');
  Canvas.Stroke([M,32,-21,L,27+Feel,-36,M,37,-22,L,45+Feel,-40],$BEB18A,2.6);
  Canvas.Ellipse(27+Feel,-36,2.5,2.4,$413B39);
  Canvas.Ellipse(45+Feel,-40,2.8,2.7,$413B39);
  Canvas.Transform(0,0);
end;

procedure DrawRainySeason(Canvas: TTVCanvas; Phase: Double);
var
  Index: Integer;
  X,Y,Position: Single;
begin
  Canvas.Shade(0,0,960,540,$596C79,$B2B2AD);
  Canvas.ShadePath([M,0,393,L,174,325,L,347,313,L,600,326,L,960,424,L,960,540,L,0,540,Z],
    $687D7B,$456166,315,540,'rain path');
  Canvas.Path([M,0,385,C,186,376,257,357,318,329,C,244,400,207,413,0,466,Z],
    $A9AFAC,'rain path reflection',0.53);
  for Index := 0 to 22 do
  begin
    X := 43+915*SeasonVariation(Cardinal(Index+16));
    Y := 100+330*SeasonVariation(Cardinal(Index+881));
    Canvas.Ellipse(X,Y,18+2*Index,23+Index,$DCE0D0,0.085);
  end;
  Canvas.ShadePath([M,39,405,C,88,380,124,386,185,380,C,254,371,277,388,319,387,
    C,379,385,401,414,347,425,C,290,436,205,425,149,435,C,95,445,9,427,39,405,Z],
    $9EAFB0,$607E86,380,437,'rain foreground puddle');
  Canvas.Stroke([M,48,410,C,103,389,134,402,180,391,C,235,383,279,397,330,395],
    $D2DBD5,2.3,'rain foreground bank highlight',0.72);
  Canvas.Path([M,182,355,C,222,339,297,332,365,341,C,385,345,400,353,358,358,
    C,272,361,254,376,184,372,C,166,371,166,362,182,355,Z],$90A5A8,'rain distant puddle');
  for Index := 0 to 6 do
  begin
    Position := TVCycle(Phase*4+Index*0.29,1);
    X := 78+253*SeasonVariation(Cardinal(Index+913));
    Y := 398+22*SeasonVariation(Cardinal(Index+977));
    DrawRainRipple(Canvas,X,Y,0.84,Position);
  end;
  DrawRainRipple(Canvas,231,355,0.59,TVCycle(Phase*4+0.27,1));
  DrawRainRipple(Canvas,310,349,0.64,TVCycle(Phase*4+0.75,1));
  DrawHydrangeaPlant(Canvas,787,451,178,1.43,Phase+0.2,$8F86AF,1126);
  DrawHydrangeaPlant(Canvas,899,482,129,0.95,Phase+0.6,$7297AF,1194);
  DrawHydrangeaPlant(Canvas,554,463,155,1.17,Phase,$767DAB,1014);
  DrawHydrangeaPlant(Canvas,669,489,139,1.03,Phase+0.37,$AF889E,1079);
  Canvas.Path([M,371,426,C,396,413,466,409,500,425,L,485,443,L,381,440,Z],
    $687A70,'snail wet stone');
  Canvas.Stroke([M,383,423,C,417,412,467,415,489,424],$A6AF9A,2.9,'snail stone highlight',0.76);
  DrawSnail(Canvas,436,419,0.93,Phase);
  for Index := 0 to 116 do
  begin
    Position := TVCycle(Phase*(5+Index mod 3)+SeasonVariation(Cardinal(Index+1232)),1);
    X := 1075*SeasonVariation(Cardinal(Index+1395))-37-60*Position;
    Y := -35+610*Position;
    Canvas.Line(X,Y,X-6,Y+20+(Index mod 9),1.05,$E6EBEC,0.48);
    if Index mod 5=0 then
      Canvas.Line(X-1,Y+9,X-6,Y+26,1.55,$F0F4F1,0.50);
  end;
  DrawSeasonCaption(Canvas,'6月','雨に咲く紫陽花',$CCC9E6);
end;

procedure DrawTanabata(Canvas: TTVCanvas; Phase: Double);
const
  Paper: array[0..5] of TTVColor = ($D28B94,$D5B56D,$719BA6,$8EA187,$AD94B0,$C78072);
var
  Index: Integer;
  X,Y,EndX,EndY,MoveX,Opacity: Single;
begin
  Canvas.Shade(0,0,960,540,$242A49,$5B6478);
  for Index := 0 to 79 do
  begin
    X := 960*SeasonVariation(Cardinal(Index+1731));
    Y := 480*SeasonVariation(Cardinal(Index+1823));
    Opacity := 0.43+0.23*SeasonWave(Phase+Index/19,2);
    Canvas.Ellipse(X,Y,0.9+Index mod 3,0.9+Index mod 3,$F6E5C8,Opacity);
  end;
  DrawSeasonSpark(Canvas,196,134,13,$D7E9F1,0.81);
  DrawSeasonSpark(Canvas,355,223,16,$FFE8BE,0.85);
  Canvas.Stroke([M,925,557,C,780,379,681,182,500,-49],$6F876C,15,'tanabata bamboo');
  Canvas.Stroke([M,930,553,C,785,375,687,178,509,-48],$8E9E79,3,'tanabata highlight');
  for Index := 0 to 11 do
  begin
    X := 550+29*Index;
    Y := 41+33*Index;
    MoveX := 19*SeasonWave(Phase+Index/16);
    EndX := X-93+MoveX+42*(Index mod 2);
    EndY := Y-26-16*(Index mod 3);
    Canvas.Line(X,Y,EndX,EndY,4,$788E74);
    Canvas.Path([M,EndX+47,EndY+13,C,EndX+9,EndY-34,EndX-55,EndY-28,EndX-48,EndY-31,
      C,EndX-16,EndY-2,EndX+13,EndY+18,EndX+47,EndY+13,Z],$74907A);
    if Index mod 2=0 then
    begin
      Canvas.Line(EndX,EndY,EndX+MoveX*0.44,EndY+24,1.7,$E9DEC2);
      Canvas.Path([M,EndX-15+MoveX*0.44,EndY+23,L,EndX+13+MoveX*0.44,EndY+20,
        L,EndX+20+MoveX,EndY+103,L,EndX-10+MoveX,EndY+101,Z],Paper[Index div 2]);
      Canvas.Line(EndX-1+MoveX*0.76,EndY+44,EndX+6+MoveX*0.91,EndY+82,
        2,$343F51,0.59);
    end;
  end;
  DrawSeasonCaption(Canvas,'7月','星空と七夕飾り',$DDCBE9);
end;

procedure DrawBeach(Canvas: TTVCanvas; Phase: Double);
const
  Parasols: array[0..2] of TTVColor = ($BA756C,$648F9F,$C6A061);
var
  Index: Integer;
  X,Y,Tide,W: Single;
begin
  Canvas.Shade(0,0,960,266,$719CB3,$D4E3D9);
  DrawCloud(Canvas,143+30*SeasonWave(Phase),125,1.34,$F0E4D0);
  DrawCloud(Canvas,801+30*SeasonWave(Phase+0.2),111,1.49,$F3EAD7);
  Canvas.Path([M,0,251,L,94,224,L,156,233,L,196,248,L,318,251,L,327,262,L,0,262,Z],
    $75918C,'beach headland');
  Canvas.Shade(0,258,960,282,$749EAD,$82B0A9);
  Canvas.ShadePath([M,0,411,C,299,404,679,319,960,343,L,960,540,L,0,540,Z],
    $D0B891,$E0C9A3,343,540,'beach sand');
  Tide := 9*SeasonWave(Phase,2);
  Canvas.Stroke([M,0,413+Tide,C,299,405+Tide,699,326+Tide,960,345+Tide],
    $E9E5CE,7.5);
  Canvas.Stroke([M,0,400+Tide,C,287,394+Tide,695,309+Tide,960,334+Tide],
    $DDE8D5,2.8);
  for Index := 0 to 23 do
  begin
    X := 935*SeasonVariation(Cardinal(Index+1983));
    Y := 267+SeasonVariation(Cardinal(Index+2032))*75;
    W := 12+10*SeasonWave(Phase+Index/12,3);
    Canvas.Line(X-W,Y,X+W,Y,1.7,$DEECE2,0.61);
  end;
  for Index := 0 to 3 do
  begin
    X := 171+116*Index+9*SeasonWave(Phase+Index/9);
    Y := 326-8*Index+3*SeasonWave(Phase+Index/7,3);
    Canvas.Ellipse(X,Y,20,9,Parasols[Index mod 3]);
    Canvas.Ellipse(X,Y-0.6,11,4,$7CA7AE);
    Canvas.Ellipse(X+4,Y-7,6,7,$5D4C45);
    Canvas.Line(X+5,Y-4,X+14,Y-5,4,$D7A287);
  end;
  for Index := 0 to 2 do
  begin
    X := 563+143*Index;
    Y := 432-Index*21;
    Canvas.Ellipse(X-17,Y+12,44,9,$A68D78,0.50);
    Canvas.Line(X,Y+8,X-8,Y-63,4,$74665E);
    Canvas.Path([M,X-54,Y-41,C,X-38,Y-92,X+33,Y-91,X+53,Y-42,Z],Parasols[Index]);
    Canvas.Path([M,X-36,Y-41,C,X-17,Y-75,X+6,Y-82,X-6,Y-76,
      C,X+12,Y-74,X+21,Y-64,X+28,Y-41,Z],$EAD4B1);
  end;
  DrawLive(Canvas,'海辺から',$EDCC9E);
  DrawSeasonCaption(Canvas,'7月','海開き・海水浴',$C2E2DF);
end;

procedure DrawFireworkBurst(Canvas: TTVCanvas; X,Y,Radius: Single; Position: Double;
  Paint: TTVColor; Seed: Cardinal);
var
  Index: Integer;
  Angle,Length,EndX,EndY,Tail: Single;
  Strength: Single;
begin
  if Position<0.15 then
  begin
    Strength := Sin(Pi*Position/0.15);
    Canvas.Line(X,Y+200-1300*Position,X,Y+226-1300*Position,2.7,Paint,Strength);
    Exit;
  end;
  Position := (Position-0.15)/0.85;
  Strength := 1-TVSmooth((Position-0.32)/0.68);
  Length := Radius*(1-Power(1-Position,3));
  Canvas.Ellipse(X,Y,Length*0.65,Length*0.53,Paint,Strength*0.12);
  Canvas.Ellipse(X,Y,6*Strength,6*Strength,$FFF4D1,Strength);
  for Index := 0 to 39 do
  begin
    Angle := Index*2*Pi/40+SeasonVariation(Seed)*0.5;
    Tail := Length*(0.58+0.35*SeasonVariation(Seed+Cardinal(Index+1)));
    EndX := X+Cos(Angle)*Tail;
    EndY := Y+Sin(Angle)*Tail+49*Sqr(Position);
    Canvas.Line(X+Cos(Angle)*Tail*0.62,Y+Sin(Angle)*Tail*0.62+36*Sqr(Position),
      EndX,EndY,1.4+2.2*Strength,Paint,Strength*0.66);
    Canvas.Ellipse(EndX,EndY,1+1.6*Strength,1+1.6*Strength,$FFF2CF,Strength);
  end;
end;

procedure DrawFireworks(Canvas: TTVCanvas; Phase: Double);
var
  Index: Integer;
  X,Y,H,W,Glint: Single;
begin
  Canvas.Shade(0,0,960,540,$152036,$404254);
  Canvas.Path([M,0,376,L,155,339,L,226,363,L,349,324,L,468,378,L,960,354,L,960,434,
    L,0,434,Z],$283344,'fireworks distant ridge');
  DrawFireworkBurst(Canvas,236,208,146,TVCycle(Phase*3+0.08,1),$DDA478,2170);
  DrawFireworkBurst(Canvas,526,155,190,TVCycle(Phase*3+0.68,1),$EAB983,2299);
  DrawFireworkBurst(Canvas,710,226,147,TVCycle(Phase*2+0.37,1),$C4829C,2428);
  DrawFireworkBurst(Canvas,843,113,100,TVCycle(Phase*2+0.86,1),$90A9BF,2570);
  for Index := 0 to 25 do
  begin
    X := 37*Index;
    H := 13+46*SeasonVariation(Cardinal(Index+2611));
    Canvas.Fill(X,404-H,31,H,$222B39);
    Canvas.Fill(X+8,394-H,4,2,$D2AB82,0.66);
    Canvas.Fill(X+22,402-H,3,2,$EBB988,0.56);
  end;
  Canvas.Shade(0,404,960,136,$555463,$263449);
  for Index := 0 to 25 do
  begin
    X := 950*SeasonVariation(Cardinal(Index+2716));
    Y := 411+Index*4.8;
    W := 12+21*SeasonVariation(Cardinal(Index+2812));
    Glint := 7*SeasonWave(Phase+Index/16,2);
    Canvas.Line(X-W+Glint,Y,X+W+Glint,Y,1.2,$E3AD8B,0.34+0.19*SeasonWave(Phase+Index/11,3));
  end;
  DrawLive(Canvas,'生中継',$E9A578);
  DrawSeasonCaption(Canvas,'8月','花火大会',$F8D0A6);
end;

procedure DrawSunflower(Canvas: TTVCanvas; X,Y,Size,Sway: Single; Seed: Cardinal);
var
  Index: Integer;
  Angle,CX,CY: Single;
begin
  Canvas.Transform(X+Sway,Y,Size);
  Canvas.Stroke([M,-Sway/Size,113,C,-5,69,-9,39,0,2],$5E734E,7);
  Canvas.Path([M,-5,58,C,-47,61,-51,33,-45,28,C,-25,30,-14,35,-5,58,Z,
    M,-3,70,C,12,40,39,46,42,47,C,35,69,19,76,-3,70,Z],$73895A,'sunflower leaves');
  for Index := 0 to 13 do
  begin
    Angle := Index*2*Pi/14+0.3*SeasonVariation(Seed);
    CX := 33*Cos(Angle);
    CY := 31*Sin(Angle);
    Canvas.Line(CX*0.67,CY*0.67,CX*1.23,CY*1.23,8,$B7974F);
    Canvas.Ellipse(CX,CY,6.5+5*Abs(Cos(Angle)),6.5+5*Abs(Sin(Angle)),
      TVColorMix($CF9C48,$E3C273,SeasonVariation(Seed+Cardinal(Index+1))));
  end;
  Canvas.Ellipse(0,0,24,23,$75563F);
  Canvas.Ellipse(-2,-2,18,17,$886745);
  for Index := 0 to 12 do
  begin
    Angle := Index*2.39996;
    CX := 17*Cos(Angle)*Sqrt(Index/12);
    CY := 17*Sin(Angle)*Sqrt(Index/12);
    Canvas.Ellipse(CX,CY,1.6,1.45,$BB955B);
  end;
  Canvas.Transform(0,0);
end;

procedure DrawSunflowerField(Canvas: TTVCanvas; Phase: Double);
var
  Index,Row: Integer;
  X,Y,Size: Single;
begin
  Canvas.Shade(0,0,960,540,$7C9EAD,$D8D9B6);
  DrawCloud(Canvas,699+46*SeasonWave(Phase),100,2.18,$ECE2C4);
  DrawCloud(Canvas,239+35*SeasonWave(Phase+0.17),132,1.36,$EBE4CC);
  Canvas.Path([M,0,322,L,129,263,L,257,281,L,391,243,L,584,290,L,752,260,L,960,317,
    L,960,540,L,0,540,Z],$839274,'sunflower hills');
  Canvas.Shade(0,317,960,223,$99A16B,$626C4C);
  for Index := 0 to 41 do
  begin
    X := Index*24+7*SeasonVariation(Cardinal(Index+3121));
    Y := 319+39*SeasonVariation(Cardinal(Index+3229));
    Canvas.Ellipse(X+5*SeasonWave(Phase+Index/9),Y,10,6,$D2AF62,0.83);
  end;
  for Row := 0 to 1 do
    for Index := 0 to 10 do
    begin
      X := Index*99-12+29*SeasonVariation(Cardinal(Row*27+Index+3361));
      Y := 349+Row*67+42*SeasonVariation(Cardinal(Row*23+Index+3419));
      Size := 0.41+Row*0.45+0.43*SeasonVariation(Cardinal(Row*31+Index+3493));
      DrawSunflower(Canvas,X,Y,Size,(6+4*Row)*SeasonWave(Phase+Index*0.08),
        Cardinal(3539+Index+Row*64));
    end;
  DrawSunflower(Canvas,729,318,1.65,13*SeasonWave(Phase+0.28),3691);
  DrawSunflower(Canvas,874,360,1.46,10*SeasonWave(Phase+0.35),3757);
  DrawSeasonCaption(Canvas,'8月','ひまわり畑',$EFCD87);
end;

end.
