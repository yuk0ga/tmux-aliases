# tmux の alias。bash / zsh どちらからでも source できる。
# 元ネタ: https://www.hardscrabble.net/2023/my-tmux-aliases/

# 古い alias 版が残っていると t の関数定義が alias 展開されて落ちるので先に外す
unalias t tl ta to tch 2>/dev/null

# ~/bin を PATH に入れる（tch が参照する tmux-cheatsheet の置き場）
case ":$PATH:" in
  *":$HOME/bin:"*) ;;
  *) PATH="$HOME/bin:$PATH" ;;
esac

# ディレクトリごとに1セッション。名前は「ディレクトリ名 + パスのハッシュ4桁」。
# 同名ディレクトリが別パスにあっても衝突しない。
# shasum は macOS と perl-Digest-SHA のある環境、sha256sum は coreutils、
# openssl は両方に無いときの保険。どれも16進を返すので .tmux.conf 側の
# 末尾4桁を削る書式（[a-f0-9]{4}）と対になる。
_tmux_session_hash() {
  if command -v shasum >/dev/null 2>&1; then
    echo "$1" | shasum -a 256 | cut -c1-4
  elif command -v sha256sum >/dev/null 2>&1; then
    echo "$1" | sha256sum | cut -c1-4
  else
    echo "$1" | openssl dgst -sha256 | sed 's/.*= *//' | cut -c1-4
  fi
}

# 引数があればそれをセッション名にする（t レビュー会）。無ければディレクトリ名 + ハッシュ。
# -A は「同名があれば作らずにそこへ入る」。
t() {
  if [ $# -gt 0 ]; then
    tmux new-session -A -s "$*"
  else
    tmux new-session -A -s "$(basename "$PWD") $(_tmux_session_hash "$PWD")"
  fi
}

alias tl="tmux list-sessions -F '#{s/ [a-f0-9][a-f0-9][a-f0-9][a-f0-9]\$//:session_name}' 2>/dev/null || echo 'no sessions'"
alias ta='tmux attach-session'
alias to='tmux attach-session -t'
alias tch='tmux-cheatsheet'
