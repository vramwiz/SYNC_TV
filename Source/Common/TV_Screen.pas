unit TV_Screen;

// Copyright (c) 2026 VRAMの魔術師
// SPDX-License-Identifier: GPL-3.0-only
// 番組映像とテレビの筐体を合成し、必要な場合に四隅を射影変形する。

interface

uses
  AviUtl2FilterTypes, System.Types, TV_Canvas, TV_Timeline;

type
  TTVPixels = TArray<TPIXEL_RGBA>;
  TTVCorners = array[0..3] of TPointF; // 左上、右上、右下、左下。

  TTVBodyStyle = (tbsNone,tbsSlimLCD,tbsEarlyLCD,tbsFlatCRT,tbsRoundedCRT,tbsWoodCRT);
  TTVSettings = record
    Channel: Integer;
    Body: TTVBodyStyle;
    BodyColor: TTVColor;
    CornerRadius, Ambient: Double;
    Corners: TTVCorners;
  end;

  TTVScreen = class
  private
    FCanvas: TTVCanvas;
    FLastChannel: Integer;
    FLastTime: Double;
    FPanel: TTVPixels;
    procedure PaintPanel(const Settings: TTVSettings; const Signal: TTVSignal;
      out Width, Height: Integer);
  public
    destructor Destroy; override;
    // Pixels は呼出側の再利用バッファ。補正後も画像中心を同じ座標に保つ。
    procedure Render(const Settings: TTVSettings; const Signal: TTVSignal;
      var Pixels: TTVPixels; out Width, Height: Integer);
  end;

implementation

uses
  System.Math, System.SysUtils, TV_Programs;

{$POINTERMATH ON}

type
  TProjectiveMap = record
    A, B, C, D, E, F, G, H, I: Double;
    function InverseOfQuad(const Quad: TTVCorners; out Forward: TProjectiveMap): Boolean;
  end;

  TTVBodyLayout = record
    Left, Top, Right, Bottom, OuterRadius, GlassHeight, GlassRadius, GlassTrim, BaseBottom: Integer;
  end;

const
  BodyLayouts: array[TTVBodyStyle] of TTVBodyLayout = (
    (Left:0; Top:0; Right:0; Bottom:0; OuterRadius:0; GlassHeight:540; GlassRadius:0; GlassTrim:0; BaseBottom:0),
    (Left:8; Top:8; Right:8; Bottom:10; OuterRadius:5; GlassHeight:540; GlassRadius:0; GlassTrim:3; BaseBottom:38),
    (Left:26; Top:25; Right:26; Bottom:52; OuterRadius:16; GlassHeight:540; GlassRadius:3; GlassTrim:8; BaseBottom:101),
    (Left:34; Top:28; Right:41; Bottom:86; OuterRadius:31; GlassHeight:720; GlassRadius:23; GlassTrim:17; BaseBottom:103),
    (Left:54; Top:49; Right:68; Bottom:73; OuterRadius:62; GlassHeight:720; GlassRadius:86; GlassTrim:23; BaseBottom:89),
    (Left:62; Top:54; Right:177; Bottom:64; OuterRadius:21; GlassHeight:720; GlassRadius:105; GlassTrim:20; BaseBottom:127));
  HalfScreenWidth = TV_PROGRAM_WIDTH*0.5;

function Cross(const A,B,C: TPointF): Double;
begin
  Result := (B.X-A.X)*(C.Y-B.Y) - (B.Y-A.Y)*(C.X-B.X);
end;

function TProjectiveMap.InverseOfQuad(const Quad: TTVCorners; out Forward: TProjectiveMap): Boolean;
var
  S1, S2, S3: TPointF;
  P, Q, R, U, V, W, L, M, Det: Double;
  Index: Integer;
begin
  Result := False;
  for Index := 0 to 3 do
    if Cross(Quad[Index],Quad[(Index+1) mod 4],Quad[(Index+2) mod 4]) <= 1 then Exit;
  S1 := PointF(Quad[1].X-Quad[2].X,Quad[1].Y-Quad[2].Y);
  S2 := PointF(Quad[3].X-Quad[2].X,Quad[3].Y-Quad[2].Y);
  S3 := PointF(Quad[0].X-Quad[1].X+Quad[2].X-Quad[3].X,
               Quad[0].Y-Quad[1].Y+Quad[2].Y-Quad[3].Y);
  Det := S1.X*S2.Y-S2.X*S1.Y;
  if Abs(Det)<0.0001 then Exit;
  L := (S3.X*S2.Y-S2.X*S3.Y)/Det;
  M := (S1.X*S3.Y-S3.X*S1.Y)/Det;
  if (1+L <= 1E-6) or (1+M <= 1E-6) or (1+L+M <= 1E-6) then Exit;
  P := Quad[1].X*(1+L)-Quad[0].X;
  Q := Quad[3].X*(1+M)-Quad[0].X;
  R := Quad[0].X;
  U := Quad[1].Y*(1+L)-Quad[0].Y;
  V := Quad[3].Y*(1+M)-Quad[0].Y;
  W := Quad[0].Y;
  Forward.A := P;
  Forward.B := Q;
  Forward.C := R;
  Forward.D := U;
  Forward.E := V;
  Forward.F := W;
  Forward.G := L;
  Forward.H := M;
  Forward.I := 1;
  // 逆行列は斉次座標で使うため共通の行列式による除算は不要。
  A := V-W*M;
  B := R*M-Q;
  C := Q*W-R*V;
  D := W*L-U;
  E := P-R*L;
  F := R*U-P*W;
  G := U*M-V*L;
  H := Q*L-P*M;
  I := P*V-Q*U;
  Result := True;
end;

function RoundedDistance(X,Y,HalfWidth,HalfHeight,Radius: Double): Double;
var
  DX, DY: Double;
begin
  DX := Abs(X)-HalfWidth+Radius;
  DY := Abs(Y)-HalfHeight+Radius;
  if (DX>0) and (DY>0) then
    Result := Sqrt(DX*DX+DY*DY)-Radius
  else
    Result := Max(DX,DY)-Radius;
end;

function Pixel(R,G,B,A: Double): TPIXEL_RGBA;
begin
  Result.R := Round(EnsureRange(R,0.0,255.0));
  Result.G := Round(EnsureRange(G,0.0,255.0));
  Result.B := Round(EnsureRange(B,0.0,255.0));
  Result.A := Round(EnsureRange(A,0.0,255.0));
  if Result.A = 0 then Result := Default(TPIXEL_RGBA);
end;

function Overlay(const Fore, Back: TPIXEL_RGBA): TPIXEL_RGBA;
var
  A, B, Total: Double;
begin
  if (Fore.A=255) or (Back.A=0) then Exit(Fore);
  if Fore.A=0 then Exit(Back);
  A := Fore.A;
  B := Back.A*(255-A)/255;
  Total := A+B;
  Result := Pixel((Fore.R*A+Back.R*B)/Total,(Fore.G*A+Back.G*B)/Total,
    (Fore.B*A+Back.B*B)/Total,Total);
end;

function Sample(const Buffer: TTVPixels; Width, Height: Integer; X,Y: Double): TPIXEL_RGBA;
var
  Xi,Yi, Xj,Yj: Integer;
  P0,P1,P2,P3: TPIXEL_RGBA;
  SX,SY,W0,W1,W2,W3,A: Double;
begin
  X := X*Width-0.5;
  Y := Y*Height-0.5;
  Xi := Floor(X);
  Yi := Floor(Y);
  Xj := Xi+1;
  Yj := Yi+1;
  SX := X-Xi;
  SY := Y-Yi;
  P0 := Default(TPIXEL_RGBA);
  P1 := P0;
  P2 := P0;
  P3 := P0;
  if (Xi>=0) and (Xi<Width) and (Yi>=0) and (Yi<Height) then P0 := Buffer[Yi*Width+Xi];
  if (Xj>=0) and (Xj<Width) and (Yi>=0) and (Yi<Height) then P1 := Buffer[Yi*Width+Xj];
  if (Xi>=0) and (Xi<Width) and (Yj>=0) and (Yj<Height) then P2 := Buffer[Yj*Width+Xi];
  if (Xj>=0) and (Xj<Width) and (Yj>=0) and (Yj<Height) then P3 := Buffer[Yj*Width+Xj];
  W0 := (1-SX)*(1-SY)*P0.A;
  W1 := SX*(1-SY)*P1.A;
  W2 := (1-SX)*SY*P2.A;
  W3 := SX*SY*P3.A;
  A := W0+W1+W2+W3;
  if A<0.5 then Exit(Default(TPIXEL_RGBA));
  Result := Pixel((P0.R*W0+P1.R*W1+P2.R*W2+P3.R*W3)/A,
    (P0.G*W0+P1.G*W1+P2.G*W2+P3.G*W3)/A,(P0.B*W0+P1.B*W1+P2.B*W2+P3.B*W3)/A,A);
end;

procedure Warp(const Source: TTVPixels; SourceWidth,SourceHeight,GlassHeight: Integer;
  const Corrections: TTVCorners; var Dest: TTVPixels; out Width,Height: Integer);
var
  Quad: TTVCorners;
  Map, Forward: TProjectiveMap;
  Index,X,Y: Integer;
  EdgeX,EdgeY,U,V,W,Xc,Yc,RowA,RowB,RowC,ScaleX,ScaleY,HalfScreenHeight: Double;
  HasOffsets, ValidQuad: Boolean;
  P: PPIXEL_RGBA;
begin
  Width := SourceWidth;
  Height := SourceHeight;
  HalfScreenHeight := GlassHeight*0.5;
  Quad[0] := PointF(-HalfScreenWidth,-HalfScreenHeight);
  Quad[1] := PointF(HalfScreenWidth,-HalfScreenHeight);
  Quad[2] := PointF(HalfScreenWidth,HalfScreenHeight);
  Quad[3] := PointF(-HalfScreenWidth,HalfScreenHeight);
  HasOffsets := False;
  for Index := 0 to High(Quad) do
  begin
    HasOffsets := HasOffsets or (Corrections[Index].X<>0) or (Corrections[Index].Y<>0);
    Quad[Index].X := Quad[Index].X+Corrections[Index].X;
    Quad[Index].Y := Quad[Index].Y+Corrections[Index].Y;
  end;
  ValidQuad := HasOffsets and Map.InverseOfQuad(Quad,Forward);
  EdgeX := 0;
  EdgeY := 0;
  ScaleX := TV_PROGRAM_WIDTH/SourceWidth;
  ScaleY := GlassHeight/SourceHeight;
  if ValidQuad then
    for Index := 0 to 3 do
    begin
      // 四隅は液晶面の座標。ベゼルやスタンドは同じ射影の範囲を外へ延長する。
      U := 0.5 + (Ord(Index in [1,2])-0.5)/ScaleX;
      V := 0.5 + (Ord(Index in [2,3])-0.5)/ScaleY;
      W := Forward.G*U+Forward.H*V+1;
      if W<=1E-6 then
      begin
        ValidQuad := False;
        Break;
      end;
      EdgeX := Max(EdgeX,Abs((Forward.A*U+Forward.B*V+Forward.C)/W));
      EdgeY := Max(EdgeY,Abs((Forward.D*U+Forward.E*V+Forward.F)/W));
    end;
  if not ValidQuad or (EdgeX>1600) or (EdgeY>1600) then
  begin
    SetLength(Dest,Length(Source));
    Move(Source[0],Dest[0],Length(Source)*SizeOf(TPIXEL_RGBA));
    Exit;
  end;
  Width := 2*Ceil(EdgeX+1);
  Height := 2*Ceil(EdgeY+1);
  SetLength(Dest,Width*Height);
  P := @Dest[0];
  for Y := 0 to Height-1 do
  begin
    Yc := Y-Height*0.5+0.5;
    RowA := Map.B*Yc+Map.C;
    RowB := Map.E*Yc+Map.F;
    RowC := Map.H*Yc+Map.I;
    for X := 0 to Width-1 do
    begin
      Xc := X-Width*0.5+0.5;
      W := Map.G*Xc+RowC;
      P^ := Default(TPIXEL_RGBA);
      if Abs(W)>1E-7 then
      begin
        U := 0.5 + ((Map.A*Xc+RowA)/W-0.5)*ScaleX;
        V := 0.5 + ((Map.D*Xc+RowB)/W-0.5)*ScaleY;
        if (U>=-0.5/SourceWidth) and (U<=1+0.5/SourceWidth) and
           (V>=-0.5/SourceHeight) and (V<=1+0.5/SourceHeight) then
          P^ := Sample(Source,SourceWidth,SourceHeight,U,V);
      end;
      Inc(P);
    end;
  end;
end;

function CabinetDistance(const Layout: TTVBodyLayout; X,Y: Double): Double;
begin
  Result := RoundedDistance(X-(Layout.Right-Layout.Left)*0.5,
    Y-(Layout.Bottom-Layout.Top)*0.5,HalfScreenWidth+(Layout.Left+Layout.Right)*0.5,
    (Layout.GlassHeight+Layout.Top+Layout.Bottom)*0.5,Layout.OuterRadius);
end;

function CabinetShade(Color: TTVColor; Light, Highlight, Alpha: Double): TPIXEL_RGBA;
begin
  Result := Pixel(((Color shr 16) and $FF)*Light+Highlight,
    ((Color shr 8) and $FF)*Light+Highlight,(Color and $FF)*Light+Highlight,Alpha);
end;

function DialPixel(DX,DY: Double; out Fore: TPIXEL_RGBA): Boolean;
var
  Distance: Double;
begin
  Result := False;
  if (Abs(DX)>35) or (Abs(DY)>35) then Exit;
  Distance := Sqrt(Sqr(DX)+Sqr(DY));
  if Distance>=35 then Exit;
  Result := True;
  if Distance>31 then
    Fore := Pixel(180,155,115,255)
  else if Distance>27 then
    Fore := Pixel(30,29,30,255)
  else if (Distance<23) and (DY<-5) and (Abs(DX+0.40*DY)<2.6) then
    Fore := Pixel(233,208,152,255)
  else
    Fore := Pixel(84-DY*0.68,79-DY*0.68,72-DY*0.64,255);
end;

// スタンドと筐体をガラス面の周囲へ重ねる。座標と距離は番組面中心からのピクセル値。
function CabinetPixel(const Layout: TTVBodyLayout; Style: TTVBodyStyle; Color: TTVColor;
  X,Y,GlassDist,OuterDist,Ambient,Indicator: Double): TPIXEL_RGBA;
var
  AbsX, BelowScreen, Brow, Light, Highlight, Coverage, CaseBottom, FootDist,
  Grain, LedX, LedY, LedDist, HalfScreenHeight: Double;
  Fore: TPIXEL_RGBA;
begin
  Result := Default(TPIXEL_RGBA);
  AbsX := Abs(X);
  HalfScreenHeight := Layout.GlassHeight*0.5;
  BelowScreen := Y-HalfScreenHeight;
  CaseBottom := HalfScreenHeight+Layout.Bottom;
  Light := 0.57+0.48*Ambient;
  if (Y>=CaseBottom-2) and (BelowScreen<Layout.BaseBottom) then
  begin
    FootDist := 2;
    case Style of
      tbsSlimLCD:
        FootDist := Min(RoundedDistance(X,Y-(CaseBottom+10),17,12,3),
          RoundedDistance(X,Y-(HalfScreenHeight+33),64,4,3));
      tbsEarlyLCD:
        FootDist := Min(RoundedDistance(X,Y-(CaseBottom+12),48,16,7),
          RoundedDistance(X,Y-(HalfScreenHeight+87),151,12,11));
      tbsFlatCRT, tbsRoundedCRT:
        FootDist := RoundedDistance(AbsX-345,Y-(CaseBottom+5),48,8,5);
      tbsWoodCRT:
        FootDist := Abs(Abs(X-49)-(405+0.30*(Y-CaseBottom)))-14;
    end;
    if FootDist<0.5 then
      Result := CabinetShade(Color,Light*0.73,7,255*TVClamp(0.5-FootDist));
  end;
  if OuterDist>=0.5 then Exit;

  Coverage := TVClamp(0.5-OuterDist);
  Brow := TVClamp(0.52-Y/(HalfScreenHeight*2));
  Highlight := Ambient*(5+23*Brow+22*TVClamp(1+OuterDist/3));
  if GlassDist<Layout.GlassTrim then
  begin
    Light := Light*(0.40+0.22*TVClamp(GlassDist/Layout.GlassTrim));
    Highlight := Highlight*0.55;
  end;
  if Style=tbsWoodCRT then
  begin
    Grain := 0.66*Sin(Y*0.38+1.7*Sin(X*0.014))+0.34*Sin(Y*1.34+X*0.023);
    Light := Light*(1+0.19*Grain);
    Highlight := Highlight+6+Grain*5;
  end;
  Result := Overlay(CabinetShade(Color,Light,Highlight,255*Coverage),Result);
  if OuterDist>-2.5 then Exit;

  LedX := HalfScreenWidth-18;
  LedY := HalfScreenHeight+5;
  case Style of
    tbsEarlyLCD:
      begin
        LedY := HalfScreenHeight+34;
        if (BelowScreen>12) and (BelowScreen<45) and (AbsX<465) then
        begin
          Result := CabinetShade(Color,Light*0.60,9,255);
          if (BelowScreen<15) or (BelowScreen>42) then
            Result := CabinetShade(Color,Light*1.22,19,255);
          if (AbsX<394) and (AbsX>210) and (Trunc(BelowScreen) mod 5=0) then
            Result := CabinetShade(Color,Light*0.30,5,255);
        end;
      end;
    tbsFlatCRT:
      begin
        LedX := 437;
        LedY := HalfScreenHeight+57;
        if (BelowScreen>25) and (BelowScreen<72) and (AbsX<452) then
        begin
          Result := CabinetShade(Color,Light*0.82,14,255);
          if (X<270) and (Trunc(AbsX) mod 8<4) and (Trunc(BelowScreen) mod 7<3) then
            Result := CabinetShade(Color,Light*0.32,5,255);
          if (X>300) and (X<418) and (BelowScreen>44) and (BelowScreen<57) and
            (Trunc(X-300) mod 27<17) then Result := CabinetShade(Color,Light*1.22,18,255);
        end;
      end;
    tbsRoundedCRT:
      begin
        LedX := 455;
        LedY := HalfScreenHeight+39;
        if (X>HalfScreenWidth+22) and (X<HalfScreenWidth+56) and (Y>-138) and (Y<194) and
          (Trunc(Y+138) mod 10<4) then Result := CabinetShade(Color,Light*0.25,5,255);
        if (X>310) and (X<429) and (BelowScreen>32) and (BelowScreen<47) and
          (Trunc(X-310) mod 26<17) then Result := CabinetShade(Color,Light*0.59,10,255);
      end;
    tbsWoodCRT:
      begin
        LedX := 564;
        LedY := 259;
        if (OuterDist>-8) and (OuterDist<-5) then
          Result := Pixel(158+26*Ambient,123+25*Ambient,87+24*Ambient,255);
        if (X>509) and (X<637) and (Y>-225) and (Y<284) then
        begin
          Result := CabinetShade(Color,Light*0.41,16,255);
          if (X<514) or (X>631) or (Y<-220) or (Y>279) then
            Result := Pixel(139,112,75,255)
          else if DialPixel(X-570,Y+141,Fore) or DialPixel(X-570,Y+40,Fore) then
            Result := Fore
          else if (X>530) and (X<617) and (Y>42) and (Y<223) and (Trunc(Y-42) mod 9<4) then
            Result := Pixel(18,18,19,255);
        end;
      end;
  end;
  if (Abs(X-LedX)<4) and (Abs(Y-LedY)<3) then
  begin
    LedDist := Sqr((X-LedX)/3.8)+Sqr((Y-LedY)/2.7);
    Result := Overlay(Pixel(TVLerp(196,94,Indicator),TVLerp(57,231,Indicator),
      TVLerp(52,204,Indicator),246*TVClamp(1-LedDist)),Result);
  end;
end;

destructor TTVScreen.Destroy;
begin
  FCanvas.Free;
  inherited;
end;

procedure TTVScreen.PaintPanel(const Settings: TTVSettings; const Signal: TTVSignal;
  out Width,Height: Integer);
const
  GlowRadius = 24;
  PanelBlack = 2;
var
  Layout: TTVBodyLayout;
  PaddingX,PaddingY,X,Y,Row,Column,Count,FirstRow,LastRow: Integer;
  Radius,Ambient,Glow,GlowR,GlowG,GlowB,Emit,Black,Darkness,Falloff,HalfScreenHeight: Double;
  GlassAmbient,XP,YP,Dist,OuterDist,Reflection,Alpha,Red,Green,Blue: Double;
  VerticalScale,SourceY,RowWeight,SourceR,SourceG,SourceB: Double;
  Source,Video,TopRow,BottomRow,NextVideo: PTVBGRAPixel;
  Target: PPIXEL_RGBA;
  Back, Fore: TPIXEL_RGBA;
  DrawVideo, DrawBody: Boolean;
begin
  Layout := BodyLayouts[Settings.Body];
  DrawBody := Settings.Body<>tbsNone;
  HalfScreenHeight := Layout.GlassHeight*0.5;
  Radius := Max(Layout.GlassRadius,Min(Settings.CornerRadius,HalfScreenHeight));
  Ambient := Settings.Ambient/100;
  Darkness := 1-Ambient;
  DrawVideo := (Signal.Channel>0) and (Signal.Light>0.0001);
  Source := nil;
  Glow := 0;
  GlowR := 0;
  GlowG := 0;
  GlowB := 0;
  if DrawVideo then
  begin
    if FCanvas=nil then
    begin
      FCanvas := TTVCanvas.Create;
      FLastChannel := -1;
    end;
    if (FLastChannel<>Signal.Channel) or
      ((Signal.Channel<>2) and (FLastTime<>Signal.ProgramTime)) then
    begin
      try
        DrawTVProgram(FCanvas,Signal.Channel,Signal.ProgramTime);
      except
        FreeAndNil(FCanvas);
        raise;
      end;
      FLastChannel := Signal.Channel;
      FLastTime := Signal.ProgramTime;
    end;
    Source := FCanvas.Pixels;
    if Darkness>0 then
    begin
      Count := 0;
      for Row := 0 to 6 do
        for Column := 0 to 31 do
        begin
          Video := Source+(Row*79+17)*TV_PROGRAM_WIDTH+Column*30+14;
          GlowR := GlowR+Video^.R;
          GlowG := GlowG+Video^.G;
          GlowB := GlowB+Video^.B;
          Inc(Count);
        end;
      GlowR := 70+0.72*GlowR/Count;
      GlowG := 70+0.72*GlowG/Count;
      GlowB := 70+0.72*GlowB/Count;
      Glow := 0.72*Signal.Light*Darkness*(0.65+0.35*Darkness)*
        (GlowR*0.2126+GlowG*0.7152+GlowB*0.0722);
    end;
  end;
  // 本体なしでは余白込みで 16:9。照明や電源の変化で AviUtl2 へ返す寸法を変えない。
  PaddingX := Max(48,Max(Layout.Left,Layout.Right)+GlowRadius);
  PaddingY := Max(27,Max(Max(Layout.Top,Layout.Bottom)+GlowRadius,Layout.BaseBottom+7));
  Width := TV_PROGRAM_WIDTH+2*PaddingX;
  Height := Layout.GlassHeight+2*PaddingY;
  VerticalScale := TV_PROGRAM_HEIGHT/Layout.GlassHeight;
  SetLength(FPanel,Width*Height);
  Target := @FPanel[0];

  // 季節番組とマラソンは点灯中の中間照度で黒浮きと反射を弱める。
  // 消灯時と照度両端を同じ値に保ち、光量に応じて滑らかにつなぐ。
  GlassAmbient := Ambient;
  if (Signal.Channel>=TV_FIRST_SEASON_CHANNEL) and (Signal.Channel<=TV_MARATHON_CHANNEL) then
    GlassAmbient := TVLerp(Ambient,Ambient*Ambient*Ambient,Signal.Light);
  Black := PanelBlack+22*GlassAmbient;
  Emit := Signal.Light*(1-0.29*GlassAmbient);
  for Y := 0 to Height-1 do
  begin
    YP := Y-Height*0.5+0.5;
    TopRow := nil;
    BottomRow := nil;
    RowWeight := 0;
    if DrawVideo and (Abs(YP)<HalfScreenHeight) then
    begin
      // 映像の全行をガラス面に割り当て、ブラウン管では上下の画素を補間する。
      SourceY := EnsureRange((Y-PaddingY+0.5)*VerticalScale-0.5,0.0,TV_PROGRAM_HEIGHT-1.0);
      FirstRow := Trunc(SourceY);
      LastRow := Min(FirstRow+1,TV_PROGRAM_HEIGHT-1);
      TopRow := Source+FirstRow*TV_PROGRAM_WIDTH;
      BottomRow := Source+LastRow*TV_PROGRAM_WIDTH;
      RowWeight := SourceY-FirstRow;
    end;
    for X := 0 to Width-1 do
    begin
      XP := X-Width*0.5+0.5;
      Dist := RoundedDistance(XP,YP,HalfScreenWidth,HalfScreenHeight,Radius);
      Back := Default(TPIXEL_RGBA);
      if Dist>-0.5 then
      begin
        OuterDist := Dist;
        if DrawBody then OuterDist := CabinetDistance(Layout,XP,YP);
        if (Glow>0) and (OuterDist>=0) and (OuterDist<GlowRadius) and
          ((Abs(XP)>HalfScreenWidth) or (Abs(YP)>HalfScreenHeight)) then
        begin
          Falloff := 1-OuterDist/GlowRadius;
          Alpha := Glow*Falloff*(0.55+0.45*Falloff);
          Back := Pixel(GlowR,GlowG,GlowB,Alpha);
        end;
        if DrawBody then Back := Overlay(
          CabinetPixel(Layout,Settings.Body,Settings.BodyColor,XP,YP,Dist,OuterDist,Ambient,Signal.Indicator),Back);
      end;
      if Dist<0.5 then
      begin
        Reflection := GlassAmbient*(16*Sqr(TVClamp((2.8-2.3*YP/HalfScreenHeight-XP/HalfScreenWidth)/5))+
          25*Sqr(TVClamp(1-Abs(XP/HalfScreenWidth+0.64*YP/HalfScreenHeight+0.36)/0.29)));
        Red := Black+Reflection;
        Green := Black+Reflection+1.4*GlassAmbient;
        Blue := Black+Reflection+3.1*GlassAmbient;
        if TopRow<>nil then
        begin
          Video := TopRow+(X-PaddingX);
          SourceR := Video^.R;
          SourceG := Video^.G;
          SourceB := Video^.B;
          if RowWeight>0 then
          begin
            NextVideo := BottomRow+(X-PaddingX);
            SourceR := TVLerp(SourceR,NextVideo^.R,RowWeight);
            SourceG := TVLerp(SourceG,NextVideo^.G,RowWeight);
            SourceB := TVLerp(SourceB,NextVideo^.B,RowWeight);
          end;
          Red := Red+Emit*(SourceR-PanelBlack);
          Green := Green+Emit*(SourceG-PanelBlack);
          Blue := Blue+Emit*(SourceB-PanelBlack);
        end;
        Fore := Pixel(Red,Green,Blue,255*TVClamp(0.5-Dist));
        Back := Overlay(Fore,Back);
      end;
      Target^ := Back;
      Inc(Target);
    end;
  end;
end;

procedure TTVScreen.Render(const Settings: TTVSettings; const Signal: TTVSignal;
  var Pixels: TTVPixels; out Width, Height: Integer);
var
  PanelWidth, PanelHeight: Integer;
begin
  PaintPanel(Settings,Signal,PanelWidth,PanelHeight);
  Warp(FPanel,PanelWidth,PanelHeight,BodyLayouts[Settings.Body].GlassHeight,
    Settings.Corners,Pixels,Width,Height);
end;

end.
