#!/usr/bin/env bash
# mousa-tools(図表と資料を描く道具)のリリースを、linux x86_64(glibc)の計算機にインストールする。何度実行してもよい(同じバージョンなら展開を飛ばして点検だけ行う)。
#   MOUSA_TOOLS_VERSION=v0.1.0-alpha.6 bash install.sh [インストール先]     # GitHub の Release から、バージョンを指定して
#   bash install.sh [インストール先]                                         # GitHub の最新の正式版から(試作版は取れない)
#   MOUSA_TOOLS_ARCHIVE=<アーカイブ> bash install.sh [インストール先]        # 手元のアーカイブ(隣に SHA256SUMS)から
# 配布元は既定で haru0416-dev/mousa-tools(MOUSA_TOOLS_RELEASE_REPO で変えられる)。
# インストール先は既定で /home/hatch/workspace/mousa-tools。引数か MOUSA_TOOLS_RUNTIME で変えられる。
# 新しいバージョンの準備と点検(tools doctor)が通ってから bin/mousa-tools の指すバージョンを切り替える。失敗したら、元のバージョンと前のバージョンはそのまま残る。
# 同時に 2 つ動かしても、後の方は前の方が終わるまで待つ。
# root は要らない。呼ぶときに使うコマンドは <インストール先>/bin/mousa-tools で、環境変数は要らない。前のバージョンへ戻すときもバージョンを指定して実行する。
# 進捗は stderr、最後に tools doctor の結果 JSON を stdout に出す。認証は使わない。
set -euo pipefail

REPO="${MOUSA_TOOLS_RELEASE_REPO:-haru0416-dev/mousa-tools}"
VERSION="${MOUSA_TOOLS_VERSION:-latest}"
ASSET="mousa-tools-linux-x64.tar.gz"
runtime="${1:-${MOUSA_TOOLS_RUNTIME:-/home/hatch/workspace/mousa-tools}}"

# curl … | bash で動かすので、全体を関数にして最後に呼ぶ(途中で切れた物を動かさず、中で呼ぶ道具に残りを読ませない)
log() { printf '[mousa-tools install] %s\n' "$*" >&2; }
fail() {
  log "失敗: $*"
  exit 1
}

tmp=""
# この実行で展開し、まだ点検を通っていないバージョン。途中で止まったら消す
unfinished=""
cleanup() {
  [ -z "$tmp" ] || rm -rf "$tmp"
  [ -z "$unfinished" ] || rm -rf "$unfinished"
}

# current と bin/mousa-tools のリンクを 1 回の rename で差し替える(ln -sfn は消してから作るので、間に呼ぶとリンクが無い)
point() {
  local link="$1" target="$2"
  rm -f "$tmp/link"
  ln -s "$target" "$tmp/link"
  mv -fT "$tmp/link" "$link"
}

# 点検を通ったバージョンの目印。無ければ(前の install.sh で入れたバージョン)、ここで点検する
works() {
  [ -e "$runtime/releases/$1/.verified" ] ||
    "$runtime/releases/$1/bin/mousa-tools" tools doctor </dev/null >/dev/null 2>&1
}

main() {
  local command libc
  [ "$(uname -s)-$(uname -m)" = "Linux-x86_64" ] || fail "linux x86_64 だけに対応する($(uname -s)-$(uname -m))"
  # 実行ファイルには glibc 版のネイティブ部品だけを入れている
  # grep -q へ直につなぐと、先に閉じた grep のせいで ldd が SIGPIPE で終わり、pipefail で glibc でも止まることがあった
  libc="$(ldd --version 2>&1 || true)"
  [[ "${libc,,}" == *glibc* ]] || fail "glibc の Linux だけに対応する(musl は不可)"
  for command in curl tar sha256sum flock; do
    command -v "$command" >/dev/null 2>&1 || fail "$command が無い"
  done

  mkdir -p "$runtime/releases" "$runtime/bin" "$runtime/tmp"
  runtime="$(cd "$runtime" && pwd)"
  export MOUSA_TOOLS_RUNTIME="$runtime"

  # インストール先ごとに 1 つずつ動かす。鍵はファイルではなく開いている間だけ効くので、途中で止まっても残らない
  exec 9>"$runtime/tmp/install.lock"
  if ! flock -n 9; then
    log "ほかのインストールが動いているので、終わるまで待つ(最長 10 分)"
    flock -w 600 9 || fail "ほかのインストールが 10 分たっても終わらない。動いている install.sh を確かめてから、もう一度実行する"
  fi

  trap cleanup EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM HUP
  tmp="$(mktemp -d "$runtime/tmp/install.XXXXXX")"

  if [ -n "${MOUSA_TOOLS_ARCHIVE:-}" ]; then
    # 公開前の確かめ用: 手元のアーカイブと SHA256SUMS を使う
    cp "$MOUSA_TOOLS_ARCHIVE" "$tmp/$ASSET"
    cp "$(dirname "$MOUSA_TOOLS_ARCHIVE")/SHA256SUMS" "$tmp/SHA256SUMS"
  else
    local base
    [[ "$REPO" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || fail "MOUSA_TOOLS_RELEASE_REPO は owner/repo の形で書く($REPO)"
    if [ "$VERSION" = latest ]; then
      # GitHub の latest は試作版(prerelease)を指さない。試作版は MOUSA_TOOLS_VERSION でバージョンを指定する
      base="https://github.com/$REPO/releases/latest/download"
    else
      [[ "$VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$ ]] || fail "MOUSA_TOOLS_VERSION は v0.1.0 や v0.1.0-alpha.1 の形で書く($VERSION)"
      base="https://github.com/$REPO/releases/download/$VERSION"
    fi
    log "$base/$ASSET を取得する"
    curl -fsSL -o "$tmp/$ASSET" "$base/$ASSET" || fail "アーカイブの取得(試作版なら MOUSA_TOOLS_VERSION でバージョンを指定する)"
    curl -fsSL -o "$tmp/SHA256SUMS" "$base/SHA256SUMS" || fail "SHA256SUMS の取得"
  fi
  (cd "$tmp" && grep " $ASSET\$" SHA256SUMS | sha256sum -c --quiet -) || fail "アーカイブのハッシュが SHA256SUMS と合わない"

  # アーカイブの中は mousa-tools-<バージョン>/ の 1 ディレクトリ
  # head が先に閉じると tar が SIGPIPE で終わり、pipefail で止まったので、この行だけ pipefail を外す
  local top tag release
  top="$(set +o pipefail; tar -tzf "$tmp/$ASSET" | head -1 | cut -d/ -f1)"
  case "$top" in
    mousa-tools-v*) ;;
    *) fail "アーカイブの形が想定と違う($top)" ;;
  esac
  tag="${top#mousa-tools-}"
  release="$runtime/releases/$tag"
  if [ -x "$release/libexec/mousa-tools" ]; then
    log "$tag は展開済み"
  else
    log "$tag を展開する"
    # 持ち主は展開する人にする(root で展開してもアーカイブの uid にしない)
    tar --no-same-owner -xzf "$tmp/$ASSET" -C "$tmp"
    rm -rf "$release"
    unfinished="$release"
    mv "$tmp/$top" "$release"
  fi

  # リンクの書き方(相対・絶対)によらず、指しているバージョンの名前で比べる
  local before="" current
  current="$(readlink -f "$runtime/current" 2>/dev/null || true)"
  if [ "$(dirname "$current")" = "$(readlink -f "$runtime/releases")" ] && [ -d "$current" ]; then
    before="$(basename "$current")"
  fi

  # bin/mousa-tools の指すバージョンを切り替える前に、新しいバージョンを実際の置き場所で準備して点検する。結果の JSON は stdout に出る
  if ! "$release/muse/setup.sh" </dev/null; then
    if [ -n "$before" ]; then
      fail "$tag の準備か点検が通らないので、bin/mousa-tools は $before のまま変えていない"
    fi
    fail "$tag の準備か点検が通らないので、bin/mousa-tools を作っていない"
  fi
  touch "$release/.verified"

  # 前のバージョンが動く物かを、切り替える前に見ておく
  local prune=0
  if [ -n "$before" ] && [ "$before" != "$tag" ] && works "$before"; then
    prune=1
  fi

  # 切り替えの前に、消す物から外す。後で外すと、切り替えた直後に止まったとき、bin/mousa-tools が指すバージョンを消してしまう
  unfinished=""
  point "$runtime/current" "releases/$tag"
  point "$runtime/bin/mousa-tools" ../current/bin/mousa-tools
  log "呼ぶコマンド: $runtime/bin/mousa-tools($tag)"

  # 今のバージョンと 1 つ前のバージョンだけ残す。同じバージョンの入れ直しと、前のバージョンが動かないときは、戻せるバージョンを失わないように消さない
  if [ "$prune" = 1 ]; then
    local dir name
    for dir in "$runtime"/releases/*; do
      name="$(basename "$dir")"
      [ "$name" = "$tag" ] || [ "$name" = "$before" ] || rm -rf "$dir"
    done
  fi
}

main "$@"
exit
