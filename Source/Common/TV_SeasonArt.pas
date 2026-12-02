unit TV_SeasonArt;

// Copyright (c) 2026 VRAMの魔術師
// SPDX-License-Identifier: GPL-3.0-only
// 季節番組のテロップ、周期運動、配置に使う共通描画と計算。

interface

uses TV_Canvas;

const
  TV_BROADCAST_LOOP = 12; // 秒。季節番組とマラソン中継の基本周期。

// Phase はループ内の位置（0～1）。Cycles はループ中の整数周期数。
function SeasonWave(Phase: Double; Cycles: Integer = 1): Double;
// Seed ごとに0～1の固定値を返す。シーク順やインスタンスに依存しない。
function SeasonVariation(Seed: Cardinal): Double;

// 座標と半径は 960×540 の番組面上のピクセル。Canvas の所有権は移さない。
procedure DrawSeasonSpark(Canvas: TTVCanvas; X,Y,Radius: Single; Color: TTVColor;
  Opacity: Single = 1);
// 季節番組の下部に月と見出しを重ねる。呼び出し側が描画フレームを管理する。
procedure DrawSeasonCaption(Canvas: TTVCanvas; const Month, Title: string; Accent: TTVColor);

implementation

uses System.Math, TV_Timeline;

function SeasonWave(Phase: Double; Cycles: Integer): Double;
begin
  Result := Sin(Phase*Cycles*2*Pi);
end;

function SeasonVariation(Seed: Cardinal): Double;
begin
  Result := (TVHash(Seed) shr 8)/$FFFFFF;
end;

procedure DrawSeasonSpark(Canvas: TTVCanvas; X,Y,Radius: Single; Color: TTVColor;
  Opacity: Single);
begin
  Canvas.Path([M,X,Y-Radius,L,X+Radius*0.21,Y-Radius*0.19,L,X+Radius*0.65,Y,
    L,X+Radius*0.21,Y+Radius*0.19,L,X,Y+Radius,L,X-Radius*0.21,Y+Radius*0.19,
    L,X-Radius*0.65,Y,L,X-Radius*0.21,Y-Radius*0.19,Z],Color,'',Opacity);
end;

procedure DrawSeasonCaption(Canvas: TTVCanvas; const Month, Title: string; Accent: TTVColor);
begin
  Canvas.RoundRect(28,450,378,64,7,$172132,0.93);
  Canvas.Fill(42,462,3,39,Accent);
  Canvas.LabelText(Month+'  季節のたより',56,454,337,16,Accent,True);
  Canvas.LabelText(Title,56,474,337,28,$FFF7E9,True);
end;

end.
