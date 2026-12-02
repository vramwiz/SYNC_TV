# ライセンスと共通基盤の由来

テレビ演出（SYNC_TV） Copyright (c) 2026 VRAMの魔術師

本プラグインのライセンスは GNU General Public License v3.0 のみ（GPL-3.0-only）です。 [ライセンス全文](LICENSE)

AviUtl2との接続には、VRAMの魔術師が作成したDelphi用SDKを使用しています。

## 継承元

- **SYNC_WeatherFX** から Delphi プロジェクト、DLLの公開関数、SDKの型定義、フィルターテーブル登録処理、配布スクリプトを引き継ぎました。
- **SYNC_AquaFX**、**SYNC_ParticleFX**、**SYNC_Mine**、**SYNC_Nicomea** は共通基盤の継承元です。Win64 ビルド設定は **SYNC_PhotoShot**、フィルターテーブル登録処理は **Syncroh2 / SYNC_Lyrics** に由来します。

ソースコード、同梱の説明書、番組のサンプル画像は GPL-3.0-only で配布します。番組の架空の人物・商品・背景と、季節番組20種類を掲載した `Sample/TV_Seasons.png` は、プラグインの描画処理で生成しています。描画には Windows の Direct2D、DirectWrite、システムフォントを使用します。

配布ZIPの作成には xxHash の `xxhsum.exe` を使用します。チェックサムの算出に使う開発用ツールで、GNU General Public License v2.0 以降（GPL-2.0-or-later）が適用されます。 [xxhsum のライセンス表記](https://github.com/Cyan4973/xxHash/blob/v0.8.4/cli/xxhsum.c#L1-L9)
