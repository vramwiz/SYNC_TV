unit TV_SeasonSpring;

// Copyright (c) 2026 VRAMの魔術師
// SPDX-License-Identifier: GPL-3.0-only
// 正月から花見まで、1～4月の季節番組を描く。

interface

uses TV_Canvas;

// Phase は周期内の位置（0以上1未満）。背景からテロップまでを Canvas の番組面に描く。
// 描画フレームと資源の所有権は呼び出し元にある。
procedure DrawNewYear(Canvas: TTVCanvas; Phase: Double);
procedure DrawFirstSunrise(Canvas: TTVCanvas; Phase: Double);
procedure DrawSetsubun(Canvas: TTVCanvas; Phase: Double);
procedure DrawValentine(Canvas: TTVCanvas; Phase: Double);
procedure DrawHinamatsuri(Canvas: TTVCanvas; Phase: Double);
procedure DrawGraduation(Canvas: TTVCanvas; Phase: Double);
procedure DrawCherryBlossoms(Canvas: TTVCanvas; Phase: Double);

implementation

uses System.Math, TV_Timeline, TV_Artwork, TV_SeasonArt;

procedure DrawKadomatsu(Canvas: TTVCanvas; X,Y,Scale,Wind: Single);
var
  Index: Integer;
  Tip, Spread, Height: Single;
begin
  Canvas.Transform(X,Y,Scale);
  Canvas.Ellipse(0,6,82,17,$573C38,0.35);
  for Index := -8 to 8 do
  begin
    Spread := Index*8;
    Tip := Spread+Wind;
    Height := -115-38*SeasonVariation(Cardinal(Index+8));
    Canvas.Stroke([M,0,-27,C,Spread*0.35,-89,Tip*0.65,Height+23,Tip,Height],
      TVColorMix($253C35,$546249,SeasonVariation(Cardinal(Index+18))),7);
    Canvas.Line(Tip*0.56,Height+35,Tip-18,Height-7,3,$768A54);
    Canvas.Line(Tip*0.70,Height+25,Tip+14,Height-10,3,$486D47);
  end;
  for Index := -1 to 1 do
  begin
    Spread := Index*28;
    Height := -232+Abs(Index)*58+Index*13;
    Canvas.ShadePath([M,Spread-12,-61,L,Spread-12,Height+17,L,Spread+13,Height,
      L,Spread+13,-61,Z],$AFC27D,$547B55,Height,-61);
    Canvas.Line(Spread-10,Height+17,Spread+11,Height+5,4,$D0D7A3);
    Canvas.Line(Spread-12,Height+64,Spread+13,Height+64,3,$52754A);
    Canvas.Line(Spread-12,Height+116,Spread+13,Height+116,3,$52754A);
  end;
  Canvas.ShadePath([M,-67,-77,L,67,-77,L,51,0,C,21,5,-21,5,-51,0,Z],
    $BA955F,$77543E,-77,0);
  for Index := -7 to 7 do
    Canvas.Line(Index*8,-73,Index*6,0,2,$D0AD75,0.65);
  Canvas.Line(-63,-55,63,-55,5,$5C3E31);
  Canvas.Line(-58,-39,58,-39,4,$673E32);
  Canvas.Transform(0,0);
end;

procedure DrawNewYear(Canvas: TTVCanvas; Phase: Double);
var
  Index: Integer;
  X,Y: Single;
begin
  Canvas.Shade(0,0,960,540,$84544E,$D2A88E);
  Canvas.Shade(102,48,756,355,$C18D66,$DCC39A);
  for Index := 0 to 6 do
  begin
    Canvas.Fill(102+126*Index,48,3,355,$774936,0.64);
    if Index<6 then Canvas.Fill(106+126*Index,49,4,351,$F0D4A7,0.57);
  end;
  Canvas.Fill(102,48,756,7,$80533D);
  Canvas.Shade(0,394,960,146,$643B38,$402933);
  Canvas.Ellipse(481,411,161,21,$302432,0.33);
  DrawKadomatsu(Canvas,240,405,1.12,12*SeasonWave(Phase));
  DrawKadomatsu(Canvas,720,410,1.25,14*SeasonWave(Phase+0.19));
  Canvas.Shade(377,385,208,35,$9C3438,$5D303A);
  Canvas.Path([M,398,365,L,561,365,L,585,385,L,377,385,Z],$D69585);
  Canvas.Ellipse(481,345,82,29,$C7BDB0);
  Canvas.Ellipse(480,337,81,28,$F2DFC6);
  Canvas.Ellipse(476,309,62,26,$D1C6BA);
  Canvas.Ellipse(477,301,61,25,$FFECDA);
  Canvas.Ellipse(478,272,24,19,$C97339);
  Canvas.Ellipse(472,267,12,9,$E89249);
  Canvas.Path([M,479,256,C,483,242,503,240,511,244,C,499,257,492,259,479,256,Z],$5D7451);
  for Index := 0 to 15 do
  begin
    X := 130+700*SeasonVariation(Cardinal(Index+76));
    Y := 76+150*SeasonVariation(Cardinal(Index+140));
    DrawSeasonSpark(Canvas,X,Y,3+2*SeasonWave(Phase+Index/13,2),$FBE4AA,0.43);
  end;
  DrawSeasonCaption(Canvas,'1月','お正月のしつらえ',$F6CEA2);
end;

procedure DrawFirstSunrise(Canvas: TTVCanvas; Phase: Double);
var
  Index: Integer;
  SunY,Y,Width,Glint: Single;
begin
  Canvas.Shade(0,0,960,317,$494960,$E79A70);
  Canvas.Ellipse(636,223,138,100,$F6AC78,0.24);
  SunY := 230+5*SeasonWave(Phase);
  Canvas.Ellipse(636,SunY,48,47,$FCE0A4);
  Canvas.Ellipse(636,SunY,58,55,$FBD7A3,0.26);
  Canvas.Fill(0,95,960,16,$C18C84,0.31);
  Canvas.Fill(153+27*SeasonWave(Phase),139,361,10,$DB9E8E,0.44);
  Canvas.Fill(547+28*SeasonWave(Phase+0.25),185,361,6,$DD9A86,0.37);
  Canvas.ShadePath([M,0,294,L,100,280,L,204,241,L,291,145,L,335,153,L,403,236,
    L,500,278,L,613,300,L,960,295,L,960,326,L,0,326,Z],$726482,$45445A,150,310,'sunrise mountain');
  Canvas.Path([M,204,241,L,291,145,L,335,153,L,375,202,L,344,189,L,316,196,
    L,288,177,L,269,205,L,248,208,Z],$C5AFAC,'sunrise mountain snow');
  Canvas.Shade(0,316,960,224,$A98083,$34374F);
  for Index := 0 to 27 do
  begin
    Y := 322+7*Index;
    Width := 24+Index*6;
    Glint := 22*SeasonWave(Phase+Index/29,2);
    Canvas.Line(636-Width+Glint,Y,636+Width+Glint,Y,1.2+Index*0.075,$F8C892,
      0.28+0.23*SeasonWave(Phase+Index/17,3));
    Canvas.Line(25+SeasonVariation(Cardinal(Index))*360,Y,
      140+SeasonVariation(Cardinal(Index))*360,Y,1.2,$D5A9A7,0.22);
  end;
  DrawLive(Canvas,'風景中継',$EBA781);
  DrawSeasonCaption(Canvas,'1月','初日の出',$FFD0A6);
end;

procedure DrawSetsubun(Canvas: TTVCanvas; Phase: Double);
var
  Index: Integer;
  ThrowPhase,Position,Travel: Double;
  X,Y,HitX,HitY,Scatter,Recoil,EyeHeight: Single;
begin
  ThrowPhase := TVCycle(Phase*4,1);
  Recoil := 18*Sin(Pi*TVClamp((ThrowPhase-0.30)/0.21));
  EyeHeight := 14-Recoil*0.46;
  Canvas.Shade(0,0,960,540,$4D4B58,$352730);
  Canvas.Fill(115,44,730,350,$866957);
  Canvas.Shade(131,60,698,322,$D5B993,$AC8B70);
  for Index := 1 to 7 do Canvas.Fill(131+87*Index,60,3,322,$8E6A53,0.52);
  for Index := 1 to 3 do Canvas.Fill(131,60+80*Index,698,4,$8E6A53,0.52);
  Canvas.Shade(0,388,960,152,$88654C,$49352D);
  Canvas.Ellipse(602,400,213,34,$342936,0.48);
  Canvas.Transform(625+Recoil,282+7*SeasonWave(Phase,2)-Recoil*0.38);
  Canvas.Path([M,-105,-63,L,-123,-164,L,-108,-173,L,-48,-108,L,47,-108,
    L,106,-173,L,121,-164,L,106,-64,Z],$634B4A,'oni horn silhouette');
  Canvas.Path([M,-101,-91,L,-112,-163,L,-59,-102,Z,M,59,-102,L,111,-162,
    L,101,-91,Z],$E5C081,'oni horns');
  Canvas.ShadePath([M,-119,-64,C,-122,-121,-60,-132,-9,-125,C,73,-138,122,-104,121,-51,
    L,113,59,C,83,132,-77,133,-111,65,Z],$B8594B,$7E383E,-124,120,'oni mask');
  Canvas.Stroke([M,-100,-29,L,-66,-53,L,-34,-31,M,29,-31,L,68,-56,L,101,-32],
    $432C36,14,'oni eyebrows');
  Canvas.Ellipse(-63,-4,25,EyeHeight,$EED8AB);
  Canvas.Ellipse(63,-4,25,EyeHeight,$EED8AB);
  Canvas.Ellipse(-63+6*SeasonWave(Phase,2),-4,9,EyeHeight*0.79,$412F38);
  Canvas.Ellipse(63+6*SeasonWave(Phase,2),-4,9,EyeHeight*0.79,$412F38);
  Canvas.Ellipse(0,22,22,16,$B35C4B);
  Canvas.RoundRect(-58,48,116,38,15,$492C36);
  Canvas.Path([M,-42,50,L,-21,51,L,-31,72,Z,M,22,51,L,43,50,L,30,72,Z],$F3DBB7,'oni teeth');
  Canvas.Transform(0,0);
  Canvas.Path([M,171,321,L,332,321,L,302,411,L,198,411,Z],$BC9469,'bean box');
  Canvas.Path([M,171,321,L,211,295,L,364,295,L,332,321,Z],$5F473A,'bean box top');
  for Index := 0 to 24 do
  begin
    X := 201+138*SeasonVariation(Cardinal(Index+11));
    Y := 301+17*SeasonVariation(Cardinal(Index+61));
    Canvas.Ellipse(X,Y,5.2,3.1,$E2BE81);
  end;
  // 一投ごとに時刻をずらし、全ての豆が同じ面へ向かうよう命中位置を固定する。
  for Index := 0 to 8 do
  begin
    Position := TVCycle(ThrowPhase-Index*0.017,1);
    HitX := 527+37*SeasonVariation(Cardinal(Index+153));
    HitY := 250+80*SeasonVariation(Cardinal(Index+85));
    if Position<0.30 then
    begin
      Travel := Position/0.30;
      X := TVLerp(62+Index*17,HitX,Travel);
      Y := TVLerp(301+Index*6,HitY,Travel)-(52+Index*3)*Sin(Pi*Travel);
      Canvas.Line(X-28,Y+4-X*0.006,X-8,Y+0.5,2.7,$FFE6B4,0.86);
      Canvas.Ellipse(X,Y,6.2,4.7,$E9AA65);
      Canvas.Ellipse(X-1,Y-1,4.5,3.2,$FFE4A3);
    end
    else if Position<0.52 then
    begin
      Scatter := (Position-0.30)/0.22;
      X := HitX-(23+62*SeasonVariation(Cardinal(Index+188)))*Scatter;
      Y := HitY+54*Sqr(Scatter)-(33+Index*4)*Scatter;
      Canvas.Ellipse(X,Y,5.1,3.7,$F2CE8A,1-Scatter);
      if Index mod 3=0 then
        DrawSeasonSpark(Canvas,HitX,HitY,10+21*Scatter,$FFF1C7,Sqr(1-Scatter));
    end;
  end;
  DrawSeasonCaption(Canvas,'2月','節分の豆まき',$F3C397);
end;

procedure DrawHeart(Canvas: TTVCanvas; X,Y,Scale: Single; Top,Bottom: TTVColor;
  Opacity: Single = 1);
begin
  Canvas.Transform(X,Y,Scale);
  Canvas.ShadePath([M,0,49,C,-14,33,-63,8,-63,-18,C,-63,-52,-23,-64,0,-31,
    C,23,-64,63,-52,63,-18,C,63,8,14,33,0,49,Z],Top,Bottom,-55,49,'valentine heart',Opacity);
  Canvas.Stroke([M,-46,-20,C,-41,-37,-23,-40,-15,-27],$F1BAA6,3,'heart highlight',0.65*Opacity);
  Canvas.Transform(0,0);
end;

procedure DrawValentine(Canvas: TTVCanvas; Phase: Double);
var
  Index: Integer;
  X,Y,Shimmer,Height: Single;
  Position: Double;
begin
  Canvas.Shade(0,0,960,540,$643B4C,$B68180);
  for Index := 0 to 20 do
  begin
    X := 960*SeasonVariation(Cardinal(Index+210));
    Y := 372*SeasonVariation(Cardinal(Index+240));
    Canvas.Ellipse(X,Y,18+Index,15+Index,$F4B5A9,0.09+0.045*SeasonWave(Phase+Index/19));
  end;
  for Index := 0 to 9 do
  begin
    Position := TVCycle(Phase*(1+Index mod 2)+Index*0.17,1);
    X := 80+99*Index+27*SeasonWave(Position+Index*0.09);
    Y := 467-488*Position;
    Height := 0.27+0.50*SeasonVariation(Cardinal(Index+229));
    DrawHeart(Canvas,X,Y,Height,$F3B3AA,$C77A88,0.64*Sin(Pi*Position));
  end;
  Canvas.Ellipse(521,381,322,68,$492E38,0.47);
  Canvas.RoundRect(212,152,555,256,30,$703C46);
  Canvas.RoundRect(211,134,552,252,30,$CC9386);
  Canvas.RoundRect(231,153,512,215,21,$754348);
  Canvas.RoundRect(242,164,490,194,19,$D4A491);
  DrawHeart(Canvas,371,246,1.12,$9F5A4C,$512F35);
  DrawHeart(Canvas,541,246,1.12,$B86D65,$733A46);
  DrawHeart(Canvas,659,274,0.56,$936053,$51323A);
  Canvas.Path([M,171,388,C,255,390,315,425,448,416,C,586,406,732,346,884,402,
    L,884,421,C,754,378,585,430,452,444,C,333,458,220,420,171,416,Z],$B66772,'gift ribbon');
  Shimmer := 14*SeasonWave(Phase);
  DrawSeasonSpark(Canvas,639+Shimmer,170,12,$FFE3C7,0.72);
  DrawSeasonSpark(Canvas,316-Shimmer,166,8,$FFE3C7,0.57);
  DrawSeasonCaption(Canvas,'2月','バレンタイン',$FAC7C1);
end;

procedure DrawHinaDoll(Canvas: TTVCanvas; X,Y,Scale: Single; Robe,Trim: TTVColor;
  Empress: Boolean);
begin
  Canvas.Transform(X,Y,Scale);
  Canvas.Ellipse(0,10,91,10,$502D3C,0.53);
  Canvas.ShadePath([M,-30,-123,C,-67,-110,-78,-56,-88,-8,L,-63,5,L,67,5,L,88,-8,
    C,77,-56,62,-109,30,-123,Z],Trim,Robe,-118,5,'hina robes');
  Canvas.Path([M,-63,-85,L,-22,-98,L,0,-78,L,24,-100,L,60,-84,L,39,-17,
    L,-47,-17,Z],Robe,'hina overrobe');
  Canvas.Stroke([M,-51,-69,L,0,-39,L,50,-69,M,-52,-61,L,0,-29,L,51,-61],Trim,5,'hina collar');
  Canvas.Ellipse(0,-131,31,38,$292732);
  Canvas.Ellipse(0,-120,25,29,$EAD2B6);
  Canvas.Stroke([M,-17,-124,L,-8,-124,M,8,-124,L,17,-124],$5D443E,2,'hina eyes');
  Canvas.Line(-4,-109,4,-109,2,$AC635C);
  if Empress then
  begin
    Canvas.Path([M,-26,-159,L,-22,-182,L,-7,-170,L,0,-188,L,10,-170,L,25,-182,
      L,26,-158,Z],$D4AD65,'hina crown');
    Canvas.Path([M,0,-32,L,-39,-63,C,-18,-79,21,-79,42,-60,Z],$DAC080,'hina fan');
    Canvas.Stroke([M,0,-34,L,-18,-70,M,0,-34,L,8,-72,M,0,-34,L,29,-68],$B58C55,2);
  end
  else
  begin
    Canvas.Path([M,-23,-154,L,-12,-185,L,5,-193,L,20,-164,L,24,-154,Z],$29272D,'hina cap');
    Canvas.Stroke([M,-11,-37,L,19,-83],$DAC080,8,'hina baton');
  end;
  Canvas.Transform(0,0);
end;

procedure DrawHinamatsuri(Canvas: TTVCanvas; Phase: Double);
var
  Index: Integer;
  X,Glow,LampX,FlameX,FlameY: Single;
  LampPhase: Double;
begin
  Canvas.Shade(0,0,960,540,$713C49,$422A39);
  Canvas.Shade(115,57,730,295,$E6CB8D,$AB8855);
  for Index := 0 to 5 do Canvas.Fill(115+145*Index,56,5,295,$896942);
  Canvas.Shade(84,361,792,68,$A24952,$5D293A);
  Canvas.Fill(84,357,792,13,$C56D69);
  DrawHinaDoll(Canvas,351,360,1.27,$42566B,$688A96,False);
  DrawHinaDoll(Canvas,600,360,1.27,$994C61,$DF9D87,True);
  for Index := 0 to 1 do
  begin
    X := 178+Index*604;
    LampPhase := Phase+Index*0.31;
    LampX := X+4.2*SeasonWave(LampPhase,2);
    FlameX := LampX+3.6*SeasonWave(LampPhase,6)+1.8*SeasonWave(LampPhase,11);
    FlameY := 242+2.4*SeasonWave(LampPhase,7);
    Glow := 0.49+0.21*SeasonWave(LampPhase,2)+0.09*SeasonWave(LampPhase,9);
    Canvas.Ellipse(LampX,238,65+12*Glow,58+11*Glow,$FFE2A2,0.66*Glow);
    Canvas.Ellipse(LampX,347,81,9,$FFE1A4,0.34*Glow);
    Canvas.Line(X,348,LampX,255,6,$754B39);
    Canvas.Ellipse(X,349,25,5,$654035);
    Canvas.Shade(LampX-29,221,58,38,$F0CE96,$DDA56E);
    Canvas.Ellipse(LampX,220,28,6,$955A49);
    Canvas.Ellipse(LampX,259,27,5,$A2694F);
    Canvas.Ellipse(FlameX,FlameY,21,15,$FDE3A0,Glow);
    Canvas.Path([M,FlameX-5,FlameY+8,C,FlameX-10,FlameY+1,FlameX+2,FlameY-4,
      FlameX+3,FlameY-12,C,FlameX+12,FlameY,FlameX+7,FlameY+8,FlameX-5,FlameY+8,Z],
      $FFF0BD,'',0.72+0.28*Glow);
    Canvas.Line(LampX-17,224,LampX-17,256,1.6,$AE794F,0.40);
    Canvas.Line(LampX+17,224,LampX+17,256,1.6,$AE794F,0.40);
  end;
  DrawSeasonCaption(Canvas,'3月','ひな祭り',$F1B9BF);
end;

procedure DrawSpringTree(Canvas: TTVCanvas; X,Y,Scale: Single; Seed: Cardinal);
var
  Index: Integer;
  CX,CY,Size: Single;
begin
  Canvas.Transform(X,Y,Scale);
  Canvas.Path([M,-15,6,L,-6,-118,L,-65,-198,L,-53,-202,L,5,-155,L,63,-214,
    L,78,-211,L,14,-120,L,23,6,Z],$665052,'spring tree trunk');
  Canvas.Stroke([M,2,-153,L,-8,-226,M,-57,-193,L,-97,-203,M,51,-199,L,91,-225],
    $73575A,7,'spring tree branches');
  for Index := 0 to 34 do
  begin
    CX := 241*(SeasonVariation(Seed+Cardinal(Index))-0.5);
    CY := -190-61*SeasonVariation(Seed+Cardinal(Index+40))+Abs(CX)*0.29;
    Size := 19+25*SeasonVariation(Seed+Cardinal(Index+85));
    Canvas.Ellipse(CX,CY,Size,Size*0.65,TVColorMix($B9849D,$F2D4CC,
      SeasonVariation(Seed+Cardinal(Index+126))),0.91);
  end;
  Canvas.Transform(0,0);
end;

procedure DrawSpringPetals(Canvas: TTVCanvas; Phase: Double; LowY,HighY: Single);
var
  Index: Integer;
  Position,X,Y,Width: Single;
begin
  for Index := 0 to 34 do
  begin
    Position := TVCycle(Phase*(1+Index mod 2)+SeasonVariation(Cardinal(Index+314)),1);
    X := 900*SeasonVariation(Cardinal(Index+352))+64*Position+16*SeasonWave(Position+Index/17);
    Y := TVLerp(LowY,HighY,Position);
    Width := 2+4*SeasonVariation(Cardinal(Index+406));
    Canvas.Ellipse(X,Y,Width,1.4+Width*0.4*Abs(SeasonWave(Position,3)),$FFF0DE,
      Min(1,Sin(Pi*Position)*3)*0.90);
  end;
end;

procedure DrawGraduate(Canvas: TTVCanvas; X,Y,Scale,Nod: Single; Hair,Uniform,Skin: TTVColor);
begin
  Canvas.Transform(X,Y,Scale);
  Canvas.Stroke([M,-13,-81,L,-17,-41,L,-19,-3,M,12,-81,L,16,-42,L,17,-3],
    TVColorMix(Uniform,$2F3545,0.52),18,'graduate trousers');
  Canvas.Stroke([M,-24,-2,L,-9,-2,M,13,-2,L,30,-2],$38333D,6,'graduate shoes');
  Canvas.Line(0,-202+Nod,0,-177,15,TVColorMix(Skin,Hair,0.15));
  Canvas.ShadePath([M,-16,-184,C,-29,-179,-39,-167,-35,-151,C,-30,-126,-25,-100,-26,-76,
    L,26,-76,C,23,-101,29,-127,35,-151,C,39,-168,28,-178,16,-184,Z],
    TVColorMix(Uniform,$A098AA,0.36),Uniform,-182,-76,'graduate uniform');
  Canvas.Path([M,-15,-184,L,0,-165,L,15,-184,L,23,-172,L,1,-145,L,-21,-172,Z],
    $E7DACF,'uniform collar');
  Canvas.Path([M,0,-165,L,6,-157,L,3,-128,L,-5,-136,L,-4,-157,Z],$9C4F62,'uniform tie');
  Canvas.Ellipse(0,-214+Nod,23,29,Hair);
  Canvas.Ellipse(0,-209+Nod,19,23,Skin);
  Canvas.Path([M,-21,-214+Nod,C,-20,-237,24,-246+Nod,23,-215+Nod,
    L,13,-224+Nod,L,-6,-218+Nod,L,-17,-209+Nod,Z],Hair);
  Canvas.Stroke([M,-11,-214+Nod,L,-7,-214+Nod,M,7,-214+Nod,L,11,-214+Nod],$48363C,2.3);
  Canvas.Stroke([M,-30,-155,L,-34,-118,L,-14,-106,M,29,-153,L,34,-114,L,17,-117],
    Uniform,12,'graduate sleeves');
  Canvas.Stroke([M,-18,-106,L,24,-126],$ECDDAD,13,'diploma');
  Canvas.Stroke([M,-2,-114,L,7,-118],$BD6369,13,'diploma ribbon');
  Canvas.Ellipse(-15,-108,4.6,5.4,Skin);
  Canvas.Ellipse(18,-122,4.6,5.4,Skin);
  Canvas.Transform(0,0);
end;

procedure DrawGraduation(Canvas: TTVCanvas; Phase: Double);
var
  Index: Integer;
begin
  Canvas.Shade(0,0,960,540,$93ABBA,$F2D4BB);
  Canvas.Shade(0,353,960,187,$9F9A83,$807B75);
  Canvas.Fill(218,154,525,188,$C5A090);
  Canvas.Path([M,201,159,L,289,105,L,663,105,L,761,159,Z],$6D6068,'school roof');
  for Index := 0 to 6 do
  begin
    Canvas.Fill(241+71*Index,183,45,53,$706D7D);
    Canvas.Fill(261+71*Index,183,3,53,$C6B0A7);
  end;
  Canvas.RoundRect(426,257,107,89,3,$6C6066);
  Canvas.Line(480,261,480,346,4,$A4837F);
  DrawSpringTree(Canvas,153,368,1.38,430);
  DrawSpringTree(Canvas,825,359,1.24,501);
  Canvas.Ellipse(422,436,54,9,$5C5259,0.32);
  Canvas.Ellipse(606,428,47,8,$5C5259,0.34);
  DrawGraduate(Canvas,424,438,1.29,2.4*SeasonWave(Phase,2),$413642,$3F4659,$DEAD96);
  DrawGraduate(Canvas,607,430,1.15,2.7*SeasonWave(Phase+0.21,2),$5A413C,$535267,$E5B6A1);
  DrawSpringPetals(Canvas,Phase,51,470);
  DrawSeasonCaption(Canvas,'3月','卒業シーズン',$F6C8CF);
end;

procedure DrawPicnic(Canvas: TTVCanvas; Phase: Double);
const
  Coats: array[0..2] of TTVColor = ($5B647A,$AE6F77,$687D72);
var
  Index: Integer;
  X,Y,Reach: Single;
begin
  Canvas.Path([M,172,356,L,252,334,L,302,356,L,217,385,Z],$BB847D,'hanami picnic blanket');
  Canvas.Stroke([M,188,351,L,236,378,M,208,346,L,254,372,M,228,340,L,275,366],
    $E8BEA8,2.5,'hanami picnic blanket stripes');
  for Index := 0 to 2 do
  begin
    X := 194+Index*36;
    Y := 348+Abs(Index-1)*9;
    Reach := 2.4*SeasonWave(Phase+Index/3);
    Canvas.Line(X-6,Y,X+7,Y+12,8,$4E4B5B);
    Canvas.RoundRect(X-9,Y-19,20,22,7,Coats[Index]);
    Canvas.Ellipse(X,Y-25,8,9,$5E464A);
    Canvas.Ellipse(X+2,Y-24,6,7,$D6A68C);
    Canvas.Line(X+4,Y-9,X+14,Y-3+Reach,4,Coats[Index]);
  end;
  Canvas.RoundRect(234,362,17,8,2,$6E5656);
  Canvas.Fill(235,363,14,2,$E2C0A3);
end;

procedure DrawCherryBlossoms(Canvas: TTVCanvas; Phase: Double);
var
  Index: Integer;
  X,Y,Glint: Single;
begin
  Canvas.Shade(0,0,960,540,$799BAE,$D9CCC5);
  Canvas.Path([M,0,279,L,134,211,L,236,253,L,366,201,L,499,256,L,650,195,L,813,246,
    L,960,233,L,960,334,L,0,334,Z],$879794,'cherry distant hills');
  Canvas.Shade(0,328,960,212,$7EA0A2,$51777F);
  Canvas.Path([M,0,339,L,250,289,L,393,312,L,199,381,L,0,432,Z],$969B77,'cherry left shore');
  Canvas.Path([M,960,306,L,790,279,L,653,314,L,858,381,L,960,421,Z],$9BA685,'cherry right shore');
  for Index := 0 to 22 do
  begin
    X := 60+815*SeasonVariation(Cardinal(Index+533));
    Y := 375+7*Index;
    Glint := 28+14*SeasonWave(Phase+Index/21,2);
    Canvas.Line(X-Glint,Y,X+Glint,Y,1.7,$E2C8C3,0.51);
  end;
  DrawSpringTree(Canvas,359,326,0.61,613);
  DrawSpringTree(Canvas,718,330,0.84,688);
  DrawSpringTree(Canvas,119,465,1.83,730);
  DrawSpringTree(Canvas,866,414,1.35,816);
  DrawPicnic(Canvas,Phase);
  DrawSpringPetals(Canvas,Phase,28,518);
  DrawLive(Canvas,'風景中継',$FAC6D0);
  DrawSeasonCaption(Canvas,'4月','桜・花見',$FAC6D0);
end;

end.
