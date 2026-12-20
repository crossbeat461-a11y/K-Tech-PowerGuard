# K-Tech PowerGuard

[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-ffdd00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/k_tech_lab)

**すべての Mac** で使える、メニューバー常駐のバッテリー通知アプリです。MacBook Neo の4色（**Silver · Blush · Citrus · Indigo**）をテーマとして選べます。無償配布（MIT）。

> バッテリー監視・通知は MacBook Air / Pro / mini / iMac など **機種共通** です。設定画面ではお使いの Mac を自動表示します。

## 機能

- **下限（デフォルト 20%）** — バッテリー駆動で下回ったら「充電を検討」の通知
- **上限（デフォルト 80%）** — 充電中に上回ったら「コンセントを外す」通知（充電の物理停止は macOS では行いません）
- しきい値は設定画面で変更可能
- **表示言語:** 日本語（初期値） / English（設定で切替）
- **設定画面** — [Buy Me a Coffee](https://buymeacoffee.com/k_tech_lab) へ開くボタン
- **Mac の充電設定を開く** — システム設定のバッテリー（充電の最適化・充電上限）へ移動（v1.3.0）
- **更新の確認** — GitHub Releases の最新版を見て、新しい版があれば通知・メニューで案内（自動インストールはしない・v1.3.1）
- **お使いの Mac** — 設定画面にモデル名・チップを自動表示（Air / Pro / Neo / mini など）
- **バッテリー使用状況** — 今日の駆動時間・充電時間を表示
- **充電履歴** — セッションごとの開始時刻・所要時間・残量の変化
- **残量の推移** — 直近24時間の簡易チャート
- **タブ式設定画面** — 一般 / 履歴 / 表示（13インチなど小さい画面でも見やすく）
- **ガラス効果** — オフ / 弱 / 中 / 強 / 最大（Neo カラーと組み合わせ可能）
- **MacBook Neo 4色** をワンタップで切替 + カスタムアクセント色
- **同じ状態では通知は1回** — 下限／上限に入ったときだけ。メニューから1時間止められます
- **サイクル数・設計容量** — 設定画面に表示のみ（充電の停止や寿命判定はしません）
- **ログイン時に起動**（設定で ON/OFF）
- **Apple Watch** — Mac の通知を Watch に表示する設定がオンなら届くことがあります（専用 Watch アプリはありません）

## ダウンロード

[GitHub Releases](https://github.com/crossbeat461-a11y/K-Tech-PowerGuard/releases/latest) から最新の `K-Tech-PowerGuard-*.dmg` を取得してください。

案内:

- LP: https://k-techlab.com/powerguard/
- Homepage: https://k-techlab.com/
- アプリ更新: https://k-techlab.com/updates/
- note マガジン: https://note.com/ktech_dev/m/m3f0d8fa48ef9
- 入口 note: https://note.com/ktech_dev/n/n54fab14afae1

> **インストール前に必ずお読みください（日本語）** — 下記「インストールに関する免責・同意」。DMG からインストールした時点で同意したものとみなします。

### インストールに関する免責・同意

- 本ソフトウェア（K-Tech PowerGuard）の **ダウンロード・インストール・利用は、すべて利用者自身の判断と責任** で行ってください。
- **お使いの Mac の環境（macOS のバージョン、機種、セキュリティ設定、通知設定、ログイン項目、他アプリとの競合など）によっては、インストールできない、起動しない、通知が出ない、期待どおり動作しない** 場合があります。開発者は **すべての環境での動作を保証しません**。
- 開発者（K-Tech Lab）は、**インストールの成功、継続的な正常動作、通知の到達、バッテリー寿命・本体・データへの影響** などについて、**いかなる保証も行いません**。
- **DMG からインストールする、または本ソフトウェアを利用開始した時点で**、上記および [MIT ライセンス](LICENSE) の内容を **理解し、同意したもの** とみなします。
- 本ソフトウェアの利用（インストールを含む）に関連して生じた **いかなる損害・不利益** についても、開発者・著作権者は **MIT ライセンスおよび適用される法令の範囲内でのみ** 責任を負い、それを超える責任の追及は受けません。

**自分の Mac で DMG を作る場合**（要 Xcode ライセンス同意）:

```bash
git clone https://github.com/crossbeat461-a11y/K-Tech-PowerGuard.git
cd K-Tech-PowerGuard
sudo xcodebuild -license accept
./scripts/build-dmg.sh
```

→ `dist/K-Tech-PowerGuard-1.3.1.dmg` ができます。詳細は [dist/ビルド手順.txt](dist/ビルド手順.txt)

1. DMG を開く  
2. **K-Tech PowerGuard** を **Applications** にドラッグ  
3. アプリをクリックしたとき、エラー（開けない）と出ることがあります。**削除は選ばないでください。**  
4. **システム設定 → プライバシーとセキュリティ** を開き、画面を下へスクロールする  
5. **K-Tech PowerGuard** の案内と **このまま開く** が出ているので、そのボタンを押す  
6. 確認が出たら、もう一度 **このまま開く** を選ぶ。その後は利用できます  
7. **システム設定 → 通知** で K-Tech PowerGuard を許可  
8. メニューバーアイコン → **設定…** で Neo カラー・しきい値を調整  

## ビルド（開発者向け）

```bash
# clone したフォルダで（GitHub 上の名前はハイフン）
cd K-Tech-PowerGuard
./scripts/build-dmg.sh
# → dist/K-Tech-PowerGuard-1.3.1.dmg
```

Xcode 26 / macOS 14 以上を想定。`K-Tech PowerGuard.xcodeproj` を開いて Run も可能です。

## MacBook Neo カラー

| プリセット | 用途 |
|-----------|------|
| Silver | 初期値（シルバー Neo） |
| Blush | ブラッシュ |
| Citrus | シトラス |
| Indigo | インディゴ |

## 支援

[Buy Me a Coffee](https://buymeacoffee.com/k_tech_lab)

## ライセンス

MIT — 詳細は [LICENSE](LICENSE)

---

## Disclaimer (English)

> **Read before install** — By installing from the DMG or using this software, you agree to the terms below and the [MIT License](LICENSE).

**Installation and use — no warranty**

- You **download, install, and use** K-Tech PowerGuard **at your own risk and responsibility**.
- **Depending on your Mac environment** (macOS version, hardware model, security settings, notification settings, login items, conflicts with other apps, etc.), the app **may fail to install, fail to launch, fail to notify, or not behave as expected**. The developer **does not guarantee operation in every environment**.
- The developer (K-Tech Lab) **does not warrant** successful installation, ongoing correct operation, delivery of notifications, or any effect on battery life, hardware, or data.
- **By installing from the DMG or starting to use the software**, you **acknowledge and agree** to this disclaimer and the MIT License.
- To the **maximum extent permitted by applicable law**, the authors and copyright holders **shall not be liable** for any damages or losses arising from installation or use of this software, except as stated in the MIT License.

### First launch

1. Open the DMG  
2. Drag **K-Tech PowerGuard** to **Applications**  
3. Clicking the app may show an error that it cannot be opened. **Do not choose Delete (or Move to Trash).**  
4. Open **System Settings → Privacy & Security** and scroll down  
5. When **K-Tech PowerGuard** appears with **Open Anyway**, press that button  
6. If asked again, choose **Open Anyway**. You can then use the app  
7. Allow K-Tech PowerGuard in **System Settings → Notifications**  
8. Menu bar icon → **Settings…** to adjust Neo colors and thresholds
