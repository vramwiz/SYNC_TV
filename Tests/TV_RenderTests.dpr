program TV_RenderTests;

// Copyright (c) 2026 VRAMの魔術師
// SPDX-License-Identifier: GPL-3.0-only
// ビルド済み本番AUF2を読み込み、SDKの描画境界とフレームの再現性を検査する。

{$APPTYPE CONSOLE}
{$POINTERMATH ON}

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.Hash, System.Math,
  AviUtl2FilterTypes in 'Source\Lib\AviUtl2FilterTypes.pas';

type
  TGetTable = function: PFILTER_PLUGIN_TABLE; cdecl;
  TInitialize = function(Version: Cardinal): Byte; cdecl;
  TRequiredVersion = function: Cardinal; cdecl;
  TItemList = array[0..99] of Pointer;
  PItemList = ^TItemList;
  PSelectChoice = ^TFILTER_ITEM_SELECT_ITEM;
  TFrame = record
    Width, Height: Integer;
    Pixels: TArray<TPIXEL_RGBA>;
    function Center: TPIXEL_RGBA;
    function AtOffset(X,Y: Integer): TPIXEL_RGBA;
    function Digest: string;
  end;

var
  Table: PFILTER_PLUGIN_TABLE;
  Video: TFILTER_PROC_VIDEO;
  Edit: TEDIT_SECTION;
  Obj: TOBJECT_INFO;
  Scene: TSCENE_INFO;
  Output: TFrame;
  Timeline: Integer;
  LastLookup: Integer;

procedure Require(Condition: Boolean; const MessageText: string);
begin
  if not Condition then raise Exception.Create(MessageText);
end;

function TFrame.Center: TPIXEL_RGBA;
begin
  Result := AtOffset(0,0);
end;

function TFrame.AtOffset(X,Y: Integer): TPIXEL_RGBA;
begin
  Result := Pixels[(Height div 2+Y)*Width+Width div 2+X];
end;

function TFrame.Digest: string;
var
  H: THashSHA2;
begin
  H := THashSHA2.Create;
  H.Update(Width, SizeOf(Width));
  H.Update(Height, SizeOf(Height));
  H.Update(Pixels[0], Length(Pixels)*SizeOf(TPIXEL_RGBA));
  Result := H.HashAsString;
end;

procedure StoreImage(Buffer: PPIXEL_RGBA; Width,Height: Integer); cdecl;
begin
  Output.Width := Width;
  Output.Height := Height;
  SetLength(Output.Pixels,Width*Height);
  Move(Buffer^,Output.Pixels[0],Length(Output.Pixels)*SizeOf(TPIXEL_RGBA));
end;

function FindItem(const ItemType,Name: string): Pointer;
var
  Index: Integer;
  Item: PFILTER_ITEM_TRACK;
begin
  for Index := 0 to 99 do
  begin
    Item := PItemList(Table^.Items)^[Index];
    if Item=nil then Break;
    if (string(Item^.ItemType)=ItemType) and (string(Item^.Name)=Name) then Exit(Item);
  end;
  Result := nil;
end;

function Track(const Name: string): PFILTER_ITEM_TRACK;
begin
  Result := FindItem('track',Name);
  Require(Result<>nil,'Missing track '+Name);
end;

function BodySelector: PFILTER_ITEM_SELECT;
begin
  Result := FindItem('select','テレビ本体描画');
  Require(Result<>nil,'Missing body selector');
end;

function BodyColor: PFILTER_ITEM_COLOR;
begin
  Result := FindItem('color','本体色');
  Require(Result<>nil,'Missing body color');
end;

function ChannelAt(Frame: Integer): Integer;
begin
  // タイムライン上のフレーム120で切替。AviUtl2オブジェクトは100から始まる。
  case Timeline of
    1: if Frame<120 then Result := 0 else Result := 2;
    2: if Frame<120 then Result := 2 else Result := 0;
    3: if Frame<120 then Result := 10 else Result := 2;
    4: if Frame<120 then Result := 10 else Result := 24;
    5: if Frame<120 then Result := 24 else Result := 0;
    6: if Frame<120 then Result := 42 else Result := 51;
  else
    Result := 10;
  end;
end;

function LookupTrack(Effect: EFFECT_HANDLE; Item: PWideChar; Frame: Double;
  out Value: Double): Boolean; cdecl;
begin
  Result := (Effect=Pointer(17)) and (string(Item)='チャンネル') and
    (Frame>=100) and (Frame<=Obj.FrameS+Obj.Frame);
  if Result then
  begin
    LastLookup := Min(LastLookup,Trunc(Frame));
    Value := ChannelAt(Trunc(Frame));
  end;
end;

function Render(Channel, Frame: Integer; Subframe: Double = 0): TFrame;
begin
  Track('チャンネル')^.Value := Channel;
  Obj.Frame := Frame;
  Obj.Time := (Frame+Subframe)*Scene.Scale/Scene.Rate;
  Output := Default(TFrame);
  LastLookup := High(Integer);
  Require(Table^.Func_Proc_Video(@Video)=1,
    Format('Render failed ch=%d frame=%d',[Channel,Frame]));
  Require((Output.Width>0) and (Output.Height>0) and
    (Length(Output.Pixels)=Output.Width*Output.Height),'Invalid output size');
  Result := Output;
end;

procedure SavePreview(const Name: string; const Frame: TFrame);
var
  Bitmap: TBitmapFileHeader;
  Info: TBitmapInfoHeader;
  FileOut: TFileStream;
  Image: TBytes;
  P: TPIXEL_RGBA;
  I, X, Y, Back: Integer;
begin
  SetLength(Image,Frame.Width*Frame.Height*4);
  for I := 0 to High(Frame.Pixels) do
  begin
    P := Frame.Pixels[I];
    X := I mod Frame.Width;
    Y := I div Frame.Width;
    Back := 35+12*((X div 32+Y div 32) mod 2);
    Image[I*4] := (P.B*P.A+Back*(255-P.A)+127) div 255;
    Image[I*4+1] := (P.G*P.A+Back*(255-P.A)+127) div 255;
    Image[I*4+2] := (P.R*P.A+Back*(255-P.A)+127) div 255;
    Image[I*4+3] := 0;
  end;
  Bitmap := Default(TBitmapFileHeader);
  Bitmap.bfType := $4D42;
  Bitmap.bfOffBits := SizeOf(Bitmap)+SizeOf(Info);
  Bitmap.bfSize := Bitmap.bfOffBits+Length(Image);
  Info := Default(TBitmapInfoHeader);
  Info.biSize := SizeOf(Info);
  Info.biWidth := Frame.Width;
  Info.biHeight := -Frame.Height;
  Info.biPlanes := 1;
  Info.biBitCount := 32;
  FileOut := TFileStream.Create(Name, fmCreate);
  try
    FileOut.WriteBuffer(Bitmap,SizeOf(Bitmap));
    FileOut.WriteBuffer(Info,SizeOf(Info));
    FileOut.WriteBuffer(Image[0],Length(Image));
  finally
    FileOut.Free;
  end;
end;

procedure CheckTimeline;
var
  First, Near, Middle, EndFrame: TFrame;
  C: TPIXEL_RGBA;
begin
  Timeline := 1;
  First := Render(2,20);
  Require(LastLookup=119,'Power-on history is not read by absolute frame');
  Near := Render(2,24);
  Middle := Render(2,27);
  EndFrame := Render(2,35);
  Require((First.Center.G<Near.Center.G) and (Near.Center.G<Middle.Center.G) and
    (Middle.Center.G<=EndFrame.Center.G),'Power-on ramp');
  Require(Render(2,24).Digest=Near.Digest,'Power-on rewind');
  Require(Render(2,0).Digest=EndFrame.Digest,'Initial channel uses full brightness');
  Timeline := 2;
  First := Render(0,20);
  Near := Render(0,24);
  EndFrame := Render(0,35);
  C := EndFrame.Center;
  Require((First.Center.G>Near.Center.G) and (Near.Center.G>C.G) and (C.A=255),'Power-off ramp');
  Require(Render(0,24).Digest=Near.Digest,'Power-off rewind');
  Timeline := 3;
  First := Render(2,20);
  Near := Render(2,26);
  Require((First.Center.G<Near.Center.G) and (Near.Center.G<Render(2,35).Center.G),'Channel blank');
  Require(Render(2,20).Digest=First.Digest,'Channel rewind');
  Timeline := 4;
  First := Render(24,20);
  Require(LastLookup=119,'Game switch uses channel history');
  EndFrame := Render(24,35);
  Timeline := 0;
  Require(First.Digest=Render(0,20).Digest,'Game channel starts with a black screen');
  Require(EndFrame.Digest=Render(24,35).Digest,'Game channel reaches full brightness');
  Timeline := 5;
  First := Render(0,20);
  EndFrame := Render(0,35);
  Timeline := 0;
  Require(First.Digest=Render(24,20).Digest,'Game image persists at the start of power-off');
  Require(EndFrame.Digest=Render(0,35).Digest,'Game channel powers off');
  Timeline := 6;
  First := Render(51,20);
  Require(LastLookup=119,'Seasonal to marathon switch uses channel history');
  EndFrame := Render(51,35);
  Require(Render(51,20).Digest=First.Digest,'Marathon channel switch rewind');
  Timeline := 0;
  Require(First.Digest=Render(0,20).Digest,'Marathon switch starts with a black screen');
  Require(EndFrame.Digest=Render(51,35).Digest,'Marathon channel reaches full brightness');
end;

procedure CheckAmbient(const PreviewDir: string);
const
  Levels: array[0..2] of Integer = (0,50,100);
var
  Index: Integer;
  OnFrame, OffFrame, Other: TFrame;
  Lit, Black, Edge: array[0..2] of TPIXEL_RGBA;
  Far, Reflection, GameEdge: TPIXEL_RGBA;
begin
  for Index := Low(Levels) to High(Levels) do
  begin
    Track('周囲の明るさ')^.Value := Levels[Index];
    OnFrame := Render(2,86);
    OffFrame := Render(0,86);
    Require((OnFrame.Width=1056) and (OnFrame.Height=594) and
      (OffFrame.Width=OnFrame.Width) and (OffFrame.Height=OnFrame.Height),
      'Ambient and power must not change the 16:9 output size');
    Lit[Index] := OnFrame.Center;
    Black[Index] := OffFrame.Center;
    Edge[Index] := OnFrame.AtOffset(-486,0);
    Require((Lit[Index].A=255) and (Black[Index].A=255) and
      (OffFrame.AtOffset(-486,0).A=0),'Screen stays opaque and a powered-off TV emits no glow');
    if Index=0 then
    begin
      Far := OnFrame.AtOffset(-500,0);
      Require((Far.A>0) and (Far.A<Edge[Index].A) and (OnFrame.AtOffset(-510,0).A=0),
        'Spill fades out inside the fixed padding');
      Other := Render(28,86);
      GameEdge := Other.AtOffset(-486,0);
      Require((GameEdge.A>0) and ((GameEdge.R<>Edge[Index].R) or
        (GameEdge.G<>Edge[Index].G) or (GameEdge.B<>Edge[Index].B)),
        'Light spill follows channel color');
    end;
    if Index=High(Levels) then
    begin
      Reflection := OffFrame.AtOffset(0,-150);
      Require(Reflection.R>Black[Index].R+18,'Bright-room reflection has a visible highlight');
    end;
    Writeln(Format('Ambient %3d: on %dx%d center RGB %d,%d,%d edge alpha %d; off center RGB %d,%d,%d',
      [Levels[Index],OnFrame.Width,OnFrame.Height,Lit[Index].R,Lit[Index].G,Lit[Index].B,
       Edge[Index].A,Black[Index].R,Black[Index].G,Black[Index].B]));
    if PreviewDir<>'' then
    begin
      SavePreview(IncludeTrailingPathDelimiter(PreviewDir)+Format('ambient-%d-on.bmp',[Levels[Index]]),OnFrame);
      SavePreview(IncludeTrailingPathDelimiter(PreviewDir)+Format('ambient-%d-off.bmp',[Levels[Index]]),OffFrame);
    end;
  end;
  Require((Lit[0].G>Lit[2].G+20) and (Lit[0].G>Lit[1].G) and (Lit[1].G>Lit[2].G),
    'Bright-room glare reduces program contrast');
  Require((Black[0].R<=3) and (Black[1].R>Black[0].R) and (Black[2].R>Black[1].R),
    'Off-screen black level follows room light');
  Require((Edge[0].A>40) and (Edge[1].A>15) and (Edge[0].A>Edge[1].A) and (Edge[2].A=0),
    'Colored glow remains visible at medium ambient and vanishes in a bright room');
  Track('周囲の明るさ')^.Value := 50;
end;

procedure CheckCabinets(const PreviewDir: string);
const
  Choices: array[0..5] of string = ('なし','昭和後期','平成初期','平成中期','平成後期','令和');
  ChoiceValues: array[0..5] of Integer = (0,5,4,3,2,1);
  Samples: array[0..5] of Cardinal = ($4E5258,$4E5258,$ADB4BC,$7FA292,$664D77,$986242);
  LampX: array[1..5] of Integer = (462,462,437,455,564);
  LampY: array[1..5] of Integer = (275,304,417,399,259);
var
  Choice, PriorWidth, PriorHeight: Integer;
  Item: PSelectChoice;
  Tint: PFILTER_ITEM_COLOR;
  SavedColor: TFILTER_ITEM_COLOR;
  RedFrame, BlueFrame, OffFrame, SampleFrame, NoBody, Bars: TFrame;
  Red, Blue, Lit, RedLamp, BlueLamp, OffLamp, Upper, Lower: TPIXEL_RGBA;

  procedure SetColor(Value: Cardinal);
  begin
    Tint^.R := Byte(Value shr 16);
    Tint^.G := Byte(Value shr 8);
    Tint^.B := Byte(Value);
  end;

begin
  Item := PSelectChoice(BodySelector^.List);
  Tint := BodyColor;
  Require((NativeUInt(@BodySelector^.List)-NativeUInt(BodySelector)=24) and
    (NativeUInt(@Tint^.B)-NativeUInt(Tint)=16) and (SizeOf(TFILTER_ITEM_SELECT_ITEM)=16),
    'Win64 selector and color ABI');
  Require(FindItem('check','テレビ本体描画')=nil,'Only the selector is registered for the body');
  SavedColor := Tint^;
  Require((Tint^.R=$4E) and (Tint^.G=$52) and (Tint^.B=$58),'Incorrect body color default');
  Track('周囲の明るさ')^.Value := 0;
  PriorWidth := 0;
  PriorHeight := 0;
  for Choice := Low(Choices) to High(Choices) do
  begin
    Require((string(Item[Choice].Name)=Choices[Choice]) and (Item[Choice].Value=ChoiceValues[Choice]),
      'Body choices must be in chronological order with stable values');
    BodySelector^.Value := Choice;
    SetColor($E03830);
    RedFrame := Render(28,86);
    SetColor($2850DF);
    BlueFrame := Render(28,86);
    if Choice=0 then
    begin
      NoBody := RedFrame;
      Require(RedFrame.Digest=BlueFrame.Digest,'Body color has no effect with no body');
    end
    else
    begin
      Red := RedFrame.AtOffset(-485,0);
      Blue := BlueFrame.AtOffset(-485,0);
      Require(((RedFrame.Width>PriorWidth) or (RedFrame.Height>PriorHeight)) and
        (RedFrame.Width=BlueFrame.Width) and
        (RedFrame.Height=BlueFrame.Height) and (Red.A=255) and (Blue.A=255) and
        (Red.R>Red.B) and (Blue.B>Blue.R),'Each body has its own shape and accepts RGB tint');
      Lit := RedFrame.Center;
      Require((Lit.R=BlueFrame.Center.R) and (Lit.G=BlueFrame.Center.G) and
        (Lit.B=BlueFrame.Center.B),'Chassis color preserves the program color');
      if Choice<3 then
        Require((Lit.R=NoBody.Center.R) and (Lit.G=NoBody.Center.G) and
          (Lit.B=NoBody.Center.B),'LCD preserves native program sampling');
      OffFrame := Render(0,86);
      Require((OffFrame.Width=RedFrame.Width) and (OffFrame.Height=RedFrame.Height),
        'Chassis dimensions stay fixed when powered off');
      RedLamp := RedFrame.AtOffset(LampX[Choice],LampY[Choice]);
      BlueLamp := BlueFrame.AtOffset(LampX[Choice],LampY[Choice]);
      OffLamp := OffFrame.AtOffset(LampX[Choice],LampY[Choice]);
      Require((RedLamp.G>RedLamp.R) and (BlueLamp.G>BlueLamp.R) and (OffLamp.R>OffLamp.G),
        'Power indicator follows the power state across chassis colors');
      if Choice>=3 then
      begin
        Bars := Render(2,86);
        Upper := Bars.AtOffset(0,-359);
        Lower := Bars.AtOffset(0,359);
        Require((Upper.A=255) and (Upper.G>120) and (Lower.A=255) and (Lower.B>=30),
          'The program fills the 4:3 tube to both vertical edges');
        Upper := Bars.AtOffset(-479,0);
        Lower := Bars.AtOffset(479,0);
        Require((Upper.A=255) and (Upper.R>150) and (Lower.A=255) and (Lower.B>100),
          'The 4:3 tube preserves both horizontal edges of the program');
      end;
    end;
    PriorWidth := RedFrame.Width;
    PriorHeight := RedFrame.Height;
    if PreviewDir<>'' then
    begin
      Track('周囲の明るさ')^.Value := 55;
      SetColor(Samples[Choice]);
      SampleFrame := Render(24,86);
      SavePreview(IncludeTrailingPathDelimiter(PreviewDir)+Format('cabinet-%d.bmp',[Choice]),SampleFrame);
      Track('周囲の明るさ')^.Value := 0;
    end;
  end;
  Require(Item[Length(Choices)].Name=nil,'Cabinet selector is nil-terminated');
  BodySelector^.Value := High(Integer);
  Require(Render(28,86).Digest=NoBody.Digest,'Unknown body choices fall back to none');
  BodySelector^.Value := 0;
  Tint^ := SavedColor;
  Track('周囲の明るさ')^.Value := 50;
end;

procedure CheckGeometry(const PreviewDir: string);
var
  Image, Body, BrightBody, Warp, Invalid: TFrame;
begin
  Track('周囲の明るさ')^.Value := 100;
  Image := Render(10,67);
  Require((Image.AtOffset(-480,0).A=255) and (Image.AtOffset(479,0).A=255) and
    (Image.AtOffset(-481,0).A=0) and (Image.AtOffset(480,0).A=0) and
    (Image.AtOffset(0,-270).A=255) and (Image.AtOffset(0,269).A=255) and
    (Image.AtOffset(0,-271).A=0) and (Image.AtOffset(0,270).A=0),'Native 960x540 screen');
  Track('角丸')^.Value := 75;
  Image := Render(10,67);
  Require(Image.AtOffset(-478,-268).A=0,'Rounded screen corner is transparent');
  BodySelector^.Value := 1;
  BrightBody := Render(10,67);
  Track('周囲の明るさ')^.Value := 0;
  Body := Render(10,67);
  Require((Body.Height>Image.Height) and (Body.Width=BrightBody.Width) and
    (Body.Height=BrightBody.Height) and (Body.AtOffset(-483,0).A=255) and
    (Body.AtOffset(0,303).A=255),'Body has fixed dimensions including bezel and stand');
  Require(BrightBody.AtOffset(-483,0).R>Body.AtOffset(-483,0).R,'Ambient light highlights bezel');
  Track('左上Y')^.Value := 115;
  Track('左下Y')^.Value := -68;
  Track('右上X')^.Value := 47;
  Warp := Render(10,67);
  Require((Warp.Digest<>Body.Digest) and (Warp.Pixels[0].A=0),'Perspective warp with transparent surround');
  if PreviewDir<>'' then SavePreview(IncludeTrailingPathDelimiter(PreviewDir)+'body-perspective.bmp',Warp);
  Track('左上Y')^.Value := 0;
  Track('左下Y')^.Value := 0;
  Track('右上X')^.Value := 0;
  Track('左上X')^.Value := 480;
  Track('右上X')^.Value := -480;
  Invalid := Render(10,67);
  Require(Invalid.Digest=Body.Digest,'Degenerate corners must leave the image intact');
  Track('左上X')^.Value := 0;
  Track('右上X')^.Value := 0;
  BodySelector^.Value := 0;
  Track('角丸')^.Value := 0;
  Track('周囲の明るさ')^.Value := 50;
end;

procedure CheckPrograms(const PreviewDir: string);
const
  Frames: array[0..4] of Integer = (65,326,540,13066,1080131);
var
  Channel, Index: Integer;
  Near, Later, Rewind, Other: TFrame;
  Digests: TStringList;
  AdditionalSession, OriginalSession: Pointer;
  Worker: TThread;
begin
  Digests := TStringList.Create;
  try
    for Channel := 0 to 51 do
    begin
      Near := Render(Channel,Frames[0]);
      for Index := 1 to High(Frames) do
      begin
        Later := Render(Channel,Frames[Index]);
        if (Channel in [1,3..51]) then
          Require(Near.Digest<>Later.Digest,'Program has no motion '+IntToStr(Channel));
      end;
      Rewind := Render(Channel,Frames[0]);
      Require(Near.Digest=Rewind.Digest,'Rewind mismatch channel '+IntToStr(Channel));
      Writeln(Format('CH %2d  %s',[Channel,Near.Digest]));
      if Channel>=10 then
      begin
        Require(Digests.IndexOf(Near.Digest)<0,'Different channels rendered the same frame');
        Digests.Add(Near.Digest);
        if PreviewDir<>'' then
        begin
          SavePreview(IncludeTrailingPathDelimiter(PreviewDir)+IntToStr(Channel)+'-a.bmp',Near);
          SavePreview(IncludeTrailingPathDelimiter(PreviewDir)+IntToStr(Channel)+'-b.bmp',
            Render(Channel,Frames[1]));
        end;
      end;
    end;
    Near := Render(999,1080131);
    Require((Near.Center.A=255) and (Render(52,1080131).Digest=Near.Digest) and
      (Render(4,1080131).Digest=Near.Digest),'Unassigned channel falls back safely');
    OriginalSession := Video.UserData;
    AdditionalSession := Table^.Func_Create(37);
    Require(AdditionalSession<>nil,'Cannot create second TV instance');
    try
      Video.UserData := AdditionalSession;
      Worker := TThread.CreateAnonymousThread(
        procedure
        begin
          Other := Render(10,65);
        end);
      Worker.FreeOnTerminate := False;
      try
        Worker.Start;
        Worker.WaitFor;
        Require(Worker.FatalException=nil,'Worker-thread render failed');
      finally
        Worker.Free;
      end;
      Render(16,326);
      Require(Render(10,65).Digest=Other.Digest,'Drawing resources fail after switching workers');
      Video.UserData := OriginalSession;
      Render(16,326);
      Require(Render(10,65).Digest=Other.Digest,'TV instances interfere');
    finally
      Video.UserData := OriginalSession;
      Table^.Func_Destroy(37,AdditionalSession);
    end;
  finally
    Digests.Free;
  end;
end;

procedure CheckGameFrames;
var
  Channel: Integer;
  Original, Later, Warped: TFrame;
begin
  for Channel := 21 to 30 do
  begin
    Original := Render(Channel,141);
    Require(Render(Channel,141).Digest=Original.Digest,'Same game frame changed while paused');
    Later := Render(Channel,140987);
    Require(Later.Digest<>Original.Digest,'Game state did not advance');
    Require(Render(Channel,141).Digest=Original.Digest,'Game seek changed the first frame');
  end;
  Scene.Rate := 1;
  for Channel := 21 to 30 do
    Require(Render(Channel,1000000000).Center.A=255,'Game fails at the upper time bound');
  Scene.Rate := 30;
  Track('角丸')^.Value := 75;
  Track('周囲の明るさ')^.Value := 100;
  Original := Render(28,86);
  Require((Original.Width=1056) and (Original.Height=594) and (Original.AtOffset(-478,-268).A=0),
    'Game video uses the native TV screen and rounded corners');
  Track('左上Y')^.Value := 75;
  Warped := Render(28,86);
  Require((Warped.Digest<>Original.Digest) and (Warped.Pixels[0].A=0),
    'Game video follows corner correction');
  Track('左上Y')^.Value := 0;
  Track('角丸')^.Value := 0;
  Track('周囲の明るさ')^.Value := 50;
end;

procedure CheckImageOutput(const PreviewDir: string);
const
  Levels: array[0..2] of Integer = (0,50,100);
var
  Bars, Picture: TFrame;
  RedBar, BlueBar, RiceCake, TableShadow: TPIXEL_RGBA;
  Index: Integer;
  Contrast: array[0..2] of Integer;
begin
  Require((SizeOf(TPIXEL_RGBA)=4) and (NativeUInt(@@Video.SetImageData)-NativeUInt(@Video)=24),
    'Win64 set_image_data ABI');
  try
    Track('周囲の明るさ')^.Value := 0;
    Bars := Render(2,65);
    RedBar := Bars.AtOffset(272,0);
    BlueBar := Bars.AtOffset(400,0);
    Require((RedBar.R=$BE) and (RedBar.G=$43) and (RedBar.B=$43) and (RedBar.A=255) and
      (BlueBar.R=$44) and (BlueBar.G=$48) and (BlueBar.B=$BA) and (BlueBar.A=255),
      'set_image_data receives the original opaque red and blue test bars in RGBA order');
    for Index := Low(Levels) to High(Levels) do
    begin
      Track('周囲の明るさ')^.Value := Levels[Index];
      Picture := Render(31,65);
      RiceCake := Picture.AtOffset(0,48);
      TableShadow := Picture.AtOffset(0,254);
      Contrast[Index] := Integer(RiceCake.G)-TableShadow.G;
      if PreviewDir<>'' then
        SavePreview(IncludeTrailingPathDelimiter(PreviewDir)+Format('season-ambient-%d.bmp',[Levels[Index]]),
          Picture);
    end;
    Require((Contrast[1]>0.92*Contrast[0]) and (Contrast[1]>Contrast[2]+20),
      'Seasonal program preserves contrast at medium ambient and dims in strong light');
    Writeln(Format('Seasonal green-channel contrast at ambient 0/50/100: %d / %d / %d',
      [Contrast[0],Contrast[1],Contrast[2]]));
  finally
    Track('周囲の明るさ')^.Value := 50;
  end;
end;

procedure CheckBroadcastLoops;
const
  LoopFrames = 360; // 30 fps で 12 秒
var
  Channel: Integer;
  Initial, Inside: string;
begin
  for Channel := 31 to 51 do
  begin
    Initial := Render(Channel,0).Digest;
    Inside := Render(Channel,113).Digest;
    Require((Initial<>Inside) and (Initial=Render(Channel,LoopFrames).Digest) and
      (Inside=Render(Channel,2*LoopFrames+113).Digest),
      'Broadcast loop mismatch on channel '+IntToStr(Channel));
  end;
  Scene.Rate := 1;
  try
    for Channel := 31 to 51 do
      Require(Render(Channel,1000000000).Center.A=255,
        'Broadcast fails at the upper time bound on channel '+IntToStr(Channel));
  finally
    Scene.Rate := 30;
  end;
end;

procedure CheckMarathonFootwork(const PreviewDir: string);
var
  First, Later: TFrame;
  Index: Integer;

  function ShoeCenterX(const Frame: TFrame): Double;
  var
    X,Y,Total,Count: Integer;
    P: TPIXEL_RGBA;
  begin
    Total := 0;
    Count := 0;
    // 先頭の走者の足元。中央基準の座標に変換して明るい靴を拾う。
    for Y := 401 to 407 do
      for X := 505 to 615 do
      begin
        P := Frame.AtOffset(X-480,Y-270);
        if (P.R>155) and (P.G>150) and (P.B>135) then
        begin
          Inc(Total,X);
          Inc(Count);
        end;
      end;
    Require(Count>16,'Marathon shoe is missing at ground level');
    Result := Total/Count;
  end;

begin
  First := Render(51,0);
  Later := Render(51,2);
  Require(ShoeCenterX(First)-ShoeCenterX(Later)>15,
    'Marathon shoe must travel backward during ground contact');
  if PreviewDir<>'' then
    for Index := 0 to 7 do
      SavePreview(IncludeTrailingPathDelimiter(PreviewDir)+Format('marathon-stride-%d.bmp',[Index]),
        Render(51,Index*2));
end;

procedure CheckHalloweenGlow(const PreviewDir: string);
var
  Bright,Dimmed: TFrame;
  EyeOn,EyeLow: TPIXEL_RGBA;
begin
  Bright := Render(45,30);
  Dimmed := Render(45,90);
  // 手前のかぼちゃの右目にあたる番組面の位置。
  EyeOn := Bright.AtOffset(568-480,334-270);
  EyeLow := Dimmed.AtOffset(568-480,334-270);
  Require((EyeOn.G>180) and (Integer(EyeOn.G)-EyeLow.G>45),
    'Halloween pumpkin eye must glow brightly and fade');
  if PreviewDir<>'' then
  begin
    SavePreview(IncludeTrailingPathDelimiter(PreviewDir)+'halloween-glow.bmp',Bright);
    SavePreview(IncludeTrailingPathDelimiter(PreviewDir)+'halloween-dimmed.bmp',Dimmed);
  end;
end;

procedure Run;
var
  LibraryHandle: HMODULE;
  GetTable: TGetTable;
  Initialize: TInitialize;
  RequiredVersion: TRequiredVersion;
  PreviewDir: string;
begin
  Require(ParamCount>=1,'Usage: TV_RenderTests <AUF2> [preview-directory]');
  PreviewDir := '';
  if ParamCount>1 then
  begin
    PreviewDir := ParamStr(2);
    ForceDirectories(PreviewDir);
  end;
  LibraryHandle := LoadLibrary(PWideChar(ParamStr(1)));
  if LibraryHandle=0 then RaiseLastOSError;
  try
    GetTable := GetProcAddress(LibraryHandle,'GetFilterPluginTable');
    Initialize := GetProcAddress(LibraryHandle,'InitializePlugin');
    RequiredVersion := GetProcAddress(LibraryHandle,'RequiredVersion');
    Require(Assigned(GetTable) and Assigned(Initialize) and Assigned(RequiredVersion),'Missing DLL exports');
    Require((RequiredVersion=2011600) and (Initialize(2011500)=0) and
      (Initialize(2011600)=1),'Incorrect minimum version');
    Table := GetTable;
    Require(Table<>nil,'Missing plugin table');
    Require((string(Table^.Name)='テレビ演出') and (string(Table^.Label_)='SYNC'),'Registration name');
    Require((Table^.Flag=21) and not Assigned(Table^.Func_Proc_Audio),'Media object without audio');
    Require((Track('チャンネル')^.Value=10) and (Track('チャンネル')^.Step=1)
      and (Track('周囲の明るさ')^.Value=50)
      and (BodySelector^.Value=0),'Incorrect initial values');
    Require(FindItem('track','縦横比')=nil,'Aspect ratio belongs to AviUtl2 standard drawing');
    Require((NativeUInt(@Obj.EffectHandle)-NativeUInt(@Obj)=112) and
      (NativeUInt(@@Edit.GetEffectTrackValue)-NativeUInt(@Edit)=472),'Win64 SDK offsets');
    Scene.Width := 1920;
    Scene.Height := 1080;
    Scene.Rate := 30;
    Scene.Scale := 1;
    Obj.FrameS := 100;
    Obj.FrameE := 1200000;
    Obj.FrameTotal := Obj.FrameE-Obj.FrameS+1;
    Obj.EffectHandle := Pointer(17);
    Edit.GetEffectTrackValue := LookupTrack;
    Video.Scene := @Scene;
    Video.Object_ := @Obj;
    Video.SetImageData := StoreImage;
    Video.UserData := Table^.Func_Create(19);
    Require(Video.UserData<>nil,'Cannot create TV instance');
    try
      CheckPrograms(PreviewDir);
      CheckAmbient(PreviewDir);
      CheckGeometry(PreviewDir);
      CheckCabinets(PreviewDir);
      CheckGameFrames;
      CheckImageOutput(PreviewDir);
      CheckBroadcastLoops;
      CheckMarathonFootwork(PreviewDir);
      CheckHalloweenGlow(PreviewDir);
      Video.Edit := @Edit;
      CheckTimeline;
    finally
      Table^.Func_Destroy(19,Video.UserData);
    end;
  finally
    FreeLibrary(LibraryHandle);
  end;
  Writeln('PASS');
end;

begin
  try
    Run;
  except
    on E: Exception do
    begin
      Writeln(ErrOutput,E.ClassName,': ',E.Message);
      ExitCode := 1;
    end;
  end;
end.
