---
name: mousa-tools
description: mousa-tools の図表・資料の道具。チャート・構成図・型の図・カード・予定表・レポート(PNG / PDF)・スライド(PDF)・文書(A4 の PDF)を、JSON を渡して手元で描くとき。モデルも外部への通信も使わない。
---

# mousa-tools で図表と資料を描く(下書き)

mousa-tools の図表・資料の道具を使う手順。この SKILL.md は Muse 向けの下書きで、「未確認」の節に書いたことは、まだ Muse の上で確かめていない。

以下では入口を `F=/home/hatch/workspace/mousa-tools/bin/mousa-tools` とする。入れた先を変えたならそのパスにする。無ければ「入れる・直す」節で入れる。呼ぶときに環境変数は要らない。

## 最初に点検する

作業の最初と、実行環境が原因らしい失敗の後に `$F tools doctor` を実行する(数秒かかる)。

- `tools[].status` が `ready` の機能を使う。`limited` は一部だけ使える(`note` を読む)。`unavailable` は `missing` が解消するまで使わない。
- `font` / `typst` の不足、または入口が無いときは、「入れる・直す」節の install.sh で直す。何度実行してもよく、揃っていれば数秒で終わる。終わったら doctor をやり直す。

## 選ぶ

| 頼まれたもの | 機能 |
| --- | --- |
| 数値の比較・推移・割合 | `chart` |
| 構成・依存・流れ(分岐や複数の接続がある) | `diagram`(D2 の記法) |
| 一本道の手順・比較・時系列・循環・2×2・階層など、決まった型に収まる図 | `template` |
| 要約・引用・要点・告知の 1 枚 | `card` |
| 月の予定・1 日の時間割 | `calendar` |
| 数字・表・チャートを並べた 1 枚の報告 | `report` |
| 発表・説明の資料 | `slides`(Markdown) |
| 文章が主役の読み物(調査のまとめ・手順書) | `document`(Markdown) |
| 手元の画像を図や資料に使う | `media_import` |

Web の調査、URL の取得、画像の生成はこの CLI では行わない。自分の機能で済ませ、使う画像は手元に保存してから `media_import` で取り込む。

## 呼ぶ

1. `$F tools schema <name>` を読み、その名前と型のとおりに JSON を作る。
2. `$F tools call <name> --input in.json --output-dir /home/hatch/workspace/mousa-tools-output/<作業名>` を実行する。
3. Markdown を書く slides と document は、先に `$F tools guide slides` / `$F tools guide document` で記法を読む。

図を slides や document に貼るとき、`media_import` で取り込んだ画像を使うときは、同じ `--output-dir` を使う(ファイル名で参照するため)。

## 見た目と数字

- 色は `theme` の 2 つだけ。`dark`(ココアの地)が図・カード・レポート・スライドの既定、`light`(生成りの地)が文書の既定。貼り付け先に合わせて揃える。`palette` / `accent` は受け付けるが色は変わらない。
- 角を丸めない計器の見た目で、本文の書体は Pancake Sans(無い字は Noto Sans CJK)。
- 数字には、利用者の資料に書いてあるときだけ、いつもの範囲(`low` / `high`)・目標(`target`)・前の値(`previous`)を添える。範囲を作らない。範囲の外か `status` を書いたときだけ「要対応」の色・言葉・印が出る。
- 幅は 720(PNG は 2 倍)で、スマートフォンの幅でも読める。レポートを PC で見せるなら `columns: 2`(幅 1200)。

## 結果を渡す

- 終了コード 0 かつ `ok: true` なら成功。
- 渡すのは `files[]` の完成品。`.json` の sidecar と、stderr・最上位の `previews` に出る途中画像は渡さない。
- スライドと文書は PDF(`previews` で先頭ページの PNG も付けられる)。report は既定で PNG で、縦に長すぎると PDF になる(`result.format` を見る)。
- `delivered: false` は、まだ会話に添付していないという意味。自分で添付してから「送った」と伝える。
- 直すときは、隣の `<ファイル名>.json`(sidecar)にある spec や Markdown を直して呼び直す。

## 失敗したとき

| 返ってきたもの | 次にすること |
| --- | --- |
| `入力が不正(tools schema …)` | 示された場所(`spec.kind` など)を schema の名前と型に直して呼び直す |
| `知らない機能` | `tools list` の名前で呼び直す |
| `URL の画像は読まない` | 画像を手元に保存して `media_import` し、返った名前を書く |
| slides の `overflow` / `wraps` / `small_images` | 文量・ページ構成・図の向きを直して呼び直す |
| diagram の `islands` | 線の付いていない箱を消すか、線でつないで呼び直す |
| Typst・フォント・入口が無い | install.sh → `tools doctor` → 呼び直す |

## 入れる・直す

```sh
curl -fsSL https://github.com/haru0416-dev/mousa-tools/releases/download/v0.1.0-alpha.2/install.sh | MOUSA_TOOLS_VERSION=v0.1.0-alpha.2 bash
```

`/home/hatch/workspace/mousa-tools` に入れ、足りないフォントを揃えて doctor の結果を出す。試作版は版を指定しないと取れない(`MOUSA_TOOLS_VERSION`)。入れる先を変えるなら、最後の `bash` を `bash -s -- <入れる先>` にする。手元のアーカイブから入れるなら `MOUSA_TOOLS_ARCHIVE=<アーカイブ> bash install.sh`(隣に `SHA256SUMS`)。今の版は `$F version`。

- 更新: 上のコマンドの版(2 か所)を新しい版に替えて実行する。入口のパスは変わらない。前の版は `releases/` に 1 つだけ残る。
- 戻す: 前の版を指定して同じコマンドを実行する。通信できないときは `ln -sfn releases/<前の版> /home/hatch/workspace/mousa-tools/current` で切り替える。

## 未確認

- このスキルの置き場所と形式。muse-tan(第三者の公開例)では `~/workspace/custom-skills/<名前>/` に `SKILL.md` と `skill.yaml` を置いている。Muse の公式資料ではまだ確かめていない。
- Muse のチャットに PNG と PDF を添付できるか、その件数と大きさの上限。
- フォントの取得時に、Muse が apt の配布元への接続の承認を求めるか。
