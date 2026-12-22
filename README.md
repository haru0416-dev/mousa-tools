# mousa-tools

mousa-tools は、エージェントが呼んで使う道具の集まり。今入っているのは**図表と資料の道具**だけで、JSON を渡すと次のものを手元で描く。

- チャート、構成図、型の図(手順・比較・時系列など)、カード、予定表(PNG)
- 統計・表・チャートを並べたレポート(PNG、縦に長ければ PDF)
- スライド(PDF)、文章が中心の A4 の文書(PDF)

チャートとレポートは CSV / JSON のファイルからも描ける。

linux x86_64(glibc)の実行ファイルとして配る。描くときにモデルも外部への通信も使わない。

## インストール

今のバージョンは試作版(prerelease)。GitHub の「最新」(latest)は試作版を指さないので、バージョンを指定してインストールする。

```sh
curl -fsSL https://github.com/haru0416-dev/mousa-tools/releases/download/v0.1.0-alpha.5/install.sh | MOUSA_TOOLS_VERSION=v0.1.0-alpha.5 bash
```

- インストール先は既定で `/home/hatch/workspace/mousa-tools`。変えるなら最後の `bash` を `bash -s -- /path/to/mousa-tools` にする。
- 手元のアーカイブからインストールするなら、アーカイブと同じフォルダに `SHA256SUMS` を置いて `MOUSA_TOOLS_ARCHIVE=./mousa-tools-linux-x64.tar.gz bash install.sh` を実行する。
- 呼ぶときに使うコマンドは `<インストール先>/bin/mousa-tools`。このコマンドは自分の置き場所から実行環境の場所を割り出すので、環境変数は要らない。フォルダごと移しても動く。
- アーカイブは `SHA256SUMS` と照合してから展開する。新しいバージョンの準備と点検(`tools doctor`)が通ってから `bin/mousa-tools` の指すバージョンを切り替えるので、失敗しても元のバージョンがそのまま動く。
- システムに足りない日本語・絵文字フォントは、apt のパッケージを root なしで `<インストール先>/sysroot` に展開する。このときだけ apt の配布元へ通信する。
- 正式版が出たあとは、`MOUSA_TOOLS_VERSION` を付けなければ最新の正式版をインストールする。

## 更新と戻し方

- 更新: 上のコマンドのバージョン(URL と `MOUSA_TOOLS_VERSION` の 2 か所)を新しいバージョンに替えて実行する。`bin/mousa-tools` のパスは変わらない。
- 前のバージョンは `<インストール先>/releases/` に 1 つだけ残る。それより古いバージョンは消す。フォントの `sysroot/` はバージョンが変わっても使い回す。
- 同じバージョンを入れ直しても前のバージョンは消えない。`install.sh` を同時に 2 つ動かすと、後の方は前の方が終わるまで待つ。
- 戻す: 前のバージョンを指定して同じコマンドを実行する。通信できないときは `ln -sfn releases/<前のバージョン> <インストール先>/current` で切り替える。

## 使い方

```sh
T=/home/hatch/workspace/mousa-tools/bin/mousa-tools
$T tools guide chart bar          # 種類ごとの書き方と、そのまま動く見本
$T tools call <name> --input in.json --output-dir ./mousa-tools-output
$T tools doctor                   # 失敗したときに点検する
```

エージェント向けの手順は [SKILL.md](SKILL.md) にある。

## 見た目と数字

- 色は `theme` で選ぶ。`"dark"`(ココア色の背景)が図・カード・レポート・スライドの既定、`"light"`(生成り色の背景)が文書の既定。貼る先の背景に合わせて、chart / calendar / report は `spec.theme`、card / diagram / template / slides / document は入力の最上位の `theme` に書く。
- いつもの範囲(`low` / `high`)・目標(`target`)・前の値(`previous`、呼び名は `previousLabel`)は、資料に書いてあるときだけ数字に添える。書く場所は card の `stats[]` と report の stats の `items[]`。チャートの範囲は `spec.range: {low, high}` に書く。範囲は作らない。範囲が無い数字は前の値と比べるだけになる。
- 「要対応」は範囲を外れたとき、または `status: "alarm"` を書いたときだけ、色・言葉・四角の印で出る。`status: "warn"` を書くと「注意」と三角の印が出る。平常の数字には差し色を使わない。
- 本文の書体は Pancake Sans(SIL Open Font License 1.1、アーカイブの `share/fonts`)。角を丸めない計器の見た目にしている。
- 図の幅は既定で 720(PNG は 2 倍)なので、スマートフォンでも読める。横の並びが意味を持つ sequence と swimlane だけは幅 720 を超えることがあり、字が小さくなるときは結果の `notes` に書く。

## ライセンス

- mousa-tools 自身のライセンスは未定。
- アーカイブの `share/THIRD_PARTY_NOTICES.txt` に、同梱した第三者のソフトウェアのライセンスを載せている。
