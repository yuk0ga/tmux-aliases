#!/bin/sh
# tmux の alias・設定・チートシートを $HOME に入れる。何度実行してもよい。
#   sh install.sh            # alias + tmux 設定 + チートシート + Claude の skill
#   sh install.sh --no-skill # Claude の skill は入れない
set -eu

SRC="$(cd "$(dirname "$0")" && pwd)"
WITH_SKILL=1
[ "${1:-}" = "--no-skill" ] && WITH_SKILL=0

SH_BEGIN='# >>> tmux aliases >>>'
SH_END='# <<< tmux aliases <<<'
TM_BEGIN='# >>> tmux shared config >>>'
TM_END='# <<< tmux shared config <<<'

backup() {
  [ -f "$1" ] && cp "$1" "$1.bak-$(date +%Y%m%d%H%M%S)"
  return 0
}

# ファイルの BEGIN〜END ブロックを消して、新しい内容を末尾に足す
write_block() {
  file="$1"; begin="$2"; end="$3"; body="$4"
  tmp="$(mktemp)"
  if [ -f "$file" ]; then
    backup "$file"
    awk -v b="$begin" -v e="$end" '$0==b{s=1} !s{print} $0==e{s=0}' "$file" > "$tmp"
  else
    : > "$tmp"
  fi
  {
    printf '%s\n' "$begin"
    printf '%s\n' "$body"
    printf '%s\n' "$end"
  } >> "$tmp"
  mkdir -p "$(dirname "$file")"
  cat "$tmp" > "$file"
  rm -f "$tmp"
  echo "  updated $file"
}

echo "install from $SRC"

# 1. チートシート本体
mkdir -p "$HOME/bin"
cp "$SRC/bin/tmux-cheatsheet" "$HOME/bin/tmux-cheatsheet"
cp "$SRC/bin/tmux-cheatsheet.md" "$HOME/bin/tmux-cheatsheet.md"
chmod +x "$HOME/bin/tmux-cheatsheet"
echo "  installed $HOME/bin/tmux-cheatsheet"

# 2. alias 本体と tmux 設定
mkdir -p "$HOME/.config/tmux"
cp "$SRC/tmux-aliases.sh" "$HOME/.config/tmux/aliases.sh"
cp "$SRC/tmux.conf" "$HOME/.config/tmux/shared.conf"
echo "  installed $HOME/.config/tmux/{aliases.sh,shared.conf}"

# 3. シェルの rc から alias を読む。bash と zsh の両方、あるものだけ。
RCS=""
[ -f "$HOME/.bashrc" ] && RCS="$RCS $HOME/.bashrc"
[ -f "$HOME/.zshrc" ] && RCS="$RCS $HOME/.zshrc"
if [ -z "$RCS" ]; then
  case "${SHELL:-}" in
    *zsh) RCS="$HOME/.zshrc" ;;
    *) RCS="$HOME/.bashrc" ;;
  esac
  echo "  no rc file found; creating $RCS"
fi
for rc in $RCS; do
  write_block "$rc" "$SH_BEGIN" "$SH_END" \
    '[ -f "$HOME/.config/tmux/aliases.sh" ] && . "$HOME/.config/tmux/aliases.sh"'
done

# macOS の Terminal はログインシェルで起動して .bashrc を読まないので、
# bash を使う場合に限り .bash_profile から .bashrc を読ませる
if [ -f "$HOME/.bashrc" ] && [ ! -f "$HOME/.bash_profile" ] && [ ! -f "$HOME/.profile" ]; then
  printf '%s\n' '[ -f ~/.bashrc ] && . ~/.bashrc' > "$HOME/.bash_profile"
  echo "  created $HOME/.bash_profile (sources .bashrc)"
fi

# 4. ~/.tmux.conf から共有設定を読む（既存の設定は消さない）
write_block "$HOME/.tmux.conf" "$TM_BEGIN" "$TM_END" \
  'source-file ~/.config/tmux/shared.conf'

# 5. Claude の /tmux-cheatsheet
if [ "$WITH_SKILL" -eq 1 ]; then
  mkdir -p "$HOME/.claude/skills/tmux-cheatsheet"
  cp "$SRC/skill/SKILL.md" "$HOME/.claude/skills/tmux-cheatsheet/SKILL.md"
  echo "  installed $HOME/.claude/skills/tmux-cheatsheet/SKILL.md"
fi

echo
echo "done. 新しいシェルを開くか、次を実行して読み込む:"
echo "  . ~/.config/tmux/aliases.sh"
echo "すでに tmux が動いている場合は設定の再読み込み:"
echo "  tmux source-file ~/.tmux.conf"
