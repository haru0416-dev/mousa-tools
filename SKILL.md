---
name: mousa-tools
description: mousa-tools の図表・資料の道具。グラフ・構成図・型の図・カード・予定表・レポート(PNG / PDF)・スライド(PDF)・文書(A4 の PDF)を、JSON を渡して手元で描くとき。CSV / JSON のファイルからも描ける。モデルも外部への通信も使わない。
---

# mousa-tools で図表と資料を描く

入口は `F=/home/hatch/workspace/mousa-tools/bin/mousa-tools`(環境変数は要らない)。点検(doctor)は毎回しない。失敗したときだけ。

## 選ぶ

| 頼まれたもの | 機能 | 種類 |
| --- | --- | --- |
| 数値の比較・推移・割合 | `chart` | bar line area pie scatter combo waterfall heatmap radar funnel treemap boxplot bubble histogram sankey rung cascade barcode dial hundred |
| 数字・表・グラフを並べた報告 1 枚 | `report` | (部品を並べる) |
| 決まった型の図 | `template` | process compare timeline cycle matrix tree hub flow sequence swimlane stack |
| 分岐や接続の多い構成・流れ | `diagram` | (D2 の記法) |
| 要約・引用・要点・告知の 1 枚 | `card` | summary quote points notice |
| 月の予定・1 日の時間割 | `calendar` | month day |
| 発表資料 / 読み物 | `slides` / `document` | (Markdown) |
| 手元の画像を使う | `media_import` | |

## 描く(2 回の呼出し)

1. `$F tools guide <機能> <種類>` で、要る名前とそのまま動く見本を読む(report は `$F tools guide report`)。
2. 見本を直して渡す。ファイルを作らなくてよい:

```sh
$F tools call chart --output-dir /home/hatch/workspace/mousa-tools-output/<作業名> --input - <<'EOF'
{"spec":{"kind":"bar","title":"土曜が最多","unit":"人","categories":["金","土"],"series":[{"name":"来店","data":[73,98]}]}}
EOF
```

CSV / JSON のファイルがあれば、値を写さず `spec.data: {"file": "<パス>", "x": "<区分の列>", "y": "<値の列>"}` を書く(chart と、report の table / chart の部品)。

## 結果

`{"ok":true,"files":[…],"summary":"…","notes":[…]}`。

- `files` の絶対パスを会話に添付してから「送った」と伝える。`.json`(sidecar)は添付しない。
- `summary` はデータから作った事実。そのまま添えてよい。原因や解釈は足さない。
- `notes` があれば利用者に伝える(省いた行、はみ出しなど)。
- 直すときは、添付した画像の隣の `<ファイル名>.json` の spec を直して呼び直す。

## 見た目と数字

- 図の既定は幅 720(スマホの幅 370 で字が読める)。色は `theme` の dark(既定)/ light だけ。文書は light が既定。
- 値・範囲(`low` / `high`)・目標・前の値は、利用者の資料にあるときだけ書く。作らない。範囲の外か `status` のときだけ要対応の色が出る。

## 失敗したとき

`{"ok":false,"error":"…"}` の 1〜2 行を読み、示された場所を直して呼び直す。

- 入力の誤り: 2 行目に引く見本(`tools guide …`)がある。
- ファイルの誤り: 行と列が示される。値を直すか、`y` の列を変える。
- `描けなかった` や フォント・Typst・takumi・D2・入口が無い: `$F tools doctor` → `ready` でない機能は下の install.sh で直す。

## 入れる・直す

```sh
curl -fsSL https://github.com/haru0416-dev/mousa-tools/releases/download/v0.1.0-alpha.3/install.sh | MOUSA_TOOLS_VERSION=v0.1.0-alpha.3 bash
```

版は `$F version`。手元のアーカイブからなら `MOUSA_TOOLS_ARCHIVE=<アーカイブ> bash install.sh`(隣に `SHA256SUMS`)。

- 更新: コマンドの版(2 か所)を替えて実行する。前の版は `releases/` に 1 つ残る。
- 戻す: 前の版で同じコマンドを実行する。通信できなければ `ln -sfn releases/<前の版> /home/hatch/workspace/mousa-tools/current`。

## 未確認

スキルの置き場所と形式、チャットに添付できる件数と大きさの上限は、まだ確かめていない(導入は sudo なし・承認の通知なしで、PNG と PDF の添付は alpha.1 で確かめた)。
