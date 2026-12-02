unit TV_SeasonAutumnWinter;

// Copyright (c) 2026 VRAMの魔術師
// SPDX-License-Identifier: GPL-3.0-only
// お月見から除夜の鐘まで、9～12月の季節番組を描く。

interface

uses TV_Canvas;

// Phase は周期内の位置（0以上1未満）。背景からテロップまでを Canvas の番組面に描く。
// 描画フレームと資源の所有権は呼び出し元にある。
procedure DrawMoonViewing(Canvas: TTVCanvas; Phase: Double);
procedure DrawHalloween(Canvas: TTVCanvas; Phase: Double);
procedure DrawAutumnLeaves(Canvas: TTVCanvas; Phase: Double);
procedure DrawSnowScene(Canvas: TTVCanvas; Phase: Double);
procedure DrawChristmasTree(Canvas: TTVCanvas; Phase: Double);
procedure DrawIllumination(Canvas: TTVCanvas; Phase: Double);
procedure DrawNewYearBell(Canvas: TTVCanvas; Phase: Double);

implementation

uses System.Math, TV_Timeline, TV_Artwork, TV_SeasonArt;

procedure DrawMoonViewing(Canvas: TTVCanvas; Phase: Double);
var
  Index,Side,Row: Integer;
  X,Y,TipX,TipY,Wind: Single;
begin
  Canvas.Shade(0,0,960,540,$222E49,$5C6074);
  Canvas.Ellipse(624,159,115,112,$D9BE91,0.11);
  Canvas.Ellipse(624,159,93,91,$F4D9A3,0.19);
  Canvas.Ellipse(624,159,75,75,$ECD7AE);
  Canvas.Ellipse(645,149,16,21,$BEAE9D,0.39);
  Canvas.Ellipse(606,174,15,10,$C2AFA0,0.46);
  Canvas.Ellipse(615,132,9,12,$BCA797,0.36);
  for Index := 0 to 20 do
    Canvas.Ellipse(960*SeasonVariation(Cardinal(Index+3911)),231*SeasonVariation(Cardinal(Index+3943)),
      1.2,1.2,$F2D7B1,0.55+0.20*SeasonWave(Phase+Index/11,2));
  Canvas.Fill(119+30*SeasonWave(Phase),203,379,7,$9D8B99,0.39);
  Canvas.Path([M,0,334,L,142,284,L,273,329,L,471,284,L,646,331,L,810,298,L,960,319,
    L,960,540,L,0,540,Z],$3D485A,'moon viewing hills');
  Canvas.Shade(0,365,960,175,$414B59,$222C3D);
  for Side := 0 to 1 do
    for Index := 0 to 16 do
    begin
      X := 18+15*Index+700*Side;
      Y := 430+71*SeasonVariation(Cardinal(Side*22+Index+3995));
      Wind := 27*SeasonWave(Phase+Index/17+Side/5);
      TipX := X-22+Wind;
      TipY := Y-108-95*SeasonVariation(Cardinal(Side*19+Index+4041));
      Canvas.Stroke([M,X,Y,C,X-9,Y-31,TipX-11,TipY+35,TipX,TipY],$908D78,2.4);
      Canvas.Stroke([M,TipX-20,TipY-29,C,TipX-3,TipY-23,TipX+2,TipY-18,TipX,TipY],
        $CFBE9D,5.1);
      Canvas.Stroke([M,TipX-18,TipY-22,L,TipX-7,TipY-11,M,TipX-14,TipY-33,L,TipX-6,TipY-19],
        $D6C6A6,1.8);
    end;
  Canvas.Path([M,466,419,L,670,419,L,652,442,L,485,442,Z],$A48369,'moon viewing offering tray');
  Canvas.Shade(507,440,120,57,$8B6D5B,$534850);
  for Row := 0 to 2 do
    for Index := 0 to 2-Row do
    begin
      X := 532+35*Index+Row*17.5;
      Y := 409-28*Row;
      Canvas.Ellipse(X,Y,18,15,$DDCBAC);
      Canvas.Ellipse(X-2,Y-4,13,9,$F5E6C6);
    end;
  DrawSeasonCaption(Canvas,'9月','お月見とすすき',$F4D7A0);
end;

procedure DrawPumpkin(Canvas: TTVCanvas; X,Y,Scale,Glow: Single);
var
  Light: Single;
begin
  Light := TVSmooth((Glow-0.42)/0.58);
  Canvas.Transform(X,Y,Scale);
  Canvas.Ellipse(0,47,106,19,$181924,0.64);
  Canvas.Ellipse(10,57,85,12,$D0864A,0.33*Light);
  Canvas.Ellipse(10,56,63,7,$EFAC66,0.25*Light);
  Canvas.Path([M,-13,-51,C,-18,-76,-9,-86,7,-85,L,17,-73,C,1,-71,4,-62,8,-52,Z],
    $6B7053,'pumpkin stem');
  Canvas.Ellipse(0,0,91,56,$975033);
  Canvas.Ellipse(-38,-3,52,54,$BD693E);
  Canvas.Ellipse(41,-2,50,53,$A75934);
  Canvas.Ellipse(-3,-3,48,57,$C77B43);
  Canvas.Stroke([M,-23,-54,C,-54,-28,-53,30,-20,51,M,18,-54,C,47,-29,52,20,22,53],
    $9B5434,3.7,'pumpkin grooves');
  Canvas.Path([M,-61,-8,L,-35,-33,L,-18,-5,Z,M,18,-5,L,34,-33,L,62,-8,Z,
    M,-62,12,L,-38,23,L,-24,24,L,-24,15,L,-11,15,L,-11,28,L,22,28,L,22,17,
    L,35,16,L,36,24,L,61,12,C,46,47,-40,56,-62,12,Z],$432D33,'pumpkin face');
  // 光源は彫った穴だけに置き、弱い光を表皮と足元ににじませる。
  Canvas.Ellipse(-39,-15,30,18,$FFBA67,0.32*Light);
  Canvas.Ellipse(39,-15,30,18,$FFBA67,0.32*Light);
  Canvas.ShadePath([M,-57,-9,L,-35,-30,L,-21,-7,Z,M,21,-7,L,35,-30,L,57,-9,Z],
    $EF9C54,$FFE9AE,-30,-7,'pumpkin eye light',0.23+0.77*Light);
  Canvas.ShadePath([M,-52,20,L,-34,29,L,-22,31,L,-22,24,L,-15,24,L,-15,33,
    L,25,33,L,25,23,L,32,23,L,33,30,L,54,19,C,24,47,-28,46,-52,20,Z],
    $CA713C,$FFD18B,19,43,'pumpkin mouth light',0.28+0.70*Light);
  Canvas.Line(-48,-10,-29,-9,2,$FFF0C4,0.81*Light);
  Canvas.Line(29,-9,48,-10,2,$FFF0C4,0.81*Light);
  Canvas.Transform(0,0);
end;

procedure DrawHalloween(Canvas: TTVCanvas; Phase: Double);
var
  Index: Integer;
  X,Y,Glow: Single;
begin
  Canvas.Shade(0,0,960,540,$2D344D,$685965);
  Canvas.Ellipse(753,152,76,75,$CEB095,0.79);
  Canvas.Path([M,557,335,L,557,210,L,620,151,L,671,208,L,671,175,L,716,131,L,758,176,
    L,758,259,L,804,216,L,850,260,L,850,340,Z],$3E3B4C,'halloween house');
  for Index := 0 to 7 do
    Canvas.Fill(581+Index*32,235+20*(Index mod 2),12,22,$DBA472,0.44);
  Canvas.Path([M,0,370,L,175,306,L,299,339,L,431,325,L,644,374,L,798,310,L,960,342,
    L,960,540,L,0,540,Z],$393644,'halloween hill');
  Canvas.Stroke([M,172,433,L,163,221,L,119,140,L,83,120,M,162,239,L,203,172,L,272,154,
    M,120,141,L,118,103,M,204,172,L,225,133],$35323D,15,'halloween bare branches');
  Canvas.Shade(0,405,960,135,$55444A,$392E39);
  DrawPumpkin(Canvas,250,376,0.83,0.69+0.21*SeasonWave(Phase+0.21,3)+
    0.06*SeasonWave(Phase+0.12,11));
  DrawPumpkin(Canvas,745,334,0.76,0.67+0.21*SeasonWave(Phase+0.14,4)+
    0.08*SeasonWave(Phase+0.37,13));
  DrawPumpkin(Canvas,513,355,1.49,0.72+0.20*SeasonWave(Phase,3)+
    0.07*SeasonWave(Phase+0.08,9));
  for Index := 0 to 18 do
  begin
    X := 103+758*SeasonVariation(Cardinal(Index+4113))+14*SeasonWave(Phase+Index/18);
    Y := 133+257*SeasonVariation(Cardinal(Index+4151));
    Glow := 0.23+0.19*SeasonWave(Phase+Index/13,2);
    Canvas.Ellipse(X,Y,4,3,$ECC484,Glow);
  end;
  DrawSeasonCaption(Canvas,'10月','ハロウィン',$F1BD8C);
end;

procedure DrawMapleLeaf(Canvas: TTVCanvas; X,Y,Width,Height: Single; Color: TTVColor);
begin
  Canvas.Path([M,X,Y-Height,L,X+Width*0.22,Y-Height*0.30,L,X+Width*0.78,Y-Height*0.63,
    L,X+Width*0.63,Y-Height*0.04,L,X+Width,Y+Height*0.21,L,X+Width*0.37,Y+Height*0.39,
    L,X+Width*0.13,Y+Height*0.67,L,X-Width*0.29,Y+Height*0.44,
    L,X-Width,Y+Height*0.21,L,X-Width*0.60,Y-Height*0.06,
    L,X-Width*0.77,Y-Height*0.61,L,X-Width*0.22,Y-Height*0.28,Z],Color);
  Canvas.Line(X,Y+Height*0.4,X-Width*0.12,Y+Height,Max(1,Width*0.10),$6A4942);
end;

procedure DrawAutumnCanopy(Canvas: TTVCanvas; X,Y,Scale: Single; Seed: Cardinal);
var
  Index: Integer;
  CX,CY,Radius: Single;
begin
  Canvas.Transform(X,Y,Scale);
  Canvas.Stroke([M,10,4,L,1,-92,L,-16,-137,L,-64,-164,M,1,-92,L,68,-135,L,95,-163,
    M,-16,-137,L,-15,-193],$634943,11,'autumn tree branches');
  for Index := 0 to 46 do
  begin
    CX := 239*(SeasonVariation(Seed+Cardinal(Index))-0.5);
    CY := -167-64*SeasonVariation(Seed+Cardinal(Index+48))+Abs(CX)*0.34;
    Radius := 15+25*SeasonVariation(Seed+Cardinal(Index+96));
    Canvas.Ellipse(CX,CY,Radius,Radius*0.72,
      TVColorMix($A35044,$D9A25F,SeasonVariation(Seed+Cardinal(Index+142))),0.94);
  end;
  Canvas.Transform(0,0);
end;

procedure DrawAutumnLeaves(Canvas: TTVCanvas; Phase: Double);
var
  Index: Integer;
  Position,X,Y,Width: Single;
begin
  Canvas.Shade(0,0,960,540,$84959F,$DCC5A2);
  Canvas.ShadePath([M,0,327,L,148,206,L,285,261,L,406,168,L,473,214,L,558,263,
    L,761,202,L,960,270,L,960,540,L,0,540,Z],$98918D,$6B7477,199,430,'autumn hills');
  Canvas.Shade(0,331,960,209,$A79883,$747D81);
  Canvas.Path([M,392,339,L,542,326,C,544,372,468,425,736,540,L,280,540,
    C,220,459,480,392,392,339,Z],$8CA4A5,'autumn stream');
  for Index := 0 to 20 do
  begin
    X := 441+97*SeasonVariation(Cardinal(Index+4231));
    Y := 349+9*Index;
    Width := 8+7*SeasonWave(Phase+Index/13,3);
    Canvas.Line(X-Width,Y,X+Width,Y,1.4,$D3C4AA,0.68);
  end;
  DrawAutumnCanopy(Canvas,124,459,2.02,4264);
  DrawAutumnCanopy(Canvas,871,410,1.71,4487);
  DrawAutumnCanopy(Canvas,323,350,0.81,4700);
  DrawAutumnCanopy(Canvas,700,331,0.72,4902);
  for Index := 0 to 23 do
  begin
    Position := TVCycle(Phase*(1+Index mod 2)+SeasonVariation(Cardinal(Index+5161)),1);
    X := 928*SeasonVariation(Cardinal(Index+5201))+57*Position+20*SeasonWave(Position+Index/17);
    Y := -24+588*Position;
    Width := (4+7*SeasonVariation(Cardinal(Index+5251)))*(0.48+Abs(SeasonWave(Position,3))*0.52);
    DrawMapleLeaf(Canvas,X,Y,Width,Width*1.27,
      TVColorMix($A95449,$DFAB6E,SeasonVariation(Cardinal(Index+5281))));
  end;
  DrawLive(Canvas,'風景中継',$E7AC79);
  DrawSeasonCaption(Canvas,'11月','山あいを彩る紅葉',$F1C28C);
end;

procedure DrawFir(Canvas: TTVCanvas; X,Y,Scale: Single; Paint,Highlight: TTVColor);
var
  Tier: Integer;
  W,H,Base: Single;
begin
  Canvas.Transform(X,Y,Scale);
  Canvas.Fill(-9,-74,18,81,$65554C);
  for Tier := 0 to 3 do
  begin
    Base := -35-Tier*49;
    W := 100-Tier*20;
    H := 114-Tier*8;
    Canvas.Path([M,0,Base-H,C,-W*0.37,Base-H*0.62,-W*0.66,Base-H*0.15,-W,Base,
      C,-W*0.43,Base+12,W*0.53,Base+17,W,Base,C,W*0.65,Base-H*0.14,W*0.22,Base-H*0.66,
      0,Base-H,Z],Paint);
    Canvas.Path([M,0,Base-H,C,-W*0.41,Base-H*0.60,-W*0.62,Base-H*0.19,-W,Base,
      C,-W*0.43,Base-8,W*0.33,Base-20,W*0.63,Base-24,C,W*0.23,Base-H*0.50,
      W*0.13,Base-H*0.77,0,Base-H,Z],Highlight);
  end;
  Canvas.Transform(0,0);
end;

procedure DrawSnowfall(Canvas: TTVCanvas; Phase: Double; Count: Integer; Opacity: Single);
var
  Index: Integer;
  Position,X,Y,Size: Single;
begin
  for Index := 0 to Count-1 do
  begin
    Position := TVCycle(Phase*(1+Index mod 3)+SeasonVariation(Cardinal(Index+5333)),1);
    X := 1010*SeasonVariation(Cardinal(Index+5437))-41+
      (18+Index mod 29)*SeasonWave(Position+Index/11);
    Y := -12+564*Position;
    Size := 1+3.6*SeasonVariation(Cardinal(Index+5591));
    Canvas.Ellipse(X,Y,Size,Size*0.91,$F5F1E7,Opacity);
  end;
end;

procedure DrawSnowScene(Canvas: TTVCanvas; Phase: Double);
var
  Index: Integer;
  X,Y,Scale,Glow: Single;
begin
  Canvas.Shade(0,0,960,540,$648095,$C6CBCC);
  Canvas.Path([M,0,307,L,147,185,L,268,257,L,456,140,L,581,229,L,762,168,L,960,274,
    L,960,409,L,0,409,Z],$9CAFB8,'snow ridge');
  Canvas.Path([M,95,229,L,147,185,L,268,257,L,456,140,L,581,229,L,762,168,L,884,233,
    L,772,200,L,740,225,L,697,209,L,586,252,L,467,177,L,407,215,L,376,208,L,268,272,
    L,153,214,Z],$E2E4DF,'snow on mountains');
  Canvas.Shade(0,329,960,211,$D2D8D8,$A5B7C2);
  Canvas.Path([M,56,540,C,214,456,460,431,492,358,C,491,435,388,464,263,540,Z],
    $99AEBB,'snow road');
  for Index := 0 to 7 do
  begin
    X := 38+Index*133;
    Y := 405+31*SeasonVariation(Cardinal(Index+5691));
    Scale := 0.29+SeasonVariation(Cardinal(Index+5737))*0.47;
    DrawFir(Canvas,X,Y,Scale,$506B71,$DFE6E0);
  end;
  Canvas.Shade(565,331,154,79,$8A7168,$605861);
  Canvas.Path([M,546,335,L,641,265,L,737,335,Z],$798791,'snow cottage roof');
  Canvas.Path([M,547,330,L,641,262,L,740,331,L,708,326,L,642,283,L,583,329,Z],
    $EDF0E9,'snow cottage roof cap');
  Canvas.Fill(672,278,16,29,$79686A);
  Glow := 0.72+0.09*SeasonWave(Phase,2);
  Canvas.Ellipse(605,365,40,31,$F2D6A0,Glow*0.38);
  Canvas.RoundRect(591,351,31,27,2,$ECC796,Glow);
  Canvas.Line(606,352,606,377,2.6,$8D6E65);
  Canvas.Line(592,364,620,364,2.6,$8D6E65);
  DrawSnowfall(Canvas,Phase,90,0.81);
  DrawSeasonCaption(Canvas,'12月','雪の降る里',$D1E3EB);
end;

procedure DrawChristmasTree(Canvas: TTVCanvas; Phase: Double);
const
  Ornaments: array[0..3] of TTVColor = ($C27469,$DBBA79,$A3B9AE,$B9A5B6);
var
  Index: Integer;
  X,Y,Size,W,Glow: Single;
begin
  Canvas.Shade(0,0,960,540,$303A4B,$77636A);
  Canvas.Fill(61,87,837,302,$574E59,0.57);
  for Index := 0 to 17 do
  begin
    X := 76+812*SeasonVariation(Cardinal(Index+5813));
    Y := 89+282*SeasonVariation(Cardinal(Index+5851));
    Canvas.Ellipse(X,Y,11+Index,9+Index,$FFD7A0,0.11+0.055*SeasonWave(Phase+Index/12));
  end;
  Canvas.Shade(0,420,960,120,$7D6966,$423D48);
  DrawFir(Canvas,541,438,1.06,$3C6358,$547769);
  for Index := 0 to 34 do
  begin
    Y := 159+244*SeasonVariation(Cardinal(Index+5897));
    W := 10+(Y-150)*0.32;
    X := 541+W*(2*SeasonVariation(Cardinal(Index+5953))-1);
    Size := 3.4+Y/76;
    Glow := 0.59+0.25*SeasonWave(Phase+Index/13,2);
    Canvas.Ellipse(X,Y,Size*1.75,Size*1.63,Ornaments[Index mod 4],Glow*0.44);
    Canvas.Ellipse(X,Y,Size,Size,Ornaments[Index mod 4],Glow);
    Canvas.Ellipse(X-1,Y-1.5,Size*0.31,Size*0.31,$FFEBBB,Glow);
  end;
  DrawSeasonSpark(Canvas,541,126,29,$F4D49A);
  DrawSeasonSpark(Canvas,541,126,37+6*SeasonWave(Phase,2),$F4D49A,0.29);
  Canvas.RoundRect(424,413,62,42,3,$9B6F72);
  Canvas.Fill(452,413,7,42,$CAAD8F);
  Canvas.RoundRect(587,427,70,35,3,$A5977D);
  Canvas.Fill(619,427,8,35,$795E67);
  DrawSeasonCaption(Canvas,'12月','クリスマスツリー',$F4D7A1);
end;

procedure DrawIllumination(Canvas: TTVCanvas; Phase: Double);
var
  Side,Row,Index: Integer;
  X,Y,TX,TY,Step,Scale,Glow: Single;
begin
  Canvas.Shade(0,0,960,540,$202C43,$645666);
  Canvas.ShadePath([M,408,288,L,553,288,L,807,540,L,134,540,Z],
    $544F61,$383A4D,288,540,'illumination avenue');
  for Row := 7 downto 0 do
  begin
    Scale := 1-Row*0.107;
    Y := 507-Row*32;
    for Side := -1 to 1 do
    begin
      if Side=0 then Continue;
      X := 480+Side*(328-Row*40);
      Canvas.Stroke([M,X,Y,L,X,Y-273*Scale,L,X+Side*29*Scale,Y-346*Scale],
        $4C424F,9*Scale);
      Canvas.Stroke([M,X,Y-160*Scale,L,X+Side*73*Scale,Y-287*Scale,M,X,Y-193*Scale,
        L,X-Side*52*Scale,Y-294*Scale],$514652,5*Scale);
      for Index := 0 to 42 do
      begin
        Step := Index/42;
        TX := X+Scale*(91*SeasonVariation(Cardinal(Row*49+Index+6029))-45)*Step;
        TY := Y-(68+278*Step)*Scale;
        Glow := 0.64+0.28*SeasonWave(Phase+(Row+Index/27)*0.18,2);
        Canvas.Ellipse(TX,TY,7*Scale,7*Scale,$F2BB89,Glow*0.38);
        Canvas.Ellipse(TX,TY,2.5*Scale,2.5*Scale,$FFE0AC,Glow);
      end;
    end;
  end;
  for Index := 0 to 14 do
  begin
    X := 305+350*SeasonVariation(Cardinal(Index+6433));
    Y := 392+144*SeasonVariation(Cardinal(Index+6481));
    Canvas.Ellipse(X,Y,2.5+Index*0.2,4+Index*0.43,$E8BAA1,
      0.28+0.15*SeasonWave(Phase+Index/11,2));
  end;
  DrawLive(Canvas,'夜景中継',$F0C798);
  DrawSeasonCaption(Canvas,'12月','冬のイルミネーション',$F4C99F);
end;

procedure DrawNewYearBell(Canvas: TTVCanvas; Phase: Double);
var
  Index: Integer;
  Swing,Glow: Single;
begin
  Canvas.Shade(0,0,960,540,$222C41,$595363);
  Canvas.Ellipse(175,125,52,52,$CBC2AB,0.73);
  Canvas.Path([M,0,345,L,132,305,L,262,353,L,362,301,L,482,359,L,697,307,
    L,960,349,L,960,540,L,0,540,Z],$38414E,'bell distant hills');
  Canvas.Shade(0,406,960,134,$58505B,$333642);
  Canvas.Stroke([M,298,431,L,298,190,M,744,431,L,744,192,M,285,188,L,758,188,
    M,294,262,L,366,190,M,751,263,L,681,190],$655251,21,'bell tower beams');
  Canvas.Path([M,203,190,C,314,167,358,132,471,101,L,569,101,C,635,132,715,164,
    839,188,L,785,211,L,266,211,Z],$37343F,'bell tower roof');
  Canvas.Stroke([M,207,190,C,317,168,359,133,473,101,L,570,101,C,638,133,717,163,839,188],
    $8C7777,5.8,'bell roof ridge');
  Canvas.Line(528,208,528,228,7,$A48D71);
  Canvas.Path([M,466,267,C,473,220,584,217,592,267,L,608,361,L,451,361,Z],
    $A38561,'bell bronze body');
  Canvas.ShadePath([M,466,267,C,476,227,577,227,592,267,L,608,361,L,451,361,Z],
    $B69A71,$6A655A,228,365,'bell shade');
  for Index := 0 to 5 do
  begin
    Canvas.Line(466-Index*2,267+16*Index,593+Index*2,267+16*Index,3,$86765F);
    Canvas.Ellipse(485+15*Index,281,3.5,3.5,$CAB38E);
    Canvas.Ellipse(484+16*Index,297,3.5,3.5,$C7AE85);
  end;
  Canvas.Ellipse(529,362,81,9,$9F8B70);
  Canvas.Ellipse(529,364,73,4.5,$554D48);
  Swing := 37*SeasonWave(Phase,2);
  Canvas.Line(662,205,654+Swing,340,2.5,$ABA18A);
  Canvas.Line(723,205,701+Swing,345,2.5,$ABA18A);
  Canvas.Stroke([M,638+Swing,333,L,733+Swing,345],$8F6752,23);
  Canvas.Stroke([M,638+Swing,328,L,733+Swing,340],$B08667,4);
  Glow := 0.66+0.16*SeasonWave(Phase,3);
  Canvas.Ellipse(335,370,36,32,$EEC491,Glow*0.32);
  Canvas.RoundRect(326,355,18,30,4,$D7B185,Glow);
  DrawSnowfall(Canvas,Phase,34,0.54);
  DrawLive(Canvas,'夜の境内',$E4C6A0);
  DrawSeasonCaption(Canvas,'12月末','除夜の鐘',$EBD0A9);
end;

end.
