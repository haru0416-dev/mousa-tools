# mousa-tools で図表と資料を描く

呼ぶコマンドは `F=/home/hatch/workspace/mousa-tools/bin/mousa-tools`(環境変数は要らない)。点検(doctor)は毎回せず、失敗したときだけにする。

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

## 描く

コマンドは 2 回呼ぶ。

1. `$F tools guide <機能> <種類>` で、要る名前とそのまま動く見本を読む。`diagram` `document` `media_import` に種類は無いので、`$F tools guide diagram` のように機能だけで引く。`report` も機能だけで引き、部品の書き方が要るときだけ `$F tools guide report table` のように部品の名前を付ける。
2. 見本を直して渡す。ファイルを作らなくてよい。

```sh
$F tools call chart --output-dir /home/hatch/workspace/mousa-tools-output/<作業名> --input - <<'EOF'
{"spec":{"kind":"bar","title":"土曜が最多","unit":"人","categories":["金","土"],"series":[{"name":"来店","data":[73,98]}]}}
EOF
```

CSV / JSON のファイルがあれば、値を写さず `data` を書く。

- `chart`: `spec.data` に `{"file":"<パス>","x":"<区分の列>","y":"<値の列>"}`。report の chart の部品では同じ物を部品の `data` に書く。
- report の table の部品: 部品の `data` に `{"file":"<パス>","columns":["<列>","<列>"]}`(x と y は無い)。

## 結果

`{"ok":true,"files":[…],"summary":"…","notes":[…]}`。`summary` と `notes` は無ければ省かれる。

- `files` の絶対パスを会話に添付してから「送った」と伝える。`.json`(sidecar)は添付しない。
- `summary` はデータから作った事実。そのまま添えてよい。原因や解釈は足さない。
- `notes` があれば利用者に伝える(省いた行、描いていない項目など)。
- 直すときは、添付した画像の隣の `<ファイル名>.json` の spec を直して呼び直す。

## 見た目と数字

- 図の既定は幅 720 で、スマホの幅 370 でも字が読める。色は `theme` の dark(既定)/ light だけ。文書は light が既定。
- 値・範囲(`low` / `high`)・目標・前の値は、利用者の資料にあるときだけ書く。作らない。要対応の色は範囲の外か `status` を書いたときだけ出る。

## 失敗したとき

`{"ok":false,"error":"…"}` の 1〜2 行を読み、示された場所を直して呼び直す。

- 入力の誤り: 2 行目に引く見本(`tools guide …`)がある。
- ファイルの誤り: 行と列が示される。値を直すか、`y` の列を変える。
- `描けなかった` と出るとき、またはフォント・Typst・takumi・D2 が無いとき: `$F tools doctor` で点検し、`ready` でない機能を下の install.sh で直す。
- `bin/mousa-tools` が無いときは、下の install.sh で入れ直す。

## 入れる・直す

```sh
curl -fsSL https://github.com/haru0416-dev/mousa-tools/releases/download/v0.1.0-alpha.6/install.sh | MOUSA_TOOLS_VERSION=v0.1.0-alpha.6 bash
```

今のバージョンは `$F version` で分かる。手元のアーカイブから入れるなら、同じフォルダに `SHA256SUMS` を置いて `MOUSA_TOOLS_ARCHIVE=<アーカイブ> bash install.sh` を実行する。

- 更新: コマンドのバージョン(2 か所)を替えて実行する。前のバージョンは `releases/` に 1 つ残る。新しいバージョンの点検が通らなければ、元のバージョンのまま動く。
- 戻す: 前のバージョンを指定して同じコマンドを実行する。通信できなければ `ln -sfn releases/<前のバージョン> /home/hatch/workspace/mousa-tools/current` で切り替える。

## 未確認

チャットに添付できる件数と大きさの上限は、まだ確かめていない。
