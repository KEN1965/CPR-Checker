# CPR Checker

CPR（胸骨圧迫）のリズム練習を行う iOS アプリです。  
`Rhythm Check` と `Sound Training` を使って、テンポ感（BPM）を確認できます。

## 主な機能

- `Rhythm Check`
  - `Free`: タップして回数と BPM を確認
  - `30回`: 30回タップ時の経過時間と BPM を確認
- `Sound Training`（メトロノーム）
  - BPM スライダー（稼働中は操作不可）
  - スタート/ストップ
  - 開始直後の発音タイミングを安定化
- 設定画面
  - フィードバックメール
  - アプリ共有
  - レビュー投稿導線
  - バージョン表示
- 多言語対応
  - 日本語 / 英語 / ポルトガル語 / スペイン語 / 韓国語 / 中国語（簡体・繁体）

## 技術構成

- SwiftUI
- AVFoundation（クリック音生成）
- Google Mobile Ads SDK（AdMob）
- Google UMP（同意フロー）

## プロジェクト構成

- App エントリ: `CPR checker/CPR_checkerApp.swift`
- 同意管理: `CPR checker/AdConsentManager.swift`
- 広告バナー: `AdMobBannerView.swift`
- 画面:
  - `HomeView.swift`
  - `RhythmCheckView.swift`
  - `FreeRhythmView.swift`
  - `ThirtyCountView.swift`
  - `MetronomeView.swift`

## セットアップ

1. Xcode で `CPR checker.xcodeproj` を開く
2. Signing を自分の Team に設定
3. `AppInfo.plist` の AdMob App ID を確認
4. `AdMobBannerView.swift` の広告ユニットIDを確認
5. 実機でビルド

## 広告・同意（運用メモ）

- UMP メッセージ（US / 必要なら GDPR）は AdMob 側で `Published` にする
- Privacy Policy URL を App Store Connect に設定する
- 初回や審査中は `No ad to show` が発生することがある
- Debug と Release で広告配信挙動が異なるため、リリース前に Release ビルドで確認する

## プライバシーポリシー

- CPR checker: `cpr-checker-privacy.html`
- ImageAR: `imagear-privacy.html`

## ライセンス

個人開発プロジェクト（必要に応じて追記）

