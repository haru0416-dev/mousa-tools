#!/usr/bin/env bash
# mousa-tools(図表と資料を描く道具)のリリースを、linux x86_64(glibc)の計算機に入れる。何度実行してもよい(同じ版なら展開を飛ばして点検だけ行う)。
#   MOUSA_TOOLS_VERSION=v0.1.0-alpha.2 bash install.sh [入れる先]           # GitHub の Release から、版を指定して
#   bash install.sh [入れる先]                                               # GitHub の最新の正式版から(試作版は取れない)
#   MOUSA_TOOLS_ARCHIVE=<アーカイブ> bash install.sh [入れる先]              # 手元のアーカイブ(隣に SHA256SUMS)から
# 配布元は既定で haru0416-dev/mousa-tools(MOUSA_TOOLS_RELEASE_REPO で変えられる)。
# 入れる先は既定で /home/hatch/workspace/mousa-tools。引数か MOUSA_TOOLS_RUNTIME で変えられる。
# root は要らない。入口は <入れる先>/bin/mousa-tools で、呼ぶときに環境変数は要らない。前の版へ戻すときも版を指定して実行する。
# 進捗は stderr、最後に tools doctor の結果 JSON を stdout に出す。認証は使わない。
set -euo pipefail

REPO="${MOUSA_TOOLS_RELEASE_REPO:-haru0416-dev/mousa-tools}"
VERSION="${MOUSA_TOOLS_VERSION:-latest}"
ASSET="mousa-tools-linux-x64.tar.gz"
runtime="${1:-${MOUSA_TOOLS_RUNTIME:-/home/hatch/workspace/mousa-tools}}"

log() { printf '[mousa-tools install] %s\n' "$*" >&2; }
fail() {
  log "失敗: $*"
  exit 1
}

[ "$(uname -s)-$(uname -m)" = "Linux-x86_64" ] || fail "linux x86_64 だけに対応する($(uname -s)-$(uname -m))"
# 実行ファイルには glibc 版のネイティブ部品だけを入れている
ldd --version 2>&1 | grep -qi glibc || fail "glibc の Linux だけに対応する(musl は不可)"
for command in curl tar sha256sum; do
  command -v "$command" >/dev/null 2>&1 || fail "$command が無い"
done

mkdir -p "$runtime/releases" "$runtime/bin" "$runtime/tmp"
runtime="$(cd "$runtime" && pwd)"
export MOUSA_TOOLS_RUNTIME="$runtime"
tmp="$(mktemp -d "$runtime/tmp/install.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT

if [ -n "${MOUSA_TOOLS_ARCHIVE:-}" ]; then
  # 公開前の確かめ用: 手元のアーカイブと SHA256SUMS を使う
  cp "$MOUSA_TOOLS_ARCHIVE" "$tmp/$ASSET"
  cp "$(dirname "$MOUSA_TOOLS_ARCHIVE")/SHA256SUMS" "$tmp/SHA256SUMS"
else
  [[ "$REPO" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || fail "MOUSA_TOOLS_RELEASE_REPO は owner/repo の形で書く($REPO)"
  if [ "$VERSION" = latest ]; then
    # GitHub の latest は試作版(prerelease)を指さない。試作版は MOUSA_TOOLS_VERSION で版を指定する
    base="https://github.com/$REPO/releases/latest/download"
  else
    [[ "$VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$ ]] || fail "MOUSA_TOOLS_VERSION は v0.1.0 や v0.1.0-alpha.1 の形で書く($VERSION)"
    base="https://github.com/$REPO/releases/download/$VERSION"
  fi
  log "$base/$ASSET を取得する"
  curl -fsSL -o "$tmp/$ASSET" "$base/$ASSET" || fail "アーカイブの取得(試作版なら MOUSA_TOOLS_VERSION で版を指定する)"
  curl -fsSL -o "$tmp/SHA256SUMS" "$base/SHA256SUMS" || fail "SHA256SUMS の取得"
fi
(cd "$tmp" && grep " $ASSET\$" SHA256SUMS | sha256sum -c --quiet -) || fail "アーカイブのハッシュが SHA256SUMS と合わない"

# アーカイブの中は mousa-tools-<版>/ の 1 ディレクトリ
# head が先に閉じると tar が SIGPIPE で終わり、pipefail で止まったので、この行だけ pipefail を外す
top="$(set +o pipefail; tar -tzf "$tmp/$ASSET" | head -1 | cut -d/ -f1)"
case "$top" in
  mousa-tools-v*) ;;
  *) fail "アーカイブの形が想定と違う($top)" ;;
esac
tag="${top#mousa-tools-}"
if [ -x "$runtime/releases/$tag/libexec/mousa-tools" ]; then
  log "$tag は展開済み"
else
  log "$tag を展開する"
  # 持ち主は展開する人にする(root で展開してもアーカイブの uid にしない)
  tar --no-same-owner -xzf "$tmp/$ASSET" -C "$tmp"
  rm -rf "$runtime/releases/$tag"
  mv "$tmp/$top" "$runtime/releases/$tag"
fi

previous="$(readlink "$runtime/current" 2>/dev/null || true)"
ln -sfn "releases/$tag" "$runtime/current"
ln -sfn ../current/bin/mousa-tools "$runtime/bin/mousa-tools"
log "入口: $runtime/bin/mousa-tools($tag)"

# 今の版と 1 つ前の版だけ残す
for dir in "$runtime"/releases/*; do
  name="releases/$(basename "$dir")"
  [ "$name" = "releases/$tag" ] || [ "$name" = "$previous" ] || rm -rf "$dir"
done

# exec にすると一時ディレクトリを消す trap が走らないので、子として呼ぶ
"$runtime/current/muse/setup.sh"
