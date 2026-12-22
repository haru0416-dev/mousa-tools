# mousa-tools

mousa-tools は、エージェントが呼んで使う道具の集まり。今入っているのは**図表と資料の道具**だけで、JSON を渡して次のものを手元で描く。

- チャート、構成図、型の図(手順・比較・時系列など)、カード、予定表(PNG)
- 統計・表・チャートを並べたレポート(PNG、縦に長ければ PDF)
- スライド(PDF)、文章が主役の A4 の文書(PDF)

linux x86_64(glibc)の実行ファイルとして配る。描くときにモデルも外部への通信も使わない。

## 入れる

今の版は試作版(prerelease)。GitHub の「最新」(latest)は試作版を指さないので、版を指定して入れる。

```sh
curl -fsSL https://github.com/haru0416-dev/mousa-tools/releases/download/v0.1.0-alpha.1/install.sh | MOUSA_TOOLS_VERSION=v0.1.0-alpha.1 bash
```

- 入れる先は既定で `/home/hatch/workspace/mousa-tools`。変えるなら最後の `bash` を `bash -s -- /path/to/mousa-tools` にする。
- 手元のアーカイブから入れるなら、アーカイブの隣に `SHA256SUMS` を置いて `MOUSA_TOOLS_ARCHIVE=./mousa-tools-linux-x64.tar.gz bash install.sh`。
- 入口は `<入れる先>/bin/mousa-tools`。呼ぶときに環境変数は要らない(入口が自分の置き場所から実行環境を求める)。フォルダごと移しても動く。
- アーカイブは `SHA256SUMS` と照合してから展開する。今の版と 1 つ前の版を残す。前の版に戻すときも版を指定して実行する。
- システムに足りない日本語・絵文字フォントは、apt のパッケージを root なしで `<入れる先>/sysroot` に展開する(このときだけ apt の配布元へ通信する)。
- 正式版が出たあとは、`MOUSA_TOOLS_VERSION` を付けなければ最新の正式版を入れる。

## 使う

```sh
T=/home/hatch/workspace/mousa-tools/bin/mousa-tools
$T tools doctor
$T tools list
$T tools schema <name>
$T tools call <name> --input in.json --output-dir ./mousa-tools-output
```

エージェント向けの手順は [SKILL.md](SKILL.md)。

## ライセンス

- mousa-tools 自身のライセンスは未定。
- アーカイブの `share/THIRD_PARTY_NOTICES.txt` に、同梱した第三者のソフトウェアのライセンスを載せている。
