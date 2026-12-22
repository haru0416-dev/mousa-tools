# mousa-tools

mousa-tools は、エージェントが呼んで使う道具の集まり。今入っているのは**図表と資料の道具**だけで、JSON を渡して次のものを手元で描く。

- チャート、構成図、型の図(手順・比較・時系列など)、カード、予定表(PNG)
- 統計・表・チャートを並べたレポート(PNG、縦に長ければ PDF)。チャートとレポートは CSV / JSON のファイルからも描ける
- スライド(PDF)、文章が主役の A4 の文書(PDF)

linux x86_64(glibc)の実行ファイルとして配る。描くときにモデルも外部への通信も使わない。

## 入れる

今の版は試作版(prerelease)。GitHub の「最新」(latest)は試作版を指さないので、版を指定して入れる。

```sh
curl -fsSL https://github.com/haru0416-dev/mousa-tools/releases/download/v0.1.0-alpha.5/install.sh | MOUSA_TOOLS_VERSION=v0.1.0-alpha.5 bash
```

- 入れる先は既定で `/home/hatch/workspace/mousa-tools`。変えるなら最後の `bash` を `bash -s -- /path/to/mousa-tools` にする。
- 手元のアーカイブから入れるなら、アーカイブの隣に `SHA256SUMS` を置いて `MOUSA_TOOLS_ARCHIVE=./mousa-tools-linux-x64.tar.gz bash install.sh`。
- 入口は `<入れる先>/bin/mousa-tools`。呼ぶときに環境変数は要らない(入口が自分の置き場所から実行環境を求める)。フォルダごと移しても動く。
- アーカイブは `SHA256SUMS` と照合してから展開する。新しい版の準備と点検(`tools doctor`)が通ってから入口を切り替えるので、失敗しても元の版がそのまま動く。今の版と 1 つ前の版を残す。前の版に戻すときも版を指定して実行する。
- システムに足りない日本語・絵文字フォントは、apt のパッケージを root なしで `<入れる先>/sysroot` に展開する(このときだけ apt の配布元へ通信する)。
- 正式版が出たあとは、`MOUSA_TOOLS_VERSION` を付けなければ最新の正式版を入れる。

## 更新と戻し方

- 更新: 上のコマンドの版(URL と `MOUSA_TOOLS_VERSION` の 2 か所)を新しい版に替えて実行する。入口のパスは変わらない。
- 前の版は `<入れる先>/releases/` に 1 つだけ残る(それより古い版は消す)。フォントの `sysroot/` は版をまたいで使い回す。
- 同じ版を入れ直しても前の版は消えない。同時に 2 つ動かすと、後の方は前の方が終わるまで待つ。
- 戻す: 前の版を指定して同じコマンドを実行する。通信できないときは `ln -sfn releases/<前の版> <入れる先>/current` で切り替える。

## 使う

```sh
T=/home/hatch/workspace/mousa-tools/bin/mousa-tools
$T tools guide chart bar          # 種類ごとの書き方と、そのまま動く見本
$T tools call <name> --input in.json --output-dir ./mousa-tools-output
$T tools doctor                   # 失敗したときに点検する
```

エージェント向けの手順は [SKILL.md](SKILL.md)。

## 見た目と数字

- 色は `theme` で選ぶ。`"dark"`(ココアの地)が図・カード・レポート・スライドの既定、`"light"`(生成りの地)が文書の既定。貼る先の背景に合わせて、chart / calendar / report は `spec.theme`、card / diagram / template / slides / document は入力の最上位の `theme` に書く。
- 数字には、資料に書いてあるときだけ、いつもの範囲(`low` / `high`)・目標(`target`)・前の値(`previous`、呼び名は `previousLabel`)を添える(card の `stats[]`、report の stats の `items[]`)。チャートは `spec.range: {low, high}`。範囲は作らない。範囲が無い数字は前の値と比べるだけになる。
- 「要対応」は、範囲を外れたとき、または `status: "alarm"` を書いたときだけ、色・言葉・四角の印で出る。`status: "warn"` は「注意」と三角の印。平常の数字には差し色を使わない。
- 本文の書体は Pancake Sans(SIL Open Font License 1.1、アーカイブの `share/fonts`)。角を丸めない計器の見た目で、幅 720(PNG は 2 倍)はスマートフォンでも読める。横の並びが意味を持つ sequence と swimlane だけは幅 720 を超えることがあり、字が小さくなるときは結果の `notes` に書く。

## ライセンス

- mousa-tools 自身のライセンスは未定。
- アーカイブの `share/THIRD_PARTY_NOTICES.txt` に、同梱した第三者のソフトウェアのライセンスを載せている。
